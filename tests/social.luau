local C = require("../src/shared/Config")
local R = require("../src/server/Rules")(C, require("../src/shared/Math"))
local s = { owner = "A", policy = "Private", blocked = {}, perm = {} }
assert(R.canJoin(s, "A") and not R.canJoin(s, "B", true, false))
s.policy = "Friends"
assert(R.canJoin(s, "B", true, false) and not R.canJoin(s, "B", false, false))
s.policy = "Public"
s.blocked.B = true
assert(not R.canJoin(s, "B", true, true))
assert(R.groupFactor(2) == 1.25)
local p = R.new()
local job = { id = "a", n = 200, ore = "1_1_1", bonus = 1.5, tickets = 1 }
local before = R.copy(p)
R.award(p, {}, job)
p = before -- aborted write
R.award(p, {}, job)
R.award(p, {}, job)
assert(p.tickets == 1 and p.daily[3] == 1 and R.load(p.mail) == 150)
print("PASS access, party, award replay")

for i = 1, 4 do
	local award = { id="egg"..i, n=500, ore=i.."_1_3", bonus=1, tickets=C.bossTickets*i, gems=C.bossGems*i }
	local profile = R.new()
	assert(R.award(profile, {}, award) and R.award(profile, {}, award))
	assert(profile.tickets==3*i and profile.gems==10*i and profile.daily[3]==1)
	assert(R.load(profile.ore)+R.load(profile.mail)==500)
end
print("PASS mineral egg awards and replay in all mines")
