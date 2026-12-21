-- Original layered drawings. Logical canvas of 64 x 64 for all UI sizes.
local ink = "152142"
local rgb = Color3.fromHex
local function outline(o, n, color)
	local stroke = Instance.new("UIStroke")
	stroke.Color = rgb(color or ink)
	stroke.Thickness = n
	stroke.Parent = o
	return stroke
end
local function draw(parent, kind, x, y, size, tilt, tint)
	local frame = Instance.new("Frame")
	frame.Name = kind .. "Art"
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(64, 64)
	frame.Rotation = tilt or 0
	frame.Parent = parent
	Instance.new("UIScale", frame).Scale = size / 64
	local function shape(x, y, w, h, c, r, a, n)
		local p = Instance.new("Frame")
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Size = UDim2.fromOffset(w, h)
		p.Position = UDim2.fromOffset(x, y)
		p.BackgroundColor3 = rgb(c)
		p.BorderSizePixel = 0
		p.Rotation = a or 0
		if r then
			Instance.new("UICorner", p).CornerRadius = UDim.new(0, r)
		end
		if n then
			outline(p, n)
		end
		p.Parent = frame
		return p
	end
	local white = "FFFFFF"
	local function sparkle(x, y, w)
		shape(x, y, w, 3, white, 2)
		shape(x, y, 3, w, white, 2)
	end
	local function face(x, y, w, col)
		shape(x, y, w, w, col, 7, 0, 3)
		for _, i in { -1, 1 } do
			shape(x + i * w * 0.22, y - 1, w * 0.15, w * 0.22, ink, 3)
			shape(x + i * w * 0.22 - 1, y - 2, w * 0.065, w * 0.07, white, 2)
		end
		shape(x, y + w * 0.16, w * 0.21, w * 0.095, ink, 3)
	end
	if kind:sub(1, 4) == "Gate" then
		local c = ({ "FFE449", "D790FF", "FF6339", "50EEFF" })[tonumber(kind:sub(5))]
		local stone = ({ "987B60", "6A49B9", "7E3849", "3E61AD" })[tonumber(kind:sub(5))]
		shape(32, 33, 49, 53, stone, 24, 0, 3)
		shape(32, 35, 39, 45, c, 20, 0, 2)
		shape(32, 36, 31, 37, "211650", 16)
		for j = -3, 3 do
			local a = j * 0.49
			shape(32 + math.sin(a) * 24, 32 - math.cos(a) * 24, 11, 12, stone, 2, j * 28, 1.5)
			shape(31 + math.sin(a) * 24, 29 - math.cos(a) * 24, 7, 3, c, 1, j * 28)
		end
		for _, k in { -1, 1 } do
			shape(32 + k * 22, 43, 9, 23, stone, 2, 0, 2)
			shape(32 + k * 22, 41, 4, 13, c, 2, 0)
			shape(32 + k * 24, 49, 6, 14, c, 2, k * 22, 1)
		end
		for i = 1, 3 do
			shape(32, 57 - i * 3, 56 - i * 8, 5, c, 1, 0, 1.5)
		end
		shape(32, 33, 14, 14, c, 2, 45, 2)
		shape(32, 31, 7, 7, white, 1, 45)
		sparkle(40, 20, 9)
		sparkle(21, 40, 6)
	elseif kind == "VIP" then
		for i = -1, 1 do
			shape(32 + i * 15, 30, 17, 34, "FFB000", 4, i * 22, 3)
			shape(32 + i * 21, 13, 9, 9, "FFEF56", 5, 0, 2)
		end
		shape(32, 43, 46, 16, "FFB500", 4, 0, 3)
		shape(32, 49, 47, 7, "FFEB42", 2, 0, 2)
		shape(32, 35, 15, 15, "FF4088", 3, 45, 2)
		sparkle(47, 28, 12)
	elseif kind == "Lock" then
		shape(32, 26, 34, 41, "DAEDFF", 17, 0, 4)
		shape(32, 26, 18, 26, ink, 10)
		shape(32, 42, 45, 32, "FFBE20", 6, 0, 3)
		shape(32, 41, 11, 11, ink, 6)
		shape(32, 46, 6, 10, ink, 2)
	elseif kind == "Globe" then
		shape(32, 32, 55, 55, "349BFF", 28, 0, 3)
		shape(32, 32, 30, 53, "48CAFF", 25, 0, 2)
		shape(32, 32, 3, 52, ink)
		for i = -1, 1 do
			shape(32, 32 + i * 13, i == 0 and 52 or 45, 3, ink, 1)
		end
	elseif kind == "Trade" or kind == "Rebirth" then
		for _, i in { -1, 1 } do
			local c = i == 1 and "70FF80" or "FFE348"
			shape(32, 32 + i * 11, 46, 11, c, 3, 0, 3)
			for _, j in { -1, 1 } do
				shape(48, 32, 18, 10, c, 3, j * 45, 2).Position = UDim2.fromOffset(32 + i * 17, 32 + i * 11 + j * 5)
			end
		end
	elseif kind == "Help" then
		face(32, 37, 43, "FFB472")
		shape(32, 20, 43, 24, "FFA01E", 12, 0, 3)
		shape(32, 26, 53, 8, "FFCF31", 4, 0, 3)
		shape(32, 18, 18, 18, "FFFF99", 9, 0, 3)
		sparkle(32, 18, 11)
	elseif kind == "Shop" then
		shape(32, 38, 47, 37, "FFB22C", 5, 0, 3)
		shape(41, 42, 13, 26, "63312E", 3, 0, 2)
		shape(21, 40, 14, 13, "83EDFF", 2, 0, 2)
		shape(19, 40, 3, 10, white, 1, 25)
		shape(32, 56, 55, 6, "ED7631", 3, 0, 3)
		shape(32, 16, 43, 21, "FF455D", 4, 0, 3)
		for j = -2, 2 do
			local c = j % 2 == 0 and "FF365D" or "FFF6D6"
			shape(32 + j * 10, 20, 11, 22, c, 4, -j * 6, 2)
		end
		shape(32, 9, 44, 6, "FF738B", 3, 0, 2)
		sparkle(48, 38, 10)
	elseif kind == "Map" or kind == "pick" then
		shape(28, 38, 10, 55, "BC6231", 4, 43, 3)
		shape(27, 36, 3, 45, "FFBE5B", 2, 43)
		shape(34, 23, 47, 13, tint or "54CFED", 4, 40, 3)
		shape(12, 10, 19, 10, "A7F6FF", 3, 11, 3)
		shape(53, 42, 10, 21, tint or "58DFFF", 3, -16, 3)
		shape(34, 21, 17, 17, "FFBC26", 3, 40, 3)
		shape(34, 21, 8, 8, "FFF8BF", 2, 40)
		sparkle(51, 11, 15)
	elseif kind == "Inventory" or kind == "bag" then
		shape(32, 13, 22, 17, "ED8B2F", 6, 0, 3)
		shape(32, 14, 12, 10, ink, 3)
		shape(32, 41, 57, 27, "DB4735", 6, 0, 3)
		shape(32, 34, 44, 47, tint or "FC7234", 9, 0, 3)
		shape(32, 22, 44, 21, "FFB129", 8, 0, 3)
		shape(32, 43, 33, 17, tint or "E04B34", 5, 0, 2)
		shape(32, 40, 31, 4, "FFBC37", 2)
		for _, x in { 20, 44 } do
			shape(x, 26, 6, 16, "A84029", 2, 0, 2)
			shape(x, 29, 8, 7, "FFDD53", 2, 0, 1.8)
		end
		shape(32, 20, 11, 11, "89FDFF", 2, 45, 2)
	elseif kind=="Companion" then
		local e,s,v=tint.e,tint.s,tint.v
		local style=({
			{"dog","cat","mole","golem"}, {"bat","spider","golem","dragon"},
			{"slime","dog","golem","bird"}, {"dragon","golem","drill","titan"}, {"rose"},
		})[e][s-1]
		local c=({"E89746","AE70FF","FF6952","44D6FB","FF87B5"})[e]
		local edge=({"FFF3C7","FFCA2D","62FFE6","49157A"})[v]
		if style=="golem" then c=({"9389AC","8452C6","923646","4364BE"})[e] end
		for _,i in {-1,1} do
			if style=="dragon" or style=="bat" or style=="bird" then
				shape(32+24*i,27,13,28,c,4,36*i,2)
				shape(32+21*i,15,8,17,edge,2,25*i,2)
			elseif style=="spider" then
				for j=-1,1 do shape(32+24*i,37+j*10,12,5,ink,3,j*27*i) end
			elseif style=="dog" then
				shape(32+21*i,26,13,32,"9B593C",6,-13*i,3)
			elseif style=="cat" or style=="rose" then
				shape(32+15*i,17,17,22,c,3,28*i,3)
				shape(32+15*i,15,7,10,edge,2,28*i)
			elseif style=="golem" or style=="titan" then
				shape(32+21*i,30,14,24,edge,3,10*i,3)
			end
		end
		face(32,36,39,c)
		shape(32,20,36,6,edge,3,0,1.5)
		shape(32,17,style=="drill" and 8 or 13,style=="drill" and 26 or 13,edge,2,style=="drill" and 0 or 45,2)
		if style=="mole" then shape(32,42,13,8,"FF7D97",4,0,1) end
		if style=="bird" then shape(32,42,9,9,"FFCA2D",2,45,1) end
		if style=="rose" then shape(32,17,8,8,"FF2D7C",1,45) end
		sparkle(45,13,9)
	elseif kind=="Ore" then
		shape(32,38,47,37,"574976",9,6,3)
		for j=-1,1 do
			shape(32+j*13,27+math.abs(j)*8,15,31,tint,3,j*29,2.4)
			shape(29+j*13,23+math.abs(j)*8,3,16,white,2,j*29)
		end
		sparkle(46,12,12)
	elseif kind == "Pets" then
		for _, i in { -1, 1 } do
			shape(32 + 16 * i, 16, 21, 21, "F65A9F", 4, 45, 3)
			shape(32 + 16 * i, 16, 11, 11, "FFE2EE", 2, 45)
		end
		face(32, 36, 43, "FF9BCB")
		shape(32, 18, 14, 14, "FF518C", 2, 45, 2)
		shape(32, 18, 7, 7, white, 1, 45)
		for _, i in { -1, 1 } do
			shape(32 + i * 13, 42, 8, 4, "FF4D83", 3)
			shape(32 + i * 5, 47, 12, 9, "FFEFEF", 5, -i * 25)
		end
		shape(32, 43, 8, 5, ink, 3)
	elseif kind == "Party" then
		shape(43, 38, 34, 20, "187CCD", 8, 0, 3)
		face(42, 21, 30, "9ADFFF")
		shape(22, 48, 35, 20, "FA6B3F", 8, 0, 3)
		face(21, 31, 30, "FFCC57")
		shape(48, 48, 23, 23, "58FA73", 12, 0, 2)
		sparkle(48, 48, 15)
	elseif kind == "Goals" then
		shape(32, 23, 54, 24, "FFAF27", 10, 0, 3)
		shape(32, 23, 43, 14, "8F4E15", 6)
		shape(32, 41, 10, 21, "FFC231", 2, 0, 3)
		shape(32, 24, 34, 33, "FFBE1C", 14, 0, 3)
		shape(32, 11, 40, 9, "FFE881", 4, 0, 3)
		shape(32, 27, 15, 15, "FF7D23", 3, 45)
		shape(32, 27, 9, 9, "FFFAD1", 1, 45)
		shape(32, 54, 36, 10, "CD6F24", 3, 0, 3)
		shape(32, 53, 22, 5, "FFE15A", 2)
		sparkle(47, 11, 14)
	elseif kind == "Calendar" then
		for i = -1, 1, 2 do
			shape(32 + i*9, 15, 21, 14, "FFA01C", 7, i*30, 3)
		end
		shape(32, 41, 46, 34, "EA3481", 6, 0, 4)
		shape(32, 28, 54, 14, "FF739A", 4, 0, 3)
		shape(32, 40, 11, 37, "FFDF36", 2, 0, 2)
		sparkle(49, 16, 16)
	elseif kind == "Settings" then
		for i = 0, 3 do
			shape(32, 32, 14, 55, "CADBF0", 3, i * 45, 3)
		end
		shape(32, 32, 44, 44, "A6BCE1", 24)
		shape(32, 32, 34, 34, "EBFCFF", 20)
		shape(32, 32, 21, 21, "3673AC", 12, 0, 4)
		sparkle(44, 17, 10)
	elseif kind == "coin" or kind == "Premium" then
		local gold = kind == "coin"
		shape(32, 34, 51, 53, gold and "D5760B" or "009459", 27, 0, 4)
		shape(32, 29, 50, 48, gold and "FFEC63" or "94FF7A", 25, 0, 2)
		shape(32, 29, 37, 35, gold and "FFB000" or "1CC773", 18)
		shape(32, 29, 18, 18, gold and "FFFFB9" or white, 2, gold and 45 or 18)
		if not gold then
			shape(32, 29, 9, 9, "16854D", 1, 18)
		end
		sparkle(15, 14, 16)
	elseif kind == "ticket" then
		shape(32, 32, 55, 35, "38EEB6", 6, -22, 4)
		shape(32, 32, 42, 24, "198A91", 3, -22)
		shape(32, 32, 14, 14, "FFF6AF", 2, 23)
	elseif kind == "Style" then
		shape(32, 33, 52, 47, "FFF3C9", 23, 0, 3)
		for i, c in { "FF4A74", "9338ED", "319BFF", "67EC53" } do
			local a = i * 0.9
			shape(32 + math.cos(a) * 17, 32 - math.sin(a) * 16, 10, 10, c, 6)
		end
		shape(37, 43, 40, 7, "E48E53", 3, -44, 2)
		shape(51, 27, 12, 17, "FF55B7", 6, 40, 2)
	elseif kind == "Lift" then
		shape(32, 28, 52, 48, "5B72B8", 5, 0, 3)
		shape(32, 30, 41, 38, "172345", 3, 0, 2)
		for _, i in { -1, 1 } do
			shape(32 + 10 * i, 30, 16, 34, "AFE7FF", 2, 0, 1.7)
			shape(32 + 10 * i, 30, 5, 30, "F5FFFF", 1, 0)
		end
		shape(32, 8, 24, 10, "FFBA18", 3, 0, 2)
		shape(32, 52, 57, 7, "FFC432", 2, 0, 2)
	elseif kind == "Home" then
		shape(32, 39, 42, 37, "FFE7C3", 4, 0, 3)
		shape(32, 43, 15, 26, "90503B", 2, 0, 2)
		shape(19, 19, 37, 13, "FF4B48", 4, -35, 3)
		shape(45, 19, 37, 13, "FF4B48", 4, 35, 3)
		shape(32, 58, 56, 7, "5BE779", 3, 0, 2)
		shape(35, 44, 4, 4, "FFF26D", 2)
	elseif kind == "Pulse" then
		shape(32, 32, 54, 54, "226492", 28, 0, 3)
		shape(32, 32, 39, 39, "7EFFFC", 21)
		shape(32, 32, 31, 31, "236099", 16)
		shape(32, 32, 13, 13, "FFDC45", 8)
		shape(42, 22, 30, 4, white, 2, -45)
	elseif kind == "Egg" then
		shape(32, 32, 43, 54, tint or "FF89BB", 22, 0, 3)
		shape(32, 36, 44, 11, "FFE488", 4)
		shape(32, 35, 16, 16, "FF5188", 2, 45, 2)
		sparkle(24, 18, 13)
	else
		shape(32, 32, 42, 42, "A347F7", 7, 45, 4)
		shape(32, 26, 31, 31, "DD86FF", 4, 45)
		shape(32, 25, 15, 15, "FFF0FF", 3, 45)
		sparkle(48, 19, 13)
	end
	return frame
end
return function(U)
	U.art = draw
	function U.portrait(parent,p,h)
		local kind = p.egg and "Egg" or p.ore and "Ore" or "Companion"
		local tint = p.egg and ({"FFE451","BD68FF","FF624D","48E5FF","FF89BB"})[p.egg] or p.ore or p
		local icon = draw(parent,kind,0,0,math.min(h,parent.Size.X.Offset-4),0,tint)
		icon.Position=UDim2.fromScale(.5,.5)
		return icon
	end
	function U.bold(o, n)
		o.Font = Enum.Font.FredokaOne
		o.TextColor3 = rgb("FFFFFF")
		o.TextSize = n or 18
		local edge = o:FindFirstChild("TypeEdge") or outline(o, 2)
		edge.Name = "TypeEdge"
		edge.Thickness = math.clamp(o.TextSize * 0.105, 1.45, 3.8)
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		return o
	end
end
