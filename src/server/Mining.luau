return function(G)
	local R, M, C = G.R, G.M, G.C
	function G.actions.sell(u)
		if u.mine or not G.near(u, G.sell.Position, 11) then
			return "Near"
		end
		local first = not u.p.ach.sell
		local code, total, n, value = R.sell(u.p, 1)
		if code == "Sold" and first then
			print("MC.FirstSale", os.time() - u.start)
		end
		return code, total, n, value
	end
	local function broken(s, b)
		local boss = b.special == "Boss"
		local units = if boss
			then C.bossUnits
			elseif b.special then 15 * s.kind
			else C.ores[b.ore].units + (b.hits >= 3 and 1 or 0)
		local eligible = {}
		for k, n in b.damage do
			local contributor = s.members[k]
			if G.canMine(s,contributor) and G.ready(contributor)
				and (not boss or n >= math.min(b.max * 0.01, 5000 * s.kind)) then
				eligible[k] = n
			end
		end
		local grant = M.split(eligible, units)
		local jobs = {}
		for k, n in grant do
			local v = s.members[k]
			if boss then
				local active = os.clock() - b.last[k] <= 10
				jobs[k] = {
					id = b.id,
					ore = b.ore,
					n = n + (active and math.floor(n * 0.25) or 0),
					bonus = b.bonus[k],
					tickets = C.bossTickets * s.kind,
					gems = C.bossGems * s.kind,
				}
			elseif n > 0 and v then
				local p = v.p
				if R.add(p, v.pass, b.ore, n, b.bonus[k]) then
					p.daily[1] += 1
					p.weekly[1] += 1
					p.blocks += 1
					if M.nextTicket(p.blocks - 1) == p.blocks then
						p.tickets += 1
					end
					G.touch(v)
				else
					G.notify(v, "FullBag")
				end
			end
			if v then
				s.contrib[k] = s.contrib[k] or {}
				s.contrib[k][b.level] = true
				if
					C.flags.atlas
					and R.count(s.contrib[k]) == #C.mines[s.kind][8]
					and not v.p.ach["atlas" .. s.kind]
				then
					v.p.ach["atlas" .. s.kind] = true
					v.p.gems += 10
					G.touch(v)
					G.notify(v, "Atlas")
				end
			end
		end
		if boss then
			task.spawn(G.journal, jobs, b.id)
		end
		s.progress[b.level] = (s.progress[b.level] or 0) + 1
		if C.flags.community then
			G.rocks += 1
			if G.rocks % 250 == 0 then
				G.festival = os.time() + 60
			end
		end
		b.part:Destroy()
		b.part = nil
		if b.special then
			s[b.special] = nil
			s.nodes[b.id] = nil
		else
			b.due = os.time() + C.respawn
			if b.behind and not b.behind.part and not b.behind.due then
				G.spawnBlock(s, b.behind)
			end
		end
	end
	local function visible(u, b, range)
		local root = G.near(u, b.pos, range)
		if not root then
			return
		end
		local from = root.Position + Vector3.yAxis
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		for _, v in u.mine.members do
			table.insert(ignore, v.player.Character)
		end
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(from, b.pos - from, params)
		if hit and hit.Instance == b.part then
			return root
		end
		return nil
	end
	local function strike(u, b, pet)
		local s, p = u.mine, u.p
		if
			not b
			or not b.part
			or b.hp <= 0
			or b.level ~= u.level
			or not G.canMine(s, u)
			or s.members[u.key] ~= u
		then
			return "Miss"
		end
		if (b.special ~= "Boss" and R.load(p.ore) >= R.cap(p, u.pass)) or R.load(p.mail) > C.inbox - C.bossUnits * 2 then
			return "FullBag"
		end
		if b.special ~= "Boss" then
			for key in b.damage do
				local v = s.members[key]
				if v and v.critical then
					return "Wait"
				end
			end
		end
		local root = visible(u, b, pet and 12 or 9)
		if not root then
			return "Range"
		end
		local now = os.clock()
		if not pet then
			local delta = b.pos - root.Position
			local flat = Vector3.new(delta.X, 0, delta.Z)
			local half = b.part.Size * 0.5
			local shoulder = root.Position + Vector3.new(0, 0.65, 0)
			local point = b.pos + (shoulder - b.pos):Max(-half):Min(half)
			if (point - shoulder).Magnitude > C.reach or flat.Magnitude < 0.1 then
				return "Range"
			end
			if root.CFrame.LookVector:Dot(flat.Unit) < 0.76 then
				return "Facing"
			end
			local rate = M.swingRate(C.picks[p.pick][4],u.pass.VIP,p.speedUntil>os.time(),C.maxRate)
			if u.last > 0 and now - u.last < 1 / rate - 0.025 then
				return "Wait"
			end
			u.combo = if u.last > 0 and now - u.last <= 2 then math.min(1.2, u.combo + 0.04) else 1
			u.last = now
			u.target = b.id
		end
		local factor, pass = G.bonus(u, root, now)
		u.factor = factor
		u.partyPass = pass
		local crit = math.random(100) <= 5
		local dmg = math.min(
			b.hp,
			M.damage(
				pet or C.picks[p.pick][3],
				p.talents[1],
				p.reb,
				factor * (pass and 1.25 or 1),
				pet and 1 or u.combo,
				crit
			)
		)
		b.hp -= dmg
		b.damage[u.key] = (b.damage[u.key] or 0) + dmg
		b.last[u.key] = now
		b.bonus[u.key] = factor
		if C.flags.resonance and not b.special and b.hits < 3 then
			if not b.window or now - b.window > 4 then
				b.hits = 0
				b.window = now
			end
			b.hits += 1
			if b.hits == 3 then
				b.part.Color = b.part.Color:Lerp(Color3.fromHex(C.ores[b.ore].tint), 0.26)
				b.part:SetAttribute("Crack", true)
			end
		end
		b.part:SetAttribute("HP", b.hp)
		if b.hp > 0 then
			G.fracture(b)
		end
		for _, v in s.members do
			if v.level == b.level then
				G.fire(v, "impact", b.pos, dmg, b.hp, crit, pet ~= nil, u.key, b.face or Vector3.zAxis, b.ore, b.max, b.special == "Boss")
			end
		end
		if b.hp == 0 then
			broken(s, b)
		end
		u.changed = true
		return "Hit"
	end
	function G.actions.hit(u, id, node, seq)
		local n = tonumber(seq)
		if not u.mine or u.mine.id ~= id or not M.valid(n, 1e12) or n <= u.sequence then
			return "Miss"
		end
		u.sequence = n
		return strike(u, u.mine.nodes[node])
	end
	
end
