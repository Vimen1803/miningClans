-- Local walking only. Sell and travel are still authorized at the destination by the server.
local paths = game:GetService("PathfindingService")
local me = game.Players.LocalPlayer
local input = game:GetService("UserInputService")
return function(U)
	local active
	function U.stopWalk()
		local before = active
		active = nil
		if before and before.hum.Parent then
			before.hum:Move(Vector3.zero)
		end
	end
	input.InputBegan:Connect(function(i, used)
		if
			not used
			and table.find(
				{ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space },
				i.KeyCode
			)
		then
			U.stopWalk()
		end
	end)
	input.WindowFocusReleased:Connect(U.stopWalk)
	local function walk(page, point, offset, mine)
		if active then
			U.stopWalk()
			return
		end
		local char = me.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char.PrimaryPart
		if not root or not hum then
			return
		end
		local trip = { hum = hum }
		active = trip
		local function valid()
			local s = U.d.mine
			return active == trip
				and char == me.Character
				and not U.page
				and hum.Health > 0
				and (not mine and not s or mine and s and mine.id == s.id and mine.level == s.level)
		end
		local function arrived()
			return (point - root.Position).Magnitude < 8.5
		end
		if arrived() then
			active = nil
			U.open(page)
			return
		end
		U.toast(
			mine and U.T("Al ascensor • Muévete para cancelar", "To the lift • Move to cancel")
				or U.T("Al puesto • Muévete para cancelar", "To the stand • Move to cancel")
		)
		local path = paths:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 5 })
		local ok = pcall(function()
			path:ComputeAsync(root.Position, point + offset)
			local points = path:GetWaypoints()
			if path.Status ~= Enum.PathStatus.Success then
				points = { { Position = root.Position }, { Position = point + offset } }
			end
			for i, wp in points do
				if not valid() or arrived() then
					break
				end
				if i > 1 then
					if wp.Action == Enum.PathWaypointAction.Jump then
						hum.Jump = true
					end
					hum:MoveTo(wp.Position)
					if not hum.MoveToFinished:Wait() then
						break
					end
				end
			end
		end)
		path:Destroy()
		if not valid() then
			if active == trip then
				U.stopWalk()
			end
			return
		end
		active = nil
		if ok and arrived() then
			U.open(page)
		else
			U.toast(U.T("Ruta interrumpida. Pulsa de nuevo para reintentar.", "Path interrupted. Tap again to retry."))
		end
	end
	function U.walkToSale()
		if U.d.mine then
			return
		end
		local stand = workspace.Plaza:FindFirstChild("Sell", true)
		local point = stand and stand.Position or Vector3.new(-23.88, 3, -9.23)
		walk("Sell", point, Vector3.new(2, -2.5, 4))
	end
	function U.walkToLift()
		local s = U.d.mine
		if not s then
			return
		end
		walk("Lift", s.center + Vector3.new(0, 3, 21), Vector3.new(0, -2.4, -2), s)
	end
end
