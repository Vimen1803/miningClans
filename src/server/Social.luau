return function(G)
	local A, R = G.actions, G.R
	function G.quit(u)
		local team = u.team
		if not team then
			return
		end
		table.remove(team.order, table.find(team.order, u.key))
		u.team = nil
		if team.lead == u.key then
			team.lead = team.order[1]
		end
	end
	function A.team(u, action, key)
		local t = u.team
		local v = G.users[key]
		if action == "create" and not t then
			u.team = { id = G.id(), lead = u.key, order = { u.key } }
		elseif action == "leave" and t then
			G.quit(u)
		elseif not t or t.lead ~= u.key then
			return "Denied"
		elseif action == "disband" then
			for _, k in t.order do
				G.users[k].team = nil
			end
			t.order = {}
		elseif v and v.team == t and v ~= u and action == "kick" then
			G.quit(v)
		elseif v and v.team == t and action == "lead" then
			t.lead = key
		else
			return "Denied"
		end
		return "OK"
	end
	function A.invite(u, key, kind)
		local v = G.users[key]
		local t = u.team
		local s = G.owned[u.key]
		if not G.ready(v) or v == u or not v.p.settings.invite then
			return "Denied"
		end
		for _, x in v.pending do
			if x.from == u.key and x.kind == kind and x.expires > os.time() then
				return "Wait"
			end
		end
		local data = { from = u.key, name = u.player.Name, kind = kind, expires = os.time() + 30 }
		if kind == "party" and t and t.lead == u.key and #t.order < 4 and not v.team then
			data.team = t.id
		elseif kind == "visit" and s and not s.grace and v.mine ~= s and R.count(s.perm) < 3 then
			s.blocked[key] = nil
			data.session = s.id
			data.epoch = s.epoch
		elseif kind == "travel" and t and t.lead == u.key and v.team == t and u.mine and v.mine ~= u.mine then
			data.session = u.mine.id
			data.team = t.id
		elseif kind == "trade" and G.C.flags.trade and not v.trade and not u.trade then
			data.trade = true
		else
			return "Denied"
		end
		v.pending[G.id()] = data
		v.changed = true
		return "OK"
	end
	function A.reply(u, id, accept)
		local x = u.pending[id]
		if not x or x.expires <= os.time() then
			return "Expired"
		end
		-- The lift must be used first. Keep the invitation until expiry so it can be retried upstairs.
		if accept == "yes" and u.mine and (x.kind == "visit" or x.kind == "travel") then
			return "LiftNear"
		end
		u.pending[id] = nil
		local from = G.users[x.from]
		if not G.ready(from) then
			return "Expired"
		end
		local code = "Declined"
		if accept == "yes" then
			local t = from.team
			if x.kind == "party" then
				if not u.team and t and t.id == x.team and t.lead == from.key and #t.order < 4 then
					table.insert(t.order, u.key)
					u.team = t
					code = "OK"
				else
					code = "Full"
				end
			elseif x.kind == "visit" then
				local s = G.owned[from.key]
				if not s or R.count(s.perm) >= 3 then
					code = "Full"
				else
					code = G.join(u, x.session, x)
				end
			elseif
				x.kind == "travel"
				and t
				and t == u.team
				and t.id == x.team
				and t.lead == from.key
				and from.mine
				and from.mine.id == x.session
			then
				code = G.join(u, x.session)
			elseif x.trade and G.startTrade then
				code = G.startTrade(from, u)
			else
				code = "Expired"
			end
		end
		G.fire(from, "social", u.player.Name, code)
		return code
	end
	function G.bonus(u, root, now)
		local team = u.team
		if not team then
			return 1, false
		end
		local n = 1
		local pass = u.pass.Party
		for _, k in team.order do
			local v = G.users[k]
			if
				v ~= u
				and G.ready(v)
				and v.mine == u.mine
				and G.canMine(u.mine, v)
				and v.level == u.level
				and v.last > 0
				and now - v.last <= 10
				and G.near(v, root.Position, 25)
			then
				n += 1
				pass = pass or v.pass.Party
			end
		end
		return R.groupFactor(n), n > 1 and pass or false
	end
	function G.socialView(u, d)
		if u.team then
			d.team = { lead = u.team.lead, order = u.team.order }
		end
	end
end
