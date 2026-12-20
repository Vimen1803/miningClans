local V = Vector3.new
local CF = CFrame.new
local rgb = Color3.fromHex
local mat = Enum.Material
local function part(parent, name, pos, size, color, material, decor)
	local o = Instance.new("Part")
	o.Name = name
	o.Anchored = true
	o.Size = size
	o.Position = pos
	o.Material = material or mat.Slate
	o.Color = rgb(color)
	o.CanCollide = not decor
	o.CanTouch = false
	o.CanQuery = not decor
	o.Parent = parent
	return o
end
local function lamp(parent, pos, color)
	local l = part(parent, "Lantern", pos, V(1, 2, 1), color, mat.Neon, true)
	local light = Instance.new("PointLight")
	light.Color = l.Color
	light.Range = 16
	light.Brightness = 0.58
	light.Parent = l
end
local function crystal(parent, pos, color, h)
	for i = -1, 1 do
		local p = part(
			parent,
			"Crystal",
			pos + V(i * h * 0.3, h * (0.45 - 0.12 * math.abs(i)), 0),
			V(h * 0.29, h * (1 - 0.3 * math.abs(i)), h * 0.29),
			color,
			mat.Ice,
			true
		)
		p.CFrame *= CFrame.Angles(0.2, 0.52, -i * 0.38)
		local tip = part(
			parent,
			"Tip",
			p.Position + p.CFrame.UpVector * p.Size.Y * 0.5,
			V(h * 0.21, h * 0.21, h * 0.21),
			color,
			mat.Neon,
			true
		)
		tip.CFrame *= CFrame.Angles(0, 0.52, 0.78)
	end
