local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local players = game:GetService("Players")
local me = players.LocalPlayer
local chat = game:GetService("TextChatService")
local Http = game:GetService("HttpService")
local U: any = { rs = RS, d = {}, C = require(RS.Shared.Config) }
local d = U.d
local applyLanguage = require(script.Parent:WaitForChild("Locale"))(U.C)
local T
for _, n in { "Icons", "Kit", "Interface", "Route", "Pages", "Community", "Effects", "TradeUI" } do
	require(script.Parent:WaitForChild(n))(U)
end
T = U.T
local version = 0
local function sync()
	RS.Action:FireServer("sync", Http:GenerateGUID(false))
end
local function controls()
	return d.settings and not U.page and not UIS:GetFocusedTextBox() and not game:GetService("GuiService").MenuIsOpen
end
local mathLib = require(RS.Shared.Math)
local function mine(_, state)
	if state == Enum.UserInputState.Begin and controls() and d.mine then
		U.stopWalk()
		U.down = true
		U.tap = true
		U.next = U.next or 0
	elseif state ~= Enum.UserInputState.Change then
		U.down = false
	end
	return Enum.ContextActionResult.Pass
end
CAS:BindAction("Extract", mine, false, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
CAS:BindAction("AllMenus", function(_, state)
	if state == Enum.UserInputState.Begin and controls() then
		U.open("Menu")
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonR1, Enum.KeyCode.Tab)
CAS:BindAction("Back", function(_, state)
	if state == Enum.UserInputState.Begin and U.page then
		U.open(nil)
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonB)
CAS:BindAction("Menu", function(_, state)
	if state == Enum.UserInputState.Begin and controls() then
		U.open("Map")
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonY, Enum.KeyCode.M)
UIS.WindowFocusReleased:Connect(function()
	U.down = false
end)
me.CharacterRemoving:Connect(function()
	U.down = false
end)
local signs = {}
local boards = {}
local names = {
	Sell = { "● VENDER", "● SELL" },
	Shop = { "⚒ TIENDA", "⚒ SHOP" },
	Party = { "+ GRUPO", "+ PARTY" },
	Map = { "◈ MINAS", "◈ MINES" },
	Rebirth = { "★ RENACER", "★ REBIRTH" },
	Gallery = { "◆ GALERÍA", "◆ GALLERY" },
	Egg = { "★ HUEVOS", "★ EGGS" },
	Fuse = { "◆ FUSIÓN", "◆ FUSION" },
	Elevator = { "↑ ASCENSOR", "↑ LIFT" },
}
local function add(o)
	if not o:IsA("BasePart") or signs[o] then
		return
	end
	local k = o.Name
	local slot=k:match("^Cartel(%d+)$")
        if slot and not boards[o] then
            local gui=Instance.new("SurfaceGui",o)
            gui.Face=Enum.NormalId.Back
            gui.CanvasSize=Vector2.new(920,112)
            gui.LightInfluence=0
            boards[o]={slot=slot,caption=U.label(gui,900,108,10,0,"",66)}
            return
        end
        local placard = k:match("^Sign_(%a+)$")
	if placard and names[placard] then
		if boards[o] then
			return
		end
		local surface = Instance.new("SurfaceGui")
		surface.Face = Enum.NormalId.Back
		surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		surface.CanvasSize = Vector2.new(840, 166)
		surface.LightInfluence = 0
		surface.MaxDistance = 140
		surface.Parent = o
		local cap = U.label(surface, 705, 145, 67, 5, T(table.unpack(names[placard])), 124)
		cap.TypeEdge.Thickness = 9
		boards[o] = { name = placard, caption = cap }
		return
	end
	local i = tonumber(k:match("^Mine(%d)$"))
	if not names[k] and not i then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.MaxActivationDistance = k == "Elevator" and U.C.liftRadius-1 or 11
	prompt.RequiresLineOfSight = false
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.Parent = o
	prompt.Triggered:Connect(function()
		if not d.settings or (k=="Elevator") ~= (not not d.mine) then
 return
		end
		if i then
			U.kind = i
			U.open("Portal")
		else
			U.open(k == "Elevator" and "Lift" or k)
		end
	end)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(i and 132 or 118, i and 48 or 28)
	gui.StudsOffsetWorldSpace = Vector3.new(0, i and 6 or 5, 0)
	gui.AlwaysOnTop = true
	gui.Enabled = false
	gui.MaxDistance = if k == "Elevator" then 55 elseif i then 73 else 0
	gui.Parent = o
	local label = U.box(gui, "TextLabel", gui.Size.X.Offset, gui.Size.Y.Offset, 0, 0, "14243C", "", 14)
	U.paint(label, if i then ({ "amber", "lilac", "coral", "sky" })[i] else "deep")
	local cap = U.label(label, gui.Size.X.Offset - 4, gui.Size.Y.Offset - 3, 2, 0, "", 16)
	label = cap
	signs[o] = { label = label, prompt = prompt, i = i }
end
workspace.DescendantAdded:Connect(add)
workspace.DescendantRemoving:Connect(function(o)
	signs[o] = nil
	boards[o] = nil
end)
for _, o in workspace:GetDescendants() do
	add(o)
end
local function refreshSigns()
	for _, board in boards do
		if board.slot then
                local info=d.plots and d.plots[board.slot]
                board.caption.Text=board.slot.."   •   "..(info and info.name.."   •   "..U.C.mines[info.kind][1] or T("Disponible","Available"))
            else board.caption.Text = T(table.unpack(names[board.name])) end
	end
	for o, v in signs do
		local m = U.C.mines[v.i]
		local caption = if m
			then m[1]
				.. "\n"
				.. (d.unlocked[tostring(v.i)] and "✓" or U.fmt(m[2]) .. " ●")
				.. " • "
				.. (d.records[tostring(v.i)] or 0)
				.. " m"
			else T(table.unpack(names[o.Name]))
		v.label.Parent.Parent.Enabled = not U.page and (v.i ~= nil and not d.mine or o.Name == "Elevator" and not not d.mine)
		v.label.Text = caption
		v.prompt.ActionText = caption
		v.prompt.Enabled = not U.page and (o.Name=="Elevator") == (not not d.mine)
	end
end
U.signs = refreshSigns
RS.Update.OnClientEvent:Connect(function(kind, a, b, ...)
	if kind == "full" or kind == "delta" then
		if kind == "delta" and a ~= version + 1 then
			sync()
			return
		end
		local hadTrade = d.trade
		local prior = d.mine and d.mine.id
		local level = d.mine and d.mine.level
		local previousProgress = d.mine and d.mine.progress
		if kind == "full" then
			table.clear(d)
		end
		for k, v in b do
			d[k] = v
		end
		version = a
		if prior ~= (d.mine and d.mine.id) or level ~= (d.mine and d.mine.level) then
			U.stopWalk()
			
			U.down = false
			U.target.Visible = false
		end
		if b.settings then
			applyLanguage(d.settings.lang)
		end
		U.hud()
		if U.page == "Lift" and not d.mine then U.open(nil) elseif U.page == "Lift" and d.mine and (previousProgress ~= d.mine.progress or level ~= d.mine.level or b.mine and U.lastMax ~= d.mine.max) then
 U.lastMax = d.mine.max
			U.render(true)
		end
		refreshSigns()
		if b.pets or b.pass or b.pick or b.settings or b.cosmetics or b.outfit or b.bag then
			U.visuals()
		end
		if U.page=="Premium" and (b.pass or b.allowPaidRandom~=nil or b.credits or b.cosmetics or b.pets) or U.page=="Shop" and (b.pass or b.speedUntil or b.talents or b.pick or b.bag or b.picks or b.bags or b.reb or (b.now and d.speedUntil == d.now)) then U.render(true) elseif U.page and U.updateBalance and (b.coins or b.gems or b.tickets) then
 U.updateBalance()
		end
		if (U.page == "Inventory" or U.page == "Sell") and (b.ore or b.quote or b.load) then
			U.render(true)
		end
		if b.trade and not hadTrade then U.tradeTab = 1 U.open("Trade")
		elseif U.page == "Trade" and (b.trade ~= nil or b.reserved ~= nil) then
			U.render(true)
		end
		if
			(U.page == "Goals" or U.page == "Weekly" or U.page == "Calendar") and (b.login or b.pass)
			or U.page == "Access" and b.own ~= nil
			or U.page == "Join" and b.list
			or U.page == "Explore" and b.plots
			or U.page == "Party" and (b.invites or b.team ~= nil or b.people)
		then
			U.render(true)
		end
	elseif kind == "income" then
		U.income(a)
	elseif kind == "result" then
		U.answer(a, b, ...)
	elseif kind == "impact" then
		U.impact(a, b, ...)
	elseif kind == "notice" then
		U.feedback(U.message(a, b, ...) or "✓")
	elseif kind == "social" then
		U.feedback(a .. " • " .. (U.message(b) or "✓"))
	end
end)
local function target()
	local camera = workspace.CurrentCamera
	local mouse = UIS:GetMouseLocation()
	local ray = if UIS:GetLastInputType() == Enum.UserInputType.MouseMovement
			or UIS:GetLastInputType() == Enum.UserInputType.MouseButton1
		then camera:ViewportPointToRay(mouse.X, mouse.Y)
		else camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, player in players:GetPlayers() do
		if player.Character then table.insert(ignore, player.Character) end
	end
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 70, params)
	if hit and hit.Instance:GetAttribute("Node") then
		return hit.Instance
	end
	return nil
