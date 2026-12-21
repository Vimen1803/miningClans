--!strict
local M = {}
function M.valid(n: any, max: number): boolean
	return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end
function M.damage(base: number, str: number, reb: number, party: number, combo: number, crit: boolean): number
	return math.clamp(
		math.floor(base * (1 + 0.05 * str) * (1 + 0.25 * reb) * party * combo * (if crit then 2 else 1)),
		1,
		100000000
	)
end
function M.capacity(base: number, bonus: number, double: boolean, cap: number): number
	return math.min(cap, math.floor(base * (100 + 5 * bonus) * (if double then 2 else 1) / 100))
end
function M.price(base: number, credit: number, tax: number, mult: number): number
	return math.floor((base * 100 + credit) * (100 + tax * 5) * mult / 10000)
end
function M.draw(egg: { any }, roll: number): number
	for k = 2, #egg do
		roll -= egg[k][2]
		if roll <= 0 then
			return k
		end
	end
	error("roll")
end
function M.split(damage: { [string]: number }, units: number): { [string]: number }
	local total = 0
	local keys = {}
	local out: { [string]: number } = {}
	for key, n in damage do
		if n > 0 then
			total += n
			table.insert(keys, key)
		end
	end
	if total == 0 then
		return out
	end
	local left = units
	for _, key in keys do
		out[key] = math.floor(units * damage[key] / total)
		left -= out[key]
	end
	table.sort(keys, function(a, b)
		local x, y = units * damage[a] % total, units * damage[b] % total
		return if x == y then a < b else x > y
	end)
	for i = 1, left do
		out[keys[i]] += 1
	end
	return out
end
function M.petRate(base: number, variant: number, equipped: boolean): number
	return math.ceil(math.sqrt(base)) * 4 ^ (variant - 1) * (if equipped then 3 else 1)
end
-- Introductory ticket rewards, then the regular 50-block cycle.
function M.nextTicket(blocks: number): number
	for _, milestone in {5, 15, 25} do
		if blocks < milestone then return milestone end
	end
	return blocks + 50 - blocks % 50
end
function M.petSlots(vip:boolean?,extra:boolean?):number
 return 3+(if vip then 1 else 0)+(if extra then 3 else 0)
end
function M.swingRate(base:number,vip:boolean?,boost:boolean,cap:number):number
 return math.min(cap, base*(if vip or boost then 2 else 1))
end
-- Sustained block damage before temporary combo, nearby party and critical hits.
function M.pickDps(pick: {any}, str: number, reb: number, vip: boolean?, boost: boolean, cap: number): number
	return M.damage(pick[3], str, reb, 1, 1, false) * M.swingRate(pick[4], vip, boost, cap)
end
return M
