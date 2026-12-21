local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local C = require(RS.Shared.Config)
local M = require(RS.Shared.Math)
local R = require(script.Parent.Rules)(C, M)
local G = { C = C, M = M, R = R, users = {}, sessions = {}, actions = {}, rocks = 0, festival = 0 }
function G.id()
	return Http:GenerateGUID(false)
end
function G.fire(u, ...)
	if u and u.player.Parent then
		RS.Update:FireClient(u.player, ...)
	end
end
function G.notify(u, ...)
	G.fire(u, "notice", ...)
end

for _, name in
	{ "Profiles", "World", "Sessions", "Mining", "Social", "Rewards", "Progress", "Commerce", "Trading", "Extras" }
do
	require(script.Parent[name])(G)
end
local function snapshot(u)
	local p, s = u.p, u.mine
	local own = G.owned[u.key]
	local quote, load, mail = R.quote(p, 1)
	local d = {
		memory = u.memory,
		login = R.loginState(p),
		localSave = u.localSave,
		dirty = u.rev ~= u.saved,
		failed = u.failed,
		saving = u.saving,
		cap = R.cap(p, u.pass),
		petRate = R.petRate(p,u.pass.VIP)/60,
 paidTickets = u.p.paidTickets,
 allowPaidRandom = u.allowPaidRandom==true,
		load = load,
		quote = quote,
		mail = mail,
		pass = u.pass,
		people = {},
		list = {},
 plots = {},
		invites = {},
		rocks = G.rocks,
		festival = G.festival,
		now = os.time(),
		slots = R.count(G.sessions),
	}
	for _, key in
		{
			"coins",
			"tickets",
			"gems",
			"reb",
			"bag",
			"pick",
			"bags",
			"picks",
			"pets",
			"collection",
			"unlocked",
			"stations",
			"records",
			"finished",
			"settings",
			"talents",
			"ach",
			"claims",
			"daily",
			"weekly",
			"weekClaims",
			"week",
			"weeklyGoals",
			"dailyGoals",
			"outfit",
			"blocks",
			"credits",
			"cosmetics",
			"speedUntil",
			"ore",
		}
	do
		d[key] = p[key]
	end
	for k, v in G.users do
		local display = nil
		if C.flags.gallery and v.p.settings.display then
			local deepest = 0
			for _, n in v.p.records do
				deepest = math.max(deepest, n)
			end
			display = { depth = deepest, count = R.count(v.p.collection) }
		end
		d.people[k] = { name = v.player.Name, display = display }
	end
	for id, v in u.pending do
		if v.expires > os.time() then
			d.invites[id] = v
		else
			u.pending[id] = nil
		end
	end
	for id, v in G.sessions do
        -- A public lookout describes the plot only, never the invitation or key.
        if not s and v.state == "Active" then
          d.plots[tostring(v.slot)] = {name=v.ownerName,kind=v.kind,count=R.count(v.members),policy=v.policy}
        end
		local worker = G.canMine(v,u)
		local listed = v.policy == "Public" or (v.policy == "Friends" and u.friends and u.friends[v.owner])
		if not v.grace and (worker or listed or v.perm[u.key]) and v.owner ~= u.key and not v.blocked[u.key] then
			d.list[id] = {
				name = v.ownerName,
				worker = worker,
				viewer = v.perm[u.key] == true,
				slot = v.slot,
				depth = v.rooms[v.max] and v.rooms[v.max].depth or 0,
				kind = v.kind,
				count = R.count(v.members),
				policy = v.policy,
			}
		end
	end
	if own then
		d.own = {
			id = own.id,
			policy = own.policy,
			kind = own.kind,
			perm = own.perm,
			members = {},
			count = R.count(own.members),
		}
		for key in own.members do
			d.own.members[key] = true
		end
	end
	if s then
		local room = s.rooms[u.level]
		d.mine = {
			id = s.id,
			
			level = u.level,
			spectator = not G.canMine(s,u),
			depth = room.depth,
			kind = s.kind,
			max = s.max,
			progress = s.progress[u.level] or 0,
			center = room.center,
			atlas = R.count(s.contrib[u.key] or {}),
			contributed = s.contrib[u.key] and s.contrib[u.key][u.level] == true,
			boss = s.Boss and s.Boss.level,
			bossHP = s.Boss and s.Boss.hp,
			bossMax = s.Boss and s.Boss.max,
			contribution = s.Boss and (s.Boss.damage[u.key] or 0),
			timer = C.bossInterval - s.timer,
			
			
			factor = if os.clock() - u.last < 10 then u.factor or 1 else 1,
			pass = u.partyPass and os.clock() - u.last < 10,
		}
	end
	if G.socialView then
		G.socialView(u, d)
	end
	if G.tradeView then
		G.tradeView(u, d)
	end
	return d
