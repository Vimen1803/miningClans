local C = require("../src/shared/Config")
local R = require("../src/server/Rules")(C, require("../src/shared/Math"))
local p = R.new()
local staged = R.copy(p)
assert(R.receipt(staged, "Speed", "demo"))
assert(p.credits.Speed == 0) -- write interrupted
assert(R.receipt(p, "Speed", "demo") and R.receipt(p, "Speed", "demo"))
assert(p.credits.Speed == 1 and p.tickets == 0)
assert(not R.receipt(p, "ServerBoost", "demo2") and not R.receipt(p, "Trail", "demo"))
local used = {}
for _, map in { C.passes, C.products } do
	for _, id in map do
		assert(id > 0 and not used[id])
		used[id] = true
	end
end
for name, amount in C.coinPacks do
	local q = R.new()
	assert(C.products[name] > 0 and R.receipt(q, name, name))
	assert(R.receipt(q, name, name) and q.coins == amount and q.paidCoins == amount and q.tickets == 0)
	assert(R.migrate(q).receipts[name] == name)
	if amount >= 50000 then
		assert(R.buy(q, {}, "mine", 2, false) == "OK" and q.tickets == 0 and q.paidCoins == amount - 50000)
	end
end
local high = R.new()
high.coins = C.maxBalance
assert(not R.receipt(high, "Coins500", "over") and not high.receipts.over)
print("PASS test adapter, retry, lost acknowledgement, five coin packs, ticket separation, cap")

local wallet = R.new()
assert(R.receipt(wallet, "Tickets10", "tickets"))
assert(R.receipt(wallet, "Gems25", "gems"))
assert(R.receipt(wallet, "Gems25", "gems") and wallet.gems == 25)
assert(R.hatch(wallet,1,1,"restricted",0,false) == "EarnedOnly")
assert(wallet.tickets==10 and wallet.paidTickets==10)
assert(R.hatch(wallet,5,1,"lumi",0,false) == "Hatched" and wallet.pets.lumi.bound)
assert(wallet.tickets==8 and wallet.paidTickets==8)
local G = {C=C,M=require("../src/shared/Math"),R=R,actions={},id=function() return "auto" end}
require("../src/server/Progress")(G)
local u = {p=wallet,pass={}}
assert(G.actions.setting(u,"AutoBest")=="Denied")
u.pass.AutoBest = true
assert(G.actions.hatch(u,"5")=="Hatched" and wallet.pets.auto.equipped)
assert(G.actions.setting(u,"AutoBest")=="OK" and not wallet.settings.AutoBest)
print("PASS packs, restricted eggs and automatic equipment")

for product,spec in C.directPets do
	local q = R.new()
	assert(R.receipt(q,product,"buy","one") and R.receipt(q,product,"buy","two"))
	assert(q.pets.one.e == spec[1] and q.pets.one.s == spec[2] and not q.pets.two)
	for i=2,50 do R.pet(q,tostring(i),1,2,1,i) end
	assert(R.receipt(q,product,"full","three") and q.credits[product] == 1)
	q.pets.one = nil
	assert(R.claimPet(q,product,"three",123)=="Hatched" and R.claimPet(q,product,"four",124)=="Denied")
end
print("PASS direct pet, repeated receipt, full storage and collection")
