-- Local Server & Clients test. Called only by the generated QA build.
if game:GetService("RunService"):IsStudio() then
	task.spawn(function()
		local function waitFor(fn)
			local deadline = os.clock() + 180
			repeat
				task.wait(0.2)
			until fn() or os.clock() > deadline
			assert(fn(), "Requires 2 connected clients")
		end
		waitFor(function()
			return R.count(G.users) >= 2
		end)
		local list = {}
		for _, v in G.users do
			table.insert(list, v)
		end
		local a, b = list[1], list[2]
		local A = G.actions
		assert(a.memory and b.memory and a.player ~= b.player)
		print("MC.MULTI Connected", a.player.Name, b.player.Name, #game.Players:GetPlayers())
		waitFor(function()
			return G.near(a, Vector3.new(0, 5, 19), 20) and G.near(b, Vector3.new(0, 5, 19), 20)
		end)
		task.wait(3)
		R.pet(a.p,"lumi",5,2,1,1)
		a.p.pets.lumi.bound = true
		a.p.pets.lumi.origin = "purchased"
		b.p.coins, b.p.paidCoins = 75, 50
		assert(A.invite(a,b.key,"trade")=="OK")
		assert(A.reply(b,next(b.pending),"yes")=="OK")
		local function trade(u,action,what)
			local t=u.trade
			return A.trade(u,action,t.id.."-"..t.version,what)
		end
		assert(trade(a,"offer","pet.lumi")=="OK")
		assert(trade(b,"offer","coins.60")=="OK")
		assert(trade(a,"accept")=="OK" and trade(b,"accept")=="OK")
		assert(trade(a,"confirm")=="Wait")
		assert(trade(b,"offer","coins.65")=="OK" and not a.trade.review)
		assert(trade(a,"accept")=="OK" and trade(b,"accept")=="OK")
		task.wait(5.2)
		assert(trade(a,"confirm")=="OK" and trade(b,"confirm")=="OK")
		assert(b.p.pets.lumi and not a.p.pets.lumi and a.p.coins==65 and a.p.paidCoins==40 and b.p.paidCoins==10)
		print("MC.MULTI PASS purchased pet for coins, review reset and paid balance")
		task.wait(1)
		assert(A.create(a, "1") == "Entered" and A.create(b, "1") == "Entered")
		local s = a.mine
		local other = b.mine
		task.wait(1)
		assert(s ~= other and A.hit(b, s.id, "1.10.0.6", "1") == "Miss")
		assert(A.team(a, "create") == "OK")
		assert(A.invite(a, b.key, "party") == "OK")
		assert(A.reply(b, next(b.pending), "no") == "Declined")
		assert(A.invite(a, b.key, "party") == "OK")
		b.pending[next(b.pending)].expires = os.time() - 1
		assert(A.reply(b, next(b.pending), "yes") == "Expired")
		table.clear(b.pending)
		assert(A.join(b, s.id) == "LiftNear")
		assert(A.invite(a, b.key, "visit") == "OK")
		local invite = next(b.pending)
		assert(A.reply(b, invite, "yes") == "LiftNear" and b.pending[invite])
		assert(A.lift(b, other.id, "plaza") == "LiftNear")
		G.teleport(b, other.rooms[1].station)
		assert(A.lift(b, other.id, "plaza") == "OK")
		assert(A.join(b, s.id) == "Denied")
		assert(A.reply(b, invite, "yes") == "Entered" and not b.pending[invite])
		assert(A.sell(a) == "Near" and A.sell(b) == "Near")
		print("MC.MULTI PASS isolation, party, invitation lifecycle, join")
		G.teleport(a, s.rooms[1].center + Vector3.new(5, 4, 4.5))
		G.teleport(b, s.rooms[1].center + Vector3.new(5, 4, 7.5))
		task.wait(1)
		local node = s.nodes["1.10.0.6"]
		assert(node and node.part)
		for _, v in { a, b } do
			local root = v.player.Character.PrimaryPart
			root.CFrame = CFrame.lookAt(root.Position, Vector3.new(node.pos.X, root.Position.Y, node.pos.Z))
		end
		local before = node.hp
		assert(not G.canMine(s,b) and A.hit(b,s.id,node.id,"9") == "Miss" and node.hp == before)
		assert(R.load(b.p.ore) == 0)
		print("MC.MULTI PASS spectator denied mining and loot")
		assert(A.invite(a, b.key, "party") == "OK" and A.reply(b, next(b.pending), "yes") == "OK")
		assert(G.canMine(s,b))
		node.hp = 4
		local ok = A.hit(a, s.id, node.id, "10")
		assert(ok == "Hit", ok)
		b.p.pick = 3
		b.p.picks["3"] = true
		local second = A.hit(b, s.id, node.id, "11")
		assert(second == "Hit", second)
		assert(b.factor == 1.25)
		assert(A.lift(a, s.id, "plaza") == "LiftNear")
		assert(A.hit(a, s.id, node.id, "12") == "Miss")
		assert(s.progress[1] == 1 and R.load(a.p.ore) + R.load(b.p.ore) == 1)
		print("MC.MULTI PASS shared break, active bonus, duplicate hit")
		G.special(s, "Boss", 1)
		local egg = s.Boss
		local ga, gb = a.p.gems, b.p.gems
		local ta, tb = a.p.tickets, b.p.tickets
		for i, v in {a, b} do
			local pos = egg.pos + Vector3.new(i == 1 and -2 or 2, -1, 6)
			G.teleport(v, pos)
			v.p.pick = 4
			v.p.picks["4"] = true
			v.player.Character:PivotTo(CFrame.lookAt(pos, egg.pos - Vector3.yAxis))
		end
		assert(A.hit(a, s.id, egg.id, "13") == "Hit")
		assert(A.hit(b, s.id, egg.id, "14") == "Hit")
		if s.Boss then
			task.wait(1)
			assert(A.hit(a, s.id, egg.id, "15") == "Hit")
		end
		waitFor(function() return a.p.delivery[egg.id] and b.p.delivery[egg.id] end)
		assert(a.p.gems == ga + C.bossGems and b.p.gems == gb + C.bossGems)
		assert(a.p.tickets == ta + C.bossTickets and b.p.tickets == tb + C.bossTickets)
		print("MC.MULTI PASS cooperative egg, rewards to both players")
		G.quit(a)
		assert(b.team.lead == b.key and not G.canMine(s,b))
		assert(A.manage(a, s.id, "revoke", b.key) == "OK" and not b.mine)
		assert(A.manage(a, s.id, "Public") == "OK" and A.join(b, s.id) == "Denied")
		G.close(s)
		G.close(other)
		assert(not a.mine and not b.mine)
		print("MC.MULTI PASS revoke, succession, cleanup")
		task.wait(1)
		if game:GetService("StudioTestService"):GetTestArgs()=="MC" then
			game:GetService("StudioTestService"):EndTest("MC.MULTI PASS")
		end
	end)
end
