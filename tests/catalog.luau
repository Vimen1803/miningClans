local C = require("../src/shared/Config")
local M = require("../src/shared/Math")
local R = require("../src/server/Rules")(C, M)
local G = {
	actions = {},
	C = C,
	M = M,
	R = R,
	sell = { Position = 1 },
	near = function(u, _, r)
		return u.distance <= r
	end,
}
require("../src/server/Progress")(G)
require("../src/server/Extras")(G)
require("../src/server/Mining")(G)
local A = G.actions
local p = R.new()
local u = { p = p, pass = {}, petsAt = {}, start = os.time() }
assert(A.buy(u, "pick", "2") == "Funds" and A.equip(u, "pick", "2") == "Denied")
assert(R.hatch(p, 2, 1, "wrong", 0) == "Denied")
assert(R.hatch(p, 5, 50, "wrong", 0) == "Tickets")
p.coins = 20000000
for k, items in { pick = C.picks, bag = C.bags, mine = C.mines } do
	for i, v in items do
		local before = p.coins
		if i > 1 then
			assert(A.buy(u, k, tostring(i)) == "OK")
		end
		assert(A.buy(u, k, tostring(i)) == "Owned" and p.coins == before - v[2])
		if k ~= "mine" then
			assert(A.equip(u, k, tostring(i)) == "OK" and p[k] == i)
		else
			assert(p.unlocked[tostring(i)])
		end
	end
end
assert(#C.picks == 7 and #C.bags == 6 and #C.mines == 4)
local species = 0
p.tickets = 10000
for i, egg in C.eggs do
	local histogram = {}
	for roll = 1, 100 do
		local s = M.draw(egg, roll)
		histogram[s] = (histogram[s] or 0) + 1
	end
	local r = 1
	for j = 2, #egg do
		species += 1
		assert(histogram[j] == egg[j][2])
		local key = tostring(species)
		local before = p.tickets
		assert(R.hatch(p, i, r, key, 0) == "Hatched" and p.pets[key].s == j and p.tickets == before - egg[1])
		r += egg[j][2]
		for v = 1, 3 do
			R.pet(p, "a", i, j, v, 0)
			R.pet(p, "b", i, j, v, 0)
			local id = key .. "v" .. v
			local cost = p.coins
			assert(R.fuse(p, key, "a", "b", id, 0) == "Fused" and p.coins == cost - C.fusion[v])
			assert(R.power(p.pets[id]) == egg[j][3] * 2 ^ v)
			key = id
		end
	end
end
assert(species == 17 and R.count(p.collection) == 68 and C.collectionSize == 68)
assert(R.count(R.migrate(R.copy(p)).pets) == 17)
for _, limit in { 3, 6 } do
	u.pass.ExtraPets = limit == 6
	assert(A.pet(u, "best") == "OK")
	for i, id in R.order(p) do
		assert(p.pets[id].equipped == (i <= limit))
	end
	assert(A.pet(u, "toggle", R.order(p)[limit + 1]) == "Full")
	assert(A.pet(u, "none") == "OK")
end
for n = 18, 50 do
	assert(R.hatch(p, 5, 100, tostring(n), 0) == "Hatched")
end
local balance = p.tickets
assert(R.hatch(p, 5, 1, "over", 0) == "Full" and balance == p.tickets)
assert(A.style(u, "tide") == "Funds")
p.gems = 200
for _, v in C.styles do
	local before = p.gems
	assert(A.style(u, v[1]) == "OK" and A.style(u, "base") == "OK" and A.style(u, v[1]) == "OK")
	assert(p.outfit == v[1] and p.gems == before - v[4])
end
R.rotate(p, 3 * 86400)
for i = 1, 3 do
	local key = tostring(i)
	assert(A.weekly(u, key) == "Goal" and A.claim(u, key) == "Goal")
	p.weekly[i] = p.weeklyGoals[i]
	p.daily[i] = p.dailyGoals[i]
	local g, t = p.gems, p.tickets
	assert(A.weekly(u, key) == "OK" and A.weekly(u, key) == "Denied")
	assert(A.claim(u, key) == "OK" and A.claim(u, key) == "Denied")
	assert(p.gems == g + 45 and p.tickets == t + 3 + i)
end
R.rotate(p, 4 * 86400 - 1)
assert(next(p.weekClaims) and next(p.claims))
R.rotate(p, 4 * 86400)
assert(not next(p.weekClaims) and not next(p.claims) and p.weeklyGoals[1] == 400 and p.dailyGoals[1] == 80)
p.finished["4"] = true
assert(
	A.rebirth(u, "0") == "OK"
		and p.pick == 1
		and p.bag == 1
		and p.unlocked["4"]
		and R.count(p.pets) == 50
		and p.outfit == "eclipse"
)
assert(R.count(C.ores) == 49)
for id, ore in C.ores do
	assert(ore.tint and ore.hp > 0 and ore.price > 0 and R.add(p, {}, id, 1, 1.25))
end
u.pass.VIP = true
u.pass.AutoSell = true
p.settings.auto = true
assert(R.add(p, {}, "rose", 12, 1))
local quote = R.quote(p, 1)
u.mine = {}
u.distance = 0
assert(A.sell(u) == "Near" and p.coins == 0 and R.load(p.ore) == 50)
u.mine = nil
u.distance = 12
assert(A.sell(u) == "Near" and p.coins == 0)
u.distance = 10
assert(A.sell(u) == "Sold" and p.coins == quote and A.sell(u) == "Empty")
assert(R.migrate(p).settings.auto == nil)
print(
	"PASS 7 picks, 6 bags, 4 mines, 5 eggs, 68 variants, 50 slots, styles, quests, 49 ore entries, physical sale only"
)
