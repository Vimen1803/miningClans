if game:GetService("RunService"):IsStudio() then
	task.wait(2)
	local function request(op, ...)
		task.wait(0.32)
		U.send(op, ...)
		repeat
			task.wait(0.1)
		until not U.waiting
		assert(not U.retry, "Timeout " .. op)
	end
	for _, page in
		{
			"Menu", "Explore", "Calendar",
			"Talent",
			"Trade",
			"Map",
			"Shop",
			"Inventory",
			"Style",
			"Premium",
			"Goals",
			"Weekly",
			"Party",
			"Gallery",
			"Settings",
			"Help",
			"Egg",
			"Pets",
			"Fuse",
			"Rebirth",
			"Join",
			"Index",
			"Sell",
		}
	do
		U.open(page)
		task.wait(0.06)
	end
	U.open(nil)
	for i = 1, 4 do
		U.kind = i
		U.open("Portal")
	end
	for i = 1, 5 do
		U.egg = i
		U.open("Odds")
	end
	for i = 1, 4 do
		U.variant = i
		U.open("Index")
	end
	U.open(nil)
	print("MC.PASS menus")
	RS.Action:FireServer("buy", Http:GenerateGUID(false), "bag", 0 / 0)
	RS.Action:FireServer("hit", Http:GenerateGUID(false), {}, "123", "1")
	RS.Action:FireServer("sell", Http:GenerateGUID(false), "forged")
	task.wait(0.5)
	U.open("Shop")
	U.confirm("Iron", "buy", "pick", 2)
	U.approve()
	repeat
		task.wait(0.1)
	until not U.waiting
	assert(U.page == "Premium" and U.shortfall == 500 and d.coins == 0)
	print("MC.PASS insufficient coins opens packs with correct shortfall")
	U.open(nil)
	request("create", "1")
	assert(d.mine, "Missing mine")
	task.wait(1.5)
	U.open("Lift")
	U.open("Access")
	U.open(nil)
	local folder = workspace:WaitForChild(d.mine.id, 5)
	local targets = { folder:FindFirstChild("1.10.0.6", true) }
	assert(targets[1] and targets[1]:GetAttribute("Ore") == "rose" and folder:FindFirstChild("1.-10.0.6", true))
	print("MC.PASS two accessible quartz seams")
	seq = 2
	local start = os.clock()
	for _, p in targets do
		local hp = p:GetAttribute("HP")
		repeat
			seq += 1
			RS.Action:FireServer("hit", Http:GenerateGUID(false), d.mine.id, p.Name, tostring(seq))
			task.wait(1.1)
		until d.load > 0 or not p.Parent or p:GetAttribute("HP") == hp or os.clock() - start > 20
		if d.load > 0 or os.clock() - start > 20 then
			break
		end
	end
	assert(d.load > 0, "No ore")
	print("MC.PASS mining", d.load, os.clock() - start)
	local cargo, quote = d.load, d.quote
	assert(quote > 0)
	U.open("Inventory")
	request("sell")
	assert(d.mine and d.coins == 0 and d.load == cargo)
	U.open("Shop")
	request("equip", "pick", "1")
	U.tab = "bag"
	U.open("Shop")
	request("equip", "bag", "1")
	U.open("Premium")
	U.open(nil)
	print("MC.PASS underground store, sale rejected and cargo intact")
	request("lift", d.mine.id, "plaza")
	assert(d.mine, "Lift allowed from far away")
	local hum = me.Character:FindFirstChildOfClass("Humanoid")
	hum:MoveTo(d.mine.center + Vector3.new(0,3,20))
	assert(hum.MoveToFinished:Wait(), "Walk to lift")
	request("lift", d.mine.id, "plaza")
	assert(not d.mine, "Could not leave using lift")
	task.wait(1)
	U.walkToSale()
	assert(U.page == "Sell", "Route to physical seller")
	print("MC.PASS path to the physical seller in the valley")
	request("sell")
	assert(d.coins == quote and d.load == 0 and d.quote == 0)
	print("MC.PASS sale", d.coins)
	request("hatch", "5")
	task.wait(1)
	assert(d.pets[U.pet].e == 5 and d.tickets == 0 and d.collection["5-2-1"], "Missing Lumi")
	print("MC.PASS Lumi hatch, tickets and collection")
	U.open("Pets")
	request("pet", "best")
	assert(select(2, next(d.pets)).equipped)
	U.open(nil)
	print("MC.PASS pet")
	request("join", d.own.id)
	local startCoins, first, n = d.coins, os.clock(), 0
	local last = startCoins
	repeat
		task.wait(0.05)
		if d.coins ~= last then
			assert(d.petRate == 0.3 and d.coins - last == 1, "1s income")
			n += 1
			last = d.coins
		end
	until n >= 3 or os.clock()-first > 14
	assert(n == 3 and os.clock()-first >= 8, "income cadence")
	print("MC.PASS online pet income", d.petRate, d.coins - startCoins, n, os.clock()-first)
end
