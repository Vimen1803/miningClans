local DSS = game:GetService("DataStoreService")
local studio = game:GetService("RunService"):IsStudio()
local useTestStore = false -- Only for an isolated, published test universe
return function(G)
	local R = G.R
	local memory = studio and not useTestStore
	local http = game:GetService("HttpService")
	local marker = memory and game:GetService("ServerStorage"):FindFirstChild("MiningClansLocalV1")
	local localDB = marker and marker:WaitForChild("LocalProfiles", 2)
	local function onDisk(key)
		return localDB and key:match("^%d+$") ~= nil
	end
	local function adapter(name)
		if not memory then
			return DSS:GetDataStore((studio and "TEST_" or "LIVE_") .. name)
		end
		local rows = {}
		return {
			UpdateAsync = function(_, key, fn)
				local disk = name == "Miners_v2" and onDisk(key)
				if disk and rows[key] == nil then
					local body = localDB:Invoke(key)
					assert(type(body) == "string", "Local read failed")
					if body ~= "" then
						rows[key] = http:JSONDecode(body)
					end
				end
				local v = fn(R.copy(rows[key]))
				if v ~= nil then
					if disk then
						local save = table.clone(v)
						save.lock = nil
						local encoded = http:JSONEncode(save)
						assert(localDB:Invoke(key, encoded) == true, "Local write not verified")
					end
					rows[key] = R.copy(v)
				end
				return R.copy(v)
			end,
			GetAsync = function(_, key)
				return R.copy(rows[key])
			end,
		}
	end
	local db = adapter("Miners_v2")
	local function update(store, key, fn)
		for attempt = 1, 4 do
			if not memory and DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync) < 1 then
				task.wait(1)
			end
			local ok, row = pcall(store.UpdateAsync, store, key, fn)
			if ok then
				return row
			end
			warn("MC.Store", attempt, tostring(row):sub(1, 140))
			task.wait(0.3 * 2 ^ (attempt - 1) + math.random() * 0.4)
		end
		return nil, "Failed"
	end
	G.adapter = adapter
	G.update = update
	function G.acquire(player)
		local start = os.clock()
		local token = G.id()
		local uid = tostring(player.UserId)
		local row, err = update(db, uid, function(old)
			local now = os.time()
			if old and old.lock and old.lock.untilTime > now then
				return nil
			end
			local p = if old == nil then R.new() else R.migrate(old)
			p.lock = { token = token, untilTime = now + 180 }
			return p
		end)
		if not row then
			player:Kick(err and "Perfil no disponible. Reintenta más tarde." or "Perfil en uso. Espera 3 minutos.")
			return
		end
		print("MC.Load", os.clock() - start)
		R.rotate(row, os.time())
		return {
			player = player,
			key = uid,
			p = row,
			token = token,
			pass = {},
			memory = memory and not onDisk(uid),
			localSave = onDisk(uid) == true,
			saved = 0,
			nextSave = os.time() + math.random(45, 65),
			last = 0,
			combo = 0,
			petsAt = {},
			pending = {},
			rate = {},
			cache = {},
			sequence = 0,
			rev = 0,
			version = 0,
			changed = true,
		}
	end
	function G.save(u, release)
		if u.lost or u.saving then
			return false
		end
		u.saving = true
		local v = u.rev
		local copy = R.copy(u.p)
		local row, err = update(db, u.key, function(old)
			if not old or not old.lock or old.lock.token ~= u.token or old.lock.untilTime <= os.time() then
				return nil
			end
			copy.lock = if release then nil else { token = u.token, untilTime = os.time() + 180 }
			return copy
		end)
		u.saving = false
		if row then
			u.p.lock = row.lock
			u.failed = false
			u.saved = v
			u.nextSave = os.time() + math.random(45, 65)
		else
			u.failed = true
			u.nextSave = os.time() + 8
			warn("MC.SaveFailed")
			if not err or not u.p.lock or os.time() >= u.p.lock.untilTime then
				u.lost = true
				u.player:Kick("Sesión expirada. Vuelve a entrar.")
			end
		end
		u.changed = true
		return row ~= nil
	end
	function G.ready(u)
		return u and not u.lost and not u.leaving and u.p.lock and u.p.lock.untilTime > os.time()
	end
	function G.touch(u, passive)
		u.rev += 1
		if u.localSave then
			u.nextSave = math.min(u.nextSave, os.time() + (passive and 10 or 1))
		end
		u.changed = true
	end
end