end
return function(G)
	local C = G.C
	local hub = workspace:WaitForChild("Plaza")
	G.sell = hub:FindFirstChild("Sell", true)
	function G.near(u, pos, r)
		local ch = u.player.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 and (root.Position - pos).Magnitude <= r then
			return root
		end
		return nil
	end
	function G.teleport(u, pos)
		u.anchor = pos
		u.motion = os.clock()
		u.last = 0
		u.combo = 0
		u.target = nil
		u.petsAt = {}
		u.changed = true
		local char = u.player.Character
		if char and char.PrimaryPart then
			char.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
			char:PivotTo(CF(pos))
		end
	end
	function G.guard(u)
		local char = u.player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			return false
		end
		local pos = root.Position
		local now = os.clock()
		local s = u.mine
		local center = if s then s.rooms[u.level].center else V(0, 0, 0)
		local delta = pos - center
        if not s and math.abs(math.abs(pos.Z) - C.plotZ) < 29 then
            for _,x in C.plotX do
                if math.abs(pos.X-x)<29 and pos.Y<24 then
                    G.teleport(u,V(x,5,math.sign(pos.Z)*(C.plotZ-42)))
                    return false
                end
            end
        end
		if
			math.abs(delta.X) > (s and 29 or 291)
			or math.abs(delta.Z) > (s and 30 or 273)
			or delta.Y < -3
			or delta.Y > (s and 36 or 106)
			or (u.anchor and (pos - u.anchor).Magnitude > 14 + math.min(now - u.motion, 2) * 36)
		then
			G.teleport(u, center + V(0, 5, 12))
			return false
		end
		if not u.motion or now - u.motion > 0.3 then
			u.motion = now
			u.anchor = pos
		end
		return true
	end
	-- Host rock, silhouette and mineral texture for each seam.
	local seams = {
		["1_1"] = { "938580", "slab", mat.Limestone },
		["1_2"] = { "524D5D", "cluster", mat.Basalt },
		["1_3"] = { "625762", "bar", mat.Metal },
		["1_4"] = { "625057", "cluster", mat.Metal },
		["2_1"] = { "375093", "spike", mat.Glass },
		["2_2"] = { "886494", "slab", mat.Ice },
		["2_3"] = { "532883", "spike", mat.Ice },
		["3_1"] = { "542E35", "bar", mat.Basalt },
		["3_2"] = { "31253E", "slab", mat.Glass },
		["3_3"] = { "632539", "cluster", mat.Glass },
		["4_1"] = { "443954", "cluster", mat.CorrodedMetal },
		["4_2"] = { "1B527C", "spike", mat.Glass },
		["4_3"] = { "302453", "bar", mat.Neon },
		["2_4"] = { "215568", "bar", mat.Glass },
        ["3_4"] = { "883442", "spike", mat.Neon },
        ["4_4"] = { "395E86", "cluster", mat.Ice },
        rose = { "893F73", "spike", mat.Ice },
	}
	local function seam(b, p, def)
		local spec = seams[b.ore:match("^%d+_%d+") or b.ore]
		local face = b.face or V(0, 0, 1)
		local pivot = CFrame.lookAt(b.pos + face * 1.98, b.pos + face * 3)
		b.pivot = pivot
		b.stage = 0
		local rand = Random.new(math.floor(41 * b.pos.X + 137 * b.pos.Y + 67 * b.pos.Z))
		local tint = rgb(def.tint)
		p.Color = rgb(spec[1]):Lerp(tint, rand:NextNumber(0.03, 0.24))
		p.Material = spec[2] == "bar" and mat.Basalt or mat.Slate
		local lean = rand:NextNumber(-0.75, 0.75)
		-- An exposed mineral pocket with broken rock edges and a forked vein.
		local pocket = part(p, "Matrix", b.pos, V(3.35, 1.52, 0.19), spec[1], mat.Basalt, true)
		pocket.Color = p.Color:Lerp(rgb("150F29"), 0.52)
		pocket.CFrame = pivot * CF(0,0,-0.01) * CFrame.Angles(0,0,lean * 0.7)
		for i = -1, 1, 2 do
			local vein = part(p, "Inclusion", b.pos, V(0.17, 1.73, 0.17), def.tint, mat.Ice, true)
			vein.CFrame = pivot * CF(i*0.95, -i*0.89, -0.07) * CFrame.Angles(0,0,0.6+i*0.2)
			local chip = part(p, "Chip", b.pos, V(0.58,0.51,0.32), def.tint, spec[3], true)
			chip.CFrame = pivot * CF(-i*1.29, -i*1.25, -0.08) * CFrame.Angles(0.22,0.57,0.81)
		end
		-- End faces on the offsets of the gallery remain exposed from the rails.
		local z = b.pos.Z - b.room.center.Z
		local sign = math.abs(z) == 10 and math.sign(z)
			or math.abs(z) == 2 and -math.sign(z)
			or math.abs(z) == 14 and math.sign(z)
			or 0
		b.corner = nil
		if sign ~= 0 and b.face then
			local edge = V(0, 0, sign)
			b.corner = CFrame.lookAt(b.pos + edge * 1.98, b.pos + edge * 3)
			for i = -1, 1 do
				local h = rand:NextNumber(0.64, 1.08)
				local shard =
					part(p, "Facet", b.pos, V(0.7, spec[2] == "spike" and 1.53 * h or h, 0.39), def.tint, spec[3], true)
				shard.CFrame = b.corner
					* CF(i * 0.66, i * lean - 0.1, -0.04)
					* CFrame.Angles(0.21, -0.3, lean - i * 0.44)
				if i == 0 and def.rarity > 1 then
					shard.Material = mat.Neon
				end
			end
		end
		for j = -2, 2 do
			local h = rand:NextNumber(0.72, 1.22)
			local length = 1.86 - math.abs(j) * 0.41
			local width = rand:NextNumber(0.48, 0.81)
			local spike = spec[2] == "spike"
			local dims = if spike
				then V(width, h * length, 0.78)
				elseif spec[2] == "bar" then V(0.48, h * 1.67, 0.42)
				elseif spec[2] == "slab" then V(0.91, h * 0.66, 0.32)
				else V(0.87, h, 0.75)
			local cf = pivot
				* CF(j * 0.63, lean * j * 0.52 + rand:NextNumber(-0.36, 0.36), -0.23)
				* CFrame.Angles(-0.18, rand:NextNumber(-0.58, 0.58), spike and -j * 0.26 or lean + j * 0.18)
			local gem = part(p, "Vein", b.pos, dims, def.tint, spec[3], true)
			gem.CFrame = cf
			gem.Color = tint:Lerp(j % 2 == 0 and rgb("FFFFFF") or rgb("201D39"), rand:NextNumber(0.04, 0.31))
			if math.abs(j) < 2 then
				local tip = part(gem, "Facet", b.pos, V(dims.X*0.71, dims.X*0.71, dims.Z*0.83), def.tint, mat.Ice, true)
				tip.CFrame = cf * CF(0, dims.Y * (spike and 0.5 or 0.25), -0.1) * CFrame.Angles(0, 0.17, 0.785)
				tip.Color = tint:Lerp(rgb("FFFFFF"), spike and 0.4 or 0.22)
				local edge = part(gem, "Glint", b.pos, V(0.07, dims.Y*0.63, 0.042), def.tint, mat.Neon, true)
				edge.Color = tint:Lerp(rgb("FFFFFF"), 0.48)
				edge.CFrame = cf * CF(-dims.X*0.31, 0, -dims.Z*0.51)
			end
			if def.rarity > 1 and j == 0 then
				local jewel = part(gem, "Heart", b.pos, V(0.38,0.38,0.18), def.rarity == 3 and "54EEFF" or def.tint, mat.Neon, true)
				jewel.CFrame = cf * CF(0,0,-dims.Z/2) * CFrame.Angles(0,0,0.785)
			end
		end
	end
	-- Horizontal bands form a tapered, faceted shell around a single server hitbox.
	local profile = {2.15, 3.13, 3.63, 3.84, 3.8, 3.5, 3.05, 2.48, 1.77, 0.87}
	local function shellFrame(b, ring, angle)
		return CF(b.pos) * CFrame.Angles(0, angle, 0) * CF(0, ring - 5.5, profile[ring])
	end
	local function egg(b, p, color)
		p.Transparency = 1
		b.stage = 0
		local tint = rgb(color)
		local core = part(p, "Core", b.pos, V(6.6,8.9,6.6), color, mat.Neon, true)
		core.Shape = Enum.PartType.Ball
		local light = Instance.new("PointLight", core)
		light.Color = tint
		light.Range = 16
		light.Brightness = 0.8
		for ring, radius in profile do
			local slope = ((profile[ring+1] or 0) - (profile[ring-1] or 1)) * 0.5
			for i = 0, 11 do
				local band = ring == 4 or ring == 8
				local tile = part(p, "EggShell", b.pos, V(radius*0.54, math.sqrt(1+slope*slope)+0.05, 0.3),
					color, band and mat.Metal or mat.Ice, true)
				tile.CFrame = shellFrame(b, ring, i*math.pi/6) * CFrame.Angles(math.atan(slope), 0, 0)
				tile.Color = band and rgb("FFBD39") or tint:Lerp(rgb("24143C"), 0.14+((i*3+ring*7)%5)*0.115)
				if ring == 5 and i%2==0 then
					local plate = shellFrame(b, ring, i*math.pi/6) * CF(0,0.44,0.24) * CFrame.Angles(0,0,math.pi/4)
					local gem = part(p, "Gem", b.pos, V(1.47,1.47,0.23), "FFDB66", mat.Metal, true)
					gem.CFrame = plate
					local center = part(p, "Gem", b.pos, V(1.08,1.08,0.25), color, mat.Neon, true)
					center.CFrame = plate * CF(0,0,0.1)
				end
			end
		end
		for i = -2, 2 do
			local shard = part(p, "Crown", b.pos, V(0.62, 1.94-math.abs(i)*0.38, 0.65), color, mat.Ice, true)
			shard.CFrame = CF(b.pos+V(i*0.56,4.92-math.abs(i)*0.2,0)) * CFrame.Angles(0,0.48,-i*0.33)
			local tip = part(p, "Gem", b.pos, V(0.46,0.46,0.47), "FFF2A5", mat.Neon, true)
			tip.CFrame = shard.CFrame * CF(0,shard.Size.Y/2,0) * CFrame.Angles(0,0,0.785)
		end
	end
	function G.fracture(b)
		if b.special == "Boss" then
			local stage = math.clamp(1 + math.floor((1-b.hp/b.max)*4),1,4)
			while b.stage < stage do
				b.stage += 1
				for side = 0, 1 do
					local angle = (b.stage - 2.5) * 0.53 + math.pi*side
					for ring = 2, 9 do
						local crack = part(b.part, "Fracture", b.pos, V(0.09+b.stage*0.04,1.39,0.15), "FFF4AC", mat.Neon, true)
						crack.CFrame = shellFrame(b, ring, angle) * CF(0,0,0.26)
							* CFrame.Angles(math.atan((profile[ring+1]-profile[ring-1])/2),0,ring%2==0 and 0.41 or -0.41)
					end
				end
				b.part.Core.PointLight.Brightness = 0.8 + b.stage * 0.4
			end
			return
		end
		if not b.pivot then
			return
		end
		local stage = math.clamp(1 + math.floor((1 - b.hp / b.max) * 4), 1, 4)
		while b.stage < stage do
			b.stage += 1
			local i = b.stage
			for _, plane in { b.pivot, b.corner } do
				local cf = plane * CFrame.Angles(0, 0, i * 1.57 + (b.pos.Z % 5) * 0.24)
				for j = 1, 3 do
					local crack =
						part(b.part, "Fracture", b.pos, V(0.075 + 0.024 * i, 0.86, 0.06), "1A1129", mat.Slate, true)
					crack.CFrame = cf
						* CF(j % 2 * 0.18, j * 0.59 - 0.29, -0.042)
						* CFrame.Angles(0, 0, j % 2 == 0 and 0.5 or -0.5)
				end
			end
			if i > 1 then
				local flank = b.part:FindFirstChild("Facet")
				if flank then
					flank:Destroy()
				end
				local piece = b.part:FindFirstChild("Vein")
				if piece then
					piece:Destroy()
				end
			end
		end
	end
	function G.spawnBlock(s, b)
		local def = C.ores[b.ore]
		local primary = C.mines[s.kind][7]
		local color = ({ "80798B", "766199", "653948", "394669" })[s.kind]
		local p = part(
			b.room.folder,
			b.id,
			b.pos,
			if b.special == "Boss" then V(8, 10, 8) else V(3.96, 3.96, 3.96),
			color,
			mat.Slate
		)
		b.part = p
		b.hp = b.max
		b.damage = {}
		b.last = {}
		b.bonus = {}
		b.due = nil
		b.hits = 0
		p:SetAttribute("Node", b.id)
		p:SetAttribute("Ore", b.ore)
		p:SetAttribute("HP", b.hp)
		p:SetAttribute("Max", b.hp)
		p:SetAttribute("Special", b.special)
		if b.special == "Boss" then
			egg(b, p, primary)
		else
			seam(b, p, def)
		end
	end
	function G.room(s, level)
		if s.rooms[level] then
			return s.rooms[level]
		end
		local m = C.mines[s.kind]
		local depth = m[3] - (#m[8] - level + 1) * m[4]
		local center = s.origin - V(0, (level - 1) * 100, 0)
		local folder = Instance.new("Model")
		folder.Name = "Chamber" .. level
		folder.Parent = s.folder
		local room = { folder = folder, center = center, depth = depth, nodes = {}, station = center + V(0, 3, 21) }
		s.rooms[level] = room
		local rock = ({ "494351", "453464", "471F2D", "1C2545" })[s.kind]
		local tint = m[7]
		local function make(name, x, y, z, w, h, d, c, material, decor)
			return part(folder, name, center + V(x, y, z), V(w, h, d), c, material, decor)
		end
		make("Floor", 0, -1.94, 0, 60, 4, 60, rock, mat.Cobblestone)
		make("Ceiling", 0, 26, 0, 60, 4, 60, rock)
		for _, i in { -1, 1 } do
			make("Wall", i * 29, 12, 0, 2, 26, 60, rock)
			if level == 1 and i*s.origin.Z<0 then
                local glass = make("Lookout", 0,12,i*29,60,26,2,"A1EBFF",mat.SmoothPlastic)
                glass.Transparency = 0.83
                for _,x in {-26,-15,15,26} do
                    make("Girder",x,12,i*29,1,25,2.2,"483752",mat.Metal)
                end
            else
                make("Wall", 0, 12, i * 29, 60, 26, 2, rock)
            end
			for z = -20, 20, 20 do
				make("Beam", i * 24, 10, z, 2, 20, 2, "754439", mat.Wood)
				lamp(folder, center + V(i * 22, 9, z), "FFB35C")
				crystal(folder, center + V(i * 25, 0, z + 4), tint, 7)
				if i == 1 then
					make("Beam", 0, 21, z, 51, 2, 2, "764939", mat.Wood)
				end
			end
			make("Rail", i * 2, 0.15, 0, 0.4, 0.32, 37, "B6A2A4", mat.Metal, false)
			make("Glow", i * 26, 0.05, 0, 2, 0.22, 54, tint, mat.Neon, true)
		end
		for z = -17, 18, 3 do
			make("Sleeper", 0, 0.04, z, 6, 0.18, 0.75, "A7785E", mat.Wood, true)
		end
		for _, x in { -4, 4 } do
			make("Lift", x, 6, 25, 1, 12, 2, "E5A649", mat.Metal)
		end
		make("Lift", 0, 12, 25, 9, 1, 2, tint, mat.Neon)
		make("Lift", 0, 0.2, 24, 8, 0.4, 6, "AC805D", mat.Wood)
        for _,sign in {-1,1} do
            make("Cable",sign*2,18,26,.42,12,.42,"212335",mat.Metal)
            make("Baliza",sign*3.65,5,23.9,.45,9,.4,"8AFFCF",mat.Neon,true)
            make("Puerta",sign*1.72,5.25,26,3.32,10,1,"445773",mat.DiamondPlate)
            for i=0,2 do
                local arrow = make("Salida",sign*.64,4+i*1.65,25.35,1.8,.46,.24,"FFDA46",mat.Neon,true)
                arrow.CFrame *= CFrame.Angles(0,0,-sign*.62)
            end
        end
        make("Umbral",0,.32,21,8,.35,.45,"FCDB48",mat.Neon,true)
		for _, x in { -6, 6 } do
			crystal(folder, center + V(x * 1.6, 0, -24), tint, 7)
			lamp(folder, center + V(x, 7, -19), "FFC582")
		end
		for _, z in { -17.5, 17.5 } do
			make("Truss", 0, 15, z, 27, 1, 1, "744431", mat.Wood)
			for _, x in { -12, 12 } do
				make("Timber", x, 7.5, z, 1, 15, 1, "764636", mat.Wood)
				lamp(folder, center + V(x, 9, z + 1), "FFD398")
			end
		end
		local lift = make("Elevator", 0, 3, 21, 2, 3, 1, tint, nil, true)
		lift.Transparency = 1
		local rng = Random.new(s.seed + level * 997)
		-- Chunks along the two faces of the gallery. The second layer appears on exposure.
		for _, side in { -1, 1 } do
			for chunk = 0, 1 do
				for cell = 0, 3 do
					local z = -14 + (chunk * 4 + cell) * 4
					for y = 0, 1 do
						local prev
						for layer = 0, 1 do
							local x = side * (10 + layer * 4 + ((cell == 0 or cell == 3) and 4 or 0))
							local roll = rng:NextInteger(1, 100)
							local k = if roll <= C.weights[1]
								then 1
								elseif roll <= C.weights[1] + C.weights[2] then 2
								else 3
							local key = s.kind .. "_" .. level .. "_" .. k
							-- A visible seam on both walls near the entry of the first gallery.
							if s.kind == 1 and level == 1 and z == 6 and y == 0 and layer == 0 then
								key = "rose"
							end
							local id = level .. "." .. x .. "." .. y .. "." .. z
							local b = {
								id = id,
								room = room,
								level = level,
								ore = key,
								pos = center + V(x, 2 + y * 4, z),
								max = C.ores[key].hp,
								face = V(-side, 0, 0),
							}
							s.nodes[id] = b
							table.insert(room.nodes, b)
							if prev then
								prev.behind = b
							else
								G.spawnBlock(s, b)
							end
							prev = b
						end
					end
				end
			end
		end
		return room
	end
	function G.special(s, kind, level)
		local room = s.rooms[level]
		local ore = s.kind .. "_" .. level .. "_3"
		local b = {
			id = G.id(),
			special = kind,
			room = room,
			level = level,
			ore = ore,
			pos = room.center + (kind == "Boss" and V(0, 5, -21) or V(6, 2, -21)),
			max = if kind == "Boss" then C.mines[s.kind][6] else C.ores[ore].hp * 4,
		}
		s.nodes[b.id] = b
		s[kind] = b
		G.spawnBlock(s, b)
	end
end
