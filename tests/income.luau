local C = require("../src/shared/Config")
local M = require("../src/shared/Math")
local R = require("../src/server/Rules")(C, M)
local p = R.new()
local time = {}
assert(R.petIncome(p, time, 0) == 0 and R.petRate(p) == 0)
R.pet(p, "lumi", 5, 2, 1, 1)
assert(R.petRate(p) == 6)
for i = 1, 60 do
	assert(R.petIncome(p, time, i) == (i <= 60 and 6 or 18))
end
assert(p.coins == 360 and R.petIncome(p, time, 60) == 0)
p.pets.lumi.equipped = true
assert(R.petRate(p) == 18)
for i = 61, 120 do
	assert(R.petIncome(p, time, i) == (i <= 60 and 6 or 18))
end
assert(p.coins == 1440 and p.paidCoins == 0 and p.tickets == 0 and p.daily[2] == 0)
p.pets.lumi.reserved = true
assert(R.petRate(p) == 0 and R.petIncome(p, time, 121) == 0)
p.pets.lumi.reserved = nil
assert(R.petIncome(p, {}, 40000) == 0)
assert(R.petIncome(p, time, 120) == 0 and R.petIncome(p, time, 124) == 54)
assert(R.petIncome(p, time, 500) == 180)
p.coins = C.maxBalance - 1
assert(R.petIncome(p, time, 501) == 1 and R.petIncome(p, time, 502) == 0)
assert(R.migrate(p).coins == C.maxBalance)
for _, e in C.eggs do
	for j = 2, #e do
		for v = 1, #C.variants - 1 do
			local r = M.petRate(e[j][3], v, false)
			assert(M.petRate(e[j][3], v + 1, false) >= r * 3)
			assert(M.petRate(e[j][3], v, true) == r * 3)
		end
	end
end
print("PASS per-second online income, reserve, cap, duplicate time, no offline pay, all 68 forms")