end
local function sync(u, full)
	local d = snapshot(u)
	local delta = {}
	local prior = u.previous or {}
	for k, v in d do
		local stamp = if k == "mine"
			then Http:JSONEncode(v) .. tostring(v.center)
			elseif type(v) == "table" then Http:JSONEncode(v)
			else v
		if full or prior[k] ~= stamp then
			delta[k] = v
		end
		prior[k] = stamp
	end
	for k in prior do
		if d[k] == nil then
			delta[k] = false
			prior[k] = nil
		end
	end
	u.previous = prior
	u.changed = false
	u.version += 1
	G.fire(u, full and "full" or "delta", u.version, delta)
end
-- Visitors can walk through other avatars without blocking the pick or the lift.
local physics = game:GetService("PhysicsService")
local miners = "MiningClansCharacters"
if not physics:IsCollisionGroupRegistered(miners) then physics:RegisterCollisionGroup(miners) end
physics:CollisionGroupSetCollidable(miners, miners, false)
local function add(player)
	local u = G.acquire(player)
	if not u then
		return
	end
	if not player.Parent then
		G.save(u, true)
		return
	end
	G.users[u.key] = u
	u.start = os.time()
	local own = G.owned[u.key]
	if own then
		own.grace = nil
	end
	task.spawn(function()
		u.friends = {}
		for key, other in G.users do
			if other ~= u and other.player.Parent then
				local ok, friend = pcall(player.IsFriendsWithAsync,player,other.player.UserId)
				if ok and friend then
					u.friends[key] = true
					other.friends = other.friends or {}
					other.friends[u.key] = true
				end
			end
		end
	end)
	local function spawnChar(char)
		local function assign(o)
			if o:IsA("BasePart") and o.CollisionGroup=="Default" then o.CollisionGroup=miners end
		end
		char.DescendantAdded:Connect(assign)
		for _, o in char:GetDescendants() do assign(o) end
		if char:WaitForChild("HumanoidRootPart", 10) and G.ready(u) then
			if u.mine then
				G.teleport(u, u.mine.rooms[u.level].center + Vector3.new(0,4,12))
			else
				G.leave(u)
			end
		end
	end
	player.CharacterAdded:Connect(spawnChar)
	if player.Character then
		task.spawn(spawnChar, player.Character)
	end
	if G.rights then
		task.spawn(G.rights, u)
	end
	if G.recover then
		task.spawn(G.recover, u)
	end
	sync(u, true)
end
local function remove(u)
	if not u or u.leaving then
		return
	end
	u.leaving = true
	if u.mine then
		G.leave(u)
	end
	if G.quit then
		G.quit(u)
	end
	if G.cancelTrade then
		G.cancelTrade(u)
	end
	local own = G.owned[u.key]
	if own then
		own.grace = os.time() + C.grace
	end
	while u.saving or u.busy or u.critical do
		task.wait(0.1)
	end
	G.save(u, true)
	G.users[u.key] = nil
end
Players.PlayerRemoving:Connect(function(player)
	remove(G.users[tostring(player.UserId)])
end)
Players.PlayerAdded:Connect(add)
for _, player in Players:GetPlayers() do
	task.spawn(add, player)
end
game:BindToClose(function()
	for _, u in G.users do
		task.spawn(remove, u)
	end
	local stop = os.clock() + 25
	while next(G.users) and os.clock() < stop do
		task.wait(0.15)
	end
end)
local persistent = {
	sell = true,
	buy = true,
	equip = true,
	hatch = true,
	fuse = true,
	rebirth = true,
	talent = true,
	claim = true,
	login = true,
	activate = true,
	redeem = true,
	weekly = true,
	style = true,
	pet = true,
	setting = true,
}
local schema = {
	sync = { 0, 0 },
	create = { 1, 1 },
	join = { 1, 1 },
	manage = { 2, 3 },
	
	lift = { 2, 2 },
	hit = { 3, 3 },
	sell = { 0, 0 },
	team = { 1, 2 },
	invite = { 2, 2 },
	reply = { 2, 2 },
	buy = { 2, 2 },
	equip = { 2, 2 },
	pet = { 1, 2 },
	fuse = { 3, 3 },
	hatch = { 1, 1 },
	talent = { 1, 1 },
	claim = { 1, 1 },
	login = { 2, 2 },
	setting = { 1, 1 },
	rebirth = { 1, 1 },
	activate = { 0, 0 },
	redeem = { 1, 1 },
	weekly = { 1, 1 },
	style = { 1, 1 },
	
	save = { 0, 0 },
	trade = { 2, 3 },
	cancel = { 1, 1 },
}
local refused = 0
local function reject()
	refused += 1
	if refused % 100 == 0 then
		warn("MC.Rejected", refused)
	end
