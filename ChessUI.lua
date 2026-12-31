--[[
	ChessUI v1.2 — Full Chess Style
	Themes: ChessGray | ChessClassic | Crimson
	Sounds | Timers | Algebraic labels | Grid sections | Castling | En passant hover | Promotion | Captured counters
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

local ChessUI = {}
ChessUI.__index = ChessUI

-- SOUNDS
local SFX = {
	Move     = 140328930064176,
	Capture  = 109239080496907,
	Check    = 115636363867751,
	Castle   = 72791776642892,
	Promote  = 113931580693212,
	Click    = 80217974944172,
	Hover    = 82664691035175
}

local function PlaySFX(id, vol)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. tostring(id)
	s.Volume = vol or 0.6
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	task.delay(3, function() if s then s:Destroy() end end)
end

-- THEMES
local Themes = {
	ChessGray = {
		Bg = Color3.fromRGB(42, 42, 48),
		Top = Color3.fromRGB(28, 78, 155),
		Text = Color3.fromRGB(255, 255, 255),
		Element = Color3.fromRGB(52, 52, 58),
		Accent = Color3.fromRGB(70, 130, 210),
		Board = Color3.fromRGB(210, 210, 215),
		BoardDark = Color3.fromRGB(28, 28, 32),
		Glow = Color3.fromRGB(100, 160, 255)
	},
	ChessClassic = {
		Bg = Color3.fromRGB(58, 38, 24),
		Top = Color3.fromRGB(38, 24, 14),
		Text = Color3.fromRGB(255, 250, 235),
		Element = Color3.fromRGB(78, 52, 32),
		Accent = Color3.fromRGB(175, 135, 75),
		Board = Color3.fromRGB(235, 215, 175),
		BoardDark = Color3.fromRGB(85, 52, 28),
		Glow = Color3.fromRGB(220, 180, 100)
	},
	Crimson = {
		Bg = Color3.fromRGB(22, 22, 26),
		Top = Color3.fromRGB(130, 18, 38),
		Text = Color3.fromRGB(255, 255, 255),
		Element = Color3.fromRGB(36, 36, 42),
		Accent = Color3.fromRGB(190, 35, 55),
		Board = Color3.fromRGB(175, 175, 180),
		BoardDark = Color3.fromRGB(12, 12, 15),
		Glow = Color3.fromRGB(255, 70, 90)
	}
}

local function CTween(obj, props, t, style, dir)
	style = style or Enum.EasingStyle.Quint
	dir = dir or Enum.EasingDirection.Out
	local tw = TS:Create(obj, TweenInfo.new(t or 0.28, style, dir), props)
	tw:Play()
	return tw
end

local files = {"a","b","c","d","e","f","g","h"}
local ranks = {"1","2","3","4","5","6","7","8"}
local function nextSquare(i)
	i = ((i - 1) % 64) + 1
	local f = files[((i-1) % 8) + 1]
	local r = ranks[math.floor((i-1)/8) + 1]
	return f .. r
end

local function FallText(parent, text, color)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 120, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = color or Color3.new(1,1,1)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.Parent = parent
	lbl.Position = UDim2.new(0, math.random(8, math.max(20, parent.AbsoluteSize.X-80)), 0, 4)
	lbl.Rotation = math.random(-8,8)
	CTween(lbl, {Position = UDim2.new(0, lbl.Position.X.Offset + math.random(-20,20), 0, 70), TextTransparency = 1, Rotation = math.random(-25,25)}, 0.7, Enum.EasingStyle.Quad)
	task.delay(10, function() if lbl and lbl.Parent then lbl:Destroy() end end)
end

local function PlayIntro(parent, theme)
	local intro = Instance.new("Frame")
	intro.Size = UDim2.new(1,0,1,0)
	intro.BackgroundColor3 = Color3.fromRGB(8,8,10)
	intro.BorderSizePixel = 0
	intro.ZIndex = 100
	intro.Parent = parent

	local size, gap = 36, 4
	local positions = {
		UDim2.new(0.5, -size-gap/2, 0.5, -size-gap/2),
		UDim2.new(0.5, gap/2, 0.5, -size-gap/2),
		UDim2.new(0.5, -size-gap/2, 0.5, gap/2),
		UDim2.new(0.5, gap/2, 0.5, gap/2)
	}
	local colors = {theme.Board, theme.BoardDark, theme.BoardDark, theme.Board}
	local squares = {}
	for i=1,4 do
		local s = Instance.new("Frame")
		s.Size = UDim2.new(0,size,0,size)
		s.Position = positions[i]
		s.BackgroundColor3 = colors[i]
		s.BorderSizePixel = 0
		s.AnchorPoint = Vector2.new(0.5,0.5)
		s.ZIndex = 101
		Instance.new("UICorner", s).CornerRadius = UDim.new(0,3)
		s.Parent = intro
		squares[i] = s
	end

	local rook = Instance.new("ImageLabel")
	rook.Size = UDim2.new(0,28,0,28)
	rook.Position = UDim2.new(0.5, gap/2+size/2, 0.5, -size-gap/2+size/2)
	rook.AnchorPoint = Vector2.new(0.5,0.5)
	rook.BackgroundTransparency = 1
	rook.Image = "rbxassetid://12414179601"
	rook.ZIndex = 103
	rook.Parent = intro

	local pawn = Instance.new("ImageLabel")
	pawn.Size = UDim2.new(0,24,0,24)
	pawn.Position = UDim2.new(0.5, gap/2+size/2, 0.5, -size-gap/2+size/2+14)
	pawn.AnchorPoint = Vector2.new(0.5,0.5)
	pawn.BackgroundTransparency = 1
	pawn.Image = "rbxassetid://12414175554"
	pawn.ZIndex = 102
	pawn.Parent = intro

	task.wait(0.35)
	for _,s in ipairs(squares) do
		CTween(s, {Position = UDim2.new(0.5,0,0.5,0), Size = UDim2.new(0,22,0,22), Rotation = 45}, 0.4, Enum.EasingStyle.Back)
	end
	CTween(rook, {ImageTransparency = 1, Size = UDim2.new(0,10,0,10)}, 0.3)
	CTween(pawn, {ImageTransparency = 1, Size = UDim2.new(0,8,0,8)}, 0.3)
	task.wait(0.55)
	for i,s in ipairs(squares) do
		CTween(s, {Position = positions[i], Size = UDim2.new(0,size,0,size), Rotation = 0}, 0.4, Enum.EasingStyle.Back)
	end
	CTween(rook, {ImageTransparency = 0, Size = UDim2.new(0,28,0,28)}, 0.35)
	CTween(pawn, {ImageTransparency = 0, Size = UDim2.new(0,24,0,24)}, 0.35)
	task.wait(0.55)
	CTween(intro, {BackgroundTransparency = 1}, 0.35)
	for _,s in ipairs(squares) do CTween(s, {BackgroundTransparency = 1}, 0.3) end
	CTween(rook, {ImageTransparency = 1}, 0.25)
	CTween(pawn, {ImageTransparency = 1}, 0.25)
	task.wait(0.4)
	intro:Destroy()
end

function ChessUI:KeySystem(opts)
	opts = opts or {}
	local valid = opts.Keys or {"chess"}
	local title = opts.Title or "ChessUI Key"
	local theme = Themes[opts.Theme or "ChessGray"] or Themes.ChessGray
	local done, result = false, false

	local sg = Instance.new("ScreenGui")
	sg.Name = "ChessKeySystem"
	sg.ResetOnSpawn = false
	sg.Parent = CoreGui

	local main = Instance.new("Frame")
	main.Size = UDim2.new(0,340,0,170)
	main.Position = UDim2.new(0.5,-170,0.5,-85)
	main.BackgroundColor3 = theme.Bg
	main.BorderSizePixel = 0
	main.Parent = sg
	Instance.new("UICorner", main).CornerRadius = UDim.new(0,10)

	local top = Instance.new("Frame")
	top.Size = UDim2.new(1,0,0,42)
	top.BackgroundColor3 = theme.Top
	top.BorderSizePixel = 0
	top.Parent = main
	Instance.new("UICorner", top).CornerRadius = UDim.new(0,10)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1,-20,1,0)
	titleLbl.Position = UDim2.new(0,14,0,0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = theme.Text
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 16
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = top

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1,-40,0,36)
	box.Position = UDim2.new(0,20,0,60)
	box.BackgroundColor3 = theme.Element
	box.Text = ""
	box.PlaceholderText = "Enter key..."
	box.TextColor3 = theme.Text
	box.PlaceholderColor3 = Color3.fromRGB(140,140,150)
	box.Font = Enum.Font.Gotham
	box.TextSize = 14
	box.ClearTextOnFocus = false
	box.Parent = main
	Instance.new("UICorner", box).CornerRadius = UDim.new(0,6)

	local submit = Instance.new("TextButton")
	submit.Size = UDim2.new(1,-40,0,34)
	submit.Position = UDim2.new(0,20,0,110)
	submit.BackgroundColor3 = theme.Accent
	submit.Text = "Submit"
	submit.TextColor3 = theme.Text
	submit.Font = Enum.Font.GothamBold
	submit.TextSize = 14
	submit.AutoButtonColor = false
	submit.Parent = main
	Instance.new("UICorner", submit).CornerRadius = UDim.new(0,6)

	submit.MouseEnter:Connect(function() CTween(submit, {BackgroundColor3 = theme.Glow}, 0.2) end)
	submit.MouseLeave:Connect(function() CTween(submit, {BackgroundColor3 = theme.Accent}, 0.2) end)

	local function check()
		for _,v in ipairs(valid) do
			if box.Text == v then
				result = true
				done = true
				PlaySFX(SFX.Promote)
				CTween(main, {Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1}, 0.3)
				task.wait(0.35)
				sg:Destroy()
				return
			end
		end
		PlaySFX(SFX.Check)
		CTween(box, {BackgroundColor3 = Color3.fromRGB(180,40,40)}, 0.15)
		task.wait(0.2)
		CTween(box, {BackgroundColor3 = theme.Element}, 0.2)
		box.Text = ""
	end

	submit.MouseButton1Click:Connect(check)
	box.FocusLost:Connect(function(e) if e then check() end end)
	while not done do task.wait() end
	return result
end

function ChessUI.new(opts)
	opts = opts or {}
	local themeName = opts.Theme or "ChessGray"
	local theme = Themes[themeName] or Themes.ChessGray
	local title = opts.Title or "ChessUI"

	local self = setmetatable({}, ChessUI)
	self.Theme = theme
	self.ThemeName = themeName
	self.Pages = {}
	self.CurrentPage = nil
	self.Toggles = {}
	self.SquareCounter = 0
	self.CapturedWhite = 0
	self.CapturedBlack = 0
	self.ClockTime = 600

	local sg = Instance.new("ScreenGui")
	sg.Name = "ChessUI_" .. HS:GenerateGUID(false):sub(1,8)
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = CoreGui
	self.Gui = sg

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = UDim2.new(0,540,0,400)
	main.Position = UDim2.new(0.5,-270,0.5,-200)
	main.BackgroundColor3 = theme.Bg
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = sg
	Instance.new("UICorner", main).CornerRadius = UDim.new(0,10)
	self.Main = main

	local function corner(pos, col)
		local c = Instance.new("Frame")
		c.Size = UDim2.new(0,18,0,18)
		c.Position = pos
		c.BackgroundColor3 = col
		c.BorderSizePixel = 0
		c.ZIndex = 0
		c.Parent = main
		Instance.new("UICorner", c).CornerRadius = UDim.new(0,4)
	end
	corner(UDim2.new(0,6,0,6), theme.Board)
	corner(UDim2.new(1,-24,0,6), theme.BoardDark)
	corner(UDim2.new(0,6,1,-24), theme.BoardDark)
	corner(UDim2.new(1,-24,1,-24), theme.Board)

	local top = Instance.new("Frame")
	top.Name = "TopBar"
	top.Size = UDim2.new(1,0,0,42)
	top.BackgroundColor3 = theme.Top
	top.BorderSizePixel = 0
	top.Parent = main
	Instance.new("UICorner", top).CornerRadius = UDim.new(0,10)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0,160,1,0)
	titleLbl.Position = UDim2.new(0,12,0,0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = theme.Text
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 15
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = top

	local clockW = Instance.new("TextLabel")
	clockW.Size = UDim2.new(0,70,0,24)
	clockW.Position = UDim2.new(0,180,0.5,-12)
	clockW.BackgroundColor3 = theme.Element
	clockW.Text = "10:00"
	clockW.TextColor3 = theme.Text
	clockW.Font = Enum.Font.GothamBold
	clockW.TextSize = 13
	clockW.Parent = top
	Instance.new("UICorner", clockW).CornerRadius = UDim.new(0,5)

	local clockB = Instance.new("TextLabel")
	clockB.Size = UDim2.new(0,70,0,24)
	clockB.Position = UDim2.new(0,260,0.5,-12)
	clockB.BackgroundColor3 = theme.BoardDark
	clockB.Text = "10:00"
	clockB.TextColor3 = theme.Text
	clockB.Font = Enum.Font.GothamBold
	clockB.TextSize = 13
	clockB.Parent = top
	Instance.new("UICorner", clockB).CornerRadius = UDim.new(0,5)

	local capW = Instance.new("TextLabel")
	capW.Size = UDim2.new(0,40,0,20)
	capW.Position = UDim2.new(0,340,0.5,-10)
	capW.BackgroundTransparency = 1
	capW.Text = "♙0"
	capW.TextColor3 = theme.Board
	capW.Font = Enum.Font.GothamBold
	capW.TextSize = 14
	capW.Parent = top

	local capB = Instance.new("TextLabel")
	capB.Size = UDim2.new(0,40,0,20)
	capB.Position = UDim2.new(0,380,0.5,-10)
	capB.BackgroundTransparency = 1
	capB.Text = "♟0"
	capB.TextColor3 = theme.BoardDark
	capB.Font = Enum.Font.GothamBold
	capB.TextSize = 14
	capB.Parent = top

	self.ClockW = clockW
	self.ClockB = clockB
	self.CapW = capW
	self.CapB = capB

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.new(0,28,0,28)
	minBtn.Position = UDim2.new(1,-68,0.5,-14)
	minBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
	minBtn.BackgroundTransparency = 0.85
	minBtn.Text = "–"
	minBtn.TextColor3 = theme.Text
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 18
	minBtn.AutoButtonColor = false
	minBtn.Parent = top
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0,6)
	minBtn.MouseEnter:Connect(function() CTween(minBtn, {Rotation = 12, BackgroundTransparency = 0.6}, 0.2, Enum.EasingStyle.Back) end)
	minBtn.MouseLeave:Connect(function() CTween(minBtn, {Rotation = 0, BackgroundTransparency = 0.85}, 0.2) end)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0,28,0,28)
	closeBtn.Position = UDim2.new(1,-34,0.5,-14)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
	closeBtn.BackgroundTransparency = 0.85
	closeBtn.Text = "×"
	closeBtn.TextColor3 = theme.Text
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 18
	closeBtn.AutoButtonColor = false
	closeBtn.Parent = top
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0,6)
	closeBtn.MouseEnter:Connect(function() CTween(closeBtn, {Rotation = 180, BackgroundTransparency = 0.5}, 0.35, Enum.EasingStyle.Back) end)
	closeBtn.MouseLeave:Connect(function() CTween(closeBtn, {Rotation = 0, BackgroundTransparency = 0.85}, 0.3) end)
	closeBtn.MouseButton1Click:Connect(function()
		PlaySFX(SFX.Castle)
		CTween(main, {Position = main.Position + UDim2.new(0,-40,0,0)}, 0.15)
		task.wait(0.15)
		CTween(main, {Position = main.Position + UDim2.new(0,80,0,0)}, 0.15)
		task.wait(0.15)
		CTween(main, {Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1}, 0.3)
		task.wait(0.35)
		sg:Destroy()
	end)

	local dragging, dragStart, startPos
	top.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)

	local side = Instance.new("Frame")
	side.Name = "Side"
	side.Size = UDim2.new(0,130,1,-52)
	side.Position = UDim2.new(0,8,0,46)
	side.BackgroundColor3 = theme.Element
	side.BorderSizePixel = 0
	side.Parent = main
	Instance.new("UICorner", side).CornerRadius = UDim.new(0,8)

	local sideList = Instance.new("UIListLayout")
	sideList.Padding = UDim.new(0,6)
	sideList.SortOrder = Enum.SortOrder.LayoutOrder
	sideList.Parent = side

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0,8)
	pad.PaddingLeft = UDim.new(0,6)
	pad.PaddingRight = UDim.new(0,6)
	pad.Parent = side

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.new(1,-150,1,-58)
	content.Position = UDim2.new(0,146,0,50)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
	content.Parent = main
	self.Content = content

	local minimized = false
	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		PlaySFX(SFX.Move)
		if minimized then
			CTween(main, {Size = UDim2.new(0,540,0,42)}, 0.3)
		else
			CTween(main, {Size = UDim2.new(0,540,0,400)}, 0.3)
		end
	end)

	task.spawn(function()
		while main.Parent do
			task.wait(1)
			self.ClockTime = math.max(0, self.ClockTime - 1)
			local m = math.floor(self.ClockTime / 60)
			local s = self.ClockTime % 60
			clockW.Text = string.format("%d:%02d", m, s)
		end
	end)

	task.spawn(function() PlayIntro(sg, theme) end)

	self:AddPage({Title = "Info"})
	local infoPage = self.Pages["Info"]
	local infoSec = infoPage:AddSection({Title = "Changelogs"})

	local headerFrame = Instance.new("Frame")
	headerFrame.Size = UDim2.new(1,-12,0,120)
	headerFrame.BackgroundColor3 = theme.Element
	headerFrame.BorderSizePixel = 0
	headerFrame.ClipsDescendants = true
	headerFrame.Parent = infoSec.Container
	Instance.new("UICorner", headerFrame).CornerRadius = UDim.new(0,8)

	local headerLeft = Instance.new("Frame")
	headerLeft.Size = UDim2.new(1,0,1,0)
	headerLeft.BackgroundTransparency = 1
	headerLeft.Parent = headerFrame

	local headerTitle = Instance.new("TextLabel")
	headerTitle.Size = UDim2.new(1,-50,0,30)
	headerTitle.Position = UDim2.new(0,12,0,10)
	headerTitle.BackgroundTransparency = 1
	headerTitle.Text = "hi."
	headerTitle.TextColor3 = theme.Text
	headerTitle.Font = Enum.Font.GothamBold
	headerTitle.TextSize = 18
	headerTitle.TextXAlignment = Enum.TextXAlignment.Left
	headerTitle.Parent = headerLeft

	local headerSub = Instance.new("TextLabel")
	headerSub.Size = UDim2.new(1,-50,0,60)
	headerSub.Position = UDim2.new(0,12,0,42)
	headerSub.BackgroundTransparency = 1
	headerSub.Text = "v1.2 Chess Style\nTimers • Algebraic • Grid • Castling\nEn passant • Promotion • SFX"
	headerSub.TextColor3 = Color3.fromRGB(180,180,190)
	headerSub.Font = Enum.Font.Gotham
	headerSub.TextSize = 13
	headerSub.TextXAlignment = Enum.TextXAlignment.Left
	headerSub.TextYAlignment = Enum.TextYAlignment.Top
	headerSub.Parent = headerLeft

	local arrow = Instance.new("TextButton")
	arrow.Size = UDim2.new(0,32,0,32)
	arrow.Position = UDim2.new(1,-42,0.5,-16)
	arrow.BackgroundColor3 = theme.Accent
	arrow.Text = "→"
	arrow.TextColor3 = theme.Text
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 16
	arrow.AutoButtonColor = false
	arrow.Parent = headerLeft
	Instance.new("UICorner", arrow).CornerRadius = UDim.new(0,6)

	local detailLeft = Instance.new("Frame")
	detailLeft.Size = UDim2.new(1,0,1,0)
	detailLeft.Position = UDim2.new(1,0,0,0)
	detailLeft.BackgroundTransparency = 1
	detailLeft.Parent = headerFrame

	local detailText = Instance.new("TextLabel")
	detailText.Size = UDim2.new(1,-24,1,-20)
	detailText.Position = UDim2.new(0,12,0,10)
	detailText.BackgroundTransparency = 1
	detailText.Text = "• Chess move transitions\n• Square grid sections\n• Captured counters\n• Check flash + SFX\n• Algebraic button labels\n• King/Queen page split\n• En passant hover jump\n• Castling close anim\n• Dual clocks\n• Promotion dropdown"
	detailText.TextColor3 = theme.Text
	detailText.Font = Enum.Font.Gotham
	detailText.TextSize = 13
	detailText.TextXAlignment = Enum.TextXAlignment.Left
	detailText.TextYAlignment = Enum.TextYAlignment.Top
	detailText.Parent = detailLeft

	local showingDetail = false
	arrow.MouseButton1Click:Connect(function()
		showingDetail = not showingDetail
		PlaySFX(SFX.Move)
		if showingDetail then
			CTween(headerLeft, {Position = UDim2.new(-1,0,0,0)}, 0.35, Enum.EasingStyle.Quint)
			CTween(detailLeft, {Position = UDim2.new(0,0,0,0)}, 0.35, Enum.EasingStyle.Quint)
			arrow.Text = "←"
		else
			CTween(headerLeft, {Position = UDim2.new(0,0,0,0)}, 0.35, Enum.EasingStyle.Quint)
			CTween(detailLeft, {Position = UDim2.new(1,0,0,0)}, 0.35, Enum.EasingStyle.Quint)
			arrow.Text = "→"
		end
	end)
	arrow.MouseEnter:Connect(function() CTween(arrow, {BackgroundColor3 = theme.Glow}, 0.2) end)
	arrow.MouseLeave:Connect(function() CTween(arrow, {BackgroundColor3 = theme.Accent}, 0.2) end)

	return self
