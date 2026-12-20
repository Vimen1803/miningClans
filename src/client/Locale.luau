-- Local presentation names only. Shared IDs, prices and equipment indices stay unchanged.
return function(C)
	local changes = {}
	local function entry(t, k, en)
		table.insert(changes, { t, k, t[k], en })
	end
	for i, v in { "Stone", "Amethyst", "Magma", "Cosmic" } do
		entry(C.mines[i], 1, v)
	end
	for i, v in { "Golden chest", "Mother geode", "Volcanic core", "Ancient chest" } do
		entry(C.mines[i], 5, v)
	end
	entry(C.ores.rose, "name", "Rose quartz")
	for i, layer in
		{
			{ "Stone", "Coal", "Iron", "Gold" },
			{ "Blue crystal", "Quartz", "Amethyst", "Emerald" },
			{ "Basalt", "Obsidian", "Ruby", "Fire opal" },
			{ "Meteorite", "Diamond", "Antimatter", "Neutron star" },
		}
	do
		for j, v in layer do
			entry(C.mines[i][8], j, v)
			for k, suffix in { "", " • pure", " • prism" } do
				entry(C.ores[i .. "_" .. j .. "_" .. k], "name", v .. suffix)
			end
		end
	end
	for i, v in { "Wood", "Iron", "Gold", "Amethyst", "Magma", "Star diamond", "Dark matter" } do
		entry(C.picks[i], 1, v)
	end
	for i, v in { "Sack", "Leather", "Metal", "Amethyst", "Magma", "Cosmic" } do
		entry(C.bags[i], 1, v)
	end
	for i, v in { "Normal", "Golden", "Rainbow", "Void" } do
		entry(C.variants, i, v)
	end
	for i, egg in
		{
			{ "Mining dog", "Mining cat", "Mole", "Stone golem" },
			{ "Bat", "Spider", "Crystal golem", "Amethyst dragon" },
			{ "Slime", "Fire dog", "Magma golem", "Phoenix" },
			{ "Star dragon", "Galactic golem", "Drill", "Titan" },
			{ "Lumi the quartz fox" },
		}
	do
		for j, v in egg do
			entry(C.eggs[i][j + 1], 1, v)
		end
	end
	return function(lang)
		for _, v in changes do
			v[1][v[2]] = v[lang == "en" and 4 or 3]
		end
	end
end
