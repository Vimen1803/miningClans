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
		local row = U.row(224)
		local w = (U.width - 27) / 2
		for i, k in { localKey, t.partner } do
			local panel = U.tile(row, w, 216, (i - 1) * (w + 16) + 5, 4, i == 1 and "sky" or "lilac")
			local o = t.offers[k]
			U.label(
				panel,
				w - 8,
				34,
				4,
				0,
				(t.final[k] and "✓✓ " or t.yes[k] and "✓ " or "")
					.. (i == 1 and T("Tu oferta", "Your offer") or d.people[k] and d.people[k].name or k),
				19
			)
			if o and o.pet then
				local v = U.preview(panel, o.pet, 100)
				v.Position = UDim2.fromOffset(w / 2, 80)
				U.label(panel, w - 10, 44, 5, 129, U.petName(o.pet), 16)
				U.label(panel, w - 10, 36, 5, 174, o.id, 13)
			else
				U.art(panel, "Pets", w / 2, 98, 90)
				U.label(panel, w - 12, 54, 6, 150, T("Sin oferta", "No offer"), 17)
			end
		end
		U.text(T("Cada cambio reinicia ambas confirmaciones.", "Changes reset both confirmations."))
		if t.review then
			U.btn(T("Confirmar tras 5 segundos", "Confirm after 5 seconds"), function()
				U.send("trade", "confirm", t.version)
			end, "FFB848")
		else
			U.btn(T("Aceptar oferta", "Accept offer") .. " v" .. t.version, function()
				U.send("trade", "accept", t.version)
			end, "lime")
		end
		U.btn(T("Cancelar", "Cancel"), function()
			U.send("trade", "cancel", t.version)
		end, "red")
		for id, p in d.pets do
			if not p.locked and not p.equipped and not p.reserved then
				U.btn(U.petName(p) .. "\n" .. id, function()
					U.send("trade", "offer", t.version, id)
				end, nil, 65)
			end
		end
	end
end
