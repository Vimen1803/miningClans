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

local regular, vip = R.new(), R.new()
regular.login = nil
R.migrate(regular)
for day = 1,8 do
	for _, profile in {regular, vip} do
		R.rotate(profile, day*86400)
		local isVIP = profile == vip
		local before = R.loginState(profile)
		assert(before.index == (day-1)%7+1 and not before.claimed)
		assert(R.claimLogin(profile,isVIP,"vip",tostring(day)) == "Denied")
		assert(R.claimLogin(profile,isVIP,"free",tostring(day)) == "OK")
		assert(R.claimLogin(profile,isVIP,"free",tostring(day)) == "Denied")
		assert(R.claimLogin(profile,isVIP,"vip",tostring(day)) == (isVIP and "OK" or "Denied"))
		assert(R.claimLogin(profile,isVIP,"vip",tostring(day)) == "Denied")
		local restored = R.migrate(R.copy(profile))
		assert(R.loginState(restored).claimed and R.loginState(restored).bonus == isVIP)
	end
end
assert(regular.coins==950 and regular.gems==20 and regular.tickets==8)
assert(vip.coins==2950 and vip.gems==65 and vip.tickets==12 and vip.paidTickets==0)
R.rotate(vip,10*86400)
assert(R.loginState(vip).index == 1 and not R.loginState(vip).claimed)
assert(R.claimLogin(vip,true,"free","8")=="Expired")
vip.coins = C.maxBalance
assert(R.claimLogin(vip,true,"free","10")=="Limit" and not R.loginState(vip).claimed)
print("PASS daily streak, day 8 reset, VIP, reconnect, midnight, missed day, cap")
