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
	local list = box(window, "ScrollingFrame", 1, 1, 12, 64)
	list.Name = "Content"
	list.ScrollBarThickness = 6
	list.ScrollBarImageColor3 = rgb("D8FFFF")
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local layout = Instance.new("UIListLayout", list)
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local toast = U.tile(root, 404, 48, 0, 0, "deep")
	toast.ZIndex = 15
	local toastText = label(toast, 390, 44, 7, 1, "", 19)
	local toastScale = Instance.new("UIScale", toast)
	toast.Visible = false
	local seq = 0
	function U.toast(msg)
		seq += 1
		local v = seq
		toastText.Text = msg
		if not (d.settings and d.settings.reduce) then
			toastScale.Scale = 0.83
			U.motion(toastScale, 0.23, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		toast.Visible = true
		if U.page then
			toast.Position = size(U.w / 2, U.h - 35)
		else
			toast.Position = size(U.w / 2, U.h - 161)
		end
		task.delay(3, function()
			if seq == v then
				toast.Visible = false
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
			U.toast(T("Entrada cancelada", "Entry cancelled"))
		end
	end)
	function U.request(req)
		if req.op == "join" or req.op == "create" then
			cancelText.Text = T("Entrando… Cancelar", "Entering… Cancel")
			cancel.Visible = true
		end
		U.waiting = req
		U.toast("…")
		U.rs.Action:FireServer(req.op, req.id, table.unpack(req.args))
		task.delay(6, function()
			if U.waiting == req then
				U.waiting = nil
				cancel.Visible = false
				if req.op == "join" or req.op == "create" then
					U.rs.Action:FireServer("cancel", Http:GenerateGUID(false), req.id)
					U.toast(T("Tiempo agotado. Vuelve a entrar.", "Timed out. Try again."))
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
		if
			code == "Funds"
			and (req.op == "buy" or req.op == "fuse")
			and type((...)) == "number"
			and U.page == "Confirm"
		then
			seq += 1
			toast.Visible = false
			U.shortfall = (...)
			U.returnPage = U.back
			U.open("Premium")
			return
		end
		if code == "Entered" or (req.op == "lift" and code == "OK") then
			U.open(nil)
		elseif code == "Hatched" or code == "Fused" then
			U.selected = {}
			U.pet = (...)
			U.hatching = code == "Hatched"
			U.open("Reveal")
		elseif U.page == "Confirm" then
			U.open(U.back)
		elseif U.page then
			U.render(true)
		end
		local msg = U.message(code, ...)
		if code == "OK" and (req.op == "claim" or req.op == "weekly") then
			msg = T("¡Recompensa recibida!", "Reward claimed!")
		elseif code == "OK" and (req.op == "buy" or req.op == "style" or req.op == "talent") then
			msg = T("¡Listo!", "Done!")
		end
		if msg then
			U.toast(msg)
		else
			seq += 1
			toast.Visible = false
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
 title.Text = t
 end
 function U.header(t)
		title.Text = t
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
		local old = if keep then list.CanvasPosition else Vector2.zero
		for _, o in list:GetChildren() do
			if o ~= layout then
				o:Destroy()
			end
		end
		U.updateBalance = nil
 U.first = nil
		order = 0
		U.pages[U.page]()
		local height = 82
		for _, o in list:GetChildren() do
			if o:IsA("Frame") then
				height += o.Size.Y.Offset + 8
			end
		end
		local hh = math.min(maxHeight, math.max(227, height))
		window.Size = size(window.Size.X.Offset, hh)
		list.Size = size(list.Size.X.Offset, hh - 81)
		if not U.first then
			U.first = list:FindFirstChildWhichIsA("GuiButton", true)
		end
		list.CanvasPosition = old
		if UIS.GamepadEnabled and UIS:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			GuiService.SelectedObject = U.first or close
		end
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
		local ww, hh = math.min(w - 36, 774), math.min(h - 50, 574)
		maxHeight = hh
		window.Size = size(ww, hh)
		center(window, w / 2, h / 2 + 5)
		center(close, ww - 25, 17)
		local bw = math.min(ww - 105, 560)
		banner.Size = size(bw, 58)
		title.Size = size(bw - 73, 54)
		list.Size = size(ww - 24, hh - 81)
		U.width = ww - 36
		center(toast, w / 2, h - 39)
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
