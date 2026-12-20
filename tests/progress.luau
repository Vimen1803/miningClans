local C = require("../src/shared/Config")
local R = require("../src/server/Rules")(C, require("../src/shared/Math"))
local p = R.new()
p.tickets = 3
p.coins = 200
for _, k in { "a", "b", "c" } do
	assert(R.hatch(p, 1, 100, k, 0) == "Hatched")
end
assert(R.fuse(p, "a", "a", "b", "d", 0) == "Invalid")
for _, flag in { "locked", "equipped", "reserved" } do
	p.pets.b[flag] = true
	assert(R.fuse(p, "a", "b", "c", "d", 0) == "Invalid")
	p.pets.b[flag] = false
end
assert(R.fuse(p, "a", "b", "c", "d", 0) == "Fused" and R.power(p.pets.d) == 160 and p.coins == 0)
p.finished["1"] = true
p.coins = 100000
assert(R.rebirth(p) == "OK" and p.gems == 100 and p.pets.d)
assert(R.rebirth(p) == "Funds")
print("PASS hatch, fusion, rebirth")