end

function ChessUI:AddPage(opts)
	opts = opts or {}
	local title = opts.Title or "Page"
	local theme = self.Theme
	local side = title:lower():find("queen") and "Q" or "K"

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1,0,0,32)
	btn.BackgroundColor3 = theme.Bg
	btn.BackgroundTransparency = 0.4
	btn.Text = (side == "Q" and "♛ " or "♚ ") .. title
	btn.TextColor3 = theme.Text
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn.AutoButtonColor = false
	btn.Parent = self.Main.Side
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

	local page = Instance.new("ScrollingFrame")
	page.Name = title
	page.Size = UDim2.new(1,0,1,0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = theme.Accent
	page.CanvasSize = UDim2.new(0,0,0,0)
	page.Visible = false
	page.Parent = self.Content

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0,8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = page

	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingTop = UDim.new(0,4)
	pagePad.PaddingRight = UDim.new(0,6)
	pagePad.Parent = page

	local pageObj = {Button = btn, Frame = page, Sections = {}, Library = self}

	function pageObj:AddSection(sOpts)
		sOpts = sOpts or {}
		local secTitle = sOpts.Title or "Section"
		local theme = self.Library.Theme

		local sec = Instance.new("Frame")
		sec.Size = UDim2.new(1,-4,0,36)
		sec.BackgroundColor3 = theme.Element
		sec.BorderSizePixel = 0
		sec.ClipsDescendants = true
		sec.Parent = page
		Instance.new("UICorner", sec).CornerRadius = UDim.new(0,8)

		local grid = Instance.new("Frame")
		grid.Size = UDim2.new(1,0,1,0)
		grid.BackgroundTransparency = 1
		grid.ZIndex = 0
		grid.Parent = sec
		for r=0,3 do
			for c=0,5 do
				local cell = Instance.new("Frame")
				cell.Size = UDim2.new(0,28,0,28)
				cell.Position = UDim2.new(0, c*28, 0, r*28)
				cell.BackgroundColor3 = ((r+c)%2==0) and theme.Board or theme.BoardDark
				cell.BackgroundTransparency = 0.92
				cell.BorderSizePixel = 0
				cell.Parent = grid
			end
		end

		local secTitleLbl = Instance.new("TextLabel")
		secTitleLbl.Size = UDim2.new(1,-16,0,28)
		secTitleLbl.Position = UDim2.new(0,10,0,4)
		secTitleLbl.BackgroundTransparency = 1
		secTitleLbl.Text = secTitle
		secTitleLbl.TextColor3 = theme.Text
		secTitleLbl.Font = Enum.Font.GothamBold
		secTitleLbl.TextSize = 13
		secTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
		secTitleLbl.ZIndex = 2
		secTitleLbl.Parent = sec

		local container = Instance.new("Frame")
		container.Name = "Container"
		container.Size = UDim2.new(1,-12,0,0)
		container.Position = UDim2.new(0,6,0,32)
		container.BackgroundTransparency = 1
		container.ZIndex = 2
		container.Parent = sec

		local cList = Instance.new("UIListLayout")
		cList.Padding = UDim.new(0,6)
		cList.SortOrder = Enum.SortOrder.LayoutOrder
		cList.Parent = container

		local sectionObj = {Frame = sec, Container = container, Modules = {}}

		local function resize()
			local h = 36
			for _,m in ipairs(sectionObj.Modules) do
				h = h + (m.AbsoluteSize and m.AbsoluteSize.Y or 32) + 6
			end
			sec.Size = UDim2.new(1,-4,0,h)
			page.CanvasSize = UDim2.new(0,0,0, list.AbsoluteContentSize.Y + 20)
		end

		function sectionObj:AddButton(bOpts)
			bOpts = bOpts or {}
			local bTitle = bOpts.Title or "Button"
			local callback = bOpts.Callback or function() end
			self.Library.SquareCounter = self.Library.SquareCounter + 1
			local sq = nextSquare(self.Library.SquareCounter)

			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1,0,0,32)
			b.BackgroundColor3 = theme.Bg
			b.Text = sq .. "  " .. bTitle
			b.TextColor3 = theme.Text
			b.Font = Enum.Font.Gotham
			b.TextSize = 13
			b.AutoButtonColor = false
			b.ZIndex = 2
			b.Parent = container
			Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
			table.insert(sectionObj.Modules, b)

			b.MouseEnter:Connect(function()
				PlaySFX(SFX.Hover, 0.25)
				CTween(b, {Position = b.Position + UDim2.new(0,0,0,-4), BackgroundColor3 = theme.Accent}, 0.15, Enum.EasingStyle.Back)
			end)
			b.MouseLeave:Connect(function()
				CTween(b, {Position = UDim2.new(0,0,0,0), BackgroundColor3 = theme.Bg}, 0.15)
			end)
			b.MouseButton1Click:Connect(function()
				PlaySFX(SFX.Move)
				CTween(b, {Size = UDim2.new(1,-4,0,28)}, 0.08)
				task.wait(0.08)
				CTween(b, {Size = UDim2.new(1,0,0,32)}, 0.12, Enum.EasingStyle.Back)
				callback()
			end)
			resize()
			return b
		end

		function sectionObj:AddToggle(tOpts)
			tOpts = tOpts or {}
			local tTitle = tOpts.Title or "Toggle"
			local default = tOpts.Default or false
			local callback = tOpts.Callback or function() end
			local flag = tOpts.Flag or tTitle
			local state = default
			self.Library.Toggles[flag] = state

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1,0,0,32)
			frame.BackgroundColor3 = theme.Bg
			frame.BorderSizePixel = 0
			frame.ZIndex = 2
			frame.Parent = container
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)
			table.insert(sectionObj.Modules, frame)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1,-60,1,0)
			lbl.Position = UDim2.new(0,10,0,0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tTitle
			lbl.TextColor3 = theme.Text
			lbl.Font = Enum.Font.Gotham
			lbl.TextSize = 13
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local track = Instance.new("Frame")
			track.Size = UDim2.new(0,42,0,20)
			track.Position = UDim2.new(1,-52,0.5,-10)
			track.BackgroundColor3 = theme.Element
			track.BorderSizePixel = 0
			track.Parent = frame
			Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)

			local marker = Instance.new("Frame")
			marker.Size = UDim2.new(0,16,0,16)
			marker.Position = UDim2.new(0,2,0.5,-8)
			marker.BackgroundColor3 = theme.Text
			marker.BorderSizePixel = 0
			marker.Parent = track
			Instance.new("UICorner", marker).CornerRadius = UDim.new(1,0)

			local glow = Instance.new("UIStroke")
			glow.Color = theme.Glow
			glow.Thickness = 0
			glow.Transparency = 1
			glow.Parent = marker

			local function set(val, fire)
				state = val
				self.Library.Toggles[flag] = state
				if state then
					PlaySFX(SFX.Check)
					CTween(frame, {BackgroundColor3 = Color3.fromRGB(220,60,60)}, 0.1)
					task.delay(0.12, function() CTween(frame, {BackgroundColor3 = theme.Bg}, 0.2) end)
					CTween(marker, {Position = UDim2.new(1,-18,0.5,-8), BackgroundColor3 = theme.Accent}, 0.22, Enum.EasingStyle.Back)
					CTween(track, {BackgroundColor3 = theme.Accent}, 0.22)
					self.Library.CapturedWhite = self.Library.CapturedWhite + 1
					self.Library.CapW.Text = "♙" .. self.Library.CapturedWhite
				else
					PlaySFX(SFX.Move)
					CTween(marker, {Position = UDim2.new(0,2,0.5,-8), BackgroundColor3 = theme.Text}, 0.22, Enum.EasingStyle.Back)
					CTween(track, {BackgroundColor3 = theme.Element}, 0.22)
				end
				if fire ~= false then callback(state) end
			end
			set(default, false)

			frame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then set(not state) end
			end)
			marker.MouseEnter:Connect(function() CTween(glow, {Thickness = 3, Transparency = 0.3}, 0.2) end)
			marker.MouseLeave:Connect(function() CTween(glow, {Thickness = 0, Transparency = 1}, 0.2) end)
			resize()
			return {Set = set, Get = function() return state end, Flag = flag}
		end

		function sectionObj:AddTextbox(tbOpts)
			tbOpts = tbOpts or {}
			local tbTitle = tbOpts.Title or "Textbox"
			local default = tbOpts.Default or ""
			local callback = tbOpts.Callback or function() end

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1,0,0,32)
			frame.BackgroundColor3 = theme.Bg
			frame.BorderSizePixel = 0
			frame.ClipsDescendants = true
			frame.ZIndex = 2
			frame.Parent = container
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)
			table.insert(sectionObj.Modules, frame)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.4,0,1,0)
			lbl.Position = UDim2.new(0,10,0,0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tbTitle
			lbl.TextColor3 = theme.Text
			lbl.Font = Enum.Font.Gotham
			lbl.TextSize = 13
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0.5,-10,0,22)
			box.Position = UDim2.new(0.48,0,0.5,-11)
			box.BackgroundColor3 = theme.Element
			box.Text = default
			box.PlaceholderText = "..."
			box.TextColor3 = theme.Text
			box.PlaceholderColor3 = Color3.fromRGB(130,130,140)
			box.Font = Enum.Font.Gotham
			box.TextSize = 12
			box.ClearTextOnFocus = false
			box.Parent = frame
			Instance.new("UICorner", box).CornerRadius = UDim.new(0,5)

			local last = default
			box:GetPropertyChangedSignal("Text"):Connect(function()
				local new = box.Text
				if #new < #last then
					local rem = last:sub(#new+1)
					if #rem > 0 then FallText(frame, rem, theme.Accent) end
				end
				last = new
				callback(new)
			end)
			box.Focused:Connect(function() CTween(box, {Size = UDim2.new(0.55,-10,0,22)}, 0.2) end)
			box.FocusLost:Connect(function() CTween(box, {Size = UDim2.new(0.5,-10,0,22)}, 0.2) callback(box.Text, true) end)
			resize()
			return box
		end

		function sectionObj:AddSlider(sOpts)
			sOpts = sOpts or {}
			local sTitle = sOpts.Title or "Slider"
			local min = sOpts.Min or 0
			local max = sOpts.Max or 100
			local default = sOpts.Default or min
			local callback = sOpts.Callback or function() end

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1,0,0,48)
			frame.BackgroundColor3 = theme.Bg
			frame.BorderSizePixel = 0
			frame.ZIndex = 2
			frame.Parent = container
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)
			table.insert(sectionObj.Modules, frame)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.7,0,0,20)
			lbl.Position = UDim2.new(0,10,0,4)
			lbl.BackgroundTransparency = 1
			lbl.Text = sTitle
			lbl.TextColor3 = theme.Text
			lbl.Font = Enum.Font.Gotham
			lbl.TextSize = 13
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local valLbl = Instance.new("TextLabel")
			valLbl.Size = UDim2.new(0.25,0,0,20)
			valLbl.Position = UDim2.new(0.72,0,0,4)
			valLbl.BackgroundTransparency = 1
			valLbl.Text = tostring(default)
			valLbl.TextColor3 = theme.Accent
			valLbl.Font = Enum.Font.GothamBold
			valLbl.TextSize = 13
			valLbl.TextXAlignment = Enum.TextXAlignment.Right
			valLbl.Parent = frame

			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1,-20,0,6)
			bar.Position = UDim2.new(0,10,0,32)
			bar.BackgroundColor3 = theme.Element
			bar.BorderSizePixel = 0
			bar.Parent = frame
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
			fill.BackgroundColor3 = theme.Accent
			fill.BorderSizePixel = 0
			fill.Parent = bar
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)

			local dragging = false
			bar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
			end)
			UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
			end)
			UIS.InputChanged:Connect(function(input)
				if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
					local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
					local val = math.floor(min + (max-min)*rel + 0.5)
					fill.Size = UDim2.new(rel,0,1,0)
					valLbl.Text = tostring(val)
					callback(val)
				end
			end)
			resize()
			return {Set = function(v)
				v = math.clamp(v,min,max)
				local rel = (v-min)/(max-min)
				fill.Size = UDim2.new(rel,0,1,0)
				valLbl.Text = tostring(v)
			end}
		end

		function sectionObj:AddDropdown(dOpts)
			dOpts = dOpts or {}
			local dTitle = dOpts.Title or "Dropdown"
			local list = dOpts.List or {"Queen","Rook","Bishop","Knight"}
			local callback = dOpts.Callback or function() end

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1,0,0,32)
			frame.BackgroundColor3 = theme.Bg
			frame.BorderSizePixel = 0
			frame.ClipsDescendants = true
			frame.ZIndex = 2
			frame.Parent = container
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)
			table.insert(sectionObj.Modules, frame)

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1,0,0,32)
			btn.BackgroundTransparency = 1
			btn.Text = dTitle .. "  ♛"
			btn.TextColor3 = theme.Text
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 13
			btn.AutoButtonColor = false
			btn.Parent = frame

			local open = false
			btn.MouseButton1Click:Connect(function()
				open = not open
				PlaySFX(open and SFX.Promote or SFX.Move)
				if open then
					frame.Size = UDim2.new(1,0,0, 32 + #list * 28)
					for i,v in ipairs(list) do
						local opt = Instance.new("TextButton")
						opt.Size = UDim2.new(1,-8,0,26)
						opt.Position = UDim2.new(0,4,0, 32 + (i-1)*28)
						opt.BackgroundColor3 = theme.Element
						opt.Text = "  " .. v
						opt.TextColor3 = theme.Text
						opt.Font = Enum.Font.Gotham
						opt.TextSize = 12
						opt.TextXAlignment = Enum.TextXAlignment.Left
						opt.AutoButtonColor = false
						opt.Parent = frame
						Instance.new("UICorner", opt).CornerRadius = UDim.new(0,4)
						opt.MouseButton1Click:Connect(function()
							PlaySFX(SFX.Capture)
							btn.Text = dTitle .. "  " .. v
							callback(v)
							open = false
							frame.Size = UDim2.new(1,0,0,32)
							for _,c in ipairs(frame:GetChildren()) do
								if c:IsA("TextButton") and c ~= btn then c:Destroy() end
							end
							resize()
						end)
					end
				else
					frame.Size = UDim2.new(1,0,0,32)
					for _,c in ipairs(frame:GetChildren()) do
						if c:IsA("TextButton") and c ~= btn then c:Destroy() end
					end
				end
				resize()
			end)
			resize()
			return frame
		end

		resize()
		table.insert(pageObj.Sections, sectionObj)
		return sectionObj
	end

	btn.MouseEnter:Connect(function()
		CTween(btn, {BackgroundTransparency = 0, BackgroundColor3 = theme.Accent}, 0.2)
	end)
	btn.MouseLeave:Connect(function()
		if self.CurrentPage ~= pageObj then
			CTween(btn, {BackgroundTransparency = 0.4, BackgroundColor3 = theme.Bg}, 0.2)
		end
	end)
	btn.MouseButton1Click:Connect(function()
		PlaySFX(SFX.Move)
		if self.CurrentPage then
			self.CurrentPage.Frame.Visible = false
			CTween(self.CurrentPage.Button, {BackgroundTransparency = 0.4, BackgroundColor3 = theme.Bg}, 0.2)
		end
		page.Visible = true
		CTween(btn, {BackgroundTransparency = 0, BackgroundColor3 = theme.Accent}, 0.2)
		self.CurrentPage = pageObj
	end)

	self.Pages[title] = pageObj
	if not self.CurrentPage then
		page.Visible = true
		btn.BackgroundTransparency = 0
		btn.BackgroundColor3 = theme.Accent
		self.CurrentPage = pageObj
	end
	return pageObj
end

function ChessUI:SetTheme(name)
	local t = Themes[name]
	if not t then return end
	self.Theme = t
	self.ThemeName = name
	self.Main.BackgroundColor3 = t.Bg
	self.Main.TopBar.BackgroundColor3 = t.Top
end

function ChessUI:GetToggle(flag)
	return self.Toggles[flag]
end

return ChessUI