end
RS.Action.OnServerEvent:Connect(function(player, op, rid, ...)
	local u = G.users[tostring(player.UserId)]
	if not G.ready(u) then
		return
	end
	local now = os.clock()
	if (u.reset or 0) < now then
		u.reset = now + 1
		u.calls = 0
	end
	u.calls += 1
	if u.calls > 24 then
		reject()
		return
	end
	if
		type(op) ~= "string"
		or #op > 24
		or type(rid) ~= "string"
		or #rid > 48
		or #rid < 6
		or not rid:match("^[%w%-]+$")
		or not schema[op]
		or select("#", ...) < schema[op][1]
		or select("#", ...) > schema[op][2]
	then
		reject()
		return
	end
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) ~= "string" or #v > 80 or not v:match("^[%w%.%-_]+$") then
			reject()
			return
		end
	end
	if (u.rate[op] or 0) > now then
		if op ~= "hit" and op ~= "sync" then
			G.fire(u, "result", rid, "Wait")
		end
		reject()
		return
	end
	if op == "sync" and (u.critical or u.busy) then
		return
	end
	if op == "sync" then
		u.rate.sync = now + 0.6
		sync(u, true)
		return
	end
	if op == "cancel" then
		local tx = (...)
		if not tx then
			return
		end
		if tx == u.transfer then
			u.cancelled = tx
		
		end
		return
	end
	local handler = G.actions[op]
	if not handler then
		return
	end
	local hit = op == "hit"
	u.rate[op] = now + (hit and 0.08 or 0.16)
	if u.busy or u.critical or next(u.p.reservations) or not G.guard(u) then
		G.fire(u, "result", rid, "Wait")
		return
	end
	if u.failed and persistent[op] then
		G.fire(u, "result", rid, "SavePending")
		return
	end
	if u.p.ops[rid] or u.cache[rid] then
		G.fire(u, "result", rid, table.unpack(u.p.ops[rid] and u.p.ops[rid].result or u.cache[rid]))
		return
	end
	u.busy = true
	if op == "join" or op == "create" then
		u.transfer = rid
		u.untilAt = now + 8
	end
	R.rotate(u.p, os.time())
	local out = table.pack(pcall(handler, u, ...))
	if u.transfer then
		
		u.transfer = nil
	end
	if not out[1] then
		u.busy = false
		warn("MC.Action", op, out[2])
		G.fire(u, "result", rid, "Failed")
		return
	end
	local result = { table.unpack(out, 2, out.n) }
	if not hit then
		if R.count(u.cache) > 80 then
			table.clear(u.cache)
		end
		u.cache[rid] = result
		if persistent[op] and table.find({ "OK", "Sold", "Hatched", "Fused" }, out[2]) then
			R.once(u.p, rid, result)
			G.touch(u)
			u.critical = true
			while u.saving do
				task.wait(0.05)
			end
			if not G.save(u, false) then
				result = { "SavePending" }
			end
			u.critical = false
		end
		sync(u, false)
	end
	u.busy = false
	G.fire(u, "result", rid, table.unpack(result))
end)
local tickAt = 0
while task.wait(0.2) do
	local now = os.time()
	local second = now ~= tickAt
	if second then
		tickAt = now
		G.tickSessions(now)
	end
	for _, u in G.users do
		if G.ready(u) then
			if not u.busy and not u.critical then G.guard(u)
				-- Movement bounds also apply while idle.
			end
			if second then
				R.rotate(u.p, now)
				if not u.busy and not u.critical and not u.saving then
					u.income = u.income or {}
					local earned = R.petIncome(u.p, u.income, now,u.pass.VIP)
					if earned > 0 then
						G.touch(u, true)
						G.fire(u, "income", earned)
					end
				end
				if not u.saving and not u.busy and now >= u.nextSave and not u.critical then
					task.spawn(G.save, u, false)
				end
				if G.poll and now % 20 == 0 and not u.polling then
					task.spawn(G.poll, u)
				end
			end
			if not u.busy and not u.critical and (u.changed or second) then
				sync(u, false)
			end
		elseif not u.leaving and not u.lost then
			u.lost = true
			u.player:Kick("Perfil caducado")
		end
	end
end
