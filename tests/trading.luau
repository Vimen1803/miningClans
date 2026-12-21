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

local C = require("../src/shared/Config")
local function wallet()
	local p=R.new()
	p.coins,p.paidCoins,p.tickets,p.paidTickets,p.gems,p.credits.Speed=100,80,12,10,20,3
	p.picks["2"],p.bags["2"],p.cosmetics.amber,p.ore.rose=true,true,true,6
	R.pet(p,"lumi",5,2,1,1)
	p.pets.lumi.origin="purchased"
	p.pets.lumi.bound=true
	return p
end
for _,k in {"pick.2","bag.2","style.amber","pet.lumi","ore.rose.5","gems.10","coins.70","tickets.5","speed.1"} do
	for _,state in {"Committed","Cancelled"} do
		local a,b=wallet(),R.new()
		local offer=X.describe(a,k,C)
		assert(offer and X.fits(b,offer,{kind="other"},C,R,50),k)
		assert(X.reserve(a,offer,"tx") and not X.reserve(a,offer,"tx"))
		b.reservations.tx={kind="coins",amount=0,paid=0}
		local row={id="tx",state=state,incoming={A=b.reservations.tx,B=offer}}
		for _=1,2 do assert(X.apply(a,row,"A") and X.apply(b,row,"B")) end
		assert(X.describe(state=="Committed" and b or a,k,C))
		assert(a.paidCoins+b.paidCoins==80 and a.paidTickets+b.paidTickets==10)
		R.migrate(a)
		R.migrate(b)
	end
end
local v=wallet()
v.pets.lumi.locked=true
v.pick=2
for _,k in {"coins.0","coins.-1","gems.1.2","tickets.500","pick.1","bag.1","pick.2","pet.lumi","ore.rose.7","style.trail","VIP.1"} do
	assert(not X.describe(v,k,C),k)
end
print("PASS nine asset types, rollback, replay, ownership and limits")
