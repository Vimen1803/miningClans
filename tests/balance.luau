-- Synthetic route through Stone, fixed seed. No game service dependencies.
local C = require("../src/shared/Config")
local M = require("../src/shared/Math")
local R = require("../src/server/Rules")(C, M)
local totals = { 0, 0, 0 }
math.randomseed(437)
for run = 1, 80 do
	local p = R.new()
	local level = 1
	local n = 0
	local t = 0
	local clock = {last=0}
	p.tickets = 1
	local function egg()
		while p.tickets > 0 and R.count(p.pets) < 50 do
			R.hatch(p, 1, math.random(100), tostring(R.count(p.pets)), 0)
		end
		for i, id in R.order(p) do
			p.pets[id].equipped = i <= 3
		end
	end
	local first = false
	while t < 20000 and p.coins < 50000 do
		local roll = math.random(100)
		local key = "1_" .. level .. "_" .. (roll <= 70 and 1 or roll <= 95 and 2 or 3)
		local pick = C.picks[p.pick]
		local sec = math.max(1 / pick[4], C.ores[key].hp / (pick[3] * pick[4] * 1.15))
		R.add(p, {}, key, sec >= 3 and 2 or 1, 1)
		n += 1
		t += sec + 0.6
		if M.nextTicket(n-1) == n then
			p.tickets += 1
		end
		if n % 25 == 0 and level < 4 then
			level += 1
			t += 7
		end
		while clock.last < math.floor(t) do
			R.petIncome(p,clock,math.min(clock.last+10,math.floor(t)))
		end
		if not first or R.load(p.ore) >= R.cap(p, {}) then
			t += 14
			R.sell(p, 1)
			if not first then
				first = true
				totals[1] += t
			end
			for _, item in { { "pick", 2 }, { "bag", 2 }, { "pick", 3 }, { "bag", 3 }, { "pick", 4 } } do
				local typ, i = table.unpack(item)
				if p[typ] < i and R.buy(p, {}, typ, i, false) == "OK" then
					R.buy(p, {}, typ, i, true)
					if typ == "pick" and i == 2 then
						totals[2] += t
					end
				end
			end
			egg()
		end
	end
	assert(p.coins >= 50000 and p.pick >= 2)
	totals[3] += t
end
print(
	"PASS balance route, 80 runs, mean seconds",
	math.round(totals[1] / 80),
	math.round(totals[2] / 80),
	math.round(totals[3] / 80)
)
