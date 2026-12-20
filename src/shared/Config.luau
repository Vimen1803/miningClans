--!strict
local C = {
	slots = 8,
 liftRadius = 6,
 plotX = { -156, -52, 52, 156 },
 plotZ = 205,
	guests = 3,
	grace = 60,
	idle = 300,
	respawn = 45,
	bossInterval = 900,
	goal = 25,
	maxRate = 3,
	reach = 4.1,
	unit = 4,
	maxBalance = 1e14,
	maxBag = 300000,
	inbox = 1000000,
	bossUnits = 400,
	bossTickets = 3,
	bossGems = 10,
	rebirthLimit = 16,
	styles = {
		{ "amber", "Sol de ámbar", "Amber sun", 10, "FFB540", "653C2A" },
		{ "tide", "Marea boreal", "Northern tide", 20, "5AEDD2", "19537C" },
		{ "orchid", "Orquídea lunar", "Moon orchid", 35, "ED9FFF", "682BAF" },
		{ "eclipse", "Eclipse", "Eclipse", 50, "FF675F", "292143" },
	},
	flags = {
		
		weekly = true,
		styles = true,
		trade = false,
		resonance = true,
		atlas = true,
		gallery = true,
		community = true,
		
	},
	sound = "rbxasset://sounds/action_jump_land.mp3",
	mines = {
		{ "Piedra", 0, 200, 50, "Huevo de oro", 300, "FFB449", { "Piedra", "Carbón", "Hierro", "Oro" } },
		{ "Amatista", 50000, 500, 100, "Huevo de amatista", 6000, "B572FF", { "Cristal azul", "Cuarzo", "Amatista", "Esmeralda" } },
		{ "Magma", 500000, 800, 100, "Huevo de lava", 60000, "FF5938", { "Basalto", "Obsidiana", "Rubí", "Ópalo de fuego" } },
		{
			"Cósmica",
			5000000,
			1400,
			200,
			"Huevo estelar",
			300000,
			"43F4EF",
			{
				"Meteorito",
				"Diamante",
				"Antimateria", "Estrella de neutrones",
			},
		},
	},
	picks = {
		{ "Madera", 0, 1, 1 },
		{ "Hierro", 500, 5, 1.1 },
		{ "Oro", 3500, 25, 1.2 },
		{ "Amatista", 20000, 120, 1.25 },
		{ "Magma", 120000, 600, 1.3 },
		{ "Diamante estelar", 750000, 3000, 1.4 },
		{ "Materia oscura", 3500000, 15000, 1.5 },
	},
	bags = {
		{ "Saco", 0, 50 },
		{ "Cuero", 1000, 250 },
		{ "Metal", 8000, 1000 },
		{ "Amatista", 45000, 5000 },
		{ "Magma", 200000, 25000 },
		{ "Cósmica", 1000000, 100000 },
	},
	variants = { "Normal", "Dorado", "Arcoíris", "Vacío" },
	fusion = { 200, 1200, 6000 },
	talents = { 25, 50, 100, 200, 400 },
	collectionSize = 0,
	eggMines = { 1, 2, 3, 4, 1 },
	eggs = {
		{ 1, { "Perro minero", 60, 10 }, { "Gato minero", 25, 15 }, { "Topo", 12, 35 }, { "Gólem piedra", 3, 80 } },
		{
			5,
			{ "Murciélago", 55, 120 },
			{ "Araña", 30, 180 },
			{ "Gólem cristal", 12, 380 },
			{
				"Dragón amatista",
				3,
				950,
			},
		},
		{ 15, { "Slime", 50, 700 }, { "Perro fuego", 35, 1500 }, { "Gólem magma", 12, 3500 }, { "Fénix", 3, 9000 } },
		{
			30,
			{ "Dragón estelar", 50, 25000 },
			{ "Gólem galáctico", 35, 40000 },
			{ "Taladro", 12, 65000 },
			{
				"Titán",
				3,
				100000,
			},
		},
		{ 2, { "Lumi de cuarzo rosa", 100, 28 } },
	},
	weights = { 70, 25, 5 },
	ores = {} :: { [string]: any },
	passes = { VIP = 0, Party = 0, Capacity = 0, ExtraPets = 0, PetCrown = 0, PetWings = 0, AutoBest = 0 },
	products = {
		Trail = 0,
		Speed = 0, Tickets2=0, Tickets10=0, Tickets30=0, Gems25=0, Gems100=0, Gems400=0,
		ServerBoost = 0,
		Coins500 = 0,
		Coins5000 = 0,
		Coins50000 = 0,
		Coins500000 = 0,
		Coins5000000 = 0,
	},
	ticketPacks={ Tickets2=2, Tickets10=10, Tickets30=30 }, gemPacks={ Gems25=25, Gems100=100, Gems400=400 },
 coinPacks = { Coins500 = 500, Coins5000 = 5000, Coins50000 = 50000, Coins500000 = 500000, Coins5000000 = 5000000 },
}
for _, egg in C.eggs do
	C.collectionSize += (#egg - 1) * #C.variants
end
C.ores.rose = { name = "Cuarzo rosa", hp = 8, price = 12, units = 1, rarity = 2, tint = "FF71AD" }
local tints = {
	{ "E2CAAC", "343044", "C5D6EB", "FFBE36" },
	{ "6AC2FF", "FFDCEC", "C485FF", "33FFC0" },
	{ "C07B68", "692BB1", "FF253E", "FFC639" },
	{ "FF803E", "51FDF7", "CC69FF", "C4F9FF" },
}
for i, m in C.mines do
	for j, name in m[8] :: { string } do
		for k, suffix in { "", " • pura", " • prisma" } do
			local f = 10 ^ (i - 1)
			C.ores[i .. "_" .. j .. "_" .. k] = {
				name = name .. suffix,
				tint = tints[i][j],
				hp = ({ 5, 15, 40, 100 })[j] * f * ({ 1, 2, 3 })[k],
				price = ({ 2, 5, 12, 30 })[j] * f * ({ 1, 3, 7 })[k],
				units = i,
				rarity = k,
			}
		end
	end
end
return C