end
local seq = 0
local mark = Instance.new("Highlight")
mark.DepthMode = Enum.HighlightDepthMode.Occluded
mark.FillTransparency = 0.85
mark.OutlineColor = Color3.fromRGB(255, 215, 100)
mark.Parent = workspace.CurrentCamera
mark.Enabled = false
local aim = U.label(U.root, 24, 24, 0, 0, "+", 20)
aim.Position = UDim2.new(0.5, -12, 0.5, -12)
aim.Visible = false
local locked, deadline, walking
local function releaseTarget()
	if walking and walking.Parent then
		walking:Move(Vector3.zero)
	end
	locked = nil
	walking = nil
end
UIS.WindowFocusReleased:Connect(releaseTarget)
UIS.InputBegan:Connect(function(input, used)
	if used or not walking then
		return
	end
	if
		table.find(
			{ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space },
			input.KeyCode
		)
	then
		U.down = false
		releaseTarget()
	end
end)
local function contact(root, part)
	local shoulder = root.Position + Vector3.new(0, 0.65, 0)
	local h = part.Size * 0.5
	local surface = part.Position + (shoulder - part.Position):Max(-h):Min(h)
	return (surface - shoulder).Magnitude, surface
end
local function beginSwing(root, part)
	local delta = part.Position - root.Position
	local flat = Vector3.new(delta.X, 0, delta.Z)
	if flat.Magnitude < 0.1 then
		return
	end
	local facing = CFrame.lookAt(root.Position, root.Position + flat)
	root.CFrame = facing
	local pos = root.Position + facing.RightVector * 1.1 + Vector3.new(0, 0.48, 0)
	local h = part.Size * 0.5
	local aimPoint = part.Position + (pos - part.Position):Max(-h):Min(h)
	local mineId = d.mine.id
	U.swing = os.clock()
	U.strikePoint = aimPoint
	U.next = U.swing + 1 / mathLib.swingRate(U.C.picks[d.pick][4],d.pass.VIP,d.speedUntil>d.now,U.C.maxRate)
	task.delay(0.19, function()
		if not (root.Parent and part.Parent and d.mine and d.mine.id == mineId and controls()) then
			return
		end
		if contact(root, part) > U.C.reach then
			return
		end
		seq += 1
		RS.Action:FireServer("hit", Http:GenerateGUID(false), mineId, part.Name, tostring(seq))
	end)
