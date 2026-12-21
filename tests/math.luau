local M = require("../src/shared/Math")
local C = require("../src/shared/Config")
assert(M.damage(25, 1, 1, 1.25, 1.2, true) == 98)
assert(M.price(98, 2450, 0, 1) == 122 and M.capacity(50, 1, false, C.maxBag) == 52)
assert(not M.valid(0 / 0, 100) and not M.valid(math.huge, 100) and not M.valid(-1, 5))
local d = M.split({ A = 80, B = 20 }, 10)
assert(d.A == 8 and d.B == 2)
for _, egg in C.eggs do
	local t = 0
	for j = 2, #egg do
		assert(M.draw(egg, t + 1) == j)
		t += egg[j][2]
		assert(M.draw(egg, t) == j)
	end
	assert(t == 100)
end
print("PASS math, split, eggs")

local mathCore=require("../src/shared/Math")
local iron=require("../src/shared/Config").picks[2]
assert(mathCore.pickDps(iron,0,0,false,false,4)==5.5)
assert(mathCore.pickDps(iron,0,0,true,true,4)==11)
