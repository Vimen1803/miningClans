-- Local Server & Clients test. Called only by the generated QA build.
if game:GetService("RunService"):IsStudio() then
	task.spawn(function()
		local function waitFor(fn)
			local deadline = os.clock() + 50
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
		assert(a.memory and b.memory)
		waitFor(function()
			return G.near(a, Vector3.new(0, 5, 19), 20) and G.near(b, Vector3.new(0, 5, 19), 20)
		end)
		task.wait(3)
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
		assert(A.invite(a, b.key, "party") == "OK" and A.reply(b, next(b.pending), "yes") == "OK")
		assert(A.join(b, s.id) == "Denied")
		assert(A.invite(a, b.key, "visit") == "OK" and A.reply(b, next(b.pending), "yes") == "Entered")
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
		node.hp = 4
		local ok = A.hit(a, s.id, node.id, "10")
		assert(ok == "Hit", ok)
		b.p.pick = 3
		local second = A.hit(b, s.id, node.id, "11")
		assert(second == "Hit", second)
		assert(b.factor == 1.25)
		local prev = G.fire
		local seen = {}
		G.fire = function(receiver, code, ...)
			if code == "pulse" then
				seen[receiver.key] = true
			end
			prev(receiver, code, ...)
		end
		assert(A.pulse(a, s.id) == "Pulse" and seen[a.key] and seen[b.key])
		assert(A.pulse(a, s.id) == "Wait")
		assert(A.pulse(b, other.id) == "Denied")
		G.fire = prev
		print("MC.MULTI PASS party shared pulse, cooldown and isolation")
		assert(A.hit(a, s.id, node.id, "12") == "Miss")
		assert(s.progress[1] == 1 and R.load(a.p.ore) + R.load(b.p.ore) == 1)
		print("MC.MULTI PASS shared break, active bonus, duplicate hit")
		assert(A.manage(a, s.id, "revoke", b.key) == "OK" and not b.mine)
		assert(A.manage(a, s.id, "Public") == "OK" and A.join(b, s.id) == "Denied")
		G.quit(a)
		assert(b.team.lead == b.key)
		G.close(s)
		G.close(other)
		assert(not a.mine and not b.mine)
		print("MC.MULTI PASS revoke, succession, cleanup")
	end)
end
