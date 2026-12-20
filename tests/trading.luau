local R = require("../src/server/Rules")(require("../src/shared/Config"), require("../src/shared/Math"))
local X = require("../src/server/Exchange")
for crash = 0, 5 do
	local a, b = R.new(), R.new()
	R.pet(a, "x", 1, 2, 1, 1)
	R.pet(b, "y", 1, 3, 1, 2)
	local row = {
		id = "tx",
		state = "Prepared",
		incoming = {
			A = { id = "y", pet = R.copy(b.pets.y) },
			B = { id = "x", pet = R.copy(a.pets.x) },
		},
	}
	if crash >= 1 then
		assert(X.reserve(a, "x", "tx"))
		assert(not X.eligible(a, "x"))
	end
	if crash >= 2 then
		assert(X.reserve(b, "y", "tx"))
	end
	if crash >= 3 then
		X.decide(row, "Committed")
	end
	if crash >= 4 then
		assert(X.apply(a, row, "A"))
	end
	if crash >= 5 then
		assert(X.apply(b, row, "B"))
	end
	X.decide(row, "Cancelled")
	for i = 1, 2 do
		assert(X.apply(a, row, "A") and X.apply(b, row, "B"))
	end
	assert(
		R.count(a.pets) == 1
			and R.count(b.pets) == 1
			and (if crash >= 3 then a.pets.y and b.pets.x else a.pets.x and b.pets.y)
	)
	assert(not next(a.reservations) and not next(b.reservations))
end
print("PASS six trade recovery points")
