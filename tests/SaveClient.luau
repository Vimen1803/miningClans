if game:GetService("RunService"):IsStudio() then
	repeat
		task.wait(0.2)
	until me:GetAttribute("Fixture")
	assert(d.localSave and not d.memory)
	if me:GetAttribute("Fixture") == "Reload" then
		assert(d.coins == 924300 and d.pets.keep.equipped and d.load == 8 and d.settings.lang == "en")
		print("MC.CHECK PASS client reloaded after stop")
		U.pet = "keep"
		U.open("Detail")
		return
	end
	local function request(op, ...)
		task.wait(0.28)
		U.send(op, ...)
		repeat
			task.wait(0.05)
		until not U.waiting
		assert(not U.retry and not d.failed, op)
	end
	U.open("Shop")
	request("buy", "pick", 2)
	request("equip", "pick", 2)
	request("buy", "pick", 2)
	U.tab = "bag"
	U.open("Shop")
	request("buy", "bag", 2)
	request("equip", "bag", 2)
	request("buy", "mine", 2)
	assert(d.coins == 924500 and d.cap == 250 and d.pick == 2 and d.bag == 2 and d.unlocked["2"])
	print("MC.CHECK PASS gear + mine purchases, duplicates and equip")
	assert(d.tickets == 8, "Initial 5 plus boss 1 plus unlock 2")
	U.open("Egg")
	request("hatch", 1)
	assert(d.tickets == 7 and U.page == "Reveal")
	U.pet = "keep"
	U.open("Detail")
	request("pet", "lock", "keep")
	U.selected = { "one", "two", "three" }
	U.open("Fuse")
	request("fuse", "one", "two", "three")
	assert(d.pets[U.pet].v == 2 and d.collection["1-2-2"] and not d.pets.one)
	U.open("Pets")
	request("pet", "best")
	assert(d.pets.keep.equipped and d.pets.keep.locked)
	print("MC.CHECK PASS hatch, render, lock, fusion, collection, equip best")
	U.open("Goals")
	request("claim", 1)
	request("claim", 1)
	U.open("Weekly")
	request("weekly", 1)
	request("weekly", 1)
	U.open("Rebirth")
	request("talent", 1)
	U.open("Style")
	request("style", "tide")
	request("style", "tide")
	assert(d.gems == 100 and d.outfit == "tide")
	U.open("Settings")
	request("setting", "reduce")
	request("setting", "lang")
	assert(d.settings.reduce and d.settings.lang == "en")
	print("MC.CHECK PASS weekly, daily, duplicate claims, talent, outfit, language and accessibility")
	U.open(nil)
	request("create", 1)
	task.wait(1.2)
	assert(d.mine and d.mine.level == 1)
end
