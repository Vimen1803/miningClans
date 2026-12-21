return function(G)
	local C, R = G.C, G.R
	local A = G.actions
	local slots, owned = {}, {}
	G.owned = owned
	function G.access(u, i)
		return u.p.unlocked[tostring(i)] or (i == 4 and u.pass.VIP)
	end
	-- Only the owner's live party may work a vein. A visit grants viewing access.
	function G.canMine(s, u)
		if not s or not u or s.blocked[u.key] then return false end
		local owner = G.users[s.owner]
		return (s.owner == u.key or (owner ~= nil and owner.team ~= nil and owner.team == u.team))
			and G.access(u, s.kind) == true
	end
	function G.leave(u)
		local s = u.mine
		if s then
			s.members[u.key] = nil
			if not next(s.members) then
				s.empty = os.time()
			end
			u.mine = nil
			u.level = nil
		end
		G.teleport(u, Vector3.new(0, 5, 19))
	end
	function G.close(s)
		if s.state ~= "Active" then
			return
		end
		s.state = "Closing"
		for _, u in s.members do
			G.leave(u)
			G.notify(u, "Closed")
		end
		for _, u in G.users do
			for id, v in u.pending do
				if v.session == s.id then
					u.pending[id] = nil
				end
			end
		end
		s.folder:Destroy()
		G.sessions[s.id] = nil
		owned[s.owner] = nil
		slots[s.slot] = nil
		table.clear(s.nodes)
		table.clear(s.rooms)
		s.state = "Closed"
	end
	local function enter(u, s, level)
		assert(not u.mine)
		s.members[u.key] = u
		s.empty = nil
		s.warned = nil
		u.mine = s
		u.level = level or 1
		u.factor = 1
		u.partyPass = false
		local room = G.room(s, u.level)
		G.teleport(u, room.center + Vector3.new(0, 4, 12))
		if G.canMine(s,u) and not u.p.ach.start then
			u.p.ach.start = true
			u.p.tickets += 1
		end
		G.touch(u)
		return "Entered", s.id
	end
	function A.create(u, kind)
 if u.mine then return "LiftNear" end
		local i = tonumber(kind)
		if not C.mines[i] or not G.access(u, i) then
			return "Denied"
		end
		if owned[u.key] then
			return "Own"
		end
		if (u.created or 0) > os.clock() then
			return "Wait"
		end
		local slot
		for n = 1, C.slots do
			if not slots[n] then
				slot = n
				break
			end
		end
		if not slot then
			return "Full"
		end
		local start = os.clock()
		local s = {
			id = G.id(),
			owner = u.key,
			ownerName = u.player.Name,
			kind = i,
			created = os.time(),
			seed = math.random(1, 100000000),
			slot = slot,
			state = "Creating",
			origin = Vector3.new(C.plotX[(slot-1)%4+1],0,slot <= 4 and -C.plotZ or C.plotZ),
			rooms = {},
			members = {},
			nodes = {},
			policy = "Private",
			perm = {},
			blocked = {},
			progress = {},
			contrib = {},
			max = u.p.stations[tostring(i)] or 1,
			timer = 0,
			folder = Instance.new("Folder"),
			atlas = {},
		}
		slots[slot] = s
		owned[u.key] = s
		u.created = start + 4
		s.folder.Name = s.id
		s.folder.Parent = workspace
		local ok, err = pcall(G.room, s, 1)
		if not ok then
			slots[slot] = nil
			owned[u.key] = nil
			s.folder:Destroy()
			warn(err)
			return "Failed"
		end
		G.sessions[s.id] = s
		s.state = "Active"
		print("MC.Open", s.id, os.clock() - start, R.count(slots))
		return enter(u, s)
	end
	function G.join(u, id, invite)
		local s = G.sessions[id]
		if not s or s.state ~= "Active" or s.grace then
			return "Closed"
		end
		if u.mine == s then
			return "OK"
		end
		if u.mine then return "LiftNear" end
		local worker = G.canMine(s,u)
		if not worker and not invite and not s.perm[u.key] then return "Denied" end
		if not G.ready(u) or G.sessions[id] ~= s or s.grace then
			return "Closed"
		end
		if u.transfer and (u.cancelled == u.transfer or os.clock() > u.untilAt) then
			return "Expired"
		end
		if invite and (invite.epoch ~= s.epoch or invite.expires <= os.time()) then
			return "Expired"
		end
		if s.blocked[u.key] then return "Denied" end
		if not worker then
			local visitors = 0
			for _, other in s.members do
				if not G.canMine(s, other) then visitors += 1 end
			end
			if visitors >= C.guests then return "Full" end
		end
		if R.count(s.members) >= 4 + C.guests then return "Full" end
		if invite then
			s.perm[u.key] = true
		end
		return enter(u, s)
	end
	A.join = function(u, id)
		return G.join(u, id)
	end
	function A.manage(u, id, action, key)
		local s = owned[u.key]
		if not s or s.id ~= id then
			return "Denied"
		end
		if action == "close" then
 if u.mine == s then return "LiftNear" end
			G.close(s)
		elseif action == "revoke" and key and key ~= u.key and (s.members[key] or s.perm[key]) then
			s.perm[key] = nil
			s.blocked[key] = true
			s.epoch = G.id()
			if s.members[key] then
				G.leave(s.members[key])
			end
		elseif table.find({ "Public", "Friends", "Private" }, action) then
			s.policy = action
			s.epoch = G.id()
			if action ~= "Public" then
				for k, v in s.members do
					if k ~= u.key and not s.perm[k] and not G.canMine(s,v) then
						G.leave(v)
						G.notify(v, "Closed")
					end
				end
			end
		else
			return "Denied"
		end
		return "OK"
	end
	function A.lift(u, id, dest)
		local s = u.mine
		local j = u.level
		if not s or s.id ~= id or not G.near(u, s.rooms[j].station, C.liftRadius) then
			return "LiftNear"
		end
		if dest == "plaza" then G.leave(u) return "OK" end
 local m = C.mines[s.kind]
		local k = tostring(s.kind)
		if dest == "next" then
			if not G.canMine(s,u) then return "Denied" end
			if (s.progress[j] or 0) < C.goal or not s.contrib[u.key] or not s.contrib[u.key][j] then
				return "Goal"
			end
			local n = math.min(j + 1, #m[8])
			s.max = math.max(s.max, n)
			u.p.stations[k] = math.max(u.p.stations[k] or 1, n)
			u.p.records[k] = math.max(u.p.records[k] or 0, s.rooms[j].depth + m[4])
			if j == #m[8] then
				u.p.finished[k] = true
				G.touch(u)
				return "Complete"
			end
			dest = tostring(n)
		end
		local n = tonumber(dest)
		if not m[8][n] or n > s.max then
			return "Denied"
		end
		G.room(s, n)
		u.level = n
		G.teleport(u, s.rooms[n].station + Vector3.new(0, 1, -1))
		G.touch(u)
		return "OK"
	end
	function G.tickSessions(now)
		for _, s in G.sessions do
			if (s.grace and now >= s.grace) or (s.empty and now - s.empty >= C.idle) then
				G.close(s)
			elseif s.empty then
				if now - s.empty >= C.idle - 30 and not s.warned then
					s.warned = true
					G.notify(G.users[s.owner], "Idle")
				end
			else
				local level
				for _, member in s.members do
					if G.canMine(s,member) then
						level = member.level
						if member.key == s.owner then break end
					end
				end
				if level and not s.Boss then
					s.timer += 1
					if s.timer >= C.bossInterval then
						G.special(s, "Boss", level)
						s.timer = 0
					end
				end
				for _, b in s.nodes do
					if b.due and now >= b.due then
						local clear = true
						for _, v in s.members do
							if G.near(v, b.pos, 5) then
								clear = false
								break
							end
						end
						if clear then
							G.spawnBlock(s, b)
						else
							b.due = now + 2
						end
					end
				end
			end
		end
	end
end
