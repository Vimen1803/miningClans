-- All extras use the normal server request and persistence paths.
return function(G)
	local A, C = G.actions, G.C
	function A.save(u)
		if u.memory then
			return "Temporary"
		end
		if (u.manual or 0) > os.time() then
			return "Wait"
		end
		u.manual = os.time() + 8
		if u.saving then
			return "Wait"
		end
		if u.rev == u.saved and not u.failed then
			return "Saved"
		end
		return G.save(u, false) and "Saved" or "SavePending"
	end
	function A.weekly(u, key)
		local p = u.p
		local index = tonumber(key)
		if not C.flags.weekly or not p.weekly[index] or tostring(index) ~= key or p.weekClaims[key] then
			return "Denied"
		end
		if p.weekly[index] < p.weeklyGoals[index] then
			return "Goal"
		end
		p.weekClaims[key] = true
		p.gems += 35
		p.tickets += 3
		return "OK"
	end
	function A.style(u, key)
		local p = u.p
		if not C.flags.styles then
			return "Denied"
		end
		if key == "base" then
			p.outfit = "base"
			return "OK"
		end
		for _, item in C.styles do
			if item[1] == key then
				if not p.cosmetics[key] then
					if p.gems < item[4] then
						return "Funds",item[4]
					end
					p.gems -= item[4]
					p.cosmetics[key] = true
				end
				p.outfit = key
				return "OK"
			end
		end
		return "Invalid"
	end
	
end
