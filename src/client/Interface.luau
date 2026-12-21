local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Http = game:GetService("HttpService")

local rgb = Color3.fromHex
local gold = "FFB848"
local blue = "25446A"
local pos = UDim2.fromScale
local size = UDim2.fromOffset
return function(U)
	local me = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "Deepstar"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ClipToDeviceSafeArea = true
	gui.DisplayOrder = 5
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = me:WaitForChild("PlayerGui")
	local root = Instance.new("Frame", gui)
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = pos(0.5, 0.5)
	local scale = Instance.new("UIScale", root)
	local box, label, button, paint = U.box, U.label, U.button, U.paint
	U.gui = gui
	U.root = root
	local d = U.d
	local function T(es, en)
		return if d.settings and d.settings.lang == "en" then en else es
	end
	U.T = T
	local function fmt(n)
		local s = tostring(n or 0)
		return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
	end
	U.fmt = fmt
    function U.rate(n)
        local value=string.format("%.3f",n or 0)
        return (value:gsub("0+$",""):gsub("%.$",""))
    end
	require(script.Parent:WaitForChild("Hud"))(U)
	local shade = box(root, "Frame", 1, 1, 0, 0)
	shade.Name = "Modal"
	shade.BackgroundColor3 = rgb("080C30")
	shade.BackgroundTransparency = 0.63
	shade.Visible = false
	shade.Active = true
	shade.ZIndex = 10
	local window = U.tile(shade, 680, 480, 0, 0, "panel")
	window.Edge.Thickness = 4.5
	window.Name = "Window"
	window.SelectionGroup = true
	for _, dir in { "Up", "Down", "Left", "Right" } do
		window["SelectionBehavior" .. dir] = Enum.SelectionBehavior.Stop
	end
	local zoom = Instance.new("UIScale", window)
	local banner = U.tile(window, 480, 62, 0, -12, "sky")
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, -11)
	local emblem = box(banner, "Frame", 58, 58, 0, 0)
	local title = label(banner, 300, 58, 60, 0, "", 34)
	local close = button(window, 49, 49, 0, 0, "×", function()
		U.open(nil)
	end, "red", 38)
	close.Name = "Close"
	local list = box(window, "Frame", 1, 1, 12, 64)
	list.Name = "Content"
	local fit = Instance.new("UIScale",list)
	local footer = box(window,"Frame",1,46,0,0)
	footer.Name = "Navigation"
	local previous = button(footer,70,38,5,1,"◀",function() U.flip(-1) end,"sky",20)
	local nextButton = button(footer,70,38,155,1,"▶",function() U.flip(1) end,"lime",20)
	local counter = label(footer,80,40,75,0,"",18)
	local current = 1
	local pages, shared
	function U.flip(delta)
		current = math.clamp(current+delta,1,#pages)
		for index,rows in pages do
			for _,o in rows do o.Visible = index==current end
		end
		counter.Text = current.." / "..#pages
		previous.Visible = current>1
		nextButton.Visible = current<#pages
		U.first = nil
		for _,rows in {pages[current],shared} do
			for _,o in rows do
				U.first = U.first or o:FindFirstChildWhichIsA("GuiButton",true)
			end
		end
		if UIS.GamepadEnabled and UIS:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			GuiService.SelectedObject = U.first or (nextButton.Visible and nextButton) or close
		end
	end
	local layout = Instance.new("UIListLayout", list)
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	-- Show actionable errors inside the current header, without floating panels.
	local statusVersion = 0
	function U.feedback(msg)
		if not U.page then
			U.hudStatus(msg)
			return
		end
		statusVersion += 1
		local version = statusVersion
		title.Text = msg
		title.TextColor3 = rgb("FFF19A")
		task.delay(2.4, function()
			if version == statusVersion then
				title.Text = U.heading or ""
				title.TextColor3 = Color3.new(1,1,1)
			end
		end)
	end
	local retry
	retry = button(root, 320, 43, 0, 0, "", function()
		local pending = U.retry
		U.retry = nil
		retry.Visible = false
		if pending then
			U.request(pending)
		end
	end, gold)
	retry.Visible = false
	retry.ZIndex = 16
	local retryText = label(retry, 310, 40, 5, 0, "", 18)
	local cancel = box(root, "TextButton", 300, 44, 0, 0, gold, "", 16)
	cancel.Visible = false
	cancel.ZIndex = 16
	paint(cancel, "red")
	local cancelText = label(cancel, 290, 40, 5, 1, "", 19)
	cancel.Activated:Connect(function()
		local req = U.waiting
		if req and (req.op == "join" or req.op == "create") then
			U.rs.Action:FireServer("cancel", Http:GenerateGUID(false), req.id)
			U.waiting = nil
			cancel.Visible = false
			U.open(nil)
			U.feedback(T("Entrada cancelada", "Entry cancelled"))
		end
	end)
	function U.request(req)
		if req.op == "join" or req.op == "create" then
			cancelText.Text = T("Entrando… Cancelar", "Entering… Cancel")
			cancel.Visible = true
		end
		U.waiting = req
		U.rs.Action:FireServer(req.op, req.id, table.unpack(req.args))
		task.delay(6, function()
			if U.waiting == req then
				U.waiting = nil
				cancel.Visible = false
				if req.op == "join" or req.op == "create" then
					U.rs.Action:FireServer("cancel", Http:GenerateGUID(false), req.id)
					U.feedback(T("Tiempo agotado. Vuelve a entrar.", "Timed out. Try again."))
					return
				end
				U.retry = req
				retryText.Text = T("Sin respuesta • Reintentar", "No reply • Retry")
				retry.Visible = true
				U.rs.Action:FireServer("sync", Http:GenerateGUID(false))
			end
		end)
	end
	function U.send(op, ...)
		if U.waiting then
			return
		end
		local args = { ... }
		for i, v in args do
			args[i] = tostring(v)
		end
		U.retry = nil
		retry.Visible = false
		U.request({ op = op, args = args, id = Http:GenerateGUID(false) })
	end
	function U.answer(id, code, ...)
		local req = U.waiting or U.retry
		if not req or req.id ~= id then
			return
		end
		U.waiting = nil
		cancel.Visible = false
		U.retry = nil
		retry.Visible = false
		local currency = ({buy="coins", fuse="coins", talent="gems", style="gems", hatch="tickets"})[req.op]
		if (code == "Funds" or code == "Tickets") and currency and type((...)) == "number"
			and (U.page == "Confirm" or U.page == "Odds") then
			U.shortfall = (...)
			U.premiumTab = 1
			U.currency = currency
			U.returnPage = U.page == "Confirm" and U.back or U.page
			U.open("Premium")
			return
		end
		if code == "Entered" or (req.op == "lift" and code == "OK") then
			U.open(nil)
		elseif code == "Hatched" or code == "Fused" then
			U.selected = {}
			U.pet = (...)
			U.reveal = code
			U.fused = code == "Fused"
			U.open("Reveal")
		elseif U.page == "Confirm" then
			U.open(U.back)
		elseif U.page then
			U.render(true)
		end
		if code ~= "OK" and code ~= "Hatched" and code ~= "Fused" and code ~= "Entered" and code ~= "Sold" and code ~= "Complete" then
			local msg = U.message(code, ...)
			if msg then U.feedback(msg) end
		end
	end
	function U.confirm(text, op, ...)
		local args = { ... }
		U.back = U.page
		U.question = text
		U.operation = op
		U.arguments = args
		U.approve = function()
			U.send(op, table.unpack(args))
		end
		U.open("Confirm")
	end
	function U.setTitle(t)
		statusVersion += 1
		U.heading = t
		title.Text = t
		title.TextColor3 = Color3.new(1,1,1)
	end
	function U.header(t)
		U.setTitle(t)
		emblem:ClearAllChildren()
		local key = ({
			Sell = "coin",
			Coins = "coin",
			Portal = "Gate" .. (U.kind or 1),
			Join = "Globe", Explore="Globe",
			Access = "Lock",
			Reveal = "Pets",
			Detail = "Pets",
			Weekly = "Goals",
			Fuse = "Pets",
			Gallery = "Goals",
			Index = "Pets",
			Confirm = "Help",
			Talent = "gem",
			Premium = "VIP",
			Odds = "Egg",
		})[U.page] or U.page
		U.art(emblem, key, 30, 26, 63, -9)
		paint(banner, ({
			Index = "lilac",
			Reveal = "pink",
			Fuse = "lilac",
			Egg = "lilac",
			Odds = "lilac",
			Coins = "amber",
			Sell = "amber",
		})[U.page] or "sky")
	end
	local order = 0
	local maxHeight = 574
	local function row(h)
		order += 1
		local o = box(list, "Frame", U.width, h, 0, 0, nil)
		o.LayoutOrder = order
		return o
	end
	U.row = row
	function U.text(t, h, color)
		return label(row(h or 41), U.width - 10, h or 41, 5, 0, t, 16, color)
	end
	function U.btn(t, fn, bg, h)
		local b = button(row((h or 48) + 6), U.width - 10, h or 48, 5, 3, t, fn, bg, 20)
		U.first = U.first or b
		return b
	end
	function U.pair(t, f, t2, g, firstColor, secondColor)
		local r = row(52)
		local w = math.floor((U.width - 22) / 2)
		local b = button(r, w, 46, 5, 3, t, f, firstColor or "sky", 19)
		U.first = U.first or b
		local b2 = button(r, w, 46, w + 17, 3, t2, g, secondColor or "lilac", 19)
		return b, b2
	end
	function U.render(keep)
		if not U.page then
			return
		end
		if not keep then current=1 end
		U.fixedRows=0
		for _, o in list:GetChildren() do
			if o ~= layout and o ~= fit then
				o:Destroy()
			end
		end
		U.updateBalance = nil
 U.first = nil
		order = 0
		U.pages[U.page]()
		-- Each row is indivisible. Keep tab selectors and both trade offers in view.
		local rows,total,pinned,maxRow = {},0,0,0
		for _,o in list:GetChildren() do
			if o:IsA("Frame") then
				rows[o.LayoutOrder]=o
				total += o.Size.Y.Offset + 8
				if o.LayoutOrder<=U.fixedRows then pinned+=o.Size.Y.Offset+8
				else maxRow=math.max(maxRow,o.Size.Y.Offset+8) end
			end
		end
		local available = maxHeight-81
		local multi = total > available / .80
		local room = available - (multi and 47 or 0)
		local budget = math.max(room/.82, pinned+maxRow)
		pages,shared={{}},{}
		local used,highest=0,0
		for i,o in rows do
			local cost=o.Size.Y.Offset+8
			if i<=U.fixedRows then table.insert(shared,o)
			else
				if multi and used>0 and used+cost+pinned>budget then
					table.insert(pages,{})
					used=0
				end
				table.insert(pages[#pages],o)
				used+=cost
				highest=math.max(highest,used)
			end
		end
		footer.Visible = #pages>1
		local nav = footer.Visible and 47 or 0
		local height = math.max(1,pinned+highest)
		fit.Scale = math.min(1,(available-nav)/height)
		local ww=window.Size.X.Offset
		local hh=maxHeight
		window.Size=size(ww,hh)
		list.Size=size(U.width+12,height)
		list.Position=size((ww-(U.width+12)*fit.Scale)/2,64+(available-nav-height*fit.Scale)*.5)
		footer.Size=size(230,44)
		footer.Position=size((ww-230)/2,hh-54)
		U.flip(0)
	end
	function U.open(page)
		if (not U.page) ~= not page then
			pcall(function()
				game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat, page == nil)
			end)
		end
		if U.stopWalk then
			U.stopWalk()
		end
		if page ~= "Premium" then U.shortfall = nil U.premiumTab = nil U.currency = nil end
		U.page = page
		shade.Visible = page ~= nil
		U.down = false
		U.tap = false
		U.hudRoot.Visible = page == nil
		if U.signs then
			U.signs()
		end
		if page then
			U.render(false)
			if not d.settings.reduce then
				zoom.Scale = 0.89
				U.motion(zoom, 0.205, { Scale = 1 }, Enum.EasingStyle.Back)
			else
				zoom.Scale = 1
			end
		elseif UIS.GamepadEnabled then
			GuiService.SelectedObject = nil
		end
	end
	local function center(o, x, y)
		o.AnchorPoint = Vector2.new(0.5, 0.5)
		o.Position = size(x, y)
	end
	local function resize()
		local a = gui.AbsoluteSize
		if a.X == 0 or a.Y == 0 then
			return
		end
		local portrait = a.Y > a.X
		scale.Scale =
			math.clamp(math.min(a.X / (portrait and 425 or 762), a.Y / 447), 0.42, math.clamp(a.X / 1160, 1.03, 1.32))
		local w, h = math.floor(a.X / scale.Scale), math.floor(a.Y / scale.Scale)
		root.Size = size(w, h)
		shade.Size = size(w, h)
		local ww, hh = w - 24, h - 38
		maxHeight = hh
		window.Size = size(ww, hh)
		center(window, w / 2, h / 2 + 5)
		center(close, ww - 25, 17)
		local bw = math.min(ww - 105, 560)
		banner.Size = size(bw, 58)
		title.Size = size(bw - 73, 54)
		list.Size = size(ww - 24, hh - 81)
		U.width = math.min(ww - 36, 1320)
		center(retry, w / 2, h * 0.55)
		center(cancel, w / 2, h * 0.78)
		U.w = w
		U.h = h
		U.layoutHud(w, h, portrait)
		if U.page then
			U.render(true)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
end
