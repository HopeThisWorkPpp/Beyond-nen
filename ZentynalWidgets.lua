-- ZentynalWidgets.lua: extra Section widgets (Banner, Table, Progress), spliced into ZentynalLib by ZentynalLibExt.lua
	-- Banner: image/title header strip (like SHOP, BOSS FARM, WEBHOOKS) -----
	function S:Banner(o)
		if type(o) == "string" then o = { Title = o } end
		o = o or {}
		local H = o.Height or 64
		local r = row(H)
		local f = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true }, r)
		corner(f, 10)
		gradient(f, "panelAlt", "panel", 0)
		stroke(f, "stroke", 0.2)
		local wash = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, f)
		gradient(wash, "accent", "accent2", 20, fadeSeq(0.72, 0.92, 1))
		local textW = -14
		if o.Image then
			local img = mk("ImageLabel", { BackgroundTransparency = 1, Image = tostring(o.Image), ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(H - 8, H - 8) }, f)
			textW = -(H + 6)
		end
		label(f, { Text = string.upper(tostring(o.Title or "")), Font = Enum.Font.GothamBlack, TextSize = 20,
			Position = UDim2.fromOffset(14, o.Subtitle and 10 or 0), Size = UDim2.new(1, textW, 0, o.Subtitle and 26 or H), Truncate = true })
		if o.Subtitle then
			label(f, { Text = tostring(o.Subtitle), Font = Enum.Font.Gotham, TextSize = 11, Color = "textDim",
				Position = UDim2.fromOffset(14, 36), Size = UDim2.new(1, textW, 0, 16), Truncate = true })
		end
		track(tostring(o.Title or "") .. " " .. tostring(o.Subtitle or ""), r)
		return { Instance = r }
	end

	-- Table: header + rows, cells can be "text" or { "text", colorKeyOrColor3 } ---
	function S:Table(o)
		o = o or {}
		local cols = o.Columns or {}
		local weights, total = {}, 0
		for i = 1, #cols do weights[i] = (o.Widths and o.Widths[i]) or 1 total += weights[i] end
		if total <= 0 then total = 1 end
		local RHt = 22
		local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		list(holder, 2)
		local function place(rowFrame, cells, header)
			local x = 0
			for i = 1, #cols do
				local w = weights[i] / total
				local cell = cells[i]
				local text, color = cell, nil
				if type(cell) == "table" then text, color = cell[1], cell[2] end
				local lbl = label(rowFrame, { Text = tostring(text == nil and "" or text), Font = header and Enum.Font.GothamBold or Enum.Font.GothamMedium,
					TextSize = header and 9 or 12, Color = header and "textMute" or "text", Truncate = true,
					AlignX = (i == 1) and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
					Position = UDim2.new(x, (i == 1) and 8 or 0, 0, 0), Size = UDim2.new(w, (i == 1) and -12 or -8, 1, 0) })
				if header then lbl.Text = string.upper(lbl.Text) end
				if color then
					if type(color) == "string" then paint(lbl, { TextColor3 = color })
					else themed[lbl] = nil lbl.TextColor3 = color end
				end
				x += w
			end
		end
		local head = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 0 }, holder)
		local hc = {}
		for i, c in ipairs(cols) do hc[i] = c end
		place(head, hc, true)
		local rowsHolder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, holder)
		list(rowsHolder, 2)
		local footer = label(holder, { Text = "", Font = Enum.Font.Gotham, TextSize = 10, Color = "textMute", AlignX = Enum.TextXAlignment.Right, Size = UDim2.new(1, -4, 0, 14), Order = 2 })
		local data = {}
		local function render()
			for _, ch in ipairs(rowsHolder:GetChildren()) do
				if ch:IsA("Frame") then ch:Destroy() end
			end
			for i, cells in ipairs(data) do
				local rf = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, RHt), LayoutOrder = i }, rowsHolder)
				corner(rf, 6)
				paint(rf, { BackgroundColor3 = "tile" })
				rf.BackgroundTransparency = (i % 2 == 0) and 0.55 or 0.8
				place(rf, cells, false)
			end
			footer.Text = #data .. (#data == 1 and " row" or " rows")
		end
		data = o.Rows or {}
		render()
		track(table.concat(cols, " "), holder)
		local api = { Instance = holder }
		function api:SetRows(rows) data = rows or {} render() end
		function api:AddRow(cells) table.insert(data, cells) render() end
		function api:Clear() data = {} render() end
		return api
	end

	-- Progress: label + value + gradient bar. Value is 0..1 (or Min..Max) or a function.
	function S:Progress(o)
		o = o or {}
		local r = row(34)
		label(r, { Text = tostring(o.Text or "Progress"), TextSize = 12, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0.6, 0, 0, 16), Truncate = true })
		local val = label(r, { Text = "", Font = Enum.Font.GothamBold, TextSize = 11, Color = "textDim", AlignX = Enum.TextXAlignment.Right,
			Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, 0, 0, 16) })
		local bar = mk("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 6) }, r)
		corner(bar, 3)
		paint(bar, { BackgroundColor3 = "off" })
		local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, bar)
		corner(fill, 3)
		gradient(fill, "accent", "accent2", 0)
		local min, max = o.Min or 0, o.Max or 1
		local src = o.Value or 0
		local function refresh()
			local v = src
			if isFn(v) then local ok, res = pcall(v) v = ok and tonumber(res) or 0 end
			v = tonumber(v) or 0
			local p = math.clamp((v - min) / math.max(max - min, 1e-9), 0, 1)
			tween(fill, { Size = UDim2.fromScale(p, 1) }, 0.2)
			val.Text = o.Format and string.format(o.Format, v, max) or (math.floor(p * 100 + 0.5) .. "%")
		end
		refresh()
		if isFn(src) then table.insert(window._tickers, refresh) end
		track(o.Text or "Progress", r)
		local api = { Instance = r }
		function api:Set(v) src = v refresh() end
		return api
	end

	return S
end
