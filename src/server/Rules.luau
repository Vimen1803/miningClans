-- Pure domain operations, shared by Studio and the CLI tests.
return function(C, M)
	local R: any = {}
	function R.count(map)
		local n = 0
		for _ in map do
			n += 1
		end
		return n
	end
	function R.copy(t)
		if type(t) ~= "table" then
			return t
		end
		local v = {}
		for k, item in t do
			v[k] = R.copy(item)
		end
		return v
	end
	function R.new()
		return {
			version = 2,
			coins = 0,
			paidCoins = 0,
			gems = 0,
			tickets = 0, paidTickets=0,
			reb = 0,
			picks = { ["1"] = true },
			bags = { ["1"] = true },
			pick = 1,
			bag = 1,
			ore = {},
			credit = 0,
			mail = {},
			mailCredit = 0,
			unlocked = { ["1"] = true },
			stations = { ["1"] = 1 },
			records = {},
			finished = {},
			pets = {},
			collection = {},
			talents = { 0, 0, 0 },
			settings = {
				invite = true,
				PetCrown = true, PetWings = true, AutoBest = true,
				volume = 2,
				reduce = false,

				display = false,
				skin = false,
				trail = false,
				lang = "es",
			},
			day = -1,
			login = { last = -1, streak = 0, vipDay = -1 },
			week = -1,
			weekly = { 0, 0, 0 },
			weekClaims = {},
			weeklyGoals = { 250, 500, 5 },
			dailyGoals = { 50, 100, 1 },
			outfit = "base",
			daily = { 0, 0, 0 },
			claims = {},
			ach = {},
			blocks = 0,
			receipts = {},
			ops = {},
			delivery = {},
			credits = { Speed = 0 },
			speedUntil = 0,
			cosmetics = {},
			reservations = {},
		}
	end
	function R.migrate(p)
		assert(type(p) == "table" and (p.version == 1 or p.version == 2) and p.coins ~= nil, "Invalid schema")
		local function fill(t, base)
			for k, v in base do
				if t[k] == nil then
					t[k] = v
				else
					assert(type(t[k]) == type(v), "Invalid " .. k)
					if type(v) == "table" then
						fill(t[k], v)
					end
				end
			end
		end
		fill(p, R.new())
		p.version = 2
		p.settings.auto = nil
		p.settings.guide = nil
		assert(M.valid(p.login.streak, #C.calendar))
		assert(M.valid(p.login.last + 1, 10000000) and M.valid(p.login.vipDay + 1, 10000000))
		for _, k in { "coins", "tickets", "gems", "reb", "credit", "mailCredit", "blocks", "speedUntil" } do
			assert(M.valid(p[k], C.maxBalance), k)
		end
		assert(M.valid(p.paidCoins,p.coins) and M.valid(p.paidTickets,p.tickets))
		assert(C.picks[p.pick] and C.bags[p.bag] and p.picks[tostring(p.pick)] and p.bags[tostring(p.bag)])
		for _, map in { p.ore, p.mail } do
			for k, n in map do
				assert(C.ores[k] and M.valid(n, C.inbox))
			end
		end
		for _, n in p.talents do
			assert(M.valid(n, 5))
		end
		assert(R.count(p.pets) <= 50 and R.load(p.ore) <= C.maxBag and R.load(p.mail) <= C.inbox)
		assert(p.settings.lang == "es" or p.settings.lang == "en")
		for _, values in { p.daily, p.weekly, p.dailyGoals, p.weeklyGoals } do
			for i = 1, 3 do
				assert(M.valid(values[i], C.maxBalance))
			end
		end
		for _, pet in p.pets do
			assert(C.variants[pet.v] and C.eggs[pet.e] and pet.s >= 2 and C.eggs[pet.e][pet.s])
		end
		for i, n in p.stations do
			assert(C.mines[tonumber(i)] and n >= 1 and M.valid(n, #C.mines[tonumber(i)][8]))
		end
		return p
	end
	function R.rotate(p, now)
		local day = math.floor(now / 86400)
		local week = math.floor((day + 3) / 7)
		local tier = math.clamp(R.count(p.unlocked), 1, 4)
		if p.week ~= week then
			p.week = week
			p.weekly = { 0, 0, 0 }
			p.weekClaims = {}
			p.weeklyGoals = { 250 + 50 * (tier - 1), 500 * tier, 5 }
		end
		if p.day ~= day then
			p.day = day
			p.dailyGoals = { 50 + 10 * (tier - 1), 100 * tier, 1 }
			p.daily = { 0, 0, 0 }
			p.claims = {}
		end
	end
	function R.loginState(p)
		local log = p.login
		local claimed = log.last == p.day and log.streak > 0
		local index = if claimed then log.streak elseif log.last == p.day-1 then log.streak % #C.calendar + 1 else 1
		return { day=p.day, index=index, claimed=claimed, bonus=log.vipDay == p.day }
	end
	function R.claimLogin(p, vip, lane, expectedDay)
		local state = R.loginState(p)
		if expectedDay ~= tostring(state.day) or state.day < 0 then return "Expired" end
		if lane == "vip" then
			if not vip or not state.claimed or state.bonus then return "Denied" end
		elseif lane ~= "free" or state.claimed then
			return "Denied"
		end
		local item = C.calendar[state.index][lane == "vip" and 2 or 1]
		local currency, amount = item[1], item[2]
		if p[currency] + amount > C.maxBalance then return "Limit" end
		p[currency] += amount
		if lane == "vip" then
			p.login.vipDay = state.day
		else
			p.login.last = state.day
			p.login.streak = state.index
		end
		return "OK"
	end
	function R.once(p, id, result)
		if not p.ops[id] then
			if R.count(p.ops) >= 200 then
				local oldest = nil
				for key, v in p.ops do
					if not oldest or v.time < p.ops[oldest].time then
						oldest = key
					end
				end
				p.ops[oldest] = nil
			end
			p.ops[id] = { time = os.time(), result = result }
		end
	end
	function R.load(map)
		local n, value = 0, 0
		for key, q in map do
			n += q
			value += q * C.ores[key].price
		end
		return n, value
	end
	function R.cap(p, pass)
		return M.capacity(C.bags[p.bag][3], p.talents[2], pass.Capacity == true, C.maxBag)
	end
	function R.add(p, pass, key, n: number, factor: number)
		local take = math.clamp(R.cap(p, pass) - R.load(p.ore), 0, n)
		if R.load(p.mail) + n - take > C.inbox then
			return false
		end
		local bonus = math.round((factor - 1) * 100) * C.ores[key].price
		if take > 0 then
			p.ore[key] = (p.ore[key] or 0) + take
			p.credit += take * bonus
		end
		if n > take then
			p.mail[key] = (p.mail[key] or 0) + n - take
			p.mailCredit += (n - take) * bonus
		end
		return true
	end
	function R.quote(p, mult)
		local n, value = R.load(p.ore)
		local extra, amount = R.load(p.mail)
		return M.price(value + amount, p.credit + p.mailCredit, p.talents[3], mult), n, extra, value + amount
	end
	function R.sell(p, mult)
		local total, n, extra, base = R.quote(p, mult)
		if n + extra == 0 then
			return "Empty"
		end
		if p.coins + total > C.maxBalance then
			return "Limit"
		end
		p.coins += total
		p.ore = {}
		p.mail = {}
		p.credit = 0
		p.mailCredit = 0
		p.daily[2] += n + extra
		p.weekly[2] += n + extra
		if not p.ach.sell then
			p.ach.sell = true
			p.tickets += 1
		end
		return "Sold", total, n + extra, base
	end
	function R.buy(p, pass, kind, i, equip)
		local list = if kind == "pick"
			then C.picks
			elseif kind == "bag" then C.bags
			elseif kind == "mine" then C.mines
			else nil
		if not list or not list[i] then
			return "BadItem"
		end
		local key = tostring(i)
		local map = if kind == "mine" then p.unlocked else p[kind .. "s"]
		if equip then
			if kind == "mine" or not map[key] then
				return "Denied"
			end
			if
				kind == "bag"
				and M.capacity(list[i][3], p.talents[2], pass.Capacity == true, C.maxBag) < R.load(p.ore)
			then
				return "SellFirst"
			end
			p[kind] = i
		else
			if map[key] then
				return "Owned"
			end
			if p.coins < list[i][2] then
				return "Funds", list[i][2]
			end
			p.coins -= list[i][2]
			local paid = p.paidCoins > p.coins
			p.paidCoins = math.min(p.paidCoins, p.coins)
			map[key] = true
			if kind == "mine" then
				p.stations[key] = 1
				if not p.ach.mine and not paid then
					p.ach.mine = true
					p.tickets += 2
				end
			end
		end
		return "OK"
	end
	function R.canJoin(s, k, friend, invite)
		return s.owner == k
			or (
				not s.blocked[k]
				and (invite or s.perm[k] == true or s.policy == "Public" or (s.policy == "Friends" and friend))
			)
	end
	function R.groupFactor(n)
		return ({ 1, 1.25, 1.5, 2 })[math.clamp(n, 1, 4)]
	end
	function R.award(p, pass, job)
		if p.delivery[job.id] then
			return true
		end
		-- Old queued mail may predate the gem bonus.
		if p.tickets + job.tickets > C.maxBalance or p.gems + (job.gems or 0) > C.maxBalance then return false end
		if not R.add(p, pass, job.ore, job.n, job.bonus) then
			return false
		end
		p.delivery[job.id] = true
		p.tickets += job.tickets
		p.gems += job.gems or 0
		p.daily[3] += 1
		return true
	end
	function R.petRate(p,vip)
		local n = 0
		for _, pet in p.pets do
			if not pet.reserved then
				n += M.petRate(C.eggs[pet.e][pet.s][3], pet.v, pet.equipped)
			end
		end
		return n*(vip and 2 or 1)
	end
	-- Whole online seconds, capped catch-up after a stall. Never load a previous session's clock.
	function R.petIncome(p, clock, now,vip)
		if not clock.last then
			clock.last = now
			return 0
		end
		if now <= clock.last then
			return 0
		end
		local elapsed = math.min(10, now - clock.last)
		clock.last = now
		clock.carry=(clock.carry or 0)+elapsed*R.petRate(p,vip)
        local amount=math.min(C.maxBalance-p.coins,math.floor(clock.carry/60))
        clock.carry%=60
		p.coins += amount
		return amount
	end
	function R.power(pet)
		return C.eggs[pet.e][pet.s][3] * 2 ^ (pet.v - 1)
	end
	function R.pet(p, id, e, s, v, now)
		p.pets[id] = { e = e, s = s, v = v, locked = false, equipped = false, origin = "earned", date = now }
		p.collection[e .. "-" .. s .. "-" .. v] = true
	end
	function R.hatch(p, e, roll, id, now,allowPaidRandom)
		local egg = C.eggs[e]
		if not egg or not p.unlocked[tostring(C.eggMines[e])] then
			return "Denied"
		end
		if p.tickets < egg[1] then
            if #egg > 2 and not allowPaidRandom then return "EarnedOnly" end
            return "Tickets",egg[1]
        end
        local paid = if #egg == 2 then math.min(p.paidTickets,egg[1]) else math.max(0,egg[1]-(p.tickets-p.paidTickets))
        if paid>0 and #egg>2 and not allowPaidRandom then
            return "EarnedOnly"
		end
		if R.count(p.pets) >= 50 then
			return "Full"
		end
		local s = M.draw(egg, roll)
		p.tickets -= egg[1]
 p.paidTickets -= paid
		p.weekly[3] += 1
		R.pet(p, id, e, s, 1, now)
 if paid>0 then p.pets[id].bound=true end
		return "Hatched", id
	end
	function R.fuse(p, a, b, c, id, now)
		local pet = p.pets[a]
		if not pet or not b or not c or a == b or b == c or c == a or pet.v >= 4 then
			return "Invalid"
		end
		for _, key in { a, b, c } do
			local v = p.pets[key]
			if not v or v.e ~= pet.e or v.s ~= pet.s or v.v ~= pet.v or v.locked or v.equipped or v.reserved then
				return "Invalid"
			end
		end
		local bound=pet.bound or p.pets[b].bound or p.pets[c].bound
 local cost = C.fusion[pet.v]
		if p.coins < cost then
			return "Funds", cost
		end
		p.coins -= cost
		p.paidCoins = math.min(p.paidCoins, p.coins)
		p.pets[a] = nil
		p.pets[b] = nil
		p.pets[c] = nil
		R.pet(p, id, pet.e, pet.s, pet.v + 1, now)
 p.pets[id].bound=bound
		p.ach.fuse = true
		return "Fused", id
	end
	function R.order(p)
		local keys = {}
		for k, v in p.pets do
			if not v.reserved then
				table.insert(keys, k)
			end
		end
		table.sort(keys, function(a, b)
			local function rate(pet)
				return M.petRate(C.eggs[pet.e][pet.s][3], pet.v, false)
			end
			local x, y = rate(p.pets[a]), rate(p.pets[b])
			return if x == y then a < b else x > y
		end)
		return keys
	end
	function R.rebirth(p)
		if p.reb >= C.rebirthLimit then
			return "Limit"
		end
		if next(p.ore) or next(p.mail) then
			return "SellFirst"
		end
		local top = 1
		for key in p.unlocked do
			top = math.max(top, tonumber(key))
		end
		if not p.finished[tostring(top)] then
			return "Goal"
		end
		if p.coins < 100000 * 3 ^ p.reb then
			return "Funds"
		end
		p.reb += 1
		p.coins = 0
		p.paidCoins = 0
		p.gems += 100
		p.bag = 1
		p.pick = 1
		p.picks = { ["1"] = true }
		p.bags = { ["1"] = true }
		return "OK"
	end
	function R.claimPet(p, product, petId, now)
		local pet = C.directPets[product]
		if not pet or (p.credits[product] or 0) <= 0 or p.pets[petId] then return "Denied" end
		if R.count(p.pets) >= 50 then return "Full" end
		R.pet(p, petId, pet[1], pet[2], 1, now)
		p.pets[petId].origin = "purchased"
		p.pets[petId].bound = true -- retains paid provenance through fusion
		p.credits[product] -= 1
		return "Hatched", petId
	end
	function R.receipt(p, product, id, petId)
		if type(id) ~= "string" or #id < 1 or #id > 160 then
			return false
		end
		if p.receipts[id] then
			return p.receipts[id] == product
		end
		local amount = C.coinPacks[product]
		if C.directPets[product] then
			p.credits[product] = (p.credits[product] or 0) + 1
			if petId then R.claimPet(p, product, petId, os.time()) end
		elseif amount then
			if p.coins + amount > C.maxBalance then
				return false
			end
			p.coins += amount
			p.paidCoins += amount
		elseif C.ticketPacks[product] then
            local tickets=C.ticketPacks[product]
            if p.tickets+tickets>C.maxBalance then return false end
            p.tickets+=tickets
            p.paidTickets+=tickets
        elseif C.gemPacks[product] then
            local gems=C.gemPacks[product]
            if p.gems+gems>C.maxBalance then return false end
            p.gems+=gems
        elseif product == "Speed" then
			p.credits.Speed += 1
		elseif product == "Trail" then
			p.cosmetics.trail = true
			p.settings.trail = true
		else
			return false
		end
		p.receipts[id] = product
		return true
	end
	return R
end
