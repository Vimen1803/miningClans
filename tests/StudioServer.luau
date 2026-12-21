-- Appended only to the separate QA place, never shipped to players.
if game:GetService("RunService"):IsStudio() then
	task.spawn(function()
		repeat
			task.wait(0.25)
		until next(G.users)
		local u = select(2, next(G.users))
		assert(u.memory, "Requires in-memory store")
		local stats = game:GetService("Stats")
		local function metric(label)
			print("MC.Metric", label, stats:GetTotalMemoryUsageMb(), #workspace:GetDescendants())
		end
		local fake = {
			C = C,
			M = M,
			R = R,
			users = {},
			sessions = {},
			actions = {},
			id = G.id,
			fire = function() end,
			notify = function() end,
			rocks = 0,
			ready = G.ready,
			touch = G.touch,
		}
		for _, mod in { "World", "Sessions", "Mining", "Social" } do
			require(script.Parent[mod])(fake)
		end
		for i = 1, 9 do
			local k = tostring(i)
			fake.users[k] =
				{ key = k, player = { Name = "QA" .. i }, p = R.new(), pass = {}, pending = {}, rev = 0, sequence = 0 }
			fake.users[k].p.lock = { untilTime = os.time() + 120 }
		end
		local A = fake.actions
		local v = fake.users
		local a, b = v["1"], v["2"]
		metric("before")
		for i = 1, 8 do
			assert(A.create(v[tostring(i)], "1") == "Entered")
		end
		assert(A.create(v["9"], "1") == "Full")
		metric("eight")
		for _, s in fake.sessions do
			for l = 2, 4 do
				fake.room(s, l)
			end
		end
		metric("32_rooms")
		assert(a.mine.id ~= b.mine.id and A.hit(b, a.mine.id, "1.10.0.6", "1") == "Miss")
		assert(A.team(a, "create") == "OK")
		assert(A.invite(a, "2", "party") == "OK" and A.invite(a, "2", "party") == "Wait")
		assert(A.reply(b, next(b.pending), "yes") == "OK")
		assert(A.join(b, a.mine.id) == "LiftNear")
		for i = 2, 6 do fake.leave(v[tostring(i)]) end
		assert(fake.canMine(a.mine,b))
		assert(A.invite(a, "2", "visit") == "OK" and A.reply(b, next(b.pending), "yes") == "Entered")
		assert(A.manage(a, a.mine.id, "revoke", "2") == "OK" and b.mine == nil)
		assert(A.manage(a, a.mine.id, "Public") == "OK" and A.join(b, a.mine.id) == "Denied")
		for i = 3, 5 do
			local guest = v[tostring(i)]
			assert(A.join(guest, a.mine.id) == "Denied")
			assert(A.invite(a, guest.key,"visit") == "OK" and A.reply(guest,next(guest.pending),"yes") == "Entered")
			assert(not fake.canMine(a.mine,guest))
		end
		assert(A.invite(a,"6","visit") == "Denied")
		fake.quit(a)
		assert(b.team.lead == "2")
		a.mine.grace = os.time()
		fake.tickSessions(os.time())
		assert(not a.mine and not v["3"].mine)
		for _, s in fake.sessions do
			fake.close(s)
		end
		for i = 1, 2 do
			for j = 1, 8 do
				local f = v[tostring(j)]
				f.created = nil
				assert(A.create(f, "1") == "Entered")
			end
			for _, s in fake.sessions do
				fake.close(s)
			end
		end
		assert(not next(fake.sessions) and not next(fake.owned))
		metric("closed")
		print("MC.PASS session pool, party, visits, isolation, removal, grace")
		local stop = os.clock() + 85
		repeat
			task.wait(0.3)
		until u.mine or os.clock() > stop
		assert(u.mine, "Client did not enter")
		local mine = u.mine
		local rose = mine.nodes["1.10.0.6"]
		assert(G.actions.hit(u, mine.id, rose.id, "1") == "Range")
		G.teleport(u, rose.pos + Vector3.new(-4, 1, 0))
		assert(G.actions.hit(u, mine.id, rose.id, "2") == "Facing")
		u.player.Character:PivotTo(CFrame.lookAt(rose.pos + Vector3.new(-4, 1, 0), rose.pos + Vector3.yAxis))
		print("MC.PASS long distance and sideways strikes rejected")
		local probe = mine.nodes["1.-10.0.6"]
		for i = 1, 4 do
			probe.hp = 9 - 2 * i
			G.fracture(probe)
			assert(probe.stage == i and probe.part:FindFirstChild("Fracture"))
		end
		assert(probe.part:FindFirstChild("Facet") == nil)
		print("MC.PASS progressive cracks and facet loss")
		repeat
			task.wait(0.3)
		until not u.mine or os.clock() > stop
		assert(not u.mine and R.load(u.p.ore) > 0, "Missing mined load")
		assert(G.actions.sell(u) == "Near" and u.p.coins == 0 and R.load(u.p.ore) > 0)
		print("MC.PASS remote sale rejected in plaza")
		-- The real client walks to the new counter.
		repeat
			task.wait(0.3)
		until u.p.ach.sell or os.clock() > stop
		assert(u.p.ach.sell and G.save(u, false))
		print("MC.PASS saved", u.p.coins, u.p.tickets, stats.DataSendKbps, stats.DataReceiveKbps)
		metric("after")

		repeat
			task.wait(0.25)
		until u.mine or os.clock() > stop
		assert(u.mine == mine)
		local actions = G.actions
		local player = u.player
		-- Precondition fixtures only in this test build.
		assert(actions.lift(u, mine.id, "next") == "LiftNear")
		for i = 1, 4 do
			local room = mine.rooms[i]
			G.teleport(u, room.station)
			mine.progress[i] = 25
			mine.contrib[u.key][i] = true
			assert(actions.lift(u, mine.id, "next") == (i == 4 and "Complete" or "OK"))
		end
		assert(u.p.finished["1"] and u.p.records["1"] == 200)
		print("MC.PASS lift and final exit")
		mine.timer = 899
		G.tickSessions(os.time())
		local boss = mine.Boss
		assert(boss)
		local prev, gems = u.p.tickets, u.p.gems
		G.teleport(u, boss.pos + Vector3.new(0, 1, 5))
		player.Character:PivotTo(CFrame.lookAt(boss.pos + Vector3.new(0,1,5), boss.pos))
		assert(boss.part:FindFirstChild("EggShell") and boss.part:FindFirstChild("Core"))
		boss.hp = math.floor(boss.max * 0.20)
		G.fracture(boss)
		assert(boss.stage == 4 and boss.part:FindFirstChild("Fracture"))
		u.p.pick = 7
		u.p.picks["7"] = true
		assert(actions.hit(u, mine.id, boss.id, "777") == "Hit")
		assert(actions.hit(u, mine.id, boss.id, "778") == "Miss")
		task.wait(0.5)
		G.poll(u)
		assert(u.p.tickets == prev + 3 and u.p.ach.atlas1 and u.p.gems == gems + 10 + C.bossGems and u.p.delivery[boss.id] and u.p.daily[3] == 1)
		print("MC.PASS boss and single delivery")
		local runner = { UserId = -234, Name = "QA", Kick = function() end }
		local z = G.acquire(runner)
		assert(z and not G.acquire(runner))
		z.p.coins = 128
		assert(G.save(z, true))
		local nextProfile = G.acquire(runner)
		assert(nextProfile.p.coins == 128)
		assert(not G.save(z, false))
		print("MC.PASS session lock, reload, stale writer")
		G.leave(u)
		G.close(mine)
		for i = 2, 4 do
			u.created = nil
			u.p.unlocked[tostring(i)] = true
			assert(actions.create(u, tostring(i)) == "Entered")
			local s = u.mine
			for j = 1, 4 do
				assert(G.room(s, j).depth == C.mines[i][3] - (5 - j) * C.mines[i][4])
			end
			G.close(s)
		end
		print("MC.PASS all 16 chambers")
	end)
end
