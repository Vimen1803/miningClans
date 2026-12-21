-- Local UI-only diagnostic. Run through tools/ui.py.
assert(game:GetService("RunService"):IsStudio() and d.memory)
U.fixture = true
local meKey = tostring(me.UserId)
local friend = "-22"
local pressed, rendered = 0, 0
U.request = function(req)
	assert(type(req.op) == "string" and req.id)
	U.requested = req.op
end
U.walkToPlot = function()
	U.walked = true
end
U.walkToSale = function()
	U.walked = true
end
d.pets = {
	a = { e = 1, s = 2, v = 1, date = 1 },
	b = { e = 1, s = 2, v = 1, date = 2 },
	c = { e = 1, s = 2, v = 1, date = 3 },
	lumi = { e = 5, s = 2, v = 1, date = 4, equipped = true, locked = true },
}
d.own = { kind = 1, id = "local", policy = "Friends", members = { [meKey] = true }, count = 1, perm = {} }
d.mine = {
	kind = 1,
	id = "local",
	level = 1,
	max = 3,
	atlas = 3,
	progress = 20,
	depth = 0,
	center = Vector3.zero,
	boss = 1,
	bossMax = 100000,
	bossHP = 72000,
	contribution = 13000,
	timer = 620,
	factor = 1,
}
d.people[friend] = { name = "Miner" }
d.invites = { test = { name = "Miner", kind = "party", expires = d.now + 30 } }
d.list = { other = { kind = 2, name = "Miner", policy = "Friends", count = 2, depth = 50 } }
d.ore = { rose = 7, ["1_1_1"] = 12 }
d.load = 19
d.quote = 108
d.petRate = 30
d.credits.Speed = 1
d.pass.VIP = true
d.pass.PetCrown = true
d.pass.PetWings = true
d.pass.AutoBest = true
d.cosmetics.trail = true
d.team = { lead = meKey, order = { meKey, friend } }
d.daily[1] = d.dailyGoals[1]
d.weekly[1] = d.weeklyGoals[1]
d.ach.start = true
d.settings.reduce = true
U.C.flags.trade = true
d.trade = {
	partner = friend,
	version = 2,
	offers = { [meKey] = { pet = d.pets.a, id = "a" }, [friend] = {
		pet = d.pets.b,
		id = "b",
	} },
	yes = {},
	final = {},
}
U.pet = "lumi"
U.kind = 1
U.egg = 1
U.selected = { "a", "b", "c" }
U.confirm("Test", "buy", "pick", 2)
local function inspect(root)
	local buttons = {}
	for _, b in root:GetDescendants() do
		if b:IsA("GuiButton") and b.Visible and U.buttons[b] then
			assert(b.Selectable and b.Size.X.Offset > 0 and b.Size.Y.Offset > 0, b.Name)
			table.insert(buttons, U.buttons[b])
		end
	end
	U.testClick = true
	for _, callback in buttons do
		callback()
		pressed += 1
	end
	U.testClick = false
end
for _, size in { Vector2.new(1280, 660), Vector2.new(390, 786), Vector2.new(805, 339) } do
	U.testSize(size)
	U.hud()
	inspect(U.hudRoot)
	inspect(me.PlayerGui.Wallet)
	for _,b in me.PlayerGui.Wallet:GetDescendants() do
		if b:IsA("GuiButton") and U.buttons[b] and table.find({"coin","gem","ticket"},b.Name) then
			U.buttons[b]()
			assert(U.page=="Premium" and U.currency==({coin="coins",gem="gems",ticket="tickets"})[b.Name])
			U.open(nil)
		end
	end
	for page in U.pages do
		U.egg = 1
		U.kind = 1
		U.pet = "lumi"
		U.selected = { "a", "b", "c" }
		U.tab = "pick"
		U.open(page)
		task.wait()
		local window=U.root.Modal.Window
		local content = window.Content
		assert(content:IsA("ScrollingFrame") and not window:FindFirstChild("Navigation"), page)
		assert(window.Back.Visible and window.Close.Visible and window:FindFirstChild("Income",true), page)
		if page == "Party" or page == "Settings" or page == "Confirm" then
			assert(window.Size.X.Offset<=590 and window.Size.Y.Offset<=476, page)
		else
			assert(window.Size.X.Offset>=U.w-20 and window.Size.Y.Offset>=U.h-30, page)
		end
		if page == "Shop" or page == "Premium" or page == "Map" or page == "Inventory" or page == "Pets" then
			assert(math.abs(window.AbsolutePosition.Y-window.Parent.AbsolutePosition.Y)<2,page)
			local relative = window.Back.AbsolutePosition-window.AbsolutePosition
			assert(relative.Y >= game.GuiService.TopbarInset.Height - 1 or relative.X >= game.GuiService.TopbarInset.Min.X - 1,
				page .. " controls " .. tostring(relative) .. " " .. tostring(game.GuiService.TopbarInset))
		end
		assert(content.AbsolutePosition.Y+content.AbsoluteSize.Y<=window.AbsolutePosition.Y+window.AbsoluteSize.Y+2,page)
		assert(content.AbsoluteSize.Y > 0 and content.AbsoluteCanvasSize.Y + 3 >= content.UIListLayout.AbsoluteContentSize.Y,page)
		if page == "Pets" then assert(not window:FindFirstChildWhichIsA("TextBox",true)) end
		if page == "Goals" or page == "Weekly" then
			for _,item in window:GetDescendants() do
				if item:IsA("TextLabel") then assert(not item.Text:find("Racha diaria")) end
			end
		end
		if page == "Shop" or page == "Pets" or page == "Premium" or page == "Fuse" then
			assert(window.Pinned.Size.Y.Offset > 0 and window.Pinned.Position.Y.Offset >= 66, page)
			for _,line in content:GetDescendants() do
				if line:IsA("UIGridLayout") then assert(line.FillDirectionMaxCells <= 4 and line.CellSize.Y.Offset >= 170) end
			end
		end
		inspect(window.Pinned)
		inspect(content)
		rendered += 1
	end
	for i=1,4 do U.tradeTab=i U.open("Trade") inspect(U.root.Modal.Window.Content) end
	local win = U.root.Modal.Window
	for _,key in {"coins","gems","tickets"} do
		U.open(nil)
		U.currency=key
		U.open("Premium")
		task.wait()
		local list = win.Content
		for _,name in {"coins","gems","tickets","pets","passes"} do
			assert(list:FindFirstChild("Section_"..name),name)
		end
		assert(list["Section_"..key].LayoutOrder==2,key)
		assert(list.AbsoluteCanvasSize.Y>list.AbsoluteSize.Y)
		list.CanvasPosition=Vector2.new(0,120)
		U.render(true)
		task.wait()
		assert(math.abs(list.CanvasPosition.Y-120)<2, "Scroll reset "..tostring(list.CanvasPosition))
		inspect(list)
	end
	U.open(nil)
	U.tab="pick"
	U.open("Shop")
	U.tab="bag"
	U.open("Shop")
	U.open("Premium")
	U.buttons[win.Back]()
	assert(U.page=="Shop" and U.tab=="bag")
	U.buttons[win.Back]()
	assert(U.page=="Shop" and U.tab=="pick")
	U.buttons[win.Back]()
	assert(not U.page)
	U.open("Menu")
	U.open("Settings")
	U.buttons[win.Close]()
	assert(not U.page)
	U.open("Calendar")
	U.goBack()
	assert(not U.page)
	U.open(nil)
	print("MC.UI PASS layout and callbacks", size, rendered, pressed)
