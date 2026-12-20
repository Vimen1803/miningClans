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
