-- One earned pet per side. The journal's terminal decision is immutable.
local X = {}
function X.eligible(p, id)
	local pet = p.pets[id]
	return pet and pet.origin == "earned" and not pet.equipped and not pet.locked and not pet.reserved and not pet.bound
end
function X.reserve(p, id, tx)
	if not X.eligible(p, id) or next(p.reservations) then
		return false
	end
	p.reservations[tx] = id
	p.pets[id].reserved = tx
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
