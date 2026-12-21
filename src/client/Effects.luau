local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local me = game.Players.LocalPlayer
local V = Vector3.new
local cf = CFrame.new
local rgb = Color3.fromHex
local function piece(model, c, size, color, glow)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = c
	p.Anchored = true
	p.Color = rgb(color)
	p.CanQuery = false
	p.CanTouch = false
	p.CanCollide = false
	p.CastShadow = false
	p.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Parent = model
	return p
end
local function pet(p, folder, C)
	local model = Instance.new("Model")
	model.Name = "Companion"
	local col = ({ "DE9A56", "A578FA", "FF6538", "3BB8DB", "FF8FB6" })[p.e]
	local trim = ({ "FFE5B5", "FFC431", "FA76EA", "362268" })[p.v]
	local styles = {
		{ "dog", "cat", "mole", "golem" },
		{ "bat", "spider", "golem", "dragon" },
		{ "slime", "dog", "golem", "bird" },
		{ "dragon", "golem", "drill", "titan" },
		{ "rose" },
	}
	local style = styles[p.e][p.s - 1]
	if style == "golem" then
		col = ({ "787082", "8268C7", "AB4025", "4866A7" })[p.e]
	end
	local body = piece(model, cf(), V(1.65, 1.56, 1.53), col)
	model.PrimaryPart = body
	for _, i in { -1, 1 } do
		piece(model, cf(i * 0.36, 0.13, -0.81), V(0.29, 0.42, 0.13), "172039")
		piece(model, cf(i * 0.33, 0.23, -0.89), V(0.11, 0.12, 0.04), "FFFFFF", true)
		piece(model, cf(i * 0.58, 0.86, 0) * CFrame.Angles(0, 0, -i * 0.25), V(0.36, 0.3 + p.s * 0.085, 0.44), trim)
		piece(model, cf(i * 0.51, -0.82, -0.26), V(0.45, 0.29, 0.45), trim)
		if style == "rose" then
			local tilt = CFrame.Angles(0, 0, i * 0.53)
			local ear = cf(i * 0.57, 0.93, -0.12) * tilt
			piece(model, ear, V(0.52, 0.78, 0.50), "EA548F")
			piece(model, ear * cf(0, 0, -0.26), V(0.29, 0.5, 0.06), "FFE2ED")
			piece(model, cf(i * 0.52, -0.18, -0.8), V(0.32, 0.13, 0.08), "F05A89")
			piece(model, cf(i * 0.18, -0.35, -0.83) * tilt, V(0.37, 0.24, 0.15), "FFEFF5")
			piece(model, cf(i * 0.87, -0.08, 0.18) * tilt, V(0.33, 0.55, 0.42), "FFCEE6")
		elseif style == "dog" then
			piece(model, cf(i * 0.9, 0.12, 0.02) * CFrame.Angles(0, 0, i * 0.2), V(0.29, 0.98, 0.59), "774735")
		elseif style == "spider" then
			for j = -1, 1 do
				piece(model, cf(i * 1.12, -0.36, j * 0.55) * CFrame.Angles(0, 0, i * 0.6), V(0.21, 1.2, 0.23), "281F49")
			end
		elseif style == "golem" or style == "titan" then
			piece(model, cf(i * 0.99, -0.2, 0), V(0.52, 0.96, 0.8), trim)
		elseif style == "cat" then
			for j = 0, 1 do
				piece(model, cf(i * 0.73, -0.17 - j * 0.13, -0.86), V(0.51, 0.045, 0.055), trim)
			end
		elseif style == "bat" or style == "dragon" or style == "bird" then
			piece(model, cf(i * 1.07, 0.15, 0.23) * CFrame.Angles(0, 0, i * 0.7), V(0.65, 1.11, 0.22), trim, true)
		end
	end
	piece(model, cf(0, -0.24, -0.81), V(0.31, 0.17, 0.13), "642D42")
	piece(model, cf(0, 0.63, -0.66), V(1.81, 0.15, 0.7), trim)
	piece(model, cf(0, 0.79, -0.85), V(0.29, 0.29, 0.16), "FFF4B1", true)
	if style == "rose" then
		body.Reflectance = 0.08
		local diamond = CFrame.Angles(0, 0, math.pi / 4)
		piece(model, cf(0, 0.78, -0.96) * diamond, V(0.36, 0.36, 0.15), "EC3880")
		piece(model, cf(0, 0.79, -1.05) * diamond, V(0.19, 0.19, 0.04), "FFEDF8", true)
		for j = -1, 1 do
			local crest = cf(j * 0.29, 1.05 - math.abs(j) * 0.14, 0.31) * CFrame.Angles(0, 0, -j * 0.43)
			piece(model, crest, V(0.29, 0.57, 0.3), "FFB5D9")
			piece(model, crest * cf(0, 0.275, 0) * diamond, V(0.21, 0.21, 0.3), "FFF2F7", true)
		end
		local tail = cf(0.38, 0, 1.05) * CFrame.Angles(0.4, 0, -0.73)
		piece(model, tail, V(0.66, 1.26, 0.63), "F26098")
		piece(model, tail * cf(0, 0.71, 0) * diamond, V(0.46, 0.46, 0.62), trim)
	elseif style == "drill" or style == "mole" or style == "bird" then
		for j = 1, 3 do
			piece(
				model,
				cf(0, -0.17, -0.87 - j * 0.12),
				V(0.57 - 0.12 * j, 0.57 - 0.12 * j, 0.18),
				style == "mole" and "FF7791" or "FFC566"
			)
		end
	elseif style == "slime" then
		body.Material = Enum.Material.Glass
		body.Transparency = 0.16
	elseif style == "titan" then
		piece(model, cf(0, 1.35, 0) * CFrame.Angles(0, 0, 0.785), V(0.58, 0.58, 0.58), trim, true)
	end
	model.Parent = folder
	return model
