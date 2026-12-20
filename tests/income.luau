local C=require("../src/shared/Config")
local M=require("../src/shared/Math")
local R=require("../src/server/Rules")(C,M)
local p=R.new()
local clock={}
assert(R.petIncome(p,clock,0)==0)
R.pet(p,"lumi",5,2,1,1)
assert(R.petRate(p)==6)
for i=1,60 do R.petIncome(p,clock,i) end
assert(p.coins==6 and R.petIncome(p,clock,60)==0)
p.pets.lumi.equipped=true
assert(R.petRate(p)==18 and R.petRate(p,true)==36)
for i=61,120 do R.petIncome(p,clock,i) end
assert(p.coins==24)
p.pets.lumi.reserved=true
assert(R.petRate(p)==0)
p.pets.lumi.reserved=nil
assert(R.petIncome(p,{},40000)==0)
p.coins=C.maxBalance-1
assert(R.petIncome(p,clock,130)==1 and p.coins==C.maxBalance)
for _,e in C.eggs do
 for j=2,#e do
  for v=1,#C.variants-1 do
   local r=M.petRate(e[j][3],v,false)
   assert(M.petRate(e[j][3],v+1,false)==r*3)
  end
 end
end
print("PASS fractional per-minute income and VIP")