end
local insidePortal
task.spawn(function()
	while task.wait(0.04) do
		local root = me.Character and me.Character.PrimaryPart
		if root and d.settings and not d.mine then
			local crossing
			for marker, sign in signs do
				if sign.i then
					local offset = root.Position - marker.Position
					if math.abs(offset.X) < 6.8 and math.abs(offset.Y) < 8 and offset.Z < -3 and offset.Z > -16 then
						crossing = sign.i
						break
					end
				end
			end
			if crossing and crossing ~= insidePortal and not U.page then
				U.kind = crossing
				U.open("Portal")
			end
			insidePortal = crossing
		else
			insidePortal = nil
		end
		local valid = d.mine and not d.mine.spectator and controls() and root
		if not valid then
			U.down = false
			releaseTarget()
		end
		aim.Visible = not not (valid and (UIS.TouchEnabled or UIS.GamepadEnabled))
		local tap = U.tap
		U.tap = false
		if locked and (not locked.Parent or os.clock() > deadline or (not U.down and not walking)) then
			releaseTarget()
		end
		if tap then
			releaseTarget()
		end
		local part = valid and (locked or target())
		mark.Enabled = not not part
		mark.Adornee = part or nil
		U.target.Visible = not not part
		if part then
			local dist = (root.Position - part.Position).Magnitude
			local reach = contact(root, part)
			local ore = U.C.ores[part:GetAttribute("Ore")]
			mark.OutlineColor = Color3.fromHex(reach <= U.C.reach and "75FF92" or "FFC14D")
			local special = part:GetAttribute("Special")
			local name = if special == "Boss" then U.C.mines[d.mine.kind][5] else (ore and ore.name or "…")
			U.showTarget(
				name,
				part:GetAttribute("HP") or 0,
				part:GetAttribute("Max") or 1,
				walking and T("Acercando…", "Approaching…") or math.ceil(reach) .. " st"
			)
			if special == "Boss" then
				U.target.Visible = false
			end
			if (U.down or tap or locked) and os.clock() >= (U.next or 0) then
				if d.load >= d.cap and special ~= "Boss" then
					U.feedback(U.message("FullBag"))
					U.down = false
					releaseTarget()
				elseif dist > 18 then
					U.feedback(T("Acércate a la veta", "Move closer to the ore"))
					U.down = false
					releaseTarget()
				elseif reach > U.C.reach - 0.35 then
					local hum = me.Character:FindFirstChildOfClass("Humanoid")
					if hum and not walking then
						locked = part
						deadline = os.clock() + 2.3
						walking = hum
						local dir = root.Position - part.Position
						local axis = math.abs(dir.X) > math.abs(dir.Z) and Vector3.new(math.sign(dir.X), 0, 0)
							or Vector3.new(0, 0, math.sign(dir.Z))
						-- Walk up the aisle to the exposed wall instead of heading into the adjacent cell.
						if not part:GetAttribute("Special") then
							axis = Vector3.new(math.sign(d.mine.center.X - part.Position.X), 0, 0)
						end
						local dest = part.Position + axis * (part.Size * 0.5 + Vector3.new(1.95, 0, 1.95))
						hum:MoveTo(Vector3.new(dest.X, root.Position.Y, dest.Z))
					elseif walking and os.clock() > deadline - 0.15 then
						U.feedback(T("Colócate frente al bloque", "Stand in front of the block"))
						releaseTarget()
						U.down = false
					end
				else
					releaseTarget()
					beginSwing(root, part)
					if U.down then
						locked = part
						deadline = os.clock() + 1.6
					end
				end
			end
		end
	end
end)
local chatConfig = chat:FindFirstChildOfClass("ChatWindowConfiguration")
if chatConfig then
	chatConfig.BackgroundColor3 = Color3.fromHex("102049")
	chatConfig.BackgroundTransparency = 0.26
	chatConfig.TextStrokeTransparency = 0.3
	chatConfig.WidthScale = 0.5
	chatConfig.HeightScale = 0.5
end
chat.OnIncomingMessage = function(msg)
	local player = msg.TextSource and players:GetPlayerByUserId(msg.TextSource.UserId)
	if player and player:GetAttribute("VIP") then
		local props = Instance.new("TextChatMessageProperties")
		props.PrefixText = '<font color="#FFD863">[VIP]</font> ' .. msg.PrefixText
		return props
	end
	return nil
end
pcall(function()
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)
repeat
	sync()
	task.wait(1.2)
until d.settings
