return function(G)
	local A, C, R = G.actions, G.C, G.R
	function A.buy(u, k, i)
		return R.buy(u.p, u.pass, k, tonumber(i), false)
	end
	function A.equip(u, k, i)
		return R.buy(u.p, u.pass, k, tonumber(i), true)
	end
	local function equipAfterReward(u, code, id)
		if (code == "Hatched" or code == "Fused") and u.pass.AutoBest and u.p.settings.AutoBest then
			A.pet(u, "best")
		end
		return code, id
	end
	function A.redeem(u, product)
		return equipAfterReward(u, R.claimPet(u.p, product, G.id(), os.time()))
	end
	function A.hatch(u, e)
		return equipAfterReward(u, R.hatch(u.p, tonumber(e), math.random(100), G.id(), os.time(),u.allowPaidRandom))
	end
	function A.fuse(u, a, b, c)
		return equipAfterReward(u, R.fuse(u.p, a, b, c, G.id(), os.time()))
	end
	function A.pet(u, op, id)
		local p = u.p
		local pet = p.pets[id]
		local max = G.M.petSlots(u.pass.VIP,u.pass.ExtraPets)
		if op == "best" or op == "none" then
			for i, key in R.order(p) do
				p.pets[key].equipped = op == "best" and i <= max
			end
		elseif not pet or pet.reserved then
			return "Invalid"
		elseif op == "lock" then
			pet.locked = not pet.locked
		elseif op == "toggle" then
			local n = 0
			for _, v in p.pets do
				if v.equipped then
					n += 1
				end
			end
			if not pet.equipped and n >= max then
				return "Full"
			end
			pet.equipped = not pet.equipped
		else
			return "Invalid"
		end
		
		return "OK"
	end
	function A.setting(u, key)
		local settings = u.p.settings
		if C.passes[key] and not u.pass[key] then return "Denied" end
		if key == "lang" then
			settings.lang = if settings.lang == "es" then "en" else "es"
		elseif key == "volume" then
			settings.volume = (settings.volume + 1) % 4
		elseif type(settings[key]) == "boolean" then
			settings[key] = not settings[key]
		else
			return "Invalid"
		end
		return "OK"
	end
	function A.rebirth(u, confirm)
		if u.mine or confirm ~= tostring(u.p.reb) then
			return "Denied"
		end
		return R.rebirth(u.p)
	end
	function A.talent(u, index)
		local i = tonumber(index)
		local p = u.p
		if not p.talents[i] or (i == 3 and p.talents[1] == 0) then
			return "Denied"
		end
		local amount = C.talents[p.talents[i] + 1]
		if not amount then
			return "Limit"
		end
		if amount > p.gems then
			return "Funds",amount
		end
		p.gems -= amount
		p.talents[i] += 1
		return "OK"
	end
	function A.login(u, lane, day)
		return R.claimLogin(u.p, u.pass.VIP, lane, day)
	end
	function A.claim(u, key)
		local i = tonumber(key)
		local p = u.p
		if not p.daily[i] or key ~= tostring(i) or p.claims[key] then
			return "Denied"
		end
		if p.daily[i] < p.dailyGoals[i] then
			return "Goal"
		end
		p.claims[key] = true
		p.gems += 10
		p.tickets += i
		return "OK"
	end
end
