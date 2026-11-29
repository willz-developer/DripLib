local function DripUI()
	local Players, TweenService, UIS, Lighting = game:GetService("Players"), game:GetService("TweenService"), game:GetService("UserInputService"), game:GetService("Lighting")
	local LP = Players.LocalPlayer
	local C = {
		Accent = Color3.fromRGB(92, 176, 255), Accent2 = Color3.fromRGB(240, 132, 196), Deep = Color3.fromRGB(70, 92, 170),
		Text = Color3.fromRGB(240, 240, 247), Muted = Color3.fromRGB(160, 160, 177), Dim = Color3.fromRGB(112, 112, 130),
		Window = Color3.fromRGB(20, 20, 27), Title = Color3.fromRGB(26, 26, 34), Side = Color3.fromRGB(26, 26, 34),
		Card = Color3.fromRGB(23, 23, 30), CardHi = Color3.fromRGB(38, 38, 49), Track = Color3.fromRGB(44, 44, 57), Outline = Color3.fromRGB(62, 62, 77),
	}
	local FONT, BOLD = Enum.Font.GothamMedium, Enum.Font.GothamBold
	local ICONS = {
		crosshairs = "rbxassetid://96677288280405", ghost = "rbxassetid://95400397758754", mouse = "rbxassetid://74350468513068", user = "rbxassetid://97066657594742",
		pallet = "rbxassetid://83365140694071", hammer = "rbxassetid://118512898552101", code = "rbxassetid://100793810819046", save = "rbxassetid://136566823798983",
		feather = "rbxassetid://130188814728078", crown = "rbxassetid://73317911385704", dagger = "rbxassetid://133081986539088", baby = "rbxassetid://127135446273067",
		ad = "rbxassetid://134916447199398", axe = "rbxassetid://91285868461583", settings = "rbxassetid://100793810819046", spark = "rbxassetid://130188814728078",
	}
	local TABICON = {
		Credits = "crown", Config = "settings", ["Parkour System"] = "spark", Parkours = "feather", Torres = "hammer", Civils = "user", Downloads = "save",
		["Gravar Rota"] = "mouse", Fazenda = "baby", ["Atividades f\195\173sicas"] = "axe", Characters = "user", Visual = "pallet", Troll = "ghost",
		["Aux\195\173lios"] = "ad", Chars = "user", Combat = "crosshairs", Tools = "hammer", Bypass = "dagger", IA = "code",
	}
	local conns = {}
	local NTYPE = { success = Color3.fromRGB(88, 214, 141), error = Color3.fromRGB(255, 99, 120), warn = Color3.fromRGB(255, 196, 82), info = Color3.fromRGB(92, 176, 255) }
	local function resolveIcon(k)
		if type(k) == "number" then return "rbxassetid://" .. k end
		if type(k) == "string" then
			if ICONS[k] then return ICONS[k] end
			if k:find("rbxassetid") or k:find("^rbxthumb") or k:find("^http") then return k end
		end
		return ICONS.spark
	end

	local function new(class, props, kids)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end
		for _, c in ipairs(kids or {}) do c.Parent = o end
		if props and props.Parent then o.Parent = props.Parent end
		return o
	end
	local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
	local function stroke(col, tr, th) return new("UIStroke", { Color = col or Color3.new(1, 1, 1), Transparency = tr or 0.9, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
	local function pad(l, t, r, b) return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }) end
	local function grad(c0, c1, rot, tr) return new("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 0, Transparency = tr }) end
	local function list(pad_, dir) return new("UIListLayout", { Padding = UDim.new(0, pad_ or 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = dir or Enum.FillDirection.Vertical }) end
	local function tw(o, t, p, st, dr)
		local x = TweenService:Create(o, TweenInfo.new(t, st or Enum.EasingStyle.Quart, dr or Enum.EasingDirection.Out), p)
		x:Play()
		return x
	end
	local function label(p)
		p.BackgroundTransparency, p.Font, p.TextSize = 1, p.Font or FONT, p.TextSize or 13
		p.TextColor3, p.TextXAlignment = p.TextColor3 or C.Text, p.TextXAlignment or Enum.TextXAlignment.Left
		return new("TextLabel", p)
	end
	local function safe(cb, ...)
		if not cb then return end
		local a = { ... }
		task.spawn(function()
			local ok, e = pcall(cb, table.unpack(a))
			if not ok then warn("[DripUI] " .. tostring(e)) end
		end)
	end
	local function fetchAsset(url, fname)
		local ok, res = pcall(function()
			local raw = (url:gsub("github%.com/([^/]+)/([^/]+)/blob/", "raw.githubusercontent.com/%1/%2/"))
			if isfolder and not isfolder("DripMenu") then makefolder("DripMenu") end
			local path = "DripMenu/" .. fname
			if not (isfile and isfile(path)) then writefile(path, game:HttpGet(raw)) end
			return getcustomasset(path)
		end)
		return ok and res or nil
	end
	local function parentGui()
		local ok, h = pcall(function() return gethui and gethui() end)
		if ok and h then return h end
		local ok2, core = pcall(function() return game:GetService("CoreGui") end)
		if ok2 and core and pcall(function() local f = Instance.new("Folder"); f.Parent = core; f:Destroy() end) then return core end
		return LP:WaitForChild("PlayerGui")
	end
	local function dragify(handle, target, onClick)
		local dragging, start, pos, moved
		handle.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging, start, pos, moved = true, i.Position, target.Position, false
				i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then
						dragging = false
						if onClick and not moved then onClick() end
					end
				end)
			end
		end)
		conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
			if not dragging or (i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch) then return end
			local d = i.Position - start
			if d.Magnitude > 6 then moved = true end
			if moved then target.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y) end
		end)
	end

	local UI = {}
	function UI:AddTheme() end
	function UI:SetTheme(t) for k, v in pairs(t or {}) do C[k] = v end end
	function UI:AddIcon(name, id) ICONS[name] = type(id) == "number" and ("rbxassetid://" .. id) or id end
	function UI:SetTabIcon(title, key) TABICON[title] = key end
	function UI:Notify(o) if UI.Win then UI.Win:Notify(o) end end

	function UI:CreateWindow(cfg)
		cfg = cfg or {}
		local genv = (type(getgenv) == "function" and getgenv()) or _G
		if genv.__DripUIWin then pcall(function() genv.__DripUIWin:Destroy() end) end
		if cfg.Theme then UI:SetTheme(cfg.Theme) end
		local Window, cur, order, tabCount = {}, nil, 0, 0
		local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		local W = math.min(math.clamp(math.floor(vp.X * 0.6), 330, 540), vp.X - 12)
		local H = math.min(math.clamp(math.floor(vp.Y * 0.74), 240, 350), vp.Y - 12)
		local compact = W < 600
		local SB = compact and 68 or 158
		local ncols = (W - SB - 20) >= 400 and 2 or 1
		local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
		Window.Tabs = {}

		local gui = new("ScreenGui", { Name = "DripMenuUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999 })
		pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
		gui.Parent = parentGui()
		Window.Gui = gui
		local blur = new("BlurEffect", { Name = "DripBlur", Size = 0, Parent = Lighting })

		local shell = new("CanvasGroup", {
			Name = "Shell", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = C.Window, BackgroundTransparency = 0.06, BorderSizePixel = 0, GroupTransparency = 1, Parent = gui,
		}, { corner(14), stroke(C.Outline, 0.05, 1.2) })
		local bg = new("ImageLabel", { Name = "Bg", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 0, Parent = shell })
		if cfg.Background then
			task.spawn(function()
				local a = fetchAsset(cfg.Background, "bg.jpg")
				if a then bg.Image = a; tw(bg, 0.8, { ImageTransparency = 0.86 }) end
			end)
		end

		local function setOpen(open)
			if open then
				shell.Visible, shell.GroupTransparency = true, 1
				shell.Size = UDim2.fromOffset(W - 40, H - 30)
				tw(shell, 0.35, { GroupTransparency = 0, Size = UDim2.fromOffset(W, H) }, Enum.EasingStyle.Back)
				Window.Fab.Visible = false
			else
				tw(shell, 0.2, { GroupTransparency = 1, Size = UDim2.fromOffset(W - 30, H - 24) })
				task.delay(0.2, function() if shell.GroupTransparency >= 0.99 then shell.Visible = false; Window.Fab.Visible = true end end)
			end
			tw(blur, 0.3, { Size = 0 })
		end

		-- barra superior: logo, título + autor, tags, controles
		local BARH = 40
		local bar = new("Frame", { Size = UDim2.new(1, 0, 0, BARH), BackgroundColor3 = C.Title, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = shell })
		new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Outline, BorderSizePixel = 0, Parent = bar })
		dragify(bar, shell)
		new("ImageLabel", { Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(10, 7), BackgroundTransparency = 1, Image = cfg.Icon or "", ScaleType = Enum.ScaleType.Fit, Parent = bar }, { corner(8) })
		local titleW = compact and 150 or 230
		local tf = new("Frame", { Size = UDim2.new(0, titleW, 1, 0), Position = UDim2.fromOffset(44, 0), BackgroundTransparency = 1, Parent = bar }, { list(0, Enum.FillDirection.Horizontal) })
		tf.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		local titleLbl = label({ Text = tostring(cfg.Title or "Drip Menu"), Font = BOLD, TextSize = 14, TextColor3 = C.Text, Size = UDim2.fromOffset(0, BARH), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Parent = tf })
		local subtxt = (not compact and cfg.Version) and ("  " .. cfg.Version) or ""
		if cfg.Author then subtxt = subtxt .. (subtxt ~= "" and "  \226\128\162  " or "  ") .. "por: " .. cfg.Author end
		label({ Text = subtxt, Font = FONT, TextSize = 10.5, TextColor3 = C.Dim, Size = UDim2.fromOffset(0, BARH), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = tf })
		local tagBar = new("ScrollingFrame", {
			Size = UDim2.new(1, -(44 + titleW + 80), 0, 24), Position = UDim2.new(0, 44 + titleW + 4, 0.5, -12), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = bar,
		}, { list(6, Enum.FillDirection.Horizontal) })
		tagBar.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center

		local function chromeBtn(x, txt, hover, cb)
			local b = new("TextButton", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, x, 0.5, -13), BackgroundColor3 = C.Card, BackgroundTransparency = 0.1, AutoButtonColor = false, Text = txt, Font = BOLD, TextSize = 16, TextColor3 = C.Muted, Parent = bar }, { corner(8), stroke(C.Outline, 0.3, 1) })
			b.MouseEnter:Connect(function() tw(b, 0.15, { BackgroundColor3 = C.CardHi, TextColor3 = hover }) end)
			b.MouseLeave:Connect(function() tw(b, 0.15, { BackgroundColor3 = C.Card, TextColor3 = C.Muted }) end)
			b.MouseButton1Click:Connect(cb)
		end

		local modal = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 50, Parent = shell })
		local mcard = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(290, 142), BackgroundColor3 = C.Card, ZIndex = 51, Parent = modal }, { corner(16), stroke(C.Accent, 0.4, 1.4) })
		label({ Text = "Fechar o DripMenu?", Font = BOLD, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 20), ZIndex = 52, Parent = mcard })
		label({ Text = "Isso encerra a interface atual.", TextSize = 12, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 50), ZIndex = 52, Parent = mcard })
		local function mbtn(x, txt, acc, cb)
			local b = new("TextButton", { Size = UDim2.fromOffset(116, 36), Position = UDim2.fromOffset(x, 92), BackgroundColor3 = acc and Color3.new(1, 1, 1) or C.Track, AutoButtonColor = false, Text = txt, Font = BOLD, TextSize = 13, TextColor3 = C.Text, ZIndex = 52, Parent = mcard }, { corner(11) })
			if acc then grad(C.Accent2, C.Deep, 90).Parent = b end
			b.MouseButton1Click:Connect(cb)
		end
		mbtn(20, "Cancelar", false, function()
			tw(modal, 0.16, { BackgroundTransparency = 1 })
			task.delay(0.16, function() modal.Visible = false end)
		end)
		mbtn(154, "Fechar", true, function() Window:Destroy() end)
		chromeBtn(-66, "–", C.Text, function() setOpen(false) end)
		chromeBtn(-34, "×", Color3.fromRGB(255, 120, 160), function()
			modal.Visible, modal.BackgroundTransparency = true, 1
			tw(modal, 0.18, { BackgroundTransparency = 0.4 })
		end)

		-- botão flutuante (janela minimizada): quadrado com cantos arredondados, arrastável; toque abre a janela
		local FS = cfg.FabSize or 52
		local fab = new("ImageButton", { Name = "Fab", Size = UDim2.fromOffset(FS, FS), AnchorPoint = Vector2.new(0.5, 0.5), Position = cfg.FabPosition or UDim2.new(0, 16 + FS / 2, 0.5, 0), BackgroundColor3 = C.Title, AutoButtonColor = false, Image = cfg.FabIcon or cfg.Icon or "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 5, Parent = gui }, { corner(14) })
		local fs = stroke(Color3.new(1, 1, 1), 0, 2)
		fs.Parent = fab
		grad(C.Accent, C.Accent2, 45).Parent = fs
		fab.MouseEnter:Connect(function() tw(fab, 0.18, { Size = UDim2.fromOffset(FS + 6, FS + 6) }, Enum.EasingStyle.Back) end)
		fab.MouseLeave:Connect(function() tw(fab, 0.18, { Size = UDim2.fromOffset(FS, FS) }) end)
		dragify(fab, fab, function() setOpen(true) end)
		Window.Fab = fab
		if cfg.FabImage then
			task.spawn(function()
				local a = fetchAsset(cfg.FabImage, "fab.png")
				if a then fab.Image = a end
			end)
		end

		-- corpo
		local body = new("Frame", { Size = UDim2.new(1, 0, 1, -BARH), Position = UDim2.fromOffset(0, BARH), BackgroundTransparency = 1, Parent = shell })
		local side = new("Frame", { Size = UDim2.new(0, SB, 1, 0), BackgroundColor3 = C.Side, BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = body })
		new("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Outline, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = side })
		local tabList = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -58), Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = side }, { list(4), pad(7, 0, 7, 6) })
	local foot = new("Frame", { Size = UDim2.new(1, -14, 0, compact and 40 or 46), Position = UDim2.new(0, 7, 1, compact and -46 or -52), BackgroundColor3 = C.Card, BackgroundTransparency = compact and 1 or 0.2, BorderSizePixel = 0, Parent = side }, { corner(compact and 20 or 12) })
		local av = new("ImageLabel", { Size = UDim2.fromOffset(34, 34), Position = compact and UDim2.new(0.5, -17, 0.5, -17) or UDim2.fromOffset(6, 6), BackgroundColor3 = C.Track, Parent = foot }, { corner(17), stroke(C.Accent, 0.35, 1.5) })
		task.spawn(function() pcall(function() av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end) end)
		if not compact then
			label({ Text = LP.DisplayName, Font = BOLD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -52, 0, 16), Position = UDim2.fromOffset(46, 8), Parent = foot })
			label({ Text = "@" .. LP.Name, TextSize = 10, TextColor3 = C.Dim, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -52, 0, 14), Position = UDim2.fromOffset(46, 24), Parent = foot })
		end

		local content = new("Frame", { Size = UDim2.new(1, -SB, 1, 0), Position = UDim2.fromOffset(SB, 0), BackgroundColor3 = C.Window, BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = body })
		local holder = new("Frame", { Size = UDim2.new(1, -16, 1, -14), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ClipsDescendants = true, Parent = content })
		local veil = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Window, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20, Parent = holder })

		-- tooltip (descrição completa ao passar o mouse)
		local tip = new("TextLabel", { Size = UDim2.fromOffset(240, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Title, TextWrapped = true, Text = "", Font = FONT, TextSize = 11.5, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 300, Parent = gui }, { corner(9), stroke(C.Accent, 0.4, 1), pad(10, 7, 10, 7) })
		local tipToken = 0
		local function tooltip(obj, text)
			if not text or text == "" or (UIS.TouchEnabled and not UIS.MouseEnabled) then return end
			obj.MouseEnter:Connect(function()
				tipToken = tipToken + 1
				local t = tipToken
				task.delay(0.35, function() if t == tipToken then tip.Text, tip.Visible = text, true end end)
			end)
			obj.MouseMoved:Connect(function() local m = UIS:GetMouseLocation(); tip.Position = UDim2.fromOffset(m.X + 16, m.Y + 20) end)
			obj.MouseLeave:Connect(function() tipToken = tipToken + 1; tip.Visible = false end)
		end

		local function nextOrder() order = order + 1 return order end

		function Window:Tag(o)
			local pill = new("Frame", { Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.Card, BackgroundTransparency = 0.15, LayoutOrder = nextOrder(), Parent = tagBar }, {
				corner(11), pad(8, 0, 9, 0), list(5, Enum.FillDirection.Horizontal),
			})
			pill.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			local st = stroke(o.Color or C.Accent, 0.55, 1)
			st.Parent = pill
			local dot = new("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = o.Color or C.Accent, BorderSizePixel = 0, Parent = pill }, { corner(3) })
			local t = label({ Text = o.Title or "", TextSize = 10.5, Font = BOLD, Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, Parent = pill })
			local tag = {}
			function tag:SetTitle(s) t.Text = tostring(s) end
			function tag:SetColor(c) st.Color, dot.BackgroundColor3 = c, c end
			function tag:Destroy() pill:Destroy() end
			return tag
		end

		-- notificações
		local toasts = new("Frame", { Size = UDim2.new(0, compact and 232 or 284, 1, -24), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), BackgroundTransparency = 1, ZIndex = 100, Parent = gui }, { list(8) })
		local tcount = 0
		function Window:Notify(o)
			tcount = tcount + 1
			local dur = o.Duration or 3
			local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = tcount, ZIndex = 100, Parent = toasts })
			local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(1.3, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 100, Parent = wrap }, { corner(12), stroke(C.Outline, 0.2, 1.2), pad(14, 10, 12, 0), list(4) })
			grad(Color3.fromRGB(40, 40, 53), Color3.fromRGB(24, 24, 31), 0).Parent = card
			local ncol = NTYPE[o.Type or ""]
			if ncol then card:FindFirstChildOfClass("UIStroke").Color = ncol end
			label({ Text = tostring(o.Title or "DripMenu"), Font = BOLD, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, ZIndex = 101, Parent = card })
			label({ Text = tostring(o.Content or ""), TextSize = 11.5, TextColor3 = C.Muted, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 101, Parent = card })
			local pb = new("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundTransparency = 1, LayoutOrder = 3, ZIndex = 101, Parent = card })
			local prog = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 101, Parent = pb })
			grad(ncol or C.Accent, ncol or C.Accent2, 0).Parent = prog
			tw(card, 0.4, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back)
			tw(prog, dur, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)
			task.delay(dur, function()
				if card.Parent then
					tw(card, 0.3, { Position = UDim2.new(1.3, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
					task.wait(0.32)
					wrap:Destroy()
				end
			end)
		end

		-- elementos: cada opção é um cartão arredondado; seções viram títulos; grupos se distribuem em 1 ou 2 colunas só quando vale a pena
		local ROW = UIS.TouchEnabled and 34 or 32
		local function closeAll() if Window.CloseMenu then Window.CloseMenu() end end
		local function methods(obj, getGroup)
			local function slot(est)
				local g = getGroup()
				g.n = g.n + 1
				g.h = g.h + (est or ROW + 6)
				g.tab.touch()
				return g
			end
			local function cardRow(g, h, interactive)
				local props = { Size = UDim2.new(1, 0, 0, h or ROW), BackgroundColor3 = C.Card, BackgroundTransparency = 0.05, BorderSizePixel = 0, LayoutOrder = g.n, Parent = g.card }
				if interactive then props.AutoButtonColor, props.Text = false, "" end
				local r = new(interactive and "TextButton" or "Frame", props, { corner(10) })
				local st = stroke(C.Outline, 0.35, 1)
				st.Parent = r
				return r, st
			end
			local function rowBtn(g, o)
				local r, st = cardRow(g, ROW, true)
				r.MouseEnter:Connect(function() tw(r, 0.15, { BackgroundColor3 = C.CardHi }); tw(st, 0.15, { Color = C.Accent, Transparency = 0.5 }) end)
				r.MouseLeave:Connect(function() tw(r, 0.15, { BackgroundColor3 = C.Card }); tw(st, 0.15, { Color = C.Outline, Transparency = 0.35 }) end)
				tooltip(r, o.Desc)
				return r, st
			end

			function obj:Paragraph(o)
				local g = slot(52)
				local n = cardRow(g, nil, false)
				n.Size, n.AutomaticSize = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y
				pad(12, 8, 12, 9).Parent = n
				list(2).Parent = n
				local t = label({ Text = tostring(o.Title or ""), Font = BOLD, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, 17), LayoutOrder = 1, Parent = n })
				local d = label({ Text = tostring(o.Desc or ""), TextSize = 11, TextColor3 = C.Muted, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Visible = (o.Desc or "") ~= "", Parent = n })
				new("UISizeConstraint", { MaxSize = Vector2.new(math.huge, 48) }).Parent = d
				tooltip(n, o.Desc)
				local el = {}
				function el:SetTitle(s) t.Text = tostring(s) end
				function el:SetDesc(s) d.Text = tostring(s or ""); d.Visible = d.Text ~= "" end
				function el:Destroy() n:Destroy() end
				return el
			end

			function obj:Button(o)
				local g = slot()
				local b, bs = cardRow(g, ROW, true)
				local gr = grad(C.Accent, C.Accent2, 0)
				gr.Enabled, gr.Parent = false, b
				local t = label({ Text = tostring(o.Title or ""), TextSize = 12.5, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = b })
				label({ Text = "›", Font = BOLD, TextSize = 20, TextColor3 = C.Accent2, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(24, ROW), Position = UDim2.new(1, -30, 0, 0), Parent = b })
				b.MouseEnter:Connect(function() tw(b, 0.15, { BackgroundColor3 = C.CardHi }); tw(bs, 0.15, { Color = C.Accent, Transparency = 0.45 }) end)
				b.MouseLeave:Connect(function() tw(b, 0.15, { BackgroundColor3 = C.Card }); tw(bs, 0.15, { Color = C.Outline, Transparency = 0.35 }) end)
				b.MouseButton1Down:Connect(function() gr.Enabled = true; b.BackgroundColor3 = Color3.new(1, 1, 1); b.BackgroundTransparency = 0.45 end)
				local function rel() gr.Enabled = false; b.BackgroundColor3 = C.Card; b.BackgroundTransparency = 0.05 end
				b.MouseButton1Up:Connect(rel)
				b.MouseLeave:Connect(rel)
				b.MouseButton1Click:Connect(function() safe(o.Callback) end)
				tooltip(b, o.Desc)
				local el = {}
				function el:SetTitle(s) t.Text = tostring(s) end
				function el:SetDesc() end
				function el:Destroy() b:Destroy() end
				return el
			end

			function obj:Toggle(o)
				local g = slot()
				local r = rowBtn(g, o)
				local on = o.Value and true or false
				local KOFF, KON = Color3.fromRGB(120, 120, 134), Color3.fromRGB(255, 226, 238)
				local t = label({ Text = tostring(o.Title or ""), TextSize = 12.5, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -62, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = r })
				local sw = new("Frame", { Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = C.Track, BorderSizePixel = 0, Parent = r }, { corner(10), stroke(C.Outline, 0.1, 1) })
				local fill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = on and 0 or 1, BorderSizePixel = 0, Parent = sw }, { corner(10) })
				grad(C.Accent, C.Accent2, 0).Parent = fill
				local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, on and 21 or 3, 0.5, 0), BackgroundColor3 = on and KON or KOFF, BorderSizePixel = 0, Parent = sw }, { corner(7) })
				t.TextColor3 = on and C.Text or C.Muted
				local function apply(v, silent)
					on = v and true or false
					tw(fill, 0.18, { BackgroundTransparency = on and 0 or 1 })
					tw(knob, 0.18, { Position = UDim2.new(0, on and 21 or 3, 0.5, 0), BackgroundColor3 = on and KON or KOFF })
					tw(t, 0.18, { TextColor3 = on and C.Text or C.Muted })
					if not silent then safe(o.Callback, on) end
				end
				r.MouseButton1Click:Connect(function() apply(not on) end)
				local el = {}
				function el:Set(v, silent) apply(v, silent == nil and true or silent) end
				function el:Get() return on end
				function el:SetTitle(s) t.Text = tostring(s) end
				function el:SetDesc() end
				function el:Destroy() r:Destroy() end
				return el
			end

			function obj:Slider(o)
				local g = slot(ROW + 16)
				local mn, mx, stp = o.Min or 0, o.Max or 100, o.Step or 1
				local val = math.clamp(o.Value or mn, mn, mx)
				local dec = #((tostring(stp):match("%.(%d+)")) or "")
				local r = cardRow(g, ROW + 14, false)
				local t = label({ Text = tostring(o.Title or ""), TextSize = 12.5, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -90, 0, 20), Position = UDim2.fromOffset(12, 5), Parent = r })
				local vl = label({ Text = "", Font = BOLD, TextSize = 11.5, TextColor3 = C.Accent2, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(76, 20), Position = UDim2.new(1, -88, 0, 5), Parent = r })
				local track = new("TextButton", { Size = UDim2.new(1, -28, 0, 6), Position = UDim2.new(0, 14, 1, -15), BackgroundColor3 = C.Track, AutoButtonColor = false, Text = "", BorderSizePixel = 0, Parent = r }, { corner(3) })
				local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track }, { corner(3) })
				grad(C.Accent, C.Accent2, 0).Parent = fill
				local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = track }, { corner(7), stroke(C.Accent, 0.3, 1.5) })
				local function render()
					local a = (val - mn) / math.max(mx - mn, 1e-9)
					fill.Size = UDim2.fromScale(a, 1)
					knob.Position = UDim2.fromScale(a, 0.5)
					vl.Text = string.format("%." .. dec .. "f", val) .. tostring(o.Suffix or "")
				end
				local function setVal(v, silent)
					v = math.clamp(math.floor((v - mn) / stp + 0.5) * stp + mn, mn, mx)
					if v == val then return end
					val = v
					render()
					if not silent then safe(o.Callback, val) end
				end
				local dragging = false
				local function fromX(x) setVal(mn + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1) * (mx - mn)) end
				track.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; fromX(i.Position.X) end
				end)
				conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
					if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
				end)
				conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
				end)
				render()
				tooltip(r, o.Desc)
				local el = {}
				function el:Set(v, silent) setVal(v, silent == nil and true or silent) end
				function el:Get() return val end
				function el:SetTitle(x) t.Text = tostring(x) end
				function el:SetDesc() end
				function el:Destroy() r:Destroy() end
				return el
			end

			function obj:Keybind(o)
				local g = slot()
				local r = rowBtn(g, o)
				local key = o.Value
				if type(key) == "string" then key = Enum.KeyCode[key] end
				label({ Text = tostring(o.Title or ""), TextSize = 12.5, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -112, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = r })
				local kb = new("TextLabel", { Size = UDim2.fromOffset(86, ROW - 10), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), BackgroundColor3 = C.Track, Text = key and key.Name or "None", Font = BOLD, TextSize = 11, TextColor3 = C.Text, Parent = r }, { corner(8), stroke(C.Outline, 0.2, 1) })
				local listening = false
				r.MouseButton1Click:Connect(function() listening = true; kb.Text, kb.TextColor3 = "...", C.Accent2 end)
				conns[#conns + 1] = UIS.InputBegan:Connect(function(i)
					if listening and i.UserInputType == Enum.UserInputType.Keyboard then
						listening = false
						key = i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or key
						kb.Text, kb.TextColor3 = key and key.Name or "None", C.Text
						safe(o.Callback, key)
					end
				end)
				return { Destroy = function() r:Destroy() end, SetTitle = function() end, SetDesc = function() end }
			end

			function obj:Input(o)
				local g = slot(ROW + 26)
				local r = cardRow(g, nil, false)
				r.Size, r.AutomaticSize = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y
				pad(10, 7, 10, 8).Parent = r
				list(5).Parent = r
				label({ Text = tostring(o.Title or ""), TextSize = 11.5, TextColor3 = C.Muted, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, 15), LayoutOrder = 1, Parent = r })
				local box = new("TextBox", { Size = UDim2.new(1, 0, 0, ROW - 6), BackgroundColor3 = C.Window, BackgroundTransparency = 0.1, Text = tostring(o.Value or ""), PlaceholderText = o.Placeholder or "", PlaceholderColor3 = C.Dim, Font = FONT, TextSize = 12, TextColor3 = C.Text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, Parent = r }, { corner(8), pad(10, 0, 10, 0) })
				local bs = stroke(C.Outline, 0.2, 1)
				bs.Parent = box
				box.Focused:Connect(function() tw(bs, 0.2, { Color = C.Accent, Transparency = 0 }) end)
				box.FocusLost:Connect(function() tw(bs, 0.2, { Color = C.Outline, Transparency = 0.2 }); safe(o.Callback, box.Text) end)
				tooltip(r, o.Desc)
				local el = {}
				function el:Set(s) box.Text = tostring(s) end
				function el:SetTitle() end
				function el:SetDesc() end
				function el:Destroy() r:Destroy() end
				return el
			end

			function obj:Dropdown(o)
				local g = slot()
				local vals, sel = o.Values or {}, o.Value
				local function nm(v) return type(v) == "table" and (v.Title or v.Name) or tostring(v) end
				local box, bs = rowBtn(g, o)
				label({ Text = tostring(o.Title or ""), TextSize = 12.5, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(0.5, -12, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = box })
				local cur2 = label({ Text = sel and nm(sel) or "Selecionar", TextSize = 11.5, TextColor3 = C.Muted, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(0.5, -34, 1, 0), Position = UDim2.fromScale(0.5, 0), Parent = box })
				local arrow = label({ Text = "›", Font = BOLD, TextSize = 18, TextColor3 = C.Accent2, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromOffset(20, ROW), Position = UDim2.new(1, -26, 0, 0), Rotation = 90, Parent = box })
				local popup, catcher
				local function close()
					if not popup then return end
					local p, c = popup, catcher
					popup, catcher = nil, nil
					Window.CloseMenu = nil
					tw(arrow, 0.22, { Rotation = 90 })
					tw(bs, 0.2, { Transparency = 0.35 })
					tw(p, 0.18, { Size = UDim2.fromOffset(p.AbsoluteSize.X, 0) })
					task.delay(0.19, function() p:Destroy(); c:Destroy() end)
				end
				local function openMenu()
					closeAll()
					local ap, as = box.AbsolutePosition, box.AbsoluteSize
					local n = #vals
					if n == 0 then return end
					local h = math.min(n * 29 + 8, 176)
					local vh = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y) or 720
					local below = ap.Y + as.Y + 6 + h <= vh - 6
					catcher = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 190, Parent = gui })
					catcher.MouseButton1Click:Connect(close)
					popup = new("Frame", {
						AnchorPoint = Vector2.new(0, below and 0 or 1), Position = UDim2.fromOffset(ap.X, below and ap.Y + as.Y + 5 or ap.Y - 5), Size = UDim2.fromOffset(as.X, 0),
						BackgroundColor3 = C.Title, ClipsDescendants = true, ZIndex = 200, Parent = gui,
					}, { corner(10), stroke(C.Accent, 0.4, 1.2) })
					Window.CloseMenu = close
					local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = popup }, { list(3), pad(4, 4, 4, 4) })
					for i, v in ipairs(vals) do
						local active = sel ~= nil and nm(sel) == nm(v)
						local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = active and Color3.new(1, 1, 1) or C.CardHi, BackgroundTransparency = active and 0.1 or 1, AutoButtonColor = false, Text = nm(v), Font = active and BOLD or FONT, TextSize = 12, TextColor3 = active and Color3.new(1, 1, 1) or C.Muted, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, LayoutOrder = i, Parent = sc }, { corner(7), pad(10, 0, 8, 0) })
						local gr = grad(C.Accent, C.Accent2, 0)
						gr.Enabled, gr.Parent = active, b
						b.MouseEnter:Connect(function() if not active then tw(b, 0.12, { BackgroundTransparency = 0.45, TextColor3 = C.Text }) end end)
						b.MouseLeave:Connect(function() if not active then tw(b, 0.12, { BackgroundTransparency = 1, TextColor3 = C.Muted }) end end)
						b.MouseButton1Click:Connect(function()
							sel = v
							cur2.Text = nm(v)
							close()
							safe(o.Callback, type(v) == "table" and (v.Title or v.Name) or v)
						end)
						task.delay(math.min(i * 0.02, 0.18), function() if b.Parent then tw(b, 0.2, { TextTransparency = 0 }) end end)
					end
					tw(popup, 0.24, { Size = UDim2.fromOffset(as.X, h) })
					tw(arrow, 0.25, { Rotation = -90 }, Enum.EasingStyle.Back)
					tw(bs, 0.2, { Transparency = 0.1 })
				end
				box.MouseButton1Click:Connect(function() if popup then close() else openMenu() end end)
				local el = {}
				function el:Refresh(newVals) vals = newVals or {} end
				function el:Select(v) sel = v; cur2.Text = nm(v) end
				el.Set = el.Select
				function el:SetTitle() end
				function el:SetDesc() end
				function el:Destroy() close(); box:Destroy() end
				return el
			end

			function obj:Divider() return { Destroy = function() end } end
			return obj
		end

		function Window:Tab(o)
			tabCount = tabCount + 1
			local Tab = { est = { 0, 0 }, cols = {}, gn = 0, groups = {}, stamp = 0, two = false }
			local iconKey = o.Icon or TABICON[o.Title] or "spark"
			local btnH = compact and 46 or (UIS.TouchEnabled and 38 or 36)
			local btn = new("TextButton", { Size = UDim2.new(1, 0, 0, btnH), BackgroundColor3 = C.CardHi, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", LayoutOrder = tabCount, Parent = tabList }, { corner(11) })
			local bst = stroke(C.Outline, 1, 1)
			bst.Parent = btn
			local ic = new("ImageLabel", {
				Size = UDim2.fromOffset(compact and 16 or 18, compact and 16 or 18),
				Position = compact and UDim2.new(0.5, -8, 0, 6) or UDim2.new(0, 12, 0.5, -9),
				BackgroundTransparency = 1,
				Image = resolveIcon(iconKey),
				ImageColor3 = C.Dim,
				Parent = btn,
			})
			local nl = label({
				Text = tostring(o.Title or ""),
				Font = FONT,
				TextSize = compact and 9 or 12,
				TextColor3 = C.Dim,
				TextXAlignment = compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Size = compact and UDim2.new(1, -6, 0, 14) or UDim2.new(1, -42, 1, 0),
				Position = compact and UDim2.fromOffset(3, 28) or UDim2.fromOffset(38, 0),
				Parent = btn,
			})
			local page = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = holder }, { pad(2, 2, 6, 12) })
			local cols = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page })
			for i = 1, 2 do
				Tab.cols[i] = new("Frame", {
					Size = UDim2.new(1, 0, 0, 0), Position = i == 2 and UDim2.new(0.5, 5, 0, 0) or UDim2.new(),
					AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = i == 1, Parent = cols,
				}, { list(8) })
			end
			local function paint(on)
				tw(btn, 0.2, { BackgroundTransparency = on and 0.15 or 1 })
				tw(bst, 0.2, { Transparency = on and 0.3 or 1 })
				tw(ic, 0.25, { ImageColor3 = on and Color3.new(1, 1, 1) or C.Dim })
				tw(nl, 0.25, { TextColor3 = on and C.Text or C.Dim })
			end
			function Tab:Select()
				if cur == Tab then return end
				if cur then cur.Page.Visible = false; cur.Paint(false) end
				cur = Tab
				paint(true)
				page.Position = UDim2.fromOffset(0, 18)
				page.Visible = true
				veil.BackgroundTransparency = 0
				tw(veil, 0.3, { BackgroundTransparency = 1 })
				tw(page, 0.35, { Position = UDim2.fromOffset(0, 0) })
			end
			Tab.Page, Tab.Paint = page, paint
			btn.MouseButton1Click:Connect(function() Tab:Select() end)
			btn.MouseEnter:Connect(function() if cur ~= Tab then tw(btn, 0.15, { BackgroundTransparency = 0.7 }); tw(ic, 0.15, { ImageColor3 = C.Muted }); tw(nl, 0.15, { TextColor3 = C.Muted }) end end)
			btn.MouseLeave:Connect(function() if cur ~= Tab then tw(btn, 0.15, { BackgroundTransparency = 1 }); tw(ic, 0.15, { ImageColor3 = C.Dim }); tw(nl, 0.15, { TextColor3 = C.Dim }) end end)

			-- distribuição: 2 colunas só quando há conteúdo suficiente; poucas opções ficam em coluna única, largura total
			local function place(g)
				local ci = (Tab.two and Tab.est[2] < Tab.est[1]) and 2 or 1
				g.ci = ci
				Tab.est[ci] = Tab.est[ci] + g.h + 8
				g.card.Parent = Tab.cols[ci]
			end
			function Tab.layout()
				local live, total = {}, 0
				for _, g in ipairs(Tab.groups) do
					if not g.dead then live[#live + 1] = g; total = total + g.h end
				end
				Tab.two = ncols == 2 and #live >= 2 and total >= (ROW + 6) * 7
				Tab.est[1], Tab.est[2] = 0, 0
				Tab.cols[1].Size = Tab.two and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)
				Tab.cols[2].Size = UDim2.new(0.5, -5, 0, 0)
				Tab.cols[2].Visible = Tab.two
				for _, g in ipairs(live) do place(g) end
			end
			function Tab.touch()
				Tab.stamp = Tab.stamp + 1
				local s = Tab.stamp
				task.delay(0.25, function() if s == Tab.stamp and cols.Parent then Tab.layout() end end)
			end

			local function newGroup(title)
				Tab.gn = Tab.gn + 1
				local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = Tab.gn }, { list(6) })
				local g = { card = card, ci = 1, n = 0, h = 0, tab = Tab }
				if title and title ~= "" then
					g.n = 1
					g.h = 24
					label({ Text = tostring(title), Font = BOLD, TextSize = 13.5, TextColor3 = C.Text, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, Parent = card })
				end
				Tab.groups[#Tab.groups + 1] = g
				Tab.touch()
				return g
			end
			local curGroup
			methods(Tab, function()
				if not curGroup then curGroup = newGroup(nil) end
				return curGroup
			end)
			function Tab:Section(so)
				local g = newGroup(so.Title)
				curGroup = g
				local sec = { Destroy = function() g.dead = true; g.card:Destroy() end }
				methods(sec, function() return g end)
				return sec
			end
			function Tab:Divider() curGroup = nil return { Destroy = function() end } end
			Window.Tabs[o.Title or tabCount] = Tab
			if not cur then Tab:Select() end
			return Tab
		end

		conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
			if not gp and i.KeyCode == toggleKey then setOpen(not shell.Visible) end
		end)
		function Window:SetToggleKey(k) if typeof(k) == "EnumItem" then toggleKey = k end end
		function Window:SetIconSize() end
		function Window:EditOpenButton(o) o = o or {}; if o.Icon then fab.Image = o.Icon end end
		function Window:SetTitle(t) titleLbl.Text = tostring(t) end
		function Window:Toggle() setOpen(not shell.Visible) end
		function Window:SelectTab(k) local t = type(k) == "table" and k or Window.Tabs[k]; if t then t:Select() end end
		function Window:Open() setOpen(true) end
		function Window:Close() setOpen(false) end
		function Window:Destroy()
			if genv.__DripUIWin == Window then genv.__DripUIWin = nil end
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			pcall(function() blur:Destroy() end)
			pcall(function() gui:Destroy() end)
		end
		UI.Win = Window
		genv.__DripUIWin = Window
		shell.Visible = false
		setOpen(true)
		return Window
	end
	function UI:Create(cfg) return self:CreateWindow(cfg) end
	return UI
end
local lib = DripUI()
local genv = (type(getgenv) == "function" and getgenv()) or _G
genv.DripUI = lib
return lib
