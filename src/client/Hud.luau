local UIS = game:GetService("UserInputService")
local off = UDim2.fromOffset
return function(U)
	local d, T, F = U.d, U.T, U.fmt
	local hud = U.box(U.root, "Frame", 0, 0, 0, 0)
	hud.Name = "HUD"
	hud.Size = UDim2.fromScale(1, 1)
	hud.Visible = false
	U.hudRoot = hud
	local function center(o, x, y, k)
		o.AnchorPoint = Vector2.new(0.5, 0.5)
		o.Position = off(x, y)
		if k then
			local s = o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", o)
			s.Scale = k
		end
	end
	local function wrap(w, h)
		return U.box(hud, "Frame", w, h, 0, 0)
	end
	local function go(k)
		return function()
			U.open(k)
		end
	end
	local strip = wrap(532, 48)
	local wallet = Instance.new("ScreenGui")
	wallet.Name = "Wallet"
	wallet.ResetOnSpawn = false
	wallet.DisplayOrder = 6
	wallet.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	wallet.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	wallet.Parent = U.gui.Parent
	wallet.Enabled = false
	hud:GetPropertyChangedSignal("Visible"):Connect(function()
		wallet.Enabled = hud.Visible
	end)
	local values = {}
	for i, v in { { "coin", "coins", 193 }, { "gem", "gems", 156 }, { "ticket", "tickets", 151 } } do
		local w = v[3]
		local b = U.button(strip, w, 42, ({ 0, 211, 383 })[i], 2, "", function()
			U.shortfall = nil
			U.returnPage = "Shop"
			U.currency = v[2]
			U.open("Premium")
		end, "deep", 16, true)
		b.Name = v[1]
		U.art(b, v[1], 11, 21, 51, -8)
		values[i] = U.label(b, w - 78, 38, 38, 1, "0", 23)
		local plus = U.tile(b, 31, 31, w - 36, 5, "lime")
		U.label(plus, 31, 31, 0, -1, "+", 28)
	end
	local nav = {}
	local catalog = {
		Shop = { "Tienda", "Shop", "lime" },
		Pets = { "Mascotas", "Pets", "pink" },
		Inventory = { "Mochila", "Bag", "coral" },
		Map = { "Minas", "Mines", "sky" },
		Party = { "Grupo", "Party", "lilac" },
		Goals = { "Misiones", "Quests", "amber" },
		Settings = { "Ajustes", "Settings", "ice" },
		Calendar = { "Racha", "Streak", "pink" },
		More = { "Menú", "Menu", "sky", go("Menu") },
	}
	for key, item in catalog do
		local holder = wrap(92, 88)
		local b = U.button(holder, 92, 88, 0, 0, "", item[4] or go(key), item[3], 16, true)
		b.Name = key
		U.art(b, key == "More" and "Settings" or key, 46, 32, 63, -7)
		local caption = U.label(b, 94, 26, -1, 59, item[1], 20)
		nav[key] = { box = holder, button = b, text = caption }
	end
	
	local gift = U.tile(nav.Calendar.button, 26, 26, 69, -6, "red")
	U.label(gift, 26, 26, 0, -1, "!", 21)
	local invite = U.button(hud, 210, 41, 0, 0, "", go("Party"), "pink", 17, true)
	local inviteText = U.label(invite, 206, 38, 2, 0, "", 18)
	local note = U.label(hud, 322, 22, 0, 0, "", 14)
	local income = U.label(strip:FindFirstChild("coin"), 115, 16, 38, 24, "", 15, "CEFF66")
	local start = wrap(338, 69)
	local play = U.button(start, 338, 65, 0, 0, "", function()
		if d.load + d.mail > 0 then
			U.walkToSale()
		elseif d.own then
			U.send("join", d.own.id)
		else
			U.open("Map")
		end
	end, "amber", 22, true)
	play.Name = "Start"
	U.art(play, "pick", 38, 30, 61, -5)
	local cta = U.label(play, 258, 54, 68, 3, "", 31)
	local bag = wrap(287, 46)
	local fill, track, progress = U.meter(bag, 264, 36, 21, 6)
	U.art(bag, "bag", 22, 20, 53, -9)
	local where = U.label(hud, 345, 28, 0, 0, "", 19)
	local status, statusUntil = "", 0
	function U.hudStatus(msg)
		status, statusUntil = msg, os.clock() + 2.4
		U.hud()
		task.delay(2.45, U.hud)
	end
	local tutorial = wrap(286, 96)
	tutorial.Name = "Guide"
	local tip = U.button(tutorial, 286, 96, 0, 0, "", function()
		if d.mine then U.open("Help")
		elseif d.load + d.mail > 0 then U.walkToSale()
		elseif d.ach.sell then U.open("Egg")
		else U.open("Map") end
	end, "amber", 16, true)
	local badge = U.box(tip, "Frame", 58, 58, 3, 18)
	local hint = U.label(tip, 212, 43, 62, 26, "", 17)
	local stepLabel = U.label(tip, 212, 20, 62, 5, "", 15, "FFFAC9")
	local steps = {}
	for i = 1, 5 do
		steps[i] = U.box(tip, "Frame", 38, 8, 64 + (i-1)*42, 77, "624134")
		steps[i].Edge.Thickness = 1
	end
	local currentStep
	local health = wrap(265, 57)
	U.target = health
	health.Visible = false
	local oreName = U.label(health, 265, 30, 0, 0, "", 20)
	local hp = U.meter(health, 241, 24, 12, 30)
	function U.showTarget(name, now, max, info)
		oreName.Text = name .. "  •  " .. info
		hp(now, max)
	end
	local boss = wrap(454, 85)
	local bossName = U.label(boss, 454, 29, 0, 0, "", 25, "FFEB63")
	local life = U.meter(boss, 450, 31, 2, 30)
	local share = U.label(boss, 450, 24, 2, 62, "", 18)
	local touchPad = wrap(97, 95)
	local touch = U.button(touchPad, 97, 95, 0, 0, "", function() end, "amber", 18, true)
	touch.Name = "Extract"
	touch.UICorner.CornerRadius = UDim.new(1, 0)
	U.art(touch, "pick", 49, 35, 67, -6)
	local touchLabel = U.label(touch, 88, 27, 5, 61, "", 20)
	local finger
	touch.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch and d.mine and not U.page and not finger then
			U.stopWalk()
			finger = input
			U.down = true
			U.tap = true
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input == finger then
			finger = nil
			U.down = false
		end
	end)
	local function arrange()
		local w, h = U.w, U.h
		if not w then
			return
		end
		local portrait = h > w
		local mobile = UIS.TouchEnabled or portrait
		local mine = d.mine
		local battle = mine and mine.boss == mine.level
		local narrow = portrait or mobile and h < 570
		local chat = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
		local native = chat and chat.AbsoluteSize or Vector2.zero
		local ratio = U.gui.AbsoluteSize.X / w
		local reserve = math.min(w * 0.47, math.max(w * 0.415, native.X / ratio + 25))
		local top = math.clamp(math.max(h * 0.365, native.Y / ratio + 38), h * 0.26, h * 0.39)
		local k = math.min(1, (w - reserve - 38) / 548)
		local side = math.min(1.09, (h - top - 18) / 403)
		if mobile then
			side = math.clamp((h - 190) / 407, 0.62, 0.85)
		end
		for _, item in nav do
			item.box.Visible = false
		end
		local function place(keys, right, top)
			for i, key in keys do
				local v = nav[key].box
				v.Visible = true
				center(v, right and w - 14 - 46 * side or 14 + 46 * side, top + side * (45 + (i - 1) * 102), side)
			end
		end
		if narrow then
			place({ "Pets", "Shop", "Inventory", "More" }, true, portrait and 183 or 65)
			place({"Calendar"}, false, portrait and 183 or h * 0.41)
			
		else
			local y = mobile and math.min(top, h - 403 * side - 117) or top
			place({ "Shop", "Pets", "Inventory", "Settings" }, false, y)
			place(mine and { "Party", "Goals", "Calendar", "More" } or { "Map", "Party", "Goals", "Calendar" }, true, mobile and 170 or math.max(y, 162))
		end
		local sx = math.max(w / 2, reserve + k * 276)
		if portrait then
			k = math.min(1, (w - 32) / 540)
			sx = w / 2
		end
		local dock = not portrait and U.gui.AbsoluteSize.X >= 720
		if dock then
			strip.Parent = wallet
			local pixelScale = math.clamp((U.gui.AbsoluteSize.X - 260) / 553, 0.68, 1.08)
			center(strip, 0, 0, pixelScale)
			strip.AnchorPoint = Vector2.new(1, 0)
			strip.Position = UDim2.new(1, -10, 0, 6)
		else
			strip.Parent = hud
			center(strip, w - k * 268 - 7, battle and h - 34 or 27, k)
		end
		center(boss, portrait and w / 2 or sx, 47, math.min(1, (w - (portrait and 18 or reserve + 30)) / 454))
		center(start, w / 2, h - 48, math.min(1, (w - 105) / 345))
		center(bag, w / 2, h - (battle and 125 or 32), math.min(1, (w - 80) / 289))
		center(where, w / 2, h - (battle and 162 or 71))
		-- Use the same inset and scaling space as the wallet. The safe top of the
		-- gameplay ScreenGui can differ by an entire Roblox control bar.
		tutorial.Parent = strip
		local guideScale = dock and 0.9 or portrait and 1.02 or 0.84
		local right = narrow and not portrait and 110 or 0
		center(tutorial, 532-right-143*guideScale, 48+15+48*guideScale, guideScale)
		note.Parent = battle and hud or strip
		if battle then
			center(note, w/2, h-73)
		else
			local showGuide = not d.collection or not next(d.collection)
			center(note, 532-right-151, 48+18+(showGuide and (96*guideScale+14) or 0))
		end
		center(health, w / 2, h - (battle and 211 or 119), portrait and 0.78 or 1)
		center(invite, w / 2, h - (mine and 171 or 109))
		center(touchPad, w - (portrait and 82 or 173), h - (portrait and 198 or 79), portrait and 0.91 or 0.82)
		strip.Visible = dock or not battle or h >= 570
		if battle and h < 570 then
			center(bag, w / 2, h - 34)
			center(where, w / 2, h - 71)
			center(health, w / 2, h - 118)
			note.Visible = false
		else
			note.Visible = true
		end
	end
	U.layoutHud = arrange
	local chatWindow = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
	if chatWindow then
		chatWindow:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	end
	local layoutState
	function U.hud()
		if U.page then U.updateIncome() end
		local s = d.mine
		local battle = s and s.boss == s.level
		local state = (battle and "boss" or s and "mine" or "lobby") .. (next(d.collection) and "done" or "guide")
		if state ~= layoutState then
			arrange()
			layoutState = state
		end
		hud.Visible = not U.page
		values[1].Text = F(d.coins)
		values[2].Text = F(d.gems)
		values[3].Text = F(d.tickets)
		note.Text = "R "
			.. d.reb
			.. "  •  "
			.. (
				d.failed and T("Guardado pendiente", "Save pending")
				or d.memory and "Studio · " .. T("temporal", "temporary")
				or d.saving and T("Guardando…", "Saving…")
				or d.dirty and T("Sin guardar", "Unsaved")
				or d.localSave and T("Guardado local", "Saved locally")
				or T("Guardado", "Saved")
			)
		for key, v in catalog do
			nav[key].text.Text = T(v[1], v[2])
		end
		gift.Visible = not d.login.claimed or (d.pass.VIP and not d.login.bonus) == true
		invite.Visible = next(d.invites) ~= nil
		inviteText.Text = T("¡Invitación!  Ver grupo", "Invite!  Open party")
		start.Visible = not s
		local cargo = d.load + d.mail
		cta.Text = cargo > 0 and T("Ir a vender", "Go to sell")
			or d.own and T("Reanudar mina", "Resume mine")
			or T("Iniciar mi mina", "Start my mine")
		touchPad.Visible = UIS.TouchEnabled and not not s and not s.spectator
		touchLabel.Text = T("Minar", "Mine")
		bag.Visible = not not s and not s.spectator
		where.Visible = not not s
		boss.Visible = not not battle
		if battle then
			bossName.Text = "★  " .. U.C.mines[s.kind][5] .. "  ★"
			life(s.bossHP, s.bossMax)
			share.Visible = not s.spectator
			share.Text = T("Tu daño  ", "Your damage  ")
				.. F(s.contribution)
				.. "  •  "
				.. string.format("%.1f%%", 100 * s.contribution / s.bossMax)
				.. T("  •  Meta 1%  •  ", "  •  Goal 1%  •  ") .. U.C.bossTickets * s.kind .. T(" fichas + ", " tickets + ")
				.. U.C.bossGems * s.kind .. T(" gemas", " gems")
		end
		if s then
			where.Text = s.spectator and T("Visita • Solo el grupo puede picar", "Spectating • Party members can mine")
				or d.load >= d.cap and T("¡Mochila llena! Sigue las vías al ascensor", "Full bag! Follow rails to lift")
				or U.C.mines[s.kind][1]
					.. "  •  "
					.. s.depth
					.. T(" m   •   Bloques ", " m   •   Blocks ") .. math.min(s.progress,U.C.goal).."/"..U.C.goal.."   ×"
					.. s.factor
					.. (s.pass and " +25%" or "")
					.. (s.boss and not battle and T(" • Jefe ", " • Boss ") .. s.boss or "")
			fill(d.load, d.cap, F(d.load) .. " / " .. F(d.cap) .. (d.mail > 0 and "  +" .. F(d.mail) or ""))
			if U.wasFull ~= (d.load >= d.cap) then
				U.wasFull = d.load >= d.cap
				U.paint(progress, U.wasFull and "red" or "lime")
			end
		end
		if os.clock() < statusUntil then note.Text = status end
		tutorial.Visible = not battle and not (s and s.spectator) and not next(d.collection)
		if tutorial.Visible then
			local step = s and (cargo > 0 and 3 or 2) or cargo > 0 and 4 or d.ach.sell and 5 or 1
			local goal = ({
				{"Gate1", "Entra en la mina de Piedra", "Enter the Stone mine"},
				{"pick", "Mantén pulsado un bloque", "Hold on a block to mine"},
				{"Map", "Sigue las vías al ascensor", "Follow the tracks to the lift"},
				{"coin", "Vende en el puesto de venta", "Sell at the ore stand"},
				{"Egg", "Abre tu primer huevo", "Hatch your first egg"},
			})[step]
			if currentStep ~= step then
				badge:ClearAllChildren()
				U.art(badge, goal[1], 29, 29, 50, -9)
				currentStep = step
				for i, dot in steps do
					U.motion(dot, 0.2, {BackgroundColor3=Color3.fromHex(i < step and "69FA47" or i == step and "FFFFFF" or "624134")})
				end
			end
			stepLabel.Text = T("Primeros pasos", "First steps") .. "   " .. step .. "/5"
			hint.Text = T(goal[2], goal[3])
		end
		income.Visible = (d.petRate or 0) > 0
        values[1].Size = off(115,income.Visible and 24 or 38)
        income.Text = "+" .. U.rate(d.petRate) .. "/s"
	end
	function U.income(n)
		if not hud.Visible or d.settings.reduce then
			return
		end
		-- One subtle glint on the existing amount instead of a stream of floating labels.
		local amount = values[1]
		amount.TextColor3 = Color3.fromRGB(255,215,44)
		U.motion(amount, 0.48, { TextColor3 = Color3.new(1,1,1) })
	end
end
