local C = require("../src/shared/Config")
local R = require("../src/server/Rules")(C, require("../src/shared/Math"))
local p = R.new()
local staged = R.copy(p)
assert(R.receipt(staged, "Speed", "demo"))
assert(p.credits.Speed == 0) -- write interrupted
assert(R.receipt(p, "Speed", "demo") and R.receipt(p, "Speed", "demo"))
assert(p.credits.Speed == 1 and p.tickets == 0)
assert(not R.receipt(p, "ServerBoost", "demo2") and not R.receipt(p, "Trail", "demo"))
for _, map in { C.passes, C.products } do
	for _, id in map do
		assert(id == 0)
	end
end
for name, amount in C.coinPacks do
	local q = R.new()
	assert(C.products[name] == 0 and R.receipt(q, name, name))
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
