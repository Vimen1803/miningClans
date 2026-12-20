-- One durable server journal. Per-player mailboxes survive reconnects in another server.
return function(G)
	local db = G.adapter("BossMail_v1")
	local logs = G.adapter("BossJournal_v1")
	local function fanout(id, jobs)
		for key, job in jobs do
			local sent = G.update(db, key, function(rows)
				rows = rows or {}
				rows[id] = job
				return rows
			end)
			if not sent then
				return false
			end
			local u = G.users[key]
			if u then
				task.spawn(G.poll, u)
			end
		end
		G.update(logs, "pending", function(all)
			if all then
				all[id] = nil
			end
			return all
		end)
		return true
	end
	function G.journal(jobs, id)
		local row = G.update(logs, "pending", function(all)
			all = all or {}
			all[id] = jobs
			return all
		end)
		while not row do
			warn("MC.RewardsPending", id)
			task.wait(10)
			row = G.update(logs, "pending", function(all)
				all = all or {}
				all[id] = jobs
				return all
			end)
		end
		fanout(id, jobs)
	end
	function G.poll(u)
		if u.polling or not G.ready(u) then
			return
		end
		u.polling = true
		local ok, rows = pcall(db.GetAsync, db, u.key)
		if ok and rows and next(rows) and G.ready(u) and not u.saving and not u.busy and not u.critical then
			u.critical = true
			local applied = {}
			local gems, tickets, ore = 0, 0, 0
			local before = G.R.copy(u.p)
			for id, job in rows do
				local delivered = u.p.delivery[id]
				if G.R.award(u.p, u.pass, job) then
					if not delivered then
						gems += job.gems or 0
						tickets += job.tickets
						ore += job.n
					end
					applied[id] = true
					G.touch(u)
				end
			end
			if next(applied) and G.save(u, false) then
				G.update(db, u.key, function(current)
					if current then
						for id in applied do
							current[id] = nil
						end
					end
					return current
				end)
				if ore > 0 then G.notify(u, "Reward", tickets, gems, ore) end
			elseif next(applied) then
				u.p = before
			end

			u.critical = false
		end
		u.polling = false
	end
	G.recover = G.poll
	task.spawn(function()
		repeat
			local ok, rows = pcall(logs.GetAsync, logs, "pending")
			if ok and rows then
				for id, jobs in rows do
					fanout(id, jobs)
				end
			end
			task.wait(90)
		until false
	end)
end