end
U.testSize(Vector2.new(1280,660))
for i=1,46 do d.pets["extra"..i]={e=1,s=2,v=1,date=i} end
U.selected={}
U.open("Pets")
U.open("Fuse")
task.wait()
local scroll=U.root.Modal.Window.Content
local pinned=U.root.Modal.Window.Pinned
local y=pinned.AbsolutePosition.Y
scroll.CanvasPosition=Vector2.new(0,scroll.AbsoluteCanvasSize.Y)
task.wait()
assert(scroll.CanvasPosition.Y>1000 and pinned.AbsolutePosition.Y==y)
local last
for _,b in scroll:GetDescendants() do
	if b:IsA("GuiButton") and U.buttons[b] and (not last or b.AbsolutePosition.Y>last.AbsolutePosition.Y) then last=b end
end
assert(last and last.AbsolutePosition.Y+last.AbsoluteSize.Y<=scroll.AbsolutePosition.Y+scroll.AbsoluteSize.Y+1)
U.buttons[last]()
task.wait()
assert(#U.selected==1 and scroll.CanvasPosition.Y>1000)
U.goBack()
assert(U.page=="Pets")
for i=1,46 do d.pets["extra"..i]=nil end
print("MC.UI PASS 50 pets, scroll to last row, select, back")
U.testSize(Vector2.new(390, 786))
U.open(nil)
d.mine.boss = nil
d.invites = {}
U.hud()
for _, pair in
	{
		{ "login", "Denied" },
		{ "buy", "Funds" },
		{ "hatch", "Tickets" },
		{ "pet", "Full" },
		{ "join", "Denied" },
		{ "sell", "Near" },
		{ "lift", "LiftNear" },
		{ "save", "SavePending" },
		{ "fuse", "Invalid" },
	}
do
	U.confirm("Test", pair[1], "pick", 2)
	U.waiting = { op = pair[1], id = "mock" }
	U.answer("mock", pair[2], 500)
	if pair[2] == "Funds" or pair[2] == "Tickets" then
		assert(U.page == "Premium")
	end
	assert(not U.waiting)
	U.open(nil)
end
d.mine.progress = 25
d.mine.contributed = true
U.open("Lift")
inspect(U.root.Modal.Window.Content)
assert(U.requested == "lift")
U.open(nil)
d.mine = nil
d.plots = {["1"] = {name="Miner",kind=2,count=2}}
U.hud()
U.open("Explore")
inspect(U.root.Modal.Window.Content)
assert(U.walked)
U.open("Sell")
inspect(U.root.Modal.Window.Content)
d.trade.review = d.now + 5
U.open("Trade")
inspect(U.root.Modal.Window.Content)
d.team = nil
d.trade = nil
U.open("Party")
inspect(U.root.Modal.Window.Content)
U.open("Trade")
inspect(U.root.Modal.Window.Content)
U.open("Shop")
U.tab = "bag"
U.open("Shop")
inspect(U.root.Modal.Window.Content)
print("MC.UI PASS error states, sell, review, invite, bags", pressed)
d.settings.reduce = false
for _, kind in {"Hatched","Fused"} do
	U.pet = "lumi"
	U.reveal = kind
	U.fused = kind == "Fused"
	d.pets.lumi.v = U.fused and 2 or 1
	U.open("Reveal")
	task.wait(1.95)
	local reward = U.root.Modal.Window.Content:FindFirstChildWhichIsA("ViewportFrame", true)
	assert(reward and reward.ImageTransparency == 0 and reward.Size.X.Offset == 184)
	print("MC.UI PASS animated reward",kind)
end
U.reveal = "Fused"
U.open("Reveal")
task.wait(0.13)
U.open(nil)
task.wait(1)
print("MC.UI PASS close during fusion")
U.testSize(nil)
U.open("Goals")
