-- Shapes, type, controls and animated meters shared by the HUD and menus.
local tween = game:GetService("TweenService")
local rgb = Color3.fromHex
local off = UDim2.fromOffset
local ink = "10132D"
local palette = {
	sky = { "45E8FF", "008BFF", "0054D9" },
	blue = { "249AFF", "0867EF", "003DB0" },
	panel = { "1EAEFF", "0076F5", "0846BF" },
	deep = { "134EB7", "083D9D", "062976" },
	amber = { "FFFF5B", "FFCB07", "FF8800" },
	coral = { "FFBA51", "FF7526", "EB361A" },
	lime = { "C5FF46", "62E600", "1CB000" },
	mint = { "85FF92", "14D960", "009B46" },
	pink = { "FF94F3", "FF39CA", "D50782" },
	lilac = { "EA9AFF", "AC42FF", "701BD7" },
	ice = { "DCF9FF", "79BEFF", "3D86EB" },
	red = { "FF747B", "FF253B", "CA0A24" },
	slate = { "92AACD", "627AAA", "394572" },
	dark = { "263566", "1C254D", "131830" },
}
local byHex =
	{ FFB848 = "amber", ["57E5C3"] = "lime", AC4458 = "red", F94152 = "red", ["25446A"] = "sky", ["326279"] = "blue" }
