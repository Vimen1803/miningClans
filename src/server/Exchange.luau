-- A committed journal always wins, even if a server stops between profile saves.
local X = {}
local wallet = { coins = "paidCoins", tickets = "paidTickets", gems = false }
local inventory = { pick = "picks", bag = "bags", style = "cosmetics" }

function X.eligible(p, id)
	local pet = p.pets[id]
	return pet and not pet.equipped and not pet.locked and not pet.reserved
end

-- Clients send a selector, never the contents of an item or its provenance.
function X.describe(p, selector, C)
	if type(selector) ~= "string" then return nil end
	local kind, key, qty = selector:match("^(%a+)%.([%w_%-]+)%.?(%d*)$")
	if not kind then return nil end
	local o = {kind=kind, id=key, selector=selector}
	if kind == "ore" then
		local n = tonumber(qty)
		if not C.ores[key] or not n or n < 1 or n > (p.ore[key] or 0) then return nil end
		o.amount = n
		local total = 0
		for ore, count in p.ore do total += C.ores[ore].price * count end
		o.credit = math.floor(p.credit * (C.ores[key].price*n/total))
	elseif qty ~= "" then return nil
	elseif kind == "pet" then
		if not X.eligible(p,key) then return nil end
		o.pet = table.clone(p.pets[key])
	elseif inventory[kind] then
		if not p[inventory[kind]][key] then return nil end
		if kind == "style" then
			if key == p.outfit or key == "trail" then return nil end
			local found = false
			for _,style in C.styles do if style[1]==key then found=true end end
			if not found then return nil end
		elseif key=="1" or tonumber(key)==p[kind] or not C[inventory[kind]][tonumber(key)] then return nil end
	elseif wallet[kind] ~= nil or kind == "speed" then
		local n = tonumber(key)
		local balance = if kind == "speed" then p.credits.Speed else p[kind]
		if not key:match("^%d+$") or not n or n < 1 or n > balance or n > C.maxBalance then return nil end
		o.amount = n
		if wallet[kind] then o.paid = math.max(0, n - (balance - p[wallet[kind]])) end
	else return nil end
	return o
end

function X.fits(p, incoming, giving, C, R, cap)
	local k = incoming.kind
	if k == "pet" then
		return not p.pets[incoming.id] and (giving.kind == "pet" or R.count(p.pets)<50)
	elseif inventory[k] then
		return not p[inventory[k]][incoming.id]
	elseif k == "ore" then
		return R.load(p.ore) + incoming.amount - (giving.kind=="ore" and giving.amount or 0) <= cap
	end
	return (if k=="speed" then p.credits.Speed else p[k]) + incoming.amount <= C.maxBalance
end

local function transfer(p,o,sign)
	local k = o.kind
	if k=="pet" then
		p.pets[o.id] = if sign>0 then table.clone(o.pet) else nil
		if sign>0 then
			local pet = o.pet
			p.collection[pet.e.."-"..pet.s.."-"..pet.v] = true
		end
	elseif inventory[k] then
		p[inventory[k]][o.id] = if sign>0 then true else nil
	elseif k=="ore" then
		p.credit += sign*o.credit
		local n = (p.ore[o.id] or 0) + sign*o.amount
		p.ore[o.id] = if n>0 then n else nil
	elseif k=="speed" then
		p.credits.Speed += sign*o.amount
	else
		p[k] += sign*o.amount
		if wallet[k] then p[wallet[k]] += sign*o.paid end
	end
end

function X.reserve(p, offer, tx)
	if next(p.reservations) then return false end
	if type(offer)=="string" then -- v1 journal
		if not X.eligible(p,offer) then return false end
		p.pets[offer].reserved = tx
	else
		transfer(p,offer,-1)
	end
	p.reservations[tx] = offer
	return true
end
function X.decide(row, decision)
	if row and row.state == "Prepared" then
		row.state = decision
	end
	return row
end
function X.apply(p, row, key)
	if not row or row.state == "Prepared" then
		return false
	end
	local tx = row.id
	local mine = p.reservations[tx]
	if not mine then
		return p.delivery[tx] == true or row.state == "Cancelled"
	end
	if type(mine) == "table" then
		if row.state == "Committed" and row.incoming[key] then
			transfer(p,row.incoming[key],1)
			p.delivery[tx] = true
		elseif row.state == "Cancelled" then
			transfer(p,mine,1)
		else return false end
		p.reservations[tx] = nil
		return true
	end
	if not p.pets[mine] or p.pets[mine].reserved ~= tx then
		return false
	end
	if row.state == "Committed" then
		local incoming = row.incoming[key]
		if not incoming or p.pets[incoming.id] then
			return false
		end
		p.pets[mine] = nil
		local pet = table.clone(incoming.pet)
		pet.reserved = nil
		p.pets[incoming.id] = pet
		p.collection[pet.e .. "-" .. pet.s .. "-" .. pet.v] = true
		p.delivery[tx] = true
	elseif row.state == "Cancelled" then
		p.pets[mine].reserved = nil
	else
		return false
	end
	p.reservations[tx] = nil
	return true
end
return X
