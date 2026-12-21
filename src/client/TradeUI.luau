return function(U)
	local T, d = U.T, U.d
	U.pages.Trade = function()
		U.header(T("Intercambios", "Trading"))
		if not U.C.flags.trade then
			local r = U.strip(158, "deep")
			U.art(r, "Lock", U.width / 2 - 5, 49, 81)
			U.label(
				r,
				U.width - 24,
				53,
				7,
				92,
				T("Intercambios desactivados en este servidor", "Trading is disabled on this server"),
				20
			)
			U.btn(T("Volver al grupo", "Return to party"), function()
				U.open("Party")
			end)
			return
		end
		local t = d.trade
		if d.reserved or t and t.pending then
			U.text(T("Operación pendiente. Artículos reservados.", "Pending. Items reserved."))
			return
		end
		if not t then
			for k, v in d.people do
				if k ~= tostring(game.Players.LocalPlayer.UserId) then
					U.btn(v.name, function()
						U.send("invite", k, "trade")
					end)
				end
			end
			U.btn(T("Actualizar", "Refresh"), function()
				U.open("Trade")
			end)
			return
		end
		local localKey = tostring(game.Players.LocalPlayer.UserId)
		local names = { coins=T("Monedas","Coins"), gems=T("Gemas","Gems"), tickets=T("Fichas","Tickets"), speed=T("Cargas ×2","Speed charges") }
		local function describe(o)
			if not o then return T("Sin oferta","No offer") end
			if o.pet then return U.petName(o.pet) end
			if o.kind=="ore" then return U.C.ores[o.id].name.." ×"..U.fmt(o.amount) end
			if names[o.kind] then return U.fmt(o.amount).." "..names[o.kind] end
			if o.kind=="style" then
				for _,item in U.C.styles do if item[1]==o.id then return T(item[2],item[3]) end end
			end
			return (o.kind=="pick" and T("Pico ","Pick ") or T("Mochila ","Bag "))..U.C[o.kind.."s"][tonumber(o.id)][1]
		end
		local row = U.row(90)
		local w = (U.width - 27) / 2
		for i,k in {localKey,t.partner} do
			local panel = U.tile(row,w,82,(i-1)*(w+16)+5,4,i==1 and "sky" or "lilac")
			local check = t.final[k] and "✓✓ " or t.yes[k] and "✓ " or ""
			U.label(panel,w-8,30,4,0,check..(i==1 and T("Entregas","You give") or (d.people[k] and d.people[k].name or k)),18)
			U.label(panel,w-12,47,6,30,describe(t.offers[k]),18)
		end
		local ready = t.review and t.review<=d.now
		local token = (t.id or "test").."-"..t.version
		local accept = U.pair(t.review and T("Confirmar","Confirm") or T("Aceptar","Accept"),function()
			U.send("trade", t.review and "confirm" or "accept", token)
		end, T("Cancelar","Cancel"),function() U.send("trade","cancel",token) end,"lime","red")
		if t.review and not ready then
			task.spawn(function()
				while accept.Parent and os.time()<t.review do
					accept.Caption.Text = T("Revisa • ","Review • ")..(t.review-os.time()).." s"
					task.wait(.25)
				end
				if accept.Parent then accept.Caption.Text = T("Confirmar","Confirm") end
			end)
		end
		local tabs = {}
		for i,name in {T("Mascotas","Pets"),T("Saldo","Wallet"),T("Equipo","Gear"),T("Minerales","Ores")} do
			table.insert(tabs,{name,function() U.tradeTab=i U.render(false) end,"sky",nil,(U.tradeTab or 1)==i})
		end
		U.chips(tabs,36)
		U.fixedRows = 3
		local function offer(selector)
			return function() U.send("trade","offer",token,selector) end
		end
		local function amountRow(name, balance, prefix)
			local r=U.row(50)
			local width=math.floor(U.width*.45)
			U.label(r,width-8,44,4,3,name.." • "..U.fmt(balance),16)
			local amount=U.box(r,"TextBox",U.width-width-118,40,width,4,"193454","1",17)
			amount.ClearTextOnFocus=true
			amount.TextColor3=Color3.new(1,1,1)
			U.button(r,100,40,U.width-107,4,T("Ofrecer","Offer"),function()
				local n=tonumber(amount.Text)
				if not n or n%1~=0 or n<1 or n>balance then
					U.feedback(T("Cantidad no válida","Invalid amount"))
					return
				end
				offer(prefix.."."..string.format("%.0f",n))()
			end,"amber",17)
		end
		if U.tradeTab==2 then
			for _,k in {"coins","tickets","gems","speed"} do
				amountRow(names[k],k=="speed" and d.credits.Speed or d[k],k)
			end
		elseif U.tradeTab==3 then
			for _,k in {"pick","bag"} do
				for id in d[k.."s"] do
					if id~="1" and tonumber(id)~=d[k] then
						U.btn(describe({kind=k,id=id}),offer(k.."."..id))
					end
				end
			end
			for _,style in U.C.styles do
				if d.cosmetics[style[1]] and d.outfit~=style[1] then U.btn(T(style[2],style[3]),offer("style."..style[1])) end
			end
			U.text(T("Desequipa primero. Se conserva el equipo inicial.","Unequip first. Starter gear stays with you."))
		elseif U.tradeTab==4 then
			for id,n in d.ore do amountRow(U.C.ores[id].name,n,"ore."..id) end
			if not next(d.ore) then U.text(T("Sin minerales","No ore")) end
		else
			local ids={}
			for id,p in d.pets do
				if not p.locked and not p.equipped and not p.reserved then table.insert(ids,id) end
			end
			table.sort(ids)
			if #ids==0 then U.text(T("Desbloquea y desequipa una mascota.","Unlock and unequip a pet.")) end
			for i=1,#ids,2 do
				local id,other=ids[i],ids[i+1]
				if other then U.pair(U.petName(d.pets[id]),offer("pet."..id),U.petName(d.pets[other]),offer("pet."..other))
				else U.btn(U.petName(d.pets[id]),offer("pet."..id)) end
			end
		end
	end
end
