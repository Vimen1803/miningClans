local market = game:GetService("MarketplaceService")
local studio = game:GetService("RunService"):IsStudio()
return function(U)
	local C, d, T, F = U.C, U.d, U.T, U.fmt
	local me = game.Players.LocalPlayer
	local mathLib = require(U.rs.Shared.Math)
	local key = tostring(me.UserId)
	local open, send, ask = U.open, U.send, U.confirm
	local text, btn, pair, title = U.text, U.btn, U.pair, U.header
	local gold = "FFB848"
	local green = "57E5C3"
	local red = "AC4458"
	local function count(t)
		local n = 0
		for _ in t do
			n += 1
		end
		return n
	end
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
	local function power(p)
		return C.eggs[p.e][p.s][3] * 2 ^ (p.v - 1)
	end
	local function petName(p)
		return C.eggs[p.e][p.s][1] .. " • " .. C.variants[p.v] .. "  ⚡" .. F(power(p))
	end
	local P = {}
	U.pages = P
	U.selected = {}
	local errors = {
		EarnedOnly = { "Este huevo requiere fichas ganadas en misiones.", "This egg requires earned tickets from quests." },
		Facing = { "Mira hacia el bloque para picar.", "Face the block to mine." },
		Saved = { "Partida guardada y verificada", "Save verified" },
		SavePending = { "Guardado pendiente. Espera al reintento.", "Save pending. Wait for retry." },
		Temporary = { "Perfil temporal", "Temporary profile" },
		Range = { "Acércate a la veta", "Move closer to the ore" },
		Pending = { "Reserva pendiente. Se intentará de nuevo.", "Reservation pending. Retrying." },
		FullBag = { "Mochila llena. Vuelve y vende.", "Bag full. Return and sell." },
		Near = { "Acércate al puesto de venta.", "Move closer to the ore stand." },
		LiftNear = { "Ve al ascensor al final de las vías.", "Move to the lift by the tracks." },
		Denied = { "Comprueba acceso y requisitos.", "Check access and requirements." },
		Own = { "Cierra primero tu otra mina.", "Close your other mine first." },
		Wait = { "Espera un momento.", "Please wait." },
		Full = { "Sin plazas. Revisa el cupo o espera.", "Full. Check capacity or wait." },
		Goal = { "Completa el objetivo y participa en la planta.", "Meet the goal and contribute on this floor." },
		Funds = { "Saldo insuficiente.", "Insufficient funds." },
		SellFirst = { "Vende primero la carga.", "Sell your load first." },
		Tickets = { "Faltan fichas. Consulta Misiones.", "Need tickets. See Goals." },
		Invalid = { "Revisa selección, equipo y bloqueos.", "Check selection, equipped items and locks." },
		Declined = { "Invitación rechazada", "Invitation declined" },
		Expired = { "Invitación caducada", "Invite expired" },
		Closed = { "Mina cerrada", "Mine closed" },
		Idle = { "Mina vacía. Se cerrará en 30 s.", "Empty mine closes in 30 s." },
		Reward = { "Recompensa de jefe guardada", "Boss reward saved" },
		Complete = { "¡Profundidad máxima!", "Maximum depth!" },
		Atlas = { "¡Mapa completo! +10 gemas", "Map complete! +10 gems" },
		Entered = { "Recursos compartidos • Tu carga se conserva", "Shared ore • You keep your load" },
		Empty = { "No hay mineral", "No ore" },
		Limit = { "Límite alcanzado", "Limit reached" },
		Failed = { "Error. Reintenta.", "Error. Retry." },
		Owned = { "Ya adquirido", "Already owned" },
	}
	function U.message(code, a, b, c)
		if code == "Reward" and a then
			return T("¡Huevo roto! +", "Egg cracked! +") .. a .. T(" fichas  +", " tickets  +") .. b .. T(" gemas  +", " gems  +") .. c .. T(" mineral", " ore")
		end
		if code == "Sold" then
			return F(b) .. T(" ud. • Base ", " units • Base ") .. F(c) .. "  →  +" .. F(a) .. " ●"
		end
		if code == "OK" or code == "Hatched" or code == "Fused" then
			return nil
		end
		local t = errors[code]
		return if t then T(t[1], t[2]) else tostring(code)
	end
	function P.Menu()
		title(T("Menú", "Menu"))
		local card = U.grid(4, 145)
		for _, v in
			{
				{ "Map", "Minas", "Mines", "sky" },
				{ "Shop", "Tienda", "Shop", "lime" },
				{ "Pets", "Mascotas", "Pets", "pink" },
				{ "Inventory", "Mochila", "Bag", "coral" },
				{ "Party", "Grupo", "Party", "lilac" },
				{ "Goals", "Misiones", "Quests", "amber" },
				{ "Calendar", "Racha", "Streak", "pink" },
				{ "Settings", "Ajustes", "Settings", "ice" },
				{ "Help", "Ayuda", "Help", "mint" },
				{ "Rebirth", "Renacer", "Rebirth", "pink" },
				{ "Style", "Aspectos", "Styles", "blue" },
				{ "Egg", "Huevos", "Eggs", "coral" },
				{ "Index", "Colección", "Index", "amber" },
			}
		do
			card(T(v[2], v[3]), "", T("Abrir", "Open"), nil, v[4], function(p, h)
				U.art(p, v[1] == "Index" and "Pets" or v[1], p.Size.X.Offset / 2, h / 2, h + 6, -7)
			end, page(v[1]))
		end
	end
	function P.Confirm()
		title(T("Confirmar", "Confirm"))
		local panel = U.strip(154)
		local icon = ({
			manage = "Lock",
			buy = "coin",
			style = "Style",
			talent = "gem",
			rebirth = "Rebirth",
			fuse = "Pets",
			reply = "Party",
			join = "Map",
			create = "Map",
		})[U.operation] or "Help"
		U.art(panel, icon, 55, 76, 88, -7)
		U.label(panel, U.width - 129, 140, 106, 5, U.question, 21)
		pair(T("Confirmar", "Confirm"), U.approve, T("Cancelar", "Cancel"), page(U.back), "lime", "red")
	end
	local hues = { "ice", "lilac", "coral", "sky" }
	function P.Explore()
		title(T("Miradores del valle", "Valley lookouts"))
		if d.mine then
			text(T("Vuelve a la plaza por el ascensor.", "Take the lift to the plaza."))
			return
		end
		text(T("Puedes mirar desde la terraza. Para entrar necesitas permiso.", "Watch from the terrace. Entry requires access."))
		local card = U.grid(4, 145)
		for i = 1, C.slots do
			local plot = d.plots[tostring(i)]
			local kind = plot and plot.kind
			card("#" .. i .. "  " .. (plot and plot.name or T("Libre", "Empty")),
				kind and C.mines[kind][1] .. " · " .. plot.count or T("Mirador", "Lookout"),
				T("Ir a pie", "Walk"), nil, kind and hues[kind] or "ice", function(p, h)
					U.art(p, kind and "Gate" .. kind or "Globe", p.Size.X.Offset / 2, h / 2, h)
				end, function()
					open(nil)
					U.walkToPlot(i)
				end)
		end
		btn(T("Solicitar acceso", "Visit mines"), page("Join"), "mint")
	end
	function P.Map()
		title(T("Mis minas", "My mines") .. "  " .. d.slots .. "/" .. C.slots)
		if d.mine then
			text(T("Para cambiar de mina, vuelve a la plaza en el ascensor.", "Use the lift to return to the plaza before switching mines."))
			if d.own then btn(T("Administrar mi mina", "Manage my mine"), page("Access"), "amber") end
			return
		end
		if d.own then
			pair(T("Reanudar", "Resume") .. " • " .. C.mines[d.own.kind][1], function()
				send("join", d.own.id)
			end, T("Administrar", "Manage"), page("Access"), "lime", "amber")
		end
		local gate = U.grid(4, 151)
		for i, m in C.mines do
			local k = tostring(i)
			local unlocked = d.unlocked[k] or i == 4 and d.pass.VIP
			gate(
				m[1],
				T("Récord  ", "Best  ") .. F(d.records[k]) .. " m",
				unlocked and T("Entrar", "Enter") or F(m[2]),
				if unlocked then nil else "coin",
				hues[i],
				function(panel, h)
					U.art(panel, "Gate" .. i, panel.Size.X.Offset / 2, h / 2, h + 6)
					if not unlocked then
						U.art(panel, "Lock", panel.Size.X.Offset - 28, h - 18, 38, 8)
					end
				end,
				function()
					U.kind = i
					open("Portal")
				end
			)
		end
		U.chips({
			{
				T("Mi mina", "My mine"),
				function()
					if d.own then
						open("Access")
					else
						U.kind = 1
						open("Portal")
					end
				end,
				"amber",
				"Map",
			},
			{ T("Valle", "Valley"), page("Explore"), "mint", "Globe" },
			{ T("Visitar minas", "Visit mines"), page("Join"), "lilac", "Party" },
		})
		text(
			T(
				"Al cerrar se regeneran los bloques. Conservas la carga y los récords.",
				"Closing resets blocks. Keep your ore and records."
			),
			44
		)
	end
	function P.Portal()
		local i = U.kind
		local m = C.mines[i]
		local k = tostring(i)
		title("◈  " .. m[1] .. "   •   " .. (d.records[k] or 0) .. " m")
		local r = U.strip(138, hues[i])
		U.art(r, "Gate" .. i, 70, 68, 124)
		U.label(
			r,
			U.width - 159,
			116,
			140,
			8,
			table.concat(m[8], " • ") .. "\n" .. m[5] .. " • " .. F(m[6]) .. " HP",
			20
		)
		if not d.unlocked[k] and not (i == 4 and d.pass.VIP) then
			btn(T("Desbloquear para siempre", "Unlock permanently") .. " • " .. F(m[2]) .. " ●", function()
				ask(m[1] .. " • −" .. F(m[2]) .. " ●", "buy", "mine", i)
			end, gold)
		end
		if d.unlocked[k] or i == 4 and d.pass.VIP then
			if d.own and d.own.kind ~= i then
				btn(T("Gestiona tu mina abierta", "Manage open mine"), page("Access"))
			else
				btn(d.own and T("Reanudar", "Resume") or T("Iniciar mi mina", "Start my mine"), function()
					local op = d.own and "join" or "create"
					local id = d.own and d.own.id or i
					if d.mine then
						ask(T("¿Cambiar de mina?", "Switch mines?"), op, id)
					else
						send(op, id)
					end
				end, green)
			end
		end
		pair(T("Unirme", "Join"), page("Join"), T("Volver", "Back"), page("Map"))
	end
	function P.Join()
		title(T("Explorar minas", "Explore mines"))
		text(T("Solo tu grupo puede picar. Los invitados pueden observar.", "Only the owner’s party can mine. Guests may watch."))
		local filters = {}
		for i, label in { T("Todas", "All"), T("Públicas", "Public"), T("Amigos", "Friends") } do
			table.insert(filters, {
				label,
				function()
					U.visit = i
					open("Join")
				end,
				"sky",
				nil,
				(U.visit or 1) == i,
			})
		end
		U.chips(filters)
		local n = 0
		for id, v in d.list do
			if
				(U.visit or 1) == 1
				or U.visit == 2 and v.policy == "Public"
				or U.visit == 3 and v.policy == "Friends"
			then
				n += 1
				local r = U.strip(88, hues[v.kind])
				U.art(r, "Gate" .. v.kind, 40, 44, 72)
				U.label(
					r,
					U.width - 211,
					78,
					79,
					4,
					C.mines[v.kind][1]
						.. " • "
						.. v.name
						.. "\n"
						.. v.depth
						.. " m • "
						.. v.count
						.. "/"
						.. (4 + C.guests)
						.. " • "
						.. (
							v.policy == "Friends" and T("Amigos", "Friends")
							or v.policy == "Public" and T("Pública", "Public")
							or T("Privada", "Private")
						),
					18
				)
				local label = v.worker and T("Unirme", "Join") or v.viewer and T("Visitar", "Visit") or T("Mirador","Lookout")
				U.button(r, 108, 49, U.width - 127, 19, label, function()
					if v.worker or v.viewer then
						ask(label .. " • " .. v.name, "join", id)
					elseif v.slot and not d.mine then
						open(nil)
						U.walkToPlot(v.slot)
					end
				end, v.worker and "lime" or "amber")
			end
		end
		if n == 0 then
			text(T("Sin minas en esta categoría. Prueba otro filtro.", "No mines here. Try another filter."), 87)
		end
		pair(T("Actualizar", "Refresh"), function()
			U.rs.Action:FireServer("sync", game:GetService("HttpService"):GenerateGUID(false))
			open("Join")
		end, T("Volver", "Back"), page("Map"))
	end
	function P.Access()
		local s = d.own
		title(T("Mi expedición", "My expedition"))
		if not s then
			btn(T("Minas", "Mines"), page("Map"))
			return
		end
		local r = U.strip(93, hues[s.kind])
		U.art(r, "Gate" .. s.kind, 52, 47, 91)
		U.label(
			r,
			U.width - 122,
			83,
			103,
			4,
			C.mines[s.kind][1]
				.. "  •  "
				.. s.count
				.. "/"
				.. (4 + C.guests)
				.. "\n"
				.. T("Visibilidad en Explorar", "Visibility in Explore"),
			21
		)
		local choices = {}
		for i, mode in { "Private", "Friends", "Public" } do
			local label = T(({ "Privada", "Amigos", "Pública" })[i], mode)
			table.insert(choices, {
				(s.policy == mode and "✓ " or "") .. label,
				function()
					ask(
						label
							.. T(
								" • Solo el grupo y los invitados pueden entrar.",
								" • Only the party and invited visitors may enter."
							),
						"manage",
						s.id,
						mode
					)
				end,
				({ "coral", "pink", "lime" })[i],
				({ "Lock", "Party", "Globe" })[i],
				s.policy == mode,
			})
		end
		U.chips(choices, 63)
		if d.mine then
			btn(T("Grupo", "Party"), page("Party"), "lilac")
		else
			pair(T("Entrar", "Enter"), function()
				ask(T("¿Ir a tu mina?", "Go to your mine?"), "join", s.id)
			end, T("Grupo", "Party"), page("Party"), "lime", "lilac")
		end
		text(T("Invitar a mirar o retirar acceso • Solo el grupo puede picar", "Invite to watch or revoke access • Only the party can mine"), 30)
		for k in d.people do
			if k ~= key then
				if s.perm[k] or s.members[k] then
					btn("− " .. name(k), function()
						send("manage", s.id, "revoke", k)
					end, red)
				else
					btn("+ " .. name(k), function()
						send("invite", k, "visit")
					end)
				end
			end
		end
		if d.mine and d.mine.id == s.id then return end
		btn(T("Cerrar mina", "Close mine"), function()
			ask(
				T(
					"Se devolverá a todos al hub. Se conserva la carga.",
					"All miners return to the hub with their load."
				),
				"manage",
				s.id,
				"close"
			)
		end, red)
	end
	function P.Lift()
		local s = d.mine
		title(T("Ascensor de estratos", "Layer lift"))
		if not s then
			btn(T("Expediciones", "Expeditions"), page("Map"))
			return
		end
		local m = C.mines[s.kind]
		local r = U.strip(69)
		U.label(
			r,
			U.width - 20,
			29,
			5,
			0,
			T("Salida al final de las vías • Mapa ", "Exit by the tracks • Map ") .. s.atlas .. "/" .. #m[8],
			18
		)
		local meter = U.meter(r, U.width - 40, 25, 15, 32)
		meter(math.min(s.progress, C.goal), C.goal)
		btn(T("Volver a la plaza", "Return to plaza"), function()
			send("lift", s.id, "plaza")
		end, "amber")
		local card = U.grid(4, 143)
		for i, ore in m[8] do
			local travel = i <= s.max and i ~= s.level
			local action = travel and function() send("lift", s.id, tostring(i)) end or nil
			card(T("Piso ", "Floor ") .. i, ore,
				travel and T("Viajar", "Travel") or i == s.level and T("Actual", "Current") or T("Cerrado", "Locked"),
				nil, i == s.level and "amber" or travel and "lime" or "ice", function(panel, h)
					if i > s.max then U.art(panel, "Lock", panel.Size.X.Offset / 2, h / 2, h)
					else U.portrait(panel, { ore = C.ores[s.kind .. "_" .. i .. "_1"].tint }, h) end
				end, action)
		end
		local last = s.level == #m[8]
		if s.spectator then
			text(T("Visita • Puedes ver los pisos abiertos.", "Visitor • Explore unlocked floors."))
		elseif last and d.finished[tostring(s.kind)] then
			text(T("¡Mina completada!", "Mine complete!"), 36, gold)
		elseif s.progress >= C.goal and s.contributed then
			btn(last and T("Completar la mina", "Complete mine") or T("Bajar al siguiente piso", "Descend one floor"),
				function() send("lift", s.id, "next") end, "lime")
		else
			text(T("Romped " .. C.goal .. " bloques en esta planta. Participa en al menos uno.",
				"Break " .. C.goal .. " blocks on this floor. Help break at least one."))
		end
		text(
			m[5]
				.. " • "
				.. (s.boss and T("Planta ", "Floor ") .. s.boss or "~" .. math.ceil(s.timer / 60) .. " min")
				.. "\n"
				.. T("Daño mínimo ", "Damage threshold ")
				.. F(math.min(m[6] * 0.01, 5000 * s.kind))
				.. " HP",
			58
		)
		text(
			T(
				"Mineral según daño • Con el 1% ganas " .. (C.bossTickets*s.kind) .. " fichas y " .. (C.bossGems*s.kind) .. " gemas",
				"Ore by damage • Deal 1% for " .. (C.bossTickets*s.kind) .. " tickets and " .. (C.bossGems*s.kind) .. " gems"
			)
		)
	end
	local grid = U.grid
	local function contents()
		local keys = {}
		for k in d.ore do
			table.insert(keys, k)
		end
		table.sort(keys, function(a, b)
			return C.ores[a].price > C.ores[b].price
		end)
		local card = grid()
		for _, id in keys do
			local q, ore = d.ore[id], C.ores[id]
			card(
				ore.name,
				"× " .. F(q) .. "   •   " .. F(ore.price) .. T(" c/u", " each"),
				F(q * ore.price),
				"coin",
				id == "rose" and "pink" or ({ "ice", "lilac", "coral", "sky" })[tonumber(id:sub(1, 1))],
				function(panel, h)
					U.portrait(panel, { ore = ore.tint }, h)
				end
			)
		end
		if d.mail > 0 then
			text(T("Recuperación incluida  +", "Recovery included  +") .. F(d.mail), 32)
		end
	end
	function P.Inventory()
		title(T("Mochila", "Bag") .. "   •   " .. F(d.load) .. " / " .. F(d.cap))
		local panel = U.strip(76)
		local meter = U.meter(panel, U.width - 45, 25, 17, 11)
		meter(d.load, d.cap)
		U.label(
			panel,
			U.width - 20,
			29,
			4,
			39,
			T("Valor al vender  •  ", "Sale value  •  ") .. F(d.quote) .. " ●",
			20,
			"FFEF68"
		)
		local tool, bag = pair(
			C.picks[d.pick][1],
			function()
				U.tab = "pick"
				open("Shop")
			end,
			C.bags[d.bag][1],
			function()
				U.tab = "bag"
				open("Shop")
			end,
			"amber",
			"sky"
		)
		U.art(tool, "pick", 24, 22, 40, -9)
		U.art(bag, "bag", 24, 22, 39, 7)
		local pet, index = pair(
			T("Mascotas", "Pets"),
			page("Pets"),
			T("★  Colección", "★  Collection"),
			page("Index"),
			"pink",
			"lilac"
		)
		U.art(pet, "Pets", 24, 22, 41, -7)
		U.art(index, "Goals", 24, 22, 41, 7)
		for _, b in { tool, bag, pet, index } do
			b.Caption.Position = UDim2.fromOffset(48, 2)
			b.Caption.Size = UDim2.new(1, -53, 1, -6)
		end
		if d.load + d.mail == 0 then
			text(T("Mochila vacía • Pica una veta para empezar", "Empty bag • Mine a vein to begin"))
		elseif d.mine then
			text(
				T(
					"Solo puedes vender en el puesto de venta de la plaza.",
					"Sell only at the ore stand in the plaza."
				)
			)
			text(T("Sigue las vías hasta el ascensor.", "Follow the tracks to the lift."), 36, gold)
		else
			U.paint(
				btn(T("Caminar al puesto de minerales", "Walk to the ore stand"), function()
					open(nil)
					U.walkToSale()
				end),
				"amber"
			)
		end
		contents()
	end
	function P.Sell()
		title(T("Puesto de minerales", "Ore stand") .. "   •   " .. F(d.load + d.mail))
		if d.mine then
			text(T("Sube primero a la plaza", "Return to the plaza first"))
			return
		end
		if d.load + d.mail == 0 then
			text(T("Mochila vacía", "Empty bag"))
			pair(
				T("Volver a Minas", "Back to Mines"),
				page("Map"),
				T("Incubadora", "Hatchery"),
				page("Egg"),
				"amber",
				"pink"
			)
			return
		end
		local panel = U.strip(149)
		U.art(panel, "coin", 60, 72, 92, -8)
		U.label(
			panel,
			U.width - 132,
			129,
			111,
			8,
			F(d.load + d.mail)
				.. T(" unidades", " units")
				.. "\n"
				.. T("Recibirás ", "You get ")
				.. F(d.quote)
				.. " ●",
			24,
			"FFEC6D"
		)
		pair(T("Vender todo", "Sell all"), function()
			send("sell")
		end, T("Cancelar", "Cancel"), page(nil), "lime", "red")
		contents()
	end
	local function tabs(active)
		local items = {}
		for i, k in { "pick", "bag", "Style", "Premium" } do
			table.insert(items, {
				({ T("Picos", "Picks"), T("Mochilas", "Bags"), T("Aspectos", "Styles"), "Robux" })[i],
				function()
					if i < 3 then
						U.tab = k
						open("Shop")
					else
						open(k)
					end
				end,
				({ "coral", "sky", "pink", "lime" })[i],
				k,
				k == active,
			})
		end
		U.chips(items)
		U.fixedRows = 1
	end
	function P.Shop()
		local k = U.tab or "pick"
		title(T("Tienda", "Shop"))
		U.updateBalance = function()
			U.setTitle(T("Tienda", "Shop") .. "    •    " .. F(d.coins) .. "  " .. T("monedas", "coins"))
		end
		U.updateBalance()
		tabs(k)
		local card = grid(7, 138)
		for i, item in (k == "pick" and C.picks or C.bags) do
			local owned = d[k .. "s"][tostring(i)]
			local stats = if k == "pick"
				then U.rate(mathLib.pickDps(item,d.talents[1],d.reb,d.pass.VIP,d.speedUntil>d.now,C.maxRate)) .. T(" daño/s", " DPS")
				else F(item[3]) .. T(" unidades", " units")
			local equipped = d[k] == i
			local color = ({ "amber", "ice", "amber", "lilac", "coral", "sky", "pink" })[i]
			card(
				item[1],
				stats,
				equipped and "✓ " .. T("En uso", "In use") or owned and T("Equipar", "Equip") or F(item[2]),
				if owned then nil else "coin",
				color,
				function(panel, h)
					local tint = ({"B66A3B","CFEBF5","FFCB29","C17BFF","FF542D","38DFFF","9A55EB"})[i]
					U.art(panel,k,panel.Size.X.Offset/2,h/2,h-3,-7,tint)
				end,
				function()
					if owned then
						send("equip", k, i)
					else
						ask(
							item[1] .. "  •  " .. stats .. "\n−" .. F(item[2]) .. T(" monedas", " coins"),
							"buy",
							k,
							i
						)
					end
				end,
				equipped
			)
		end
	end
	local offers = {}
	if not studio then
		task.spawn(function()
			for _, catalog in { C.passes, C.products } do
				for n, id in catalog do
					if id > 0 and n ~= "ServerBoost" then
						local pass = catalog == C.passes
						local ok, info = pcall(
							market.GetProductInfoAsync,
							market,
							id,
							if pass then Enum.InfoType.GamePass else Enum.InfoType.Product
						)
						if ok and info.IsForSale and info.PriceInRobux then
							offers[n] = { id = id, pass = pass, price = info.PriceInRobux }
							if U.page == "Premium" then U.render(true) end
						end
					end
				end
			end
		end)
	end
	local function prompt(v)
		if studio or not v or not v.id or v.id <= 0 then
			return
		end
		if v.pass then
			market:PromptGamePassPurchase(me, v.id)
		else
			market:PromptProductPurchase(me, v.id)
		end
	end
	local function packGrid()
		local sorted = {}
		for id, amount in C.coinPacks do
			if offers[id] or studio then
				table.insert(sorted, { id, amount })
			end
		end
		table.sort(sorted, function(a, b)
			return a[2] < b[2]
		end)
		if studio then
			text(T("Vista previa de Studio • Pagos desactivados", "Studio preview • Payments disabled"), 30, gold)
		elseif #sorted == 0 then
			text(T("Sin recargas disponibles", "No coin packs available"))
		end
		local card = grid(5)
		for i, pack in sorted do
			local v = offers[pack[1]]
			local amount = pack[2]
			local enabled = v and not studio and d.coins + amount <= C.maxBalance
			local fn
			if enabled then
				fn = function()
					prompt(v)
				end
			end
			card(
				F(amount),
				T("Monedas", "Coins"),
				enabled and v.price .. " R$" or T("Inactivo", "Unavailable"),
				nil,
				({ "amber", "sky", "lilac", "coral", "lime" })[i],
				function(panel, h)
					local x = panel.Size.X.Offset / 2
					for j = 1, i - 1 do
						U.art(
							panel,
							"coin",
							x + (-1) ^ j * h * (j > 2 and 0.35 or 0.24),
							h * (j > 2 and 0.66 or 0.33),
							h * 0.63,
							(-1) ^ j * 14
						)
					end
					U.art(panel, "coin", x, h * 0.54, h * 0.91, -12)
				end,
				fn
			)
		end
	end
	function P.Premium()
		title(T("Tienda  •  Robux", "Shop  •  Robux"))
		tabs("Premium")
		if U.shortfall then
			local label = text("", 38, gold)
			U.updateBalance = function()
				local key = U.currency or "coins"
				local missing = math.max(0, U.shortfall - d[key])
				local unit = ({coins=T("monedas", "coins"), tickets=T("fichas", "tickets"), gems=T("gemas", "gems")})[key]
				label.Text = missing > 0 and T("Te faltan ", "You need ") .. F(missing) .. " " .. unit or T("¡Saldo suficiente!", "Enough funds!")
			end
			U.updateBalance()
			pair(T("Volver", "Back"), page(U.returnPage or "Shop"), T("Ganar jugando", "Earn by playing"), page("Goals"), "ice", "mint")
		end
		local categories = {}
		for i, name in {T("Saldo","Funds"), T("Mascotas","Pets"), T("Pases","Passes")} do
			table.insert(categories, {name, function()
				U.premiumTab = i
				U.render(false)
			end, ({"amber","pink","lime"})[i], nil, (U.premiumTab or 1) == i})
		end
		U.chips(categories, 37)
		U.fixedRows = U.shortfall and 4 or 2
		if U.premiumTab == 2 then
			text(T("Mascota garantizada • Sin sorteo", "Guaranteed pet • No random draw"), 32, gold)
			local petCard = grid(4)
			for i, name in {"PetLumi","PetDragon","PetPhoenix","PetTitan"} do
				local pairId = C.directPets[name]
				local pet = {e=pairId[1], s=pairId[2], v=1}
				local entry = C.eggs[pet.e][pet.s]
				local offer = offers[name]
				local credit = (d.credits[name] or 0)>0
				local full = count(d.pets)>=50
				local label = if full then T("Sin espacio","Full") elseif credit then T("Recoger","Collect")
					elseif offer then offer.price.." R$" else T("Inactivo","Unavailable")
				petCard(entry[1], "+"..U.rate(mathLib.petRate(entry[3],1,false)*(d.pass.VIP and 2 or 1)/60).."/s",
					label,nil,({"pink","lilac","coral","sky"})[i],
					function(panel,h) U.portrait(panel,pet,h) end,
					not full and (credit or offer) and function()
						if credit then send("redeem",name) else prompt(offer) end
					end or nil)
			end
			return
		end
		if U.premiumTab == 3 then
		local vip = offers.VIP
		if vip or studio or d.pass.VIP then
			local panel = U.strip(111, "amber")
			U.art(panel, "VIP", 55, 53, 92, -7)
			U.label(
				panel,
				U.width - 138,
				50,
				110,
				1,
				T("VIP • Pico ×2 • Ingresos ×2 • 4 mascotas\n2 premios diarios • Cósmica • Aspecto dorado", "VIP • Mining ×2 • Pet income ×2 • 4 pets\n2 daily rewards • Cosmic • Gold skin"),
				22
			)
			if vip and not d.pass.VIP then
				U.button(panel, U.width - 142, 43, 112, 55, vip.price .. " R$", function()
					prompt(vip)
				end, "lime")
			else
				U.label(
					panel,
					U.width - 138,
					43,
					110,
					55,
					d.pass.VIP and T("✓ Adquirido", "✓ Owned")
						or T("Vista previa • Inactivo", "Preview • Inactive"),
					19
				)
			end
		end
		else
			local resources = {
				{"coins", "coin", T("Monedas","Coins"), C.coinPacks, "amber"},
				{"gems","gem",T("Gemas","Gems"),C.gemPacks,"lilac"},
				{"tickets","ticket",T("Fichas","Tickets"),C.ticketPacks,"mint"},
			}
			local choices, selected = {}, resources[1]
			for _,r in resources do
				local active = (U.currency or "coins")==r[1]
				if active then selected=r end
				table.insert(choices,{r[3],function()
					U.currency=r[1]
					U.shortfall=nil
					U.render(false)
				end,r[5],r[2],active})
			end
			U.chips(choices,40)
			U.fixedRows+=1
			if selected[1]=="coins" then
				packGrid()
			else
				local currency={selected[4],selected[2],selected[3]}
				local currencyCard=grid(3)
            local entries={}
            for id,n in currency[1] do table.insert(entries,{id,n}) end
            table.sort(entries,function(a,b) return a[2]<b[2] end)
            local card=currencyCard
            for _,e in entries do
                local v=offers[e[1]]
                local action=v and not studio and function() prompt(v) end or nil
                card(F(e[2]),currency[3],v and v.price.." R$" or T("Inactivo","Inactive"),nil,"amber",function(p,h)
                    U.art(p,currency[2],p.Size.X.Offset/2,h/2,h)
                end,action)
            end
        end
		return
		end
		local card = grid()
		for _, entry in
			{

				{ "PetCrown", T("Corona solar", "Sun crown"), T("Mascotas", "Pets"), "VIP", "amber" },
				{ "PetWings", T("Alas de hielo", "Frost wings"), T("Mascotas", "Pets"), "Pets", "ice" },
				{ "AutoBest", T("Mejor equipo", "Best team"), T("Al abrir y fusionar", "On hatch & fuse"), "Style", "lime" },
				{ "Party", T("Grupo", "Party"), "+25%", "Party", "mint" },
				{ "Capacity", T("Capacidad", "Capacity"), "×2", "bag", "sky" },
				{ "ExtraPets", T("Mascotas", "Pets"), "+3", "Pets", "pink" },
				{ "Speed", T("Velocidad", "Speed"), "×2 • 15 min", "pick", "coral" },
				{ "Trail", T("Estela", "Trail"), T("Permanente", "Permanent"), "Style", "lilac" },
			}
		do
			local k = entry[1]
			local v = offers[k]
			if (v or studio or d.pass[k]) and not (k == "Speed" and d.pass.VIP) then
				local owned = d.pass[k] or k == "Trail" and d.cosmetics.trail
				local fn
				if not owned and v then
					fn = function()
						prompt(v)
					end
				end
				card(
					entry[2],
					entry[3],
					owned and "✓" or v and v.price .. " R$" or T("Inactivo", "Inactive"),
					nil,
					entry[5],
					function(panel, h)
						U.art(panel, entry[4], panel.Size.X.Offset / 2, h / 2, h, -7)
					end,
					fn,
					owned
				)
			end
		end
		if d.credits.Speed > 0 and not d.pass.VIP then
			btn(T("Activar velocidad", "Activate speed") .. " ×2 • 15 min (" .. d.credits.Speed .. ")", function()
				send("activate")
			end)
		end
		if d.speedUntil > d.now then
			text("×2 • " .. (d.speedUntil - d.now) .. " s • " .. os.date("!%H:%M UTC", d.speedUntil))
		end
	end
	function P.Style()
		title(T("Aspectos", "Styles") .. " • " .. F(d.gems) .. " ♦")
		tabs("Style")
		if C.flags.styles then
			text(
				T("Colores del pico y la mochila. Solo cambian la apariencia.", "Pick and bag colors. Appearance only."),
				39
			)
			local card = grid()
			for i, v in C.styles do
				local id, name = v[1], T(v[2], v[3])
				local owned = d.cosmetics[id]
				local using = d.outfit == id
				card(
					name,
					T("Pico y mochila", "Pick and bag"),
					using and "✓" or owned and T("Equipar", "Equip") or F(v[4]),
					if owned then nil else "gem",
					({ "amber", "sky", "lilac", "coral" })[i],
					function(panel, h)
						U.art(panel,"pick",panel.Size.X.Offset/2,h/2,h-3,-7,v[5])
						U.box(panel, "Frame", 18, 18, 8, h - 21, v[6])
					end,
					function()
						if owned then
							send("style", id)
						else
							ask(
								name .. "  •  −" .. v[4] .. " ♦\n" .. T("Comprar y equipar", "Buy and equip"),
								"style",
								id
							)
						end
					end,
					using
				)
			end
			btn(T("Restaurar colores de equipo", "Use equipment colors"), function()
				send("style", "base")
			end)
		end
		text(C.picks[d.pick][1] .. "  •  " .. C.bags[d.bag][1])
		if d.pass.VIP then
			btn("VIP " .. on(d.settings.skin), function()
				send("setting", "skin")
			end)
		end
		for _, option in {
			{"PetCrown", T("Corona solar", "Sun crown")},
			{"PetWings", T("Alas de hielo", "Frost wings")},
			{"AutoBest", T("Equipar mejores al abrir o fusionar", "Equip best on hatch or fusion")},
		} do
			local k = option[1]
			if d.pass[k] then
				btn(option[2] .. "  " .. on(d.settings[k]), function() send("setting", k) end, "mint")
			end
		end
		if d.cosmetics.trail then
			btn("Trail " .. on(d.settings.trail), function()
				send("setting", "trail")
			end)
		end
		btn(T("Galería", "Gallery"), page("Gallery"))
	end
	function P.Egg()
		title(T("Incubadora  •  Fichas ", "Hatchery  •  Tickets ") .. d.tickets)
		local card = grid(3)
		for _, i in { 1, 5, 2, 3, 4 } do
			local e = C.eggs[i]
			local mine = C.eggMines[i]
			local label = if i == 5 then T("Cuarzo rosa", "Rose quartz") else C.mines[mine][1]
			local desc = if not d.unlocked[tostring(mine)]
				then T("Sin acceso", "Locked")
				elseif i == 5 then "Lumi • 100%"
				else T("Ver probabilidades", "See odds")
			card(
				label,
				desc,
				tostring(e[1]) .. (e[1] == 1 and T(" ficha", " ticket") or T(" fichas", " tickets")),
				"ticket",
				({ "amber", "lilac", "coral", "sky", "pink" })[i],
				function(panel, h)
					local egg = U.portrait(panel, { egg = i }, h)
					if i == 5 then
						egg.Position = UDim2.fromScale(0.26, 0.5)
						U.portrait(panel, { e = 5, s = 2, v = 1 }, h * 0.87).Position = UDim2.fromScale(0.73, 0.5)
					end
				end,
				function()
					U.egg = i
					open("Odds")
				end
			)
		end
	end
	function P.Odds()
		local i = U.egg
		local e = C.eggs[i]
		local mine = C.eggMines[i]
		title(i == 5 and T("Cuarzo rosa", "Rose quartz") or C.mines[mine][1])
		local hero = U.strip(100, "lilac")
		local egg = U.preview(hero, { egg = i }, 100)
		egg.Position = UDim2.fromOffset(60, 49)
		U.label(
			hero,
			U.width - 127,
			94,
			105,
			1,
			T("Posibles mascotas", "Possible pets")
				.. "\n"
				.. F(d.tickets)
				.. T(" fichas disponibles", " tickets available"),
			21
		)
		local card = grid(4, 142)
		for j = 2, #e do
			local pet = e[j]
			card(
				pet[1],
				T("Poder ", "Power ") .. F(pet[3]),
				pet[2] .. "%",
				nil,
				({ "sky", "lime", "amber", "pink" })[j - 1],
				function(p, h)
					U.portrait(p, { e = i, s = j, v = 1 }, h + 4)
				end
			)
		end
		if #e > 2 and not d.allowPaidRandom then
			text(T("Solo fichas ganadas en el juego • ", "Earned tickets only • ") .. F(d.tickets - d.paidTickets), 35, gold)
		end
		if d.unlocked[tostring(mine)] then
			pair(T("Abrir • ", "Hatch • ") .. e[1] .. T(" fichas", " tickets"), function()
				send("hatch", i)
			end, T("Cancelar", "Cancel"), page("Egg"), "lime", "red")
		else
			pair(T("Desbloquear mina", "Unlock mine"), function()
				U.kind = mine
				open("Portal")
			end, T("Volver", "Back"), page("Egg"))
		end
	end
	local function income(p)
		return "+" .. U.rate(mathLib.petRate(C.eggs[p.e][p.s][3], p.v, p.equipped) * (d.pass.VIP and 2 or 1) / 60) .. T(" monedas/s", " coins/s")
	end
	function P.Reveal()
		local p = d.pets[U.pet]
		local effect = U.reveal
		U.reveal = nil
		title(U.fused and T("¡Fusión completada!", "Fusion complete!") or T("¡Nuevo compañero!", "New companion!"))
		if p then
			local panel = U.row(214)
			local icon = U.preview(panel, p, 184)
			local line = text(petName(p) .. "   •   " .. income(p), 44, green)
			if effect and not d.settings.reduce then
				line.Visible = false
				U.revealPet(panel, icon, p, U.fused, function() line.Visible = true end)
			end
			if U.fused then
				text(T("Una mascota genera lo que antes generaban cuatro.", "One pet now earns as much as four of the previous tier."), 32, gold)
			end
		end
		pair(T("Ver mascotas", "See pets"), page("Pets"), T("Continuar", "Continue"), page(nil), "lime", "amber")
	end
	function P.Pets()
		local n = 0
		for _, v in d.pets do
			if v.equipped then
				n += 1
			end
		end
		title(
			T("Mascotas", "Pets")
				.. "  "
				.. count(d.pets)
				.. "/50   •   "
				.. n
				.. "/"
				.. (3 + (d.pass.VIP and 1 or 0) + (d.pass.ExtraPets and 3 or 0))
		)
		text(
			T("Ingresos automáticos  +", "Passive income  +")
				.. U.rate(d.petRate)
				.. T(" monedas/s  •  Equipadas ×3", " coins/s  •  Equipped ×3"),
			32,
			"FFF69C"
		)
		local wide=U.width>=740
		local commands={
			{
				T("Equipar mejor", "Equip best"),
				function()
					send("pet", "best")
				end,
				"lime",
				"Goals",
			},
			{
				T("Quitar todas", "Unequip all"),
				function()
					send("pet", "none")
				end,
				"red",
			},
			{ T("Fusión", "Fuse"), page("Fuse"), "lilac", "gem" },
		}
		local links={
			{ T("Incubadora", "Hatchery"), page("Egg"), "pink", "Egg" },
			{
				T("Colección", "Index") .. "  " .. count(d.collection) .. "/" .. C.collectionSize,
				page("Index"),
				"amber",
				"Pets",
			},
		}
		if wide then
			for _,link in links do table.insert(commands,link) end
			U.chips(commands,42)
		else
			U.chips(commands,39)
			U.chips(links,39)
		end
		U.chips({
			{
				T("En uso", "Equipped") .. " " .. on(U.filter),
				function()
					U.filter = not U.filter
					open("Pets")
				end,
				"sky",
				nil,
				U.filter,
			},
			{
				U.recent and T("Recientes", "Latest") or T("Poder", "Power"),
				function()
					U.recent = not U.recent
					open("Pets")
				end,
				"sky",
			},
			{
				T("Bloqueadas", "Locked") .. " " .. on(U.locked),
				function()
					U.locked = not U.locked
					open("Pets")
				end,
				"sky",
				nil,
				U.locked,
			},
		}, 37)
		local search = U.box(U.row(40), "TextBox", U.width - 5, 40, 1, 0, "193454", U.query or "", 16)
		search.PlaceholderText = T("Buscar por nombre", "Search by name")
		search.PlaceholderColor3 = Color3.fromHex("B9EBFF")
		search.ClearTextOnFocus = false
		search.FocusLost:Connect(function()
			if U.page == "Pets" and search.Parent and U.query ~= search.Text then
				U.query = search.Text
				task.defer(U.render, true)
			end
		end)
		local keys = {}
		for k, p in d.pets do
			if
				(not U.filter or p.equipped)
				and (not U.locked or p.locked)
				and string.find(string.lower(petName(p)), string.lower(U.query or ""), 1, true)
			then
				table.insert(keys, k)
			end
		end
		table.sort(keys, function(a, b)
			local x = U.recent and d.pets[a].date or power(d.pets[a])
			local y = U.recent and d.pets[b].date or power(d.pets[b])
			return if x == y then a < b else x > y
		end)
		if #keys == 0 then
			text(T("Sin resultados • Visita la incubadora", "No matches • Visit the hatchery"))
		end
		U.fixedRows = wide and 4 or 5
		local card = grid(8, 136)
		for _, k in keys do
			local p = d.pets[k]
			card(
				C.eggs[p.e][p.s][1],
				C.variants[p.v] .. " • " .. F(power(p)) .. " ⚡",
				income(p),
				nil,
				p.e == 5 and "pink" or ({ "sky", "amber", "pink", "lilac" })[p.v],
				function(panel, h)
					U.portrait(panel, p, h + 6)
					if p.equipped then
						U.label(panel, 34, 32, 1, 1, "✓", 25, "9AFF45")
					end
					if p.locked then
						U.art(panel, "Lock", panel.Size.X.Offset - 21, 17, 30)
					end
				end,
				function()
					U.pet = k
					open("Detail")
				end,
				p.equipped
			)
		end
	end
	function P.Detail()
		local p = d.pets[U.pet]
		title(T("Detalle", "Details"))
		if p then
			local hero = U.strip(122, p.e == 5 and "pink" or "lilac")
			U.preview(hero, p, 122)
			text(petName(p), 43, gold)
			text(income(p) .. T(" mientras juegas", " while online"), 28, green)
			text(U.pet, 26)
			btn(p.equipped and T("Quitar", "Unequip") or T("Equipar", "Equip"), function()
				send("pet", "toggle", U.pet)
			end, green)
			btn(p.locked and T("Desbloquear", "Unlock") or T("Bloquear", "Lock"), function()
				send("pet", "lock", U.pet)
			end)
		end
		btn(T("Volver", "Back"), page("Pets"))
	end
	function P.Index()
		title(T("Colección", "Collection") .. "  " .. count(d.collection) .. "/" .. C.collectionSize)
		local options = {}
		local variant = U.variant or 1
		for v, n in C.variants do
			table.insert(options, {
				n,
				function()
					U.variant = v
					open("Index")
				end,
				({ "sky", "amber", "pink", "lilac" })[v],
				nil,
				variant == v,
			})
		end
		U.chips(options)
		local card = grid(4, 141)
		for i, e in C.eggs do
			for j = 2, #e do
				local p = { e = i, s = j, v = variant }
				local found = d.collection[i .. "-" .. j .. "-" .. variant]
				card(
					found and e[j][1] or "???",
					i == 5 and "Lumi" or C.mines[i][1],
					found and "✓  " .. F(power(p)) .. " ⚡" or T("Sin descubrir", "Undiscovered"),
					nil,
					found and ({ "sky", "amber", "pink", "lilac" })[variant] or "slate",
					function(panel, h)
						if found then
							U.portrait(panel, p, h + 6)
						else
							U.art(panel, "Lock", panel.Size.X.Offset / 2, h / 2, h * 0.85)
						end
					end
				)
			end
		end
		btn(T("Mascotas", "Pets"), page("Pets"))
	end
	function P.Fuse()
		for i = #U.selected, 1, -1 do
			local p = d.pets[U.selected[i]]
			if not p or p.equipped or p.locked or p.reserved then
				table.remove(U.selected, i)
			end
		end
		local first = d.pets[U.selected[1]]
		title(T("Fusión", "Fusion") .. "   " .. #U.selected .. "/3")
		local row = U.row(109)
		local w = (U.width - 36) / 4
		for i = 1, 4 do
			local slot = U.tile(row, w - 9, 100, (i - 1) * w + (i == 4 and 36 or 5), 4, i == 4 and "amber" or "lilac")
			local p = if i < 4 then d.pets[U.selected[i]] else first and { e = first.e, s = first.s, v = first.v + 1 }
			if p then
				U.portrait(slot, p, math.min(w - 9, 100))
			else
				U.label(slot, w - 9, 92, 0, 1, i == 4 and "?" or "+", 33)
			end
		end
		U.label(row, 39, 92, 3 * w - 5, 4, "➜", 27, "FFEF38")
		if first then
			local rate = mathLib.petRate(C.eggs[first.e][first.s][3], first.v, false) * (d.pass.VIP and 2 or 1) / 60
			text(T("Ingresos de las tres juntas", "Combined income") .. "   " .. U.rate(rate*3) .. "/s   →   " .. U.rate(rate*4) .. "/s   (+33%)", 37, green)
			local msg = C.variants[first.v + 1]
				.. "  ⚡"
				.. F(power(first) * 2)
				.. "   •   −"
				.. F(C.fusion[first.v])
				.. " ●"
			if #U.selected == 3 then
				btn(T("Fusionar • ", "Fuse • ") .. msg, function()
					ask(
						T("Consumir los tres ejemplares → ", "Consume all three → ") .. msg,
						"fuse",
						table.unpack(U.selected)
					)
				end, green)
			else
				text(msg)
			end
		end
		pair(T("Limpiar selección", "Clear selection"), function()
			U.selected = {}
			open("Fuse")
		end, T("Volver", "Back"), page("Pets"), "red", "sky")
		text(T("Tres iguales sin equipar ni bloquear. La nueva produce un 33 % más que las tres juntas.",
			"Three identical, unequipped and unlocked pets. The result earns 33% more than the three combined."))
		local groups = {}
		for id, p in d.pets do
			if not p.locked and not p.equipped and not p.reserved and p.v < 4 then
				local key = p.e .. "-" .. p.s .. "-" .. p.v
				groups[key] = groups[key] or {}
				table.insert(groups[key], id)
			end
		end
		local best, value = nil, 0
		for _, ids in groups do
			local candidate = d.pets[ids[1]]
			local rate = mathLib.petRate(C.eggs[candidate.e][candidate.s][3], candidate.v, false)
			if #ids >= 3 and rate > value then best, value = ids, rate end
		end
		if best and #U.selected == 0 then
			btn(T("Seleccionar tres iguales", "Select three matching pets"), function()
				U.selected = {best[1], best[2], best[3]}
				U.render(true)
			end, "amber")
		elseif not best then
			btn(T("Ir a la incubadora", "Visit hatchery"), page("Egg"), "pink")
		end
		local card = grid(4, 133)
		for k, p in d.pets do
			if
				not p.locked
				and not p.equipped
				and not p.reserved
				and p.v < 4
				and (not first or p.e == first.e and p.s == first.s and p.v == first.v)
			then
				local i = table.find(U.selected, k)
				card(
					C.eggs[p.e][p.s][1],
					C.variants[p.v] .. " • " .. F(power(p)),
					i and "✓" or T("Elegir", "Select"),
					nil,
					i and "mint" or "sky",
					function(panel, h)
						U.portrait(panel, p, h)
					end,
					function()
						if i then
							table.remove(U.selected, i)
						elseif #U.selected < 3 then
							table.insert(U.selected, k)
						end
						U.render(true)
					end,
					i
				)
			end
		end
	end
	U.petName = petName
end