end
return function(U)
	local d = U.d
	local models = {}
	function U.preview(parent, p, size)
		local frame = Instance.new("ViewportFrame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromOffset(size, size)
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Ambient = rgb("BCC7E9")
		frame.LightColor = rgb("FFEDCE")
		frame.LightDirection = V(1, -1, 1)
		frame.Parent = parent
		local cam = Instance.new("Camera", frame)
		cam.CFrame = CFrame.lookAt(V(-2.05, 1.35, -5.7), V(0, 0.1, 0))
		cam.FieldOfView = 33
		frame.CurrentCamera = cam
		if p.ore then
			piece(frame, cf(), V(2.2, 2.2, 2.2), "576185")
			for i = -1, 1 do
				piece(frame, cf(i * 0.55, i * 0.25, -1.15) * CFrame.Angles(0, 0.35, 0.55), V(0.52, 0.87, 0.52), p.ore)
			end
		elseif p.gear then
			local color = p.tint
				or (p.gear == "bag" and ({ "986044", "B0532D", "748FA6", "8558BB", "D6512B", "388FAE" })[p.index])
				or ({ "BF7747", "C1DFF8", "FFCB29", "C17BFF", "FF542D", "38DFFF", "9A55EB" })[p.index]
			if p.gear == "pick" then
				local pivot = cf(0, 0.12, 0) * CFrame.Angles(0, 0, -0.65)
				piece(frame, pivot * cf(0, -0.28, 0), V(0.24, 2.7, 0.23), "CD8350")
				piece(frame, pivot * cf(0, 1.05, 0), V(1.86, 0.42, 0.4), color)
				for _, side in { -1, 1 } do
					piece(
						frame,
						pivot * cf(1.1 * side, 0.79, 0) * CFrame.Angles(0, 0, -0.75 * side),
						V(0.82, 0.29, 0.35),
						color
					)
				end
				piece(frame, pivot * cf(0, 1.05, 0), V(0.51, 0.57, 0.52), "FFF2BB")
			else
				piece(frame, cf(), V(2.12, 2.31, 1.42), color)
				piece(frame, cf(0, 0.47, -0.74), V(2.31, 0.87, 0.21), color)
				piece(frame, cf(0, -0.66, -0.83), V(1.61, 0.51, 0.21), "60343B")
				for _, side in { -1, 1 } do
					piece(frame, cf(side * 0.66, 0, -0.91), V(0.25, 2.35, 0.18), "643546")
					piece(frame, cf(side * 0.66, 0.27, -1), V(0.35, 0.36, 0.16), "FFE360")
				end
			end
		elseif p.egg then
			local tint = p.egg == 5 and "FF79AE" or U.C.mines[p.egg][7]
			local dark = ({ "8D5126", "542D89", "812727", "194C86", "BB366C" })[p.egg]
			for i, w in { 1.24, 1.9, 2.1, 2.04, 1.78, 1.32, 0.72 } do
				local y = -1.52 + i * 0.4
				local color = if i == 3 or i == 6 then dark elseif i == 4 then "FFF1BE" else tint
				for j = 0, 1 do
					piece(frame, cf(0, y, 0) * CFrame.Angles(0, j * math.pi / 4, 0), V(w * 0.83, 0.4, w * 0.83), color)
				end
			end
			for _, sign in { -1, 1 } do
				piece(frame, cf(0, 0.01, sign * 1.14) * CFrame.Angles(0, 0, math.pi / 4), V(0.53, 0.53, 0.16), dark)
				piece(
					frame,
					cf(0, 0.01, sign * 1.24) * CFrame.Angles(0, 0, math.pi / 4),
					V(0.31, 0.31, 0.09),
					tint,
					true
				)
			end
		else
			pet(p, frame, U.C)
		end
		return frame
	end
	-- Choreograph only the reward already granted by the server.
	function U.revealPet(panel, icon, petData, fusion, complete)
		local size = UDim2.fromOffset
		local at = UDim2.fromScale
		local function after(t, action)
			task.delay(t, function()
				if panel:IsDescendantOf(U.gui) and icon.Parent and U.page == "Reveal" then action() end
			end)
		end
		local function chime(speed)
			if d.settings.volume == 0 then return end
			local sound = Instance.new("Sound", game.SoundService)
			sound.SoundId = U.C.sound
			sound.PlaybackSpeed = speed
			sound.Volume = d.settings.volume * 0.13
			sound:Play()
			Debris:AddItem(sound, 1.6)
		end
		icon.ImageTransparency = 1
		icon.Size = size(24, 24)
		icon.Rotation = -16
		icon.ZIndex = 3
		if fusion then
			for i = 1, 3 do
				local source = U.preview(panel, {e=petData.e, s=petData.s, v=petData.v-1}, 98)
				local phase = (i - 1) * math.pi * 2 / 3 - math.pi / 2
				local function orbit(angle, radius)
					return at(0.5 + 133 * radius * math.cos(angle) / U.width, 0.5 + 0.27 * radius * math.sin(angle))
				end
				source.Position = orbit(phase, 1)
				for step = 1, 12 do
					after(0.07 * (step-1), function()
						local t = step / 12
						local diameter = 98 - 72 * t ^ 4
						U.motion(source, 0.078, {
							Position=orbit(phase + 5.2 * t, 1 - t ^ 3),
							Size=size(diameter, diameter), Rotation=20*math.sin(phase + t*7),
						}, Enum.EasingStyle.Linear)
					end)
				end
				after(0.84, function() source:Destroy() end)
			end
			for i = 1, 3 do after(0.24*(i-1), function() chime(0.8+i*0.29) end) end
		else
			local egg = U.preview(panel, {egg=petData.e}, 153)
			egg.Position = at(0.5, 0.65)
			U.motion(egg, 0.26, {Position=at(0.5, 0.47)}, Enum.EasingStyle.Back)
			for i, angle in {-14, 17, -23, 24, 0} do
				after(0.21 + 0.1 * (i-1), function()
					U.motion(egg, 0.096, {Rotation=angle, Size=size(149+i*6, 149+i*6)})
					if i%2 == 1 then chime(0.86+i*0.14) end
				end)
			end
			after(0.72, function()
				for _, piece in egg:GetChildren() do
					if piece:IsA("BasePart") then
						local dir = piece.Position.Y > 0 and 1 or -1
						local drift = V(dir*1.35 + piece.Position.X, dir*2.7, 0)
						U.motion(piece, 0.38, {CFrame=(piece.CFrame + drift)*CFrame.Angles(0,0,dir*0.83), Transparency=1})
					end
				end
			end)
			after(1.15, function() egg:Destroy() end)
		end
		after(0.84, function()
			chime(2)
			local ring = U.box(panel, "Frame", 32, 32, 0, 0, "FFFFFF")
			ring.BackgroundTransparency = 1
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Position = at(0.5, 0.5)
			ring.UICorner.CornerRadius = UDim.new(1,0)
			ring.Edge.Color = rgb(fusion and "FE89FF" or "FFE640")
			ring.Edge.Thickness = 7
			U.motion(ring, 0.48, {Size=size(205,205)})
			U.motion(ring.Edge, 0.48, {Transparency=1})
			for i=1,16 do
				local a = i * math.pi / 8
				local spark = U.label(panel, 27, 27, 0, 0, i%2==0 and "★" or "✦", 25,
					({"FFF378", "FF87DD", "71F9FF", "FFFFFF"})[i%4+1])
				spark.AnchorPoint = Vector2.new(0.5,0.5)
				spark.Position = at(0.5,0.5)
				U.motion(spark, 0.59, {Position=at(0.5 + (123 + i%3*15)*math.cos(a)/U.width, 0.5 + 0.43*math.sin(a)), Rotation=i%2==0 and 84 or -84})
				after(0.62, function() spark:Destroy() end)
			end
			U.motion(icon, 0.44, {ImageTransparency=0, Size=size(184,184), Rotation=0}, Enum.EasingStyle.Back)
			complete()
		end)
		after(1.32, function()
			U.motion(icon, 0.5, {Position=at(0.5,0.46)}, Enum.EasingStyle.Sine)
		end)
	end
	local folder = Instance.new("Folder", workspace)
	folder.Name = "LocalArt"
	local pick, bag, trail, backpack, bagColor
	local sound = Instance.new("Sound", game.SoundService)
	sound.SoundId = U.C.sound
	function U.visuals()
		folder:ClearAllChildren()
		table.clear(models)
		for _, p in d.pets do
			if p.equipped then
				local model = pet(p, folder, U.C)
				if d.pass.PetCrown and d.settings.PetCrown then
					piece(model, cf(0, 1.65, 0), V(1.2, 0.22, 0.82), "FFC332")
					for j = -1, 1 do
						piece(model, cf(j * 0.46, 1.85, 0) * CFrame.Angles(0, 0, -j * 0.24), V(0.23, 0.43, 0.6), "FFE960", true)
					end
					piece(model, cf(0, 1.78, -0.44), V(0.22, 0.22, 0.12), "FC3978", true)
				end
				if d.pass.PetWings and d.settings.PetWings then
					for _, side in {-1, 1} do
						for j = 0, 2 do
							piece(model, cf(side * (1.38 - j * 0.14), 0.55 - j * 0.33, 0.52)
								* CFrame.Angles(0, 0, side * (0.72 - j * 0.18)), V(1.38 - j * 0.18, 0.26, 0.22),
								({"C7FEFF", "4DDCFF", "679BFF"})[j + 1], true)
						end
					end
				end
				table.insert(models, model)
			end
		end
		pick = Instance.new("Model", folder)
		local color = if d.pass.VIP and d.settings.skin
			then "FFF099"
			else ({ "B77944", "ADBBCC", "FFD455", "BB6BFF", "FF542D", "58E8FF", "472866" })[d.pick]
		local kit
		if U.C.flags.styles and d.cosmetics[d.outfit] then
			for _, v in U.C.styles do
				if v[1] == d.outfit then
					kit = v
					color = v[5]
				end
			end
		end
		pick.PrimaryPart = piece(pick, cf(), V(0.18, 2.9, 0.18), "965539")
		piece(pick, cf(0, 1.24, 0), V(0.4, 0.36, 1.63), color)
		for _, i in { -1, 1 } do
			piece(pick, cf(0, 1.05, i * 0.99) * CFrame.Angles(0.63 * i, 0, 0), V(0.28, 0.27, 0.68), color)
		end
		piece(pick, cf(0, 1.24, 0), V(0.49, 0.46, 0.39), "FFBE53")
		if d.pick >= 2 then
			piece(pick, cf(0, -1.34, 0), V(0.28, 0.28, 0.28), color)
			piece(pick, cf(0, 0.72, 0), V(0.26, 0.18, 0.26), color)
		end
		if d.pick >= 3 then
			for _, sign in { -1, 1 } do
				piece(
					pick,
					cf(0, 1.4, 0.55 * sign) * CFrame.Angles(0.55 * sign, 0, 0),
					V(0.27, 0.29, 0.39),
					color,
					d.pick >= 4
				)
			end
		end
		if d.pick >= 4 then
			piece(pick, cf(0, 1.63, 0) * CFrame.Angles(0.785, 0, 0), V(0.38, 0.43, 0.43), color, true)
		end
		if d.pick >= 5 then
			for _, sign in { -1, 1 } do
				piece(
					pick,
					cf(0, 0.74, 1.3 * sign) * CFrame.Angles(1.02 * sign, 0, 0),
					V(0.18, 0.16, 0.45),
					d.pick == 7 and "FF72EA" or color,
					true
				)
			end
		end
		bag = piece(
			folder,
			cf(),
			V(1.57, 1.48, 0.68),
			({ "986044", "B0532D", "748FA6", "8558BB", "D6512B", "388FAE" })[d.bag]
		)
		if kit then
			bag.Color = rgb(kit[6])
		end
		bagColor = bag.Color
		backpack = Instance.new("Model", folder)
		bag.Parent = backpack
		backpack.PrimaryPart = bag
		piece(backpack, cf(0, 0.39, 0.39), V(1.71, 0.56, 0.14), kit and kit[5] or "74412F")
		piece(backpack, cf(0, -0.39, 0.38), V(1.16, 0.5, 0.21), kit and kit[6] or "BA7846")
		for _, side in { -1, 1 } do
			piece(backpack, cf(side * 0.51, 0, 0.49), V(0.16, 1.42, 0.09), "57372B")
			piece(backpack, cf(side * 0.51, 0.13, 0.56), V(0.24, 0.23, 0.09), "EEB855")
		end
		piece(backpack, cf(0, 0.47, 0.47) * CFrame.Angles(0, 0, 0.785), V(0.28, 0.28, 0.09), kit and kit[5] or "4DE3EC")
		trail = nil
		if d.settings.trail and d.cosmetics.trail and not d.settings.reduce then
			local a = Instance.new("Attachment", bag)
			local b = Instance.new("Attachment", bag)
			a.Position = V(-0.5, 0, 0)
			b.Position = V(0.5, 0, 0)
			trail = Instance.new("Trail", bag)
			trail.Attachment0 = a
			trail.Attachment1 = b
			trail.Color = ColorSequence.new(rgb("4DDCEF"), rgb("DD65F5"))
			trail.Lifetime = 0.6
		end
		if d.pass.VIP then
			local light = Instance.new("PointLight", bag)
			light.Color = rgb("FFCC55")
			light.Range = 7
		end
	end
	local lastSound = 0
	function U.impact(pos, damage, left, crit, isPet, key, face, ore, maxHP, boss)
		if not d.settings then
			return
		end
		if key == tostring(me.UserId) and os.clock() - lastSound > 0.12 then
			lastSound = os.clock()
			sound.Volume = d.settings.volume * 0.19
			sound.PlaybackSpeed = if left == 0 then 1.65 else 1.1
			sound:Play()
		end
		if d.settings.reduce then
			return
		end
		if boss and left == 0 then
			for i = 1, 30 do
				local angle = i * 2.4
				local out = V(math.sin(angle), 0, math.cos(angle))
				local shard = piece(workspace, cf(pos + out*3), V(0.39, 0.92, 0.52),
					i%3 == 0 and "FFE450" or U.C.mines[d.mine and d.mine.kind or 1][7], i%4==0)
				local top = pos + out*(5+i%4) + V(0, i%6+1, 0)
				U.motion(shard, 0.32, {Position=top, Orientation=V(45, i*20, 95)})
				task.delay(0.32, function()
					if shard.Parent then
						Tween:Create(shard, TweenInfo.new(0.58, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{Position=top + out*2 - V(0,10,0), Transparency=1, Orientation=V(270,60,205)}):Play()
					end
				end)
				Debris:AddItem(shard,1)
			end
		end
		pos += (face or Vector3.zAxis) * (boss and 4 or 2)
		if ore and maxHP then
			local tangent = V(face.Z, 0, -face.X)
			for i = 1, (left == 0 and 11 or 2 + math.floor((1 - left / maxHP) * 3)) do
				local a = math.random(9, left == 0 and 51 or 27) * 0.01
				local shard = piece(
					workspace,
					cf(pos + face * 0.32 + tangent * (math.random() - 0.5)),
					V(a, a * 0.82, a * 1.2),
					i % 3 == 0 and "494054" or U.C.ores[ore].tint,
					false
				)
				local drift = face * math.random(6, 23) * 0.1 + tangent * math.random(-21, 21) * 0.1
				local endPos = shard.Position + drift - V(0, 2.1, 0)
				Tween:Create(shard, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = shard.Position + drift * 0.48 + V(0, math.random(3, 14) * 0.1, 0),
					Orientation = V(65, 90, 120),
				}):Play()
				task.delay(0.16, function()
					if shard.Parent then
						Tween:Create(
							shard,
							TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
							{ Position = endPos, Orientation = V(150, 198, 241), Transparency = 1 }
						):Play()
					end
				end)
				Debris:AddItem(shard, 0.54)
			end
		end
		local p = piece(workspace, cf(pos + V(0, 2, 0)), V(0.2, 0.2, 0.2), "FFF884", true)
		local bb = Instance.new("BillboardGui", p)
		bb.Size = UDim2.fromOffset(150, 45)
		bb.AlwaysOnTop = true
		U.label(
			bb,
			150,
			45,
			0,
			0,
			(crit and "★ " or "") .. (isPet and "♥ " or "") .. U.fmt(damage),
			24,
			crit and "FFAE38" or "FFFFFF"
		).TextStrokeTransparency =
			0.25
		local sparks = Instance.new("ParticleEmitter", p)
		sparks.Rate = 0
		sparks.Lifetime = NumberRange.new(0.2, 0.4)
		sparks.Speed = NumberRange.new(4, 8)
		sparks.SpreadAngle = Vector2.new(160, 160)
		sparks.Size = NumberSequence.new(0.35, 0)
		sparks:Emit(left == 0 and 12 or 4)
		Tween:Create(p, TweenInfo.new(0.68), { Position = p.Position + V(0, 2.7, 0) }):Play()
		Debris:AddItem(p, 0.7)
	end
	-- Rotate the shoulder during the wind-up and swing without uploaded animation IDs.
	Run.PreSimulation:Connect(function()
		local elapsed = os.clock() - (U.swing or -5)
		if elapsed > 0.4 then
			return
		end
		local ch = me.Character
		local arm = ch and (ch:FindFirstChild("RightUpperArm") or ch:FindFirstChild("Torso"))
		local joint = arm and (arm:FindFirstChild("RightShoulder") or arm:FindFirstChild("Right Shoulder"))
		if joint and joint:IsA("Motor6D") then
			local lift = elapsed < 0.12 and elapsed / 0.12 * 2.15
				or (elapsed < 0.19 and 2.15 - (elapsed - 0.12) * 9 or 1.52 * math.max(0, 1 - (elapsed - 0.19) / 0.21))
			local rotation = CFrame.Angles(lift, 0, 0.12 * lift)
			joint.Transform = joint.C0.Rotation:Inverse() * rotation * joint.C0.Rotation
		end
	end)
	-- Set dressing only exists for the current chamber. It cannot intercept strikes.
	local scene, lastCenter
	local function cavern(center,kind)
		if scene then scene:Destroy() scene=nil end
		lastCenter = center
		if not center then return end
		scene=Instance.new("Model")
		scene.Name="Galería"
		local tint=({"C66BFF","AB5CFF","FF6935","54E8FF"})[kind]
		local rng=Random.new(kind*195)
		local turn=CFrame.Angles
		local function block(x,y,z,w,h,depth,c,roll,yaw,glow)
			local part=piece(scene,cf(center+V(x,y,z))*turn(0,yaw or 0,roll or 0),V(w,h,depth),c,glow)
			part.TopSurface=Enum.SurfaceType.Smooth
			part.BottomSurface=Enum.SurfaceType.Smooth
			return part
		end
		local function light(p,c,range)
			local l=Instance.new("PointLight")
			l.Color=rgb(c)
			l.Range=range
			l.Brightness=1.65
			l.Parent=p
		end
		local function crystals(x,y,z,h,color)
			for i=-1,1 do
				local n=h*(1-math.abs(i)*.36)
				local base=cf(center+V(x+i*h*.23,y,z+math.abs(i)*.5))*turn(0,.35,-i*.38)
				local gem=piece(scene,base*cf(0,n*.39,0),V(n*.34,n*.78,n*.34),color)
				gem.Material=Enum.Material.Ice
				local tip=piece(scene,base*cf(0,n*.78,0)*turn(0,0,.785),V(n*.24,n*.24,n*.29),color,true)
				tip.Transparency=.29
				piece(scene,base*cf(-.13*n,.47*n,.18*n),V(.08,.51*n,.06),"FFE4FF",true)
				if i==0 and h>4 then light(gem,color,11) end
			end
		end
		for _,side in {-1,1} do
			for i=-3,3 do
				local h=rng:NextNumber(2.4,5)
				local x=side*rng:NextNumber(12,15)
				local z=i*5
				block(x,8.4+h/2,z,7,h,6.3,"55466E",.08*i,.15*i).Material=Enum.Material.Slate
				block(x+side*5,17,z,9,14,7,"40365B",.1*i,-.12*i).Material=Enum.Material.Basalt
				if i%2==0 then crystals(x-side*2,h+8,z,5.3,tint) end
			end
			for _,z in {-17.5,17.5} do
				block(side*9.8,12.7,z,6,1.1,1.35,"9B593C",side*-.78).Material=Enum.Material.Wood
				for _,y in {3,3.55,10.4,13.8} do block(side*12,y,z,1.45,.34,1.52,"DA985E") end
				local x=side*7
				block(x,13.4,z,.15,3,.15,"391D39")
				for _,y in {10.5,12.2} do block(x,y,z,1.84,.3,1.63,"41263A") end
				for _,i in {-1,1} do block(x+i*.67,11.3,z+.67,.18,1.68,.18,"4E2D27") end
				light(block(x,11.35,z,1.31,1.55,1.28,"FFE295",0,0,true),"FF9B39",17)
			end
			for i=1,3 do
				block(side*(12+i*4),4+i,-25,7,9+i*3,8,"514367",side*.2,i*.2).Material=Enum.Material.Slate
			end
			crystals(side*14,11,-22,6,tint)
		end
		-- Timber suspension bridge and ropes above the boss.
		for i=-10,10 do
			local x=i*1.52
			local y=15.8+i*i*.029
			block(x,y,-22,1.43,.37,4.3,"A96847",i*.037).Material=Enum.Material.Wood
			for _,s in {-1,1} do
				block(x,y+2,-22+s*2,1.72,.19,.19,"F2AC64",i*.037)
				if i%3==0 then block(x,y+1,-22+s*2,.24,2.7,.24,"BC7442") end
			end
		end
		local water=kind==3 and "FF751D" or "29CAFF"
		block(13,.13,-23,14,.18,8,water,0,0,true).Transparency=.29
		for i=-3,3 do
			local x=9+i*.8
			local z=-25+.35*math.sin(i)
			block(x,9,z,.89,18,1,water,0,0,i%3==0).Transparency=.24
			block(x,1+rng:NextNumber(2,13),z+.53,.18,4,.13,kind==3 and "FFEB74" or "A5FAFF",0,0,true)
			block(x,.46,z+1,1.6,.64,2,kind==3 and "FFB336" or "C1FDFF",.2*i,.5*i,true)
		end
		light(block(9,17,-26,7,1,2,water,0,0,true),water,17)
		for i=0,6 do
			local a=i*.225
			for _,r in {6,9} do block(-7.5+r*math.cos(a),.24,-10-r*math.sin(a),.31,.32,2.24,"BBA8AA",0,a) end
		end
		block(-6,1.97,-17.35,4.3,1.94,3,"985637").Material=Enum.Material.Wood
		for _,y in {1.13,2.94} do block(-6,y,-17.35,4.65,.29,3.3,"776C84") end
		for _,x in {-7.4,-4.6} do
			local wheel=block(x,.84,-15.86,.51,1.54,1.54,"393046",0,1.57)
			wheel.Shape=Enum.PartType.Cylinder
			block(x,.84,-15.5,.51,.51,.18,"DFA660",.785)
		end
		crystals(-6,2.73,-17.35,2.6,tint)
		scene.Parent=workspace
	end
	Run.RenderStepped:Connect(function(dt)
		local center = d.mine and d.mine.center or nil
		if center ~= lastCenter then cavern(center,d.mine and d.mine.kind) end
		local char = me.Character
		local root = char and char.PrimaryPart
		if not root or not pick then
			return
		end
		local t = os.clock()

		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or root
		local c = root.CFrame
		local idle = cf(hand.Position) * c.Rotation * CFrame.Angles(-0.35, 0, -0.2) * cf(0, 0.35, 0)
		local elapsed = t - (U.swing or -5)
		if elapsed < 0.4 and U.strikePoint and (U.strikePoint - root.Position).Magnitude < 8 then
			local wind = cf(hand.Position) * c.Rotation * CFrame.Angles(0.65, 0, -0.1) * cf(0, 0.5, 0)
			local dir = U.strikePoint - hand.Position
			local impact = idle
			if dir.Magnitude > 0.01 then
				local pivot = CFrame.lookAt(hand.Position, U.strikePoint) * CFrame.Angles(-0.9, 0, 0)
				local tip = pivot:PointToWorldSpace(V(0, 1.05, -1.23))
				local gap = U.strikePoint - tip
				impact = pivot + gap * math.min(1, 1.15 / math.max(gap.Magnitude, 0.01))
			end
			if elapsed < 0.1 then
				idle = idle:Lerp(wind, elapsed / 0.1)
			elseif elapsed < 0.19 then
				idle = wind:Lerp(impact, ((elapsed - 0.1) / 0.09) ^ 2)
			else
				idle = impact:Lerp(idle, (elapsed - 0.19) / 0.21)
			end
		end
		pick:PivotTo(idle)
		backpack:PivotTo(c * cf(0, 0.16, 0.69))
		bag.Color = bagColor
		if d.festival > d.now and not d.settings.reduce then
			bag.Color = Color3.fromHSV(t * 0.15 % 1, 0.67, 1)
		end
		for i, m in models do
			local at = c
				* cf(
					((i - 1) % 3 - 1) * 2.65,
					-0.7 + (d.settings.reduce and 0 or 0.23 * math.sin(3 * t + i)),
					3 + 2.6 * math.floor((i - 1) / 3)
				)
			if d.mine then
                -- Decorative foraging only. The server pays time-based income independently.
                local side = i%2==1 and 1 or -1
                local phase = t+i*1.27
                local lane=(math.floor(phase/5)+math.floor((i-1)/2)*2)%6
                local z = ({10,6,2,-2,-6,-10})[lane+1]
                local center = d.mine.center
                local x = (math.abs(z)==2 and 14 or 10)
                local dir = V(side,0,0)
                local bob = d.settings.reduce and 0 or math.max(0,math.cos(phase*5))^4
                local spot=center+dir*(x-3.85+.65*bob)+V(0,2.1+.36*bob,z)
                at=CFrame.lookAt(spot,spot+dir)*CFrame.Angles(-bob*.38,0,0)
            elseif root.AssemblyLinearVelocity.Magnitude < 1 then
				at = at * CFrame.Angles(0, math.pi, 0)
			end
			local prev = m:GetPivot()
			m:PivotTo(if (prev.Position - at.Position).Magnitude > 20 then at else prev:Lerp(at, 1 - math.exp((d.mine and -4 or -9) * dt)))
		end
	end)
end
