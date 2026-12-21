local Policy = game:GetService("PolicyService")
local X = require(script.Parent.Exchange)
return function(G)
	local log = G.adapter("Trade_v1")
	local R = G.R
	local function allowed(u)
		if u.memory and game:GetService("RunService"):IsStudio() then return true end
		local ok, info = pcall(Policy.GetPolicyInfoForPlayerAsync, Policy, u.player)
		return ok and info and info.IsPaidItemTradingAllowed == true
	end
	local function resolve(tx, choice)
		return G.update(log, tx, function(old)
			return X.decide(old, choice)
		end)
	end
	local function recover(u)
		if u.busy or u.saving or u.critical or not G.ready(u) or not next(u.p.reservations) then
			return
		end
		u.critical = true
		for tx in u.p.reservations do
			local row = resolve(tx, "Cancelled")
			if X.apply(u.p, row, u.key) then
				G.touch(u)
				G.save(u, false)
			end
		end
		u.critical = false
	end
	local oldPoll = G.poll
	G.poll = function(u)
		recover(u)
		oldPoll(u)
	end
	G.recover = G.poll
	if not G.C.flags.trade then
		return
	end
	function G.startTrade(a, b)
		if
			not allowed(a)
			or not allowed(b)
			or not G.ready(a)
			or not G.ready(b)
			or a.trade
			or b.trade
			or next(a.p.reservations)
			or next(b.p.reservations)
		then
			return "Denied"
		end
		local t = { id = G.id(), a = a, b = b, version = 1, offers = {}, yes = {}, final = {} }
		a.trade = t
		b.trade = t
		a.changed = true
		b.changed = true
		return "OK"
	end
	function G.cancelTrade(u)
		local t = u.trade
		if t and not t.pending then
			t.a.trade = nil
			t.b.trade = nil
			t.a.changed = true
			t.b.changed = true
		end
	end
	local function settle(t)
		local a, b = t.a, t.b
		local ia = X.describe(a.p,t.offers[a.key],G.C)
		local ib = X.describe(b.p,t.offers[b.key],G.C)
		if
			not G.ready(a)
			or not G.ready(b)
			or a.critical
			or b.critical
			or a.saving
			or b.saving
			or not ia or not ib or a.failed or b.failed
			or (ia.kind == ib.kind and (ia.amount and ia.kind ~= "ore" or ia.id == ib.id))
			or not X.fits(a.p,ib,ia,G.C,R,R.cap(a.p,a.pass))
			or not X.fits(b.p,ia,ib,G.C,R,R.cap(b.p,b.pass))
		then
			return "Invalid"
		end
		a.critical = true
		b.critical = true
		t.pending = true
		local tx = t.id
		local data = {
			id = tx,
			state = "Prepared",
			incoming = { [a.key] = ib, [b.key] = ia },
		}
		local logRow = G.update(log, tx, function(old)
			return old or data
		end)
		-- Profiles stay locked through prepare, reservation, decision and delivery.
		local ready = logRow
			and logRow.state == "Prepared"
			and X.reserve(a.p, ia, tx)
			and X.reserve(b.p, ib, tx)
			and G.save(a, false)
			and G.save(b, false)
		local row = resolve(tx, ready and "Committed" or "Cancelled")
		-- A missing journal cannot have reserved either asset.
		if not logRow and not row then row = {id=tx,state="Cancelled"} end
		local complete = true
		for _, v in { a, b } do
			if not X.apply(v.p, row, v.key) or not G.save(v, false) then
				complete = false
			end
			G.touch(v)
			v.trade = nil
			v.critical = false
		end
		return if row and row.state == "Committed" and complete then "OK" else "Pending"
	end
	function G.actions.trade(u, op, version, id)
		local t = u.trade
		if not t or t.pending or (t.id.."-"..t.version) ~= version then
			return "Expired"
		end
		local a, b = t.a.key, t.b.key
		if op == "cancel" then
			G.cancelTrade(u)
		elseif op == "offer" and X.describe(u.p,id,G.C) then
			t.offers[u.key] = id
			t.version += 1
			t.yes = {}
			t.final = {}
			t.review = nil
		elseif not t.offers[a] or not t.offers[b] then
			return "Invalid"
		elseif op == "accept" and not t.review then
			t.yes[u.key] = true
			if t.yes[a] and t.yes[b] then
				t.review = os.time() + 5
			end
		elseif op == "confirm" and t.review and os.time() >= t.review then
			t.final[u.key] = true
			if t.final[a] and t.final[b] then
				return settle(t)
			end
		else
			return "Wait"
		end
		t.a.changed = true
		t.b.changed = true
		return "OK"
	end
	function G.tradeView(u, d)
		local t = u.trade
		d.reserved = next(u.p.reservations) ~= nil
		if not t then
			return
		end
		local v = {
			id = t.id,
			partner = if t.a == u then t.b.key else t.a.key,
			offers = {},
			version = t.version,
			review = t.review,
			yes = t.yes,
			final = t.final,
			pending = t.pending,
		}
		for _, player in { t.a, t.b } do
			local id = t.offers[player.key]
			if id then
				v.offers[player.key] = X.describe(player.p,id,G.C)
			end
		end
		d.trade = v
	end
end