return function(U)
	local function motion(o, time, props, style)
		if U.d.settings and U.d.settings.reduce then
			for k, v in props do
				o[k] = v
			end
		else
			tween:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
		end
	end
	U.motion = motion
	local function fit(o, n)
		U.bold(o, n)
		o.TextScaled = true
		local lim = o:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint", o)
		lim.MaxTextSize = n
		lim.MinTextSize = math.min(10, n)
		return o
	end
	U.fit = fit
	local function box(p, kind, w, h, x, y, bg, txt, font)
		local o = Instance.new(kind)
		o.Size = off(w, h)
		o.Position = off(x, y)
		o.BorderSizePixel = 0
		o.BackgroundTransparency = bg and 0 or 1
		o.BackgroundColor3 = rgb(bg or ink)
		if bg then
			Instance.new("UICorner", o).CornerRadius = UDim.new(0, math.min(15, math.floor(h * 0.38)))
			local line = Instance.new("UIStroke", o)
			line.Name = "Edge"
			line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			line.Color = rgb(ink)
			line.Thickness = h > 50 and 3.2 or 2.4
		end
		if txt then
			o.Text = txt
			o.TextWrapped = true
			fit(o, font or 18)
		end
		if o:IsA("GuiButton") then
			o.AutoButtonColor = false
			o.Selectable = true
		end
		o.Parent = p
		return o
	end
	U.box = box
	function U.label(p, w, h, x, y, t, f, c)
		local o = box(p, "TextLabel", w, h, x, y, nil, t, f or 18)
		o.TextColor3 = rgb(c or "FFFFFF")
		return o
	end
	function U.paint(o, key, selected)
		local colors = palette[key] or palette.sky
		o.BackgroundTransparency = 0
		o.BackgroundColor3 = rgb("FFFFFF")
		local g = o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", o)
		g.Rotation = 90
		local kp = ColorSequenceKeypoint.new
		local top, mid, base = rgb(colors[1]), rgb(colors[2]), rgb(colors[3])
		g.Color = ColorSequence.new({
			kp(0, top),
			kp(0.08, top:Lerp(mid, 0.27)),
			kp(0.49, top:Lerp(mid, 0.79)),
			kp(0.5, mid),
			kp(0.91, mid:Lerp(base, 0.34)),
			kp(0.92, base),
			kp(1, base),
		})
		local line = o:FindFirstChild("Edge")
		if line then
			line.Color = rgb(selected and "FFF880" or ink)
			line.Thickness = selected and 3.6 or (o.Size.Y.Offset > 55 and 3.3 or 2.5)
		end
		return o
	end
	function U.tile(p, w, h, x, y, key, selected)
		return U.paint(box(p, "Frame", w, h, x, y, ink), key, selected)
	end
	local function animate(b)
		local zoom = Instance.new("UIScale", b)
		local function change(n)
			motion(zoom, 0.115, { Scale = n })
		end
		b.MouseEnter:Connect(function()
			change(1.025)
		end)
		b.MouseLeave:Connect(function()
			change(1)
		end)
		b.SelectionGained:Connect(function()
			change(1.025)
		end)
		b.SelectionLost:Connect(function()
			change(1)
		end)
		b.MouseButton1Down:Connect(function()
			change(0.95)
		end)
		b.MouseButton1Up:Connect(function()
			change(1)
		end)
	end
	U.lively = animate
	function U.button(p, w, h, x, y, t, fn, bg, fs, image)
		local b = box(p, image and "ImageButton" or "TextButton", w, h, x, y, ink, if not image then "" else nil)
		b.Name = if t ~= "" then t else "Card"
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = off(x + w / 2, y + h / 2)
		U.paint(b, byHex[bg] or bg or "sky")
		if not image and t ~= "" then
			local cap = U.label(b, w - 12, h - 6, 6, 1, t, fs or 21)
			cap.Name = "Caption"
		end
		animate(b)
		b.Activated:Connect(function()
			if U.d.settings and not U.waiting and b.Parent then
				fn()
			end
		end)
		return b
	end
	function U.meter(p, w, h, x, y, key)
		local base = box(p, "Frame", w, h, x, y, "322858")
		local fill = U.tile(base, w - 4, h - 4, 2, 2, key or "lime")
		fill.Edge:Destroy()
		local caption = U.label(base, w - 4, h, 2, -1, "", math.min(h, 21))
		local old
		local function set(n, total, label)
			local f = math.clamp(n / math.max(1, total), 0, 1)
			if old ~= f then
				fill.Visible = f > 0
				local dim = off(math.max(2, math.floor((w - 4) * f)), h - 4)
				if old == nil then
					fill.Size = dim
				else
					motion(fill, 0.16, { Size = dim })
				end
				old = f
			end
			caption.Text = label or U.fmt(n) .. " / " .. U.fmt(total)
		end
		return set, base, fill
	end
	function U.strip(h, color)
		return U.tile(U.row(h + 6), U.width - 10, h, 5, 3, color or "deep")
	end
	function U.chips(items, h)
		h = h or 49
		local row = U.row(h + 6)
		local w = math.floor((U.width - 10 * #items) / #items)
		for i, t in items do
			local b = U.button(row, w, h, 5 + (i - 1) * (w + 10), 3, t[1], t[2], t[3], w < 120 and 16 or 19)
			if t[4] and w > 124 then
				U.art(b, t[4], 23, h / 2, 36, -6)
				b.Caption.Position = off(43, 1)
				b.Caption.Size = off(w - 48, h - 6)
			end
			if t[5] then
				U.paint(b, "amber", true)
			end
			U.first = U.first or b
		end
	end
	function U.grid(maxColumns, minWidth)
		local large = ({Shop=true, Style=true, Premium=true, Pets=true, Fuse=true, Index=true, Egg=true, Inventory=true, Map=true})[U.page]
		local columns = if large then math.clamp(math.floor(U.width / 226), 2, math.min(maxColumns or 4, 4))
			else math.clamp(math.floor(U.width / (minWidth or 158)), 2, maxColumns or 7)
		local w = math.floor((U.width - 12 * columns) / columns)
		local h = if large then math.clamp(math.floor(w*.91), 170, 265) else math.clamp(math.floor(w*.91), 146, 189)
		local index, wrap = 0, nil
		return function(name, detail, price, icon, color, render, action, selected)
			if index % columns == 0 then
				wrap = U.row(h + 8)
				local padding = Instance.new("UIPadding", wrap)
				padding.PaddingLeft = UDim.new(0, 5)
				padding.PaddingTop = UDim.new(0, 4)
				local grid = Instance.new("UIGridLayout", wrap)
				grid.SortOrder = Enum.SortOrder.LayoutOrder
				grid.CellSize = off(w, h)
				grid.CellPadding = off(12, 12)
				grid.FillDirectionMaxCells = columns
			end
			index += 1
			local cell = box(wrap, "Frame", w, h, 0, 0)
			cell.LayoutOrder = index
			local b
			if action then
				b = U.button(cell, w, h, 0, 0, "", action, color, 18, true)
				U.first = U.first or b
			else
				b = box(cell, "Frame", w, h, 0, 0, ink)
			end
			b.Name = name
			U.paint(b, color, selected)
			local top = U.label(b, w - 10, 30, 5, 1, name, w < 146 and 17 or w >= 215 and 24 or 20)
			local art = box(b, "Frame", w, h - 88, 0, 30)
			render(art, h - 88)
			U.label(b, w - 8, 21, 4, h - 60, detail, w >= 215 and 19 or 16)
			local chip = U.tile(
				b,
				w - 16,
				30,
				8,
				h - 37,
				selected and "mint" or (not action and "deep" or icon == "coin" and "amber" or "lime")
			)
			local pad = icon and 29 or 3
			U.label(chip, w - 20 - pad, 28, pad, 0, price, w >= 215 and 20 or 17)
			if icon then
				U.art(chip, icon, 15, 14, 26, -8)
			end
			return b
		end
	end
end
