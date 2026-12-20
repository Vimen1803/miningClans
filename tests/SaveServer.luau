-- Injected only into the isolated Studio save check.
if game:GetService("RunService"):IsStudio() then
	task.spawn(function()
		repeat
			task.wait(0.2)
		until next(G.users)
		local u = select(2, next(G.users))
		assert(game.ServerStorage.MiningClansLocalV1.Value == "Check" and u.localSave, "Missing local test store")
		-- Isolate fixed balance assertions from the independently tested income scheduler.
		u.income = { last = math.huge }
		local p = u.p
		if p.saveCheck == CHECK_ID then
			assert(
				p.coins == 924300 and p.tickets == 12 and p.pick == 2 and p.bag == 2 and p.unlocked["2"],
				"Shop reload"
			)
			assert(
				p.outfit == "tide"
					and p.cosmetics.tide
					and p.talents[1] == 1
					and p.settings.reduce
					and p.settings.lang == "en",
				"Settings reload"
			)
			assert(p.gems == 100 and p.weekClaims["1"] and p.claims["1"], "Missions reload")
			assert(
				R.count(p.pets) == 3 and p.pets.keep.locked and p.pets.keep.equipped and p.collection["1-2-2"],
				"Pet reload"
			)
			assert(
				R.load(p.ore) == 8 and p.stations["1"] == 2 and p.records["1"] == 50 and p.delivery["qaBoss"],
				"Cargo reload"
			)
			assert(p.ops["retry-hatch"] and p.credits.Speed == 1 and p.receipts.test == "Speed", "Ledger reload")
			print(
				"MC.CHECK PASS reopened exact balances, pets, claim flags, collection, gear, styles, settings, cargo and ledgers"
			)
			u.player:SetAttribute("Fixture", "Reload")
			return
		end
		local fresh = R.new()
		fresh.lock = p.lock
		u.p = fresh
		p = fresh
		R.rotate(p, os.time())
		p.coins = 976000
		p.tickets = 5
		p.gems = 100
		p.weekly[1] = 250
		p.daily[1] = 50
		p.stations["1"] = 2
		p.records["1"] = 50
		for _, id in { "one", "two", "three" } do
			R.pet(p, id, 1, 2, 1, os.time())
		end
		R.pet(p, "keep", 1, 5, 1, os.time())
		assert(R.receipt(p, "Speed", "test"))
		assert(R.award(p, {}, { id = "qaBoss", n = 8, ore = "1_1_1", bonus = 1.25, tickets = 1 }))
		R.once(p, "retry-hatch", { "OK" })
		G.touch(u)
		sync(u, true)
		u.player:SetAttribute("Fixture", "Start")
		local untilAt = os.clock() + 50
		repeat
			task.wait(0.25)
		until u.mine or os.clock() > untilAt
		assert(u.mine, "Client did not reach mine")
		repeat
			task.wait(0.25)
		until u.pulseAt or os.clock() > untilAt
		assert(u.pulseAt and p.outfit == "tide" and R.count(p.pets) == 3)
		print("MC.CHECK state", p.coins, p.gems, p.tickets)
		assert(p.coins == 924300 and p.gems == 100 and p.tickets == 12, "Unexpected final balances")
		p.saveCheck = CHECK_ID
		G.touch(u)
		while u.saving or u.busy do
			task.wait(0.1)
		end
		assert(G.save(u, false))
		print("MC.CHECK PASS snapshot written and read back")
	end)
end
