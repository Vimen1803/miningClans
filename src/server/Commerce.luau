local market = game:GetService("MarketplaceService")
local studio = game:GetService("RunService"):IsStudio()
return function(G)
	local C, R = G.C, G.R
	function G.rights(u)
		local pass = {}
		if not studio then
			for name, id in C.passes do
				if id > 0 then
					local ok, owns = pcall(market.UserOwnsGamePassAsync, market, u.player.UserId, id)
					pass[name] = ok and owns == true
				end
			end
		end
		if not G.ready(u) then
			return
		end
		u.pass = pass
		if pass.Trail and not u.p.cosmetics.trail then
			u.p.cosmetics.trail = true
			u.p.settings.trail = true
		end
		u.player:SetAttribute("VIP", pass.VIP == true)
		local slots = G.M.petSlots(pass.VIP,pass.ExtraPets)
		for _, id in R.order(u.p) do
			local pet = u.p.pets[id]
			if pet.equipped then
				slots -= 1
				if slots < 0 then
					pet.equipped = false
				end
			end
		end
		if u.mine and not G.access(u, u.mine.kind) and not u.mine.perm[u.key] then
			G.leave(u)
		end
		G.touch(u)
        if not studio then
            local ok, policy = pcall(function() return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(u.player) end)
            u.allowPaidRandom=ok and policy and policy.ArePaidRandomItemsRestricted==false
            u.changed=true
        end
    end
    market.PromptGamePassPurchaseFinished:Connect(function(player, _, paid)
		local u = G.users[tostring(player.UserId)]
		if paid and u then
			G.rights(u)
		end
	end)
	local pending = Enum.ProductPurchaseDecision.NotProcessedYet
	market.ProcessReceipt = function(info)
		local u = G.users[tostring(info.PlayerId)]
		if studio or not G.ready(u) or next(u.p.reservations) or u.player.UserId ~= info.PlayerId or u.busy or u.saving or u.critical then
			return pending
		end
		local product
		for name, id in C.products do
			if id > 0 and id == info.ProductId then
				product = name
			end
		end
		if not product or product == "ServerBoost" then
			return pending
		end
		u.critical = true
		local before = R.copy(u.p)
		if not R.receipt(u.p, product, info.PurchaseId, G.id()) then
			u.critical = false
			return pending
		end
		G.touch(u)
		local ok = G.save(u, false)
		if not ok then
			u.p = before
			warn("MC.ReceiptPending")
		end
		u.critical = false
		if ok then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return pending
	end
	function G.actions.activate(u)
		local p = u.p
		local now = os.time()
		if u.pass.VIP or p.credits.Speed < 1 or p.speedUntil > now + 2700 then
			return "Denied"
		end
		p.credits.Speed -= 1
		p.speedUntil = math.max(p.speedUntil, now) + 900
		return "OK"
	end
end
