return function(U: any)
	local C, d, T, F = U.C, U.d, U.T, U.fmt
	local me = game.Players.LocalPlayer
	local key = tostring(me.UserId)
	local open, send, ask = U.open, U.send, U.confirm
	local text, btn, pair, title = U.text, U.btn, U.pair, U.header
	local gold = "FFB848"
	local green = "57E5C3"
	local red = "AC4458"
	local function on(b)
		return if b then "✓" else "—"
	end
	local function page(k)
		return function()
			open(k)
		end
	end
	local function name(k)
		return d.people[k] and d.people[k].name or k
	end
	local P = U.pages
	local function portrait(parent, id, x, y, size)
		if tonumber(id) and tonumber(id) > 0 then
			local photo = U.box(parent, "ImageLabel", size, size, x, y)
			photo.Image = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150"
		else
			U.art(parent, "Party", x + size / 2, y + size / 2, size)
		end
	end
	function P.Party()
		local team = d.team
		title(T("Grupo", "Party") .. "   " .. (team and #team.order or 0) .. "/4")
		for id, x in d.invites do
			local r = U.strip(67, "lilac")
			U.art(r, "Party", 40, 32, 63)
			U.label(r, U.width - 95, 61, 73, 3, x.name .. "  •  " .. (({
				party = T("Grupo", "Party"),
				visit = T("Mina", "Mine"),
				travel = T("Viaje", "Travel"),
				trade = T("Intercambio", "Trade"),
			})[x.kind] or x.kind) .. "  •  " .. math.max(0, x.expires - d.now) .. " s", 20)
			pair(
				T("Aceptar", "Accept"),
				function()
					ask(
						x.name
							.. " • "
							.. x.kind
							.. (d.mine and (x.kind == "visit" or x.kind == "travel") and T(" • Sube en el ascensor para aceptar", " • Return by lift to accept") or ""),
						"reply",
						id,
						"yes"
					)
				end,
				T("Rechazar", "Decline"),
				function()
					send("reply", id, "no")
				end,
				"lime",
				"red"
			)
		end
		if d.own then
			btn(T("Permisos e invitaciones de mina", "Mine access & invitations"), page("Access"), green)
		end
		if not team then
			btn(T("Crear grupo", "Create party"), function()
				send("team", "create")
			end, gold)
		else
			for _, k in team.order do
				local r = U.strip(73, team.lead == k and "amber" or "sky")
				portrait(r, k, 6, 0, 70)
				U.label(
					r,
					U.width - 108,
					65,
					84,
					3,
					(team.lead == k and T("★ Líder   ", "★ Leader   ") or "") .. name(k),
					22
				)
				if team.lead == key and k ~= key then
					pair(
						T("Líder", "Leader"),
						function()
							send("team", "lead", k)
						end,
						T("Expulsar", "Kick"),
						function()
							send("team", "kick", k)
						end,
						"amber",
						"red"
					)
					if d.mine then
						btn(T("Solicitar viaje a ", "Request travel • ") .. name(k), function()
							send("invite", k, "travel")
						end)
					end
				end
			end
			if team.lead == key then
				for k in d.people do
					if not table.find(team.order, k) then
						btn("+ " .. name(k), function()
							send("invite", k, "party")
						end)
					end
				end
				btn(T("Disolver", "Disband"), function()
					send("team", "disband")
				end, red)
			end
			btn(T("Salir del grupo", "Leave party"), function()
				send("team", "leave")
			end, red)
		end
		btn(T("Ir a minas", "Open mines"), page("Map"), gold)
		if C.flags.trade then
			btn(T("Intercambios", "Trading"), page("Trade"))
		else
			btn(T("Intercambios • Estado", "Trading • Status"), page("Trade"))
		end
		text(
			T(
				"Solo el grupo puede picar. Los invitados miran. Pica a menos de 25 studs del grupo para ganar un bonus.",
				"Only the party can mine. Guests watch. Mine within 25 studs for a bonus."
			),
			64
		)
		btn(T("Actualizar", "Refresh"), page("Party"))
	end
	local icons = {coins="coin", gems="gem", tickets="ticket"}
	local function prize(item)
		local unit = ({coins=T("monedas", "coins"), gems=T("gemas", "gems"), tickets=T("fichas", "tickets")})[item[1]]
		return "+" .. F(item[2]) .. " " .. unit
	end
	function P.Calendar()
		local state = d.login
		title(T("Racha diaria", "Daily streak") .. "   " .. state.index .. "/7")
		local today = C.calendar[state.index]
		if not state.claimed then
			btn(T("Reclamar  ", "Claim  ") .. prize(today[1]), function()
				send("login", "free", state.day)
			end, "lime")
		elseif d.pass.VIP and not state.bonus then
			btn(T("Reclamar VIP  ", "Claim VIP  ") .. prize(today[2]), function()
				send("login", "vip", state.day)
			end, "amber")
		else
			text(T("✓ Premios de hoy recogidos", "✓ Today's rewards claimed"), 32, green)
		end
		text(T("Reclama cada día antes de las 00:00 UTC. Si faltas un día o completas el séptimo, vuelves al día 1.",
			"Claim before 00:00 UTC daily. Miss a day or finish day seven and the cycle restarts."), 42)
		local card = U.grid(4, 133)
		for index, items in C.calendar do
			local past = index < state.index
			local current = index == state.index
			local done = past or current and state.claimed
			local vipDone = current and state.bonus
			card(T("Día ", "Day ") .. index .. (done and "  ✓" or ""), prize(items[1]),
				"VIP " .. (vipDone and "✓ " or "") .. "+" .. F(items[2][2]), icons[items[2][1]],
				current and "amber" or past and "mint" or index == 7 and "pink" or "lilac",
				function(panel,h)
					U.art(panel, icons[items[1][1]], panel.Size.X.Offset/2, h/2, h, -8)
				end, nil, current)
		end
		text(T("VIP recibe un segundo premio al día. No avanza la racha dos veces.",
			"VIP grants a second reward each day. The streak advances once."), 40, gold)
		btn(T("Misiones", "Quests"), page("Goals"), "sky")
	end
	local function quests(weekly)
		title(weekly and T("Contratos semanales", "Weekly quests") or T("Misiones", "Quests"))
		local options = { { T("Diarias", "Daily"), page("Goals"), "sky", "Goals", not weekly } }
		if C.flags.weekly then
			table.insert(options, { T("Semanales", "Weekly"), page("Weekly"), "lilac", "ticket", weekly })
		end
		table.insert(options, { T("Colección", "Index"), page("Index"), "pink", "Pets" })
		U.chips(options)
		local ready = not d.login.claimed or (d.pass.VIP and not d.login.bonus)
		local daily = btn(T("Racha diaria  •  Día ", "Daily streak  •  Day ") .. d.login.index .. "/7" ..
			(ready and T("     ¡Reclamar!", "     Claim!") or "   ✓"), page("Calendar"), ready and "amber" or "mint")
		U.art(daily, "Calendar", 25, 23, 45, -7)
		local wide = U.width>=720
		local cards = wide and U.row(164)
		U.fixedRows=2
		for i, t in
			{
				T("Extraer bloques", "Break blocks"),
				T("Vender unidades", "Sell units"),
				weekly and T("Incubar huevos", "Hatch eggs") or T("Derrotar al jefe", "Beat a boss"),
			}
		do
			local goal = (weekly and d.weeklyGoals or d.dailyGoals)[i]
			local n = math.min(goal, (weekly and d.weekly or d.daily)[i])
			local claimed = (weekly and d.weekClaims or d.claims)[tostring(i)]
			local color=claimed and "mint" or ({"sky","lime","lilac"})[i]
			if cards then
				local w=math.floor((U.width-36)/3)
				local card=U.tile(cards,w,156,(i-1)*(w+12)+5,4,color)
				U.art(card,({"pick","coin",weekly and "Egg" or "Goals"})[i],30,42,45,-8)
				U.label(card,w-58,36,51,3,t,18)
				local x=(w+42)/2
				U.art(card,"gem",x-55,55,26,-6)
				U.label(card,42,24,x-42,42,"+"..(weekly and 35 or 10),17,"FFF993")
				U.art(card,"ticket",x+17,55,27,0)
				U.label(card,36,24,x+29,42,"+"..(weekly and 3 or i),17,"FFF993")
				local meter=U.meter(card,w-22,23,11,77)
				meter(n,goal)
				if not claimed and n>=goal then
					U.button(card,w-24,37,12,108,T("Reclamar","Claim"),function()
						send(weekly and "weekly" or "claim",i)
					end,"lime",18)
				else
					U.label(card,w-16,38,8,107,claimed and T("✓ Listo","✓ Done") or T("En curso","In progress"),18)
				end
				continue
			end
			local row = U.strip(89,color)
			U.art(row, ({ "pick", "coin", weekly and "Egg" or "Goals" })[i], 40, 43, 65, -7)
			local w = U.width - 214
			U.label(row, w, 29, 79, 1, t, 20)
			local cx = 79 + w / 2
			U.art(row, "gem", cx - 54, 40, 26, -6)
			U.label(row, 45, 24, cx - 41, 27, "+" .. (weekly and 35 or 10), 18, "FFF993")
			U.art(row, "ticket", cx + 20, 40, 27, 0)
			U.label(row, 37, 24, cx + 33, 27, "+" .. (weekly and 3 or i), 18, "FFF993")
			local meter = U.meter(row, w, 24, 79, 53)
			meter(n, goal)
			if not claimed and n >= goal then
				U.button(row, 110, 47, U.width - 129, 20, T("Reclamar", "Claim"), function()
					send(weekly and "weekly" or "claim", i)
				end, "lime", 18)
			else
				U.label(
					row,
					110,
					74,
					U.width - 129,
					7,
					claimed and T("✓ Listo", "✓ Done") or T("En curso", "In progress"),
					18
				)
			end
		end
		pair(T("Renacer", "Rebirth"), page("Rebirth"), T("Talentos", "Talents"), page("Talent"), "pink", "amber")
		if weekly then
			text(T("Reinicio el lunes a las 00:00 UTC", "Resets Monday at 00:00 UTC"))
			btn(T("Aspectos", "Styles"), page("Style"))
		else
			local event = C.flags.community and ("   •   " .. T("Fiesta ", "Festival ")
				.. (d.festival>d.now and d.festival-d.now.." s" or d.rocks%250 .. "/250")) or ""
			text(
				T("Primera venta ", "First sale ")
					.. on(d.ach.sell)
					.. "  •  "
					.. T("Fusión ", "Fusion ")
					.. on(d.ach.fuse)
					.. "  •  "
					.. T("Nueva mina ", "New mine ")
					.. on(d.ach.mine) .. event, 31
			)
			local goal = require(U.rs.Shared.Math).nextTicket(d.blocks)
			local reward = U.strip(56, "lilac")
			U.art(reward, "ticket", 35, 27, 55, -8)
			local update = U.meter(reward, U.width - 96, 29, 66, 13)
			update(d.blocks, goal, T("Siguiente ficha  ", "Next ticket  ") .. d.blocks .. " / " .. goal)

		end
	end
	function P.Goals()
		quests(false)
	end
	function P.Weekly()
		quests(true)
	end
	function P.Rebirth()
		title(T("Renacimiento", "Rebirth") .. "  " .. d.reb)
		local cost = 100000 * 3 ^ d.reb
		local row = U.row(148)
		local w = (U.width - 104) / 2
		for i, v in
			{
				{ T("Se reinicia", "Resets"), T("Monedas, picos y mochilas", "Coins, picks and bags") },
				{
					T("Conservas", "Keep"),
					T(
						"Minas, récords, talentos, gemas, fichas, mascotas, colección, pases y aspectos",
						"Mines, records, talents, gems, tickets, pets, index, passes and styles"
					),
				},
			}
		do
			local panel = U.tile(row, w, 139, i == 1 and 5 or U.width - w - 5, 4, i == 1 and "amber" or "lime")
			U.label(panel, w - 8, 34, 4, 0, v[1], 22)
			U.label(panel, w - 15, 96, 7, 33, v[2], 18)
		end
		U.art(row, "gem", U.width / 2, 72, 93, -9)
		local r = U.strip(53, "lilac")
		U.label(r, U.width - 20, 48, 5, 0, "+100 ♦  •  +25% ⚡", 25)
		local info = T(
			"Completa la salida final de tu mina más avanzada y vende toda la carga.",
			"Finish your highest mine and sell your entire load."
		)
		text(info, 48)
		if d.reb < C.rebirthLimit then
			pair(T("Renacer • ", "Rebirth • ") .. F(cost) .. " ●", function()
				ask(
					T(
						"Perderás todas las monedas, los picos y las mochilas comprados. ¿Renacer?",
						"Reset all coins, picks and bags?"
					)
						.. "\n"
						.. F(cost)
						.. " ●  →  +100 ♦",
					"rebirth",
					d.reb
				)
			end, T("Cancelar", "Cancel"), page("Goals"), "lime", "red")
		else
			text(T("Límite alcanzado", "Limit reached"))
		end
		btn(T("Talentos", "Talents"), page("Talent"), gold)
	end
	function P.Talent()
		title(T("Talentos", "Talents") .. " • " .. F(d.gems) .. " ♦")
		local choice = U.talent or 1
		local names = { T("Fuerza", "Power"), T("Carga", "Capacity"), T("Tasación", "Value") }
		local icons = { "pick", "bag", "coin" }
		local r = U.strip(220)
		local w = math.floor((U.width - 56) / 3)
		for i, n in names do
			local x = 9 + (i - 1) * (w + 11)
			local locked = i == 3 and d.talents[1] == 0
			local b = U.button(r, w, 116, x, 10, "", function()
				U.talent = i
				open("Talent")
			end, locked and "slate" or i == choice and "amber" or "sky", 18, true)
			U.art(b, locked and "Lock" or icons[i], w / 2, 37, 67, -5)
			U.label(b, w - 4, 46, 2, 65, n .. "\n+" .. 5 * d.talents[i] .. "%", 19)
			for level = 1, #C.talents do
				local y = 133 + (level - 1) * 15
				U.tile(r, w - 22, 9, x + 11, y, d.talents[i] >= level and "lime" or "dark")
			end
		end
		local v = d.talents[choice]
		local cost = C.talents[v + 1]
		if choice == 3 and d.talents[1] == 0 then
			text(T("Tasación requiere Fuerza 1", "Value requires Power 1"))
		elseif cost then
			local msg = names[choice] .. "  " .. v .. "/" .. #C.talents .. "    +5%  •  " .. cost .. " ♦"
			btn(msg, function()
				ask(msg, "talent", choice)
			end, green)
		else
			text(T("Nivel máximo", "Max level"))
		end
		pair(T("Renacimiento", "Rebirth"), page("Rebirth"), T("Misiones", "Quests"), page("Goals"), "pink", "amber")
	end
	function P.Gallery()
		title(T("Galería", "Gallery"))
		btn(T("Compartir mi récord e índice", "Share depth and index") .. "   " .. on(d.settings.display), function()
			send("setting", "display")
		end)
		for _, v in d.people do
			if v.display then
				text(
					v.name
						.. "   •   "
						.. v.display.depth
						.. " m    ♥ "
						.. v.display.count
						.. "/"
						.. U.C.collectionSize
				)
			end
		end
	end
	function P.Settings()
		title(T("Ajustes", "Settings"))
		if not d.memory then
			btn(
				d.localSave and T("Guardar ahora • Este PC", "Save now • This PC")
					or T("Guardar ahora • Roblox", "Save now • Roblox"),
				function()
					send("save")
				end,
				green
			)
		else
			text(T("Perfil temporal • Solo para esta sesión", "Temporary profile • Session only"), 34)
		end
		for _, entry in
			{
				{ "lang", "Español / English" },
				{ "volume", T("Volumen", "Volume") },
				{ "reduce", T("Reducir efectos", "Reduce effects") },
				{ "invite", T("Invitaciones", "Invitations") },
			}
		do
			local k = entry[1]
			local value = d.settings[k]
			local r = U.strip(68, "ice")
			local icon = ({ lang = "Globe", volume = "Pulse", reduce = "Style", invite = "Party" })[k]
			U.art(r, icon, 36, 32, 54, -7)
			U.label(r, U.width - 215, 59, 68, 2, entry[2], 21)
			local caption = if type(value) == "boolean"
				then (value and T("Sí", "Yes") or "No")
				elseif k == "volume" then math.floor(value * 100 / 3 + 0.5) .. "%"
				else value == "es" and "Español" or "English"
			U.button(r, 116, 43, U.width - 140, 10, caption, function()
				send("setting", k)
			end, if k == "lang" then "lilac" elseif value == false or value == 0 then "red" else "lime")
			if k == "volume" then
				local meter = U.meter(r, U.width - 225, 9, 71, 51)
				meter(value, 3, "")
			end
		end
		btn(T("Guía de juego", "How to play"), page("Help"), green)
	end
	function P.Help()
		title(T("Primeros pasos", "First steps"))
		for i, t in
			{
				T("Entra en Minas y elige Piedra.", "Open Mines and choose Stone."),
				T("Apunta y mantén clic, RT o el botón Minar.", "Aim and hold click, RT or Mine."),
				T("Sigue las vías hasta el ascensor. Sube y vende en el puesto de venta.", "Follow the rails to the lift. Sell at the ore stand."),
				T(
					"Abre huevos con fichas. Tus mascotas generan monedas mientras juegas.",
					"Use tickets for eggs. Pets earn coins while online."
				),
				T("En el ascensor pulsa E, X o toca. Meta de ", "At the lift press E, X or tap. Goal of ")
					.. C.goal
					.. T(" bloques.", " blocks."),
				T(
					"Invita desde Grupo. Usa R1 o Tab para abrir el menú.",
					"Invite from Party. Use R1 or Tab for the menu."
				),
			}
		do
			local r = U.strip(67, i % 2 == 1 and "sky" or "blue")
			U.art(r, ({ "Map", "pick", "coin", "Egg", "Lift", "Party" })[i], 38, 32, 56)
			U.label(r, U.width - 94, 58, 74, 2, i .. "  •  " .. t, 19)
		end
		btn(T("Expediciones", "Expeditions"), page("Map"), gold)
	end
end
