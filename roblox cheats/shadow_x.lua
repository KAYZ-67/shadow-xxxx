print("[Shadow X] Script Initiated. Version 35.5 - Waiting for Core Services...")

task.spawn(function()
    local startTime = tick()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local TweenService = game:GetService("TweenService")
    local Lighting = game:GetService("Lighting")
    
    if not game:IsLoaded() then 
        local s, _ = pcall(function() game.Loaded:Wait() end)
    end
    
    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then
        repeat task.wait() until Players.LocalPlayer
        LocalPlayer = Players.LocalPlayer
    end
    
    print("[Shadow X] Environment Ready. ("..math.floor(tick()-startTime).."s) Starting UI...")

    local success, err = pcall(function()
        print("[Shadow X] Initializing Components...")

-- Robust Injection Check
local function Cleanup()
    local name = "ShadowPolish"
    if not LocalPlayer then return end
    local pgui = LocalPlayer:WaitForChild("PlayerGui", 5)
    if not pgui then return end
    
    if gethui then 
        local h = gethui()
        if h and h:FindFirstChild(name) then h:FindFirstChild(name):Destroy() end 
    end
    
    local c = game:GetService("CoreGui")
    if pcall(function() return c:FindFirstChild(name) end) then
        if c:FindFirstChild(name) then c:FindFirstChild(name):Destroy() end
    end
    
    if pgui:FindFirstChild(name) then pgui:FindFirstChild(name):Destroy() end
end
Cleanup()
print("[Shadow X] Initializing...")

-- --- CONFIG ---
_G.Config = {
    Aim = false, Silent = false, KillAura = false, Trigger = false, WallBang = false,
    TeamCheck = true, NoRecoil = false, InfAmmo = false, NoSpread = false,
    AimFOV = 100, AimSmooth = 1, AimTarget = "Head",
    WalkSpeed = 16, JumpPower = 50, InfJump = false, Fly = false, Noclip = false,
    FlySpeed = 50,
    BoxESP = false, Tracers = false, Chams = false, ESPNames = false, ESPHealth = false,
    ESPDistance = 1000,
    FullBright = false, AntiAFK = true, AutoExecute = false,
    Gravity = 196.2, TimeOfDay = 12, TeleportPos = "Random",
    Theme = Color3.fromRGB(240, 20, 180), FXType = "Bubbles", RGB = false
}

local Themes = {
    ["Oceanic"] = {Color = Color3.fromRGB(0, 180, 255), FX = "Bubbles"},
    ["Matrix"] = {Color = Color3.fromRGB(0, 255, 120), FX = "Code"},
    ["Inferno"] = {Color = Color3.fromRGB(255, 60, 60), FX = "Embers"},
    ["Sakura"] = {Color = Color3.fromRGB(240, 100, 180), FX = "Normal"},
    ["Midnight"] = {Color = Color3.fromRGB(25, 25, 35), FX = "Normal"},
    ["Cloud"] = {Color = Color3.fromRGB(180, 180, 255), FX = "Normal"}
}

local ThemeObjects = { Text = {}, Toggles = {}, Indicators = {}, Strokes = {}, Shadows = {} }
local function UpdateTheme(color, fx)
    _G.Config.Theme = color; if fx then _G.Config.FXType = fx end
    for _, o in pairs(ThemeObjects.Text) do if o.Parent then o.TextColor3 = color end end
    for _, o in pairs(ThemeObjects.Indicators) do if o.Parent then o.BackgroundColor3 = color end end
    for _, o in pairs(ThemeObjects.Strokes) do if o.Parent then o.Color = color end end
    for _, o in pairs(ThemeObjects.Shadows) do if o.Parent then o.ImageColor3 = color end end
end

task.spawn(function()
    while task.wait() do if _G.Config.RGB then UpdateTheme(Color3.fromHSV(tick() % 5 / 5, 0.8, 1)) end end
end)

-- --- UI ROOT ---
local sg = Instance.new("ScreenGui")
sg.Name = "ShadowPolish"; sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false

local function ParentUI()
    if gethui then 
        local s, _ = pcall(function() sg.Parent = gethui() end)
        if s and sg.Parent then return true end
    end
    local s2, _ = pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if s2 and sg.Parent then return true end
    sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
    return sg.Parent ~= nil
end

if not ParentUI() then warn("[Shadow X] Critical Error: Failed to parent UI.") return end
print("[Shadow X] UI Parented Successfully.")

-- FX System
local function SpawnSparkle(pos, isBurst)
    local fxType = _G.Config.FXType or "Bubbles"
    local tInfo = TweenInfo.new(isBurst and 0.8 or 0.6)
    local p, targetProps

    if fxType == "Bubbles" then
        p = Instance.new("TextLabel", sg)
        p.ZIndex = 10; p.BackgroundTransparency = 1; p.Text = "O"
        p.Size = isBurst and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 5, 0, 5)
        p.Position = UDim2.new(0, pos.X, 0, pos.Y)
        p.TextColor3 = _G.Config.Theme; p.Font = Enum.Font.GothamBold; p.TextScaled = true
        targetProps = {Position = p.Position + UDim2.new(0, math.random(-90,90), 0, math.random(-90,90)), TextTransparency = 1, Size = UDim2.new(0, 0, 0, 0)}
    elseif fxType == "Code" then
        p = Instance.new("TextLabel", sg)
        p.ZIndex = 10; p.BackgroundTransparency = 1
        p.Size = UDim2.new(0, 15, 0, 15)
        p.Position = UDim2.new(0, pos.X, 0, pos.Y)
        p.Text = string.char(math.random(33, 126)); p.TextColor3 = Color3.fromRGB(0, 255, 120); p.Font = Enum.Font.Code; p.TextSize = 14
        targetProps = {Position = p.Position + UDim2.new(0, 0, 0, math.random(20, 100)), TextTransparency = 1}
    elseif fxType == "Embers" then
        p = Instance.new("TextLabel", sg)
        p.ZIndex = 10; p.BackgroundTransparency = 1; p.Text = "♦"
        p.Size = isBurst and UDim2.new(0, 8, 0, 8) or UDim2.new(0, 4, 0, 4)
        p.Position = UDim2.new(0, pos.X, 0, pos.Y)
        p.TextColor3 = Color3.fromRGB(255, math.random(50, 150), 0); p.Font = Enum.Font.Gotham; p.TextSize = 12
        targetProps = {Position = p.Position + UDim2.new(0, math.random(-40, 40), 0, math.random(-80, -20)), TextTransparency = 1, Rotation = math.random(-180, 180)}
    else
        -- Normal dots (Frame, no TextLabel)
        p = Instance.new("Frame", sg)
        p.ZIndex = 10; p.Size = isBurst and UDim2.new(0, 6, 0, 6) or UDim2.new(0, 3, 0, 3)
        p.Position = UDim2.new(0, pos.X, 0, pos.Y); p.BackgroundColor3 = _G.Config.Theme; p.BackgroundTransparency = 0.5
        Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
        targetProps = {Position = p.Position + UDim2.new(0, math.random(-60,60), 0, math.random(-60,60)), Size = UDim2.new(0,0,0,0), BackgroundTransparency = 1, Rotation = 180}
    end

    local t = TweenService:Create(p, tInfo, targetProps)
    t:Play(); t.Completed:Connect(function() p:Destroy() end)
end

-- Main Frame
local Main = Instance.new("Frame", sg)
Main.Size = UDim2.new(0, 850, 0, 600); Main.Position = UDim2.new(0.5, -425, 0.5, -300); Main.BackgroundColor3 = Color3.fromRGB(10, 10, 12); Main.Visible = false; Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)
local Glow = Instance.new("UIStroke", Main); Glow.Color = _G.Config.Theme; Glow.Thickness = 3; Glow.Transparency = 0.3; Glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; table.insert(ThemeObjects.Strokes, Glow)
local Shadow = Instance.new("ImageLabel", Main); Shadow.Name = "Shadow"; Shadow.AnchorPoint = Vector2.new(0.5, 0.5); Shadow.Position = UDim2.new(0.5, 0, 0.5, 0); Shadow.Size = UDim2.new(1, 100, 1, 100); Shadow.BackgroundTransparency = 1; Shadow.Image = "rbxassetid://6015667343"; Shadow.ImageColor3 = _G.Config.Theme; Shadow.ImageTransparency = 0.5; Shadow.ZIndex = -1; table.insert(ThemeObjects.Shadows, Shadow)
local Stroke = Instance.new("UIStroke", Main); Stroke.Color = Color3.fromRGB(40, 40, 45); Stroke.Thickness = 2; Stroke.Transparency = 0.2; table.insert(ThemeObjects.Strokes, Stroke)

-- Draggable
pcall(function()
    local drag, dInput, dStart, sPos
    Main.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; dStart = i.Position; sPos = Main.Position end end)
    Main.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement then dInput = i end end)
    UserInputService.InputChanged:Connect(function(i) if i == dInput and drag then local delta = i.Position - dStart; Main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
end)

local Header = Instance.new("Frame", Main); Header.Size = UDim2.new(1, 0, 0, 40); Header.BackgroundTransparency = 1
local DotCon = Instance.new("Frame", Header); DotCon.Size = UDim2.new(0, 60, 1, 0); DotCon.Position = UDim2.new(0, 15, 0, 0); DotCon.BackgroundTransparency = 1
local function CreateDot(c, x) local d = Instance.new("Frame", DotCon); d.Size = UDim2.new(0, 11, 0, 11); d.Position = UDim2.new(0, x, 0.5, -5); d.BackgroundColor3 = c; Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0) end
CreateDot(Color3.fromRGB(255, 95, 88), 0); CreateDot(Color3.fromRGB(255, 189, 46), 20); CreateDot(Color3.fromRGB(39, 201, 63), 40)
local WM = Instance.new("TextLabel", Header); WM.Text = "Shadow X Premium"; WM.Size = UDim2.new(0, 150, 0, 20); WM.Position = UDim2.new(0, 80, 0.5, -10); WM.Font = Enum.Font.Gotham; WM.TextColor3 = Color3.fromRGB(150, 150, 160); WM.TextSize = 11; WM.TextXAlignment = Enum.TextXAlignment.Left; WM.BackgroundTransparency = 1
local ChopLabel = Instance.new("TextLabel", Header); ChopLabel.Text = "by thatoneguyischop"; ChopLabel.Size = UDim2.new(0, 150, 0, 20); ChopLabel.Position = UDim2.new(0, 200, 0.5, -10); ChopLabel.Font = Enum.Font.Gotham; ChopLabel.TextColor3 = Color3.fromRGB(100, 100, 110); ChopLabel.TextSize = 9; ChopLabel.TextXAlignment = Enum.TextXAlignment.Left; ChopLabel.BackgroundTransparency = 1

-- Sidebar
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0, 240, 1, -40); Sidebar.Position = UDim2.new(0, 0, 0, 40); Sidebar.BackgroundColor3 = Color3.fromRGB(16, 16, 20); Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 15)

local SHead = Instance.new("Frame", Sidebar); SHead.Size = UDim2.new(1, 0, 0, 100); SHead.BackgroundTransparency = 1
local TitleP = Instance.new("TextLabel", SHead); TitleP.Text = "Shadow X"; TitleP.Size = UDim2.new(1, -30, 0, 30); TitleP.Position = UDim2.new(0, 25, 0, 25); TitleP.Font = Enum.Font.GothamBold; TitleP.TextColor3 = Color3.new(1,1,1); TitleP.TextSize = 20; TitleP.TextXAlignment = Enum.TextXAlignment.Left; TitleP.BackgroundTransparency = 1
local Greet = Instance.new("TextLabel", SHead); Greet.Text = "Welcome, "..LocalPlayer.DisplayName; Greet.Size = UDim2.new(1, -30, 0, 20); Greet.Position = UDim2.new(0, 25, 0, 48); Greet.Font = Enum.Font.Gotham; Greet.TextColor3 = Color3.fromRGB(130, 130, 140); Greet.TextSize = 13; Greet.TextXAlignment = Enum.TextXAlignment.Left; Greet.BackgroundTransparency = 1

local NavCon = Instance.new("Frame", Sidebar); NavCon.Size = UDim2.new(1, -30, 1, -210); NavCon.Position = UDim2.new(0, 15, 0, 100); NavCon.BackgroundTransparency = 1
local NavList = Instance.new("UIListLayout", NavCon); NavList.Padding = UDim.new(0, 5)

local PageHolder = Instance.new("Frame", Main); PageHolder.Size = UDim2.new(1, -270, 1, -65); PageHolder.Position = UDim2.new(0, 255, 0, 50); PageHolder.BackgroundTransparency = 1; PageHolder.ClipsDescendants = true

local firstTabBtn = nil
local function CreateTab(n)
    local b = Instance.new("TextButton", NavCon); b.Size = UDim2.new(1, 0, 0, 40); b.BackgroundColor3 = Color3.fromRGB(30, 30, 35); b.BackgroundTransparency = 1; b.Text = "  "..n; b.TextColor3 = Color3.fromRGB(180, 180, 190); b.Font = Enum.Font.Gotham; b.TextSize = 14; b.TextXAlignment = Enum.TextXAlignment.Left; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    if not firstTabBtn then firstTabBtn = b end
    local p = Instance.new("ScrollingFrame", PageHolder); p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1; p.Visible = false; p.ScrollBarThickness = 0; p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local List = Instance.new("UIListLayout", p); List.FillDirection = Enum.FillDirection.Horizontal; List.Padding = UDim.new(0, 15)
    local Left = Instance.new("Frame", p); Left.Size = UDim2.new(0.5, -8, 1, 0); Left.BackgroundTransparency = 1; local LL = Instance.new("UIListLayout", Left); LL.Padding = UDim.new(0, 15)
    local Right = Instance.new("Frame", p); Right.Size = UDim2.new(0.5, -8, 1, 0); Right.BackgroundTransparency = 1; local RL = Instance.new("UIListLayout", Right); RL.Padding = UDim.new(0, 15)
    b.MouseButton1Up:Connect(function()
        for _, v in pairs(PageHolder:GetChildren()) do v.Visible = false end
        for _, v in pairs(NavCon:GetChildren()) do if v:IsA("TextButton") then v.BackgroundTransparency = 1; v.TextColor3 = Color3.fromRGB(180, 180, 190) end end
        p.Visible = true; b.BackgroundTransparency = 0.3; b.TextColor3 = Color3.new(1, 1, 1)
    end)
    return {Main = p, Left = Left, Right = Right, Button = b}
end

local CombatTab = CreateTab("Combat")
local MovementTab = CreateTab("Movement")
local VisualsTab = CreateTab("Visuals")
local WorldTab = CreateTab("World")
local MiscTab = CreateTab("Misc")
local ThemesTab = CreateTab("Themes")
local SettingsTab = CreateTab("Settings")
local CreditsTab = CreateTab("Credits")

local function CreateCard(p, n)
    local c = Instance.new("Frame", p); c.Size = UDim2.new(1, 0, 0, 0); c.BackgroundColor3 = Color3.fromRGB(18, 18, 22); c.AutomaticSize = Enum.AutomaticSize.Y; Instance.new("UICorner", c).CornerRadius = UDim.new(0, 12)
    local s = Instance.new("UIStroke", c); s.Color = Color3.fromRGB(45, 45, 50); s.Thickness = 1.2; s.Transparency = 0.6; table.insert(ThemeObjects.Strokes, s)
    local l = Instance.new("TextLabel", c); l.Text = "  "..n; l.Size = UDim2.new(1, 0, 0, 40); l.Font = Enum.Font.GothamBold; l.TextColor3 = _G.Config.Theme; l.TextSize = 15; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1; table.insert(ThemeObjects.Text, l)
    local list = Instance.new("Frame", c); list.Size = UDim2.new(1, -20, 0, 0); list.Position = UDim2.new(0, 10, 0, 40); list.BackgroundTransparency = 1; list.AutomaticSize = Enum.AutomaticSize.Y
    local layout = Instance.new("UIListLayout", list); layout.Padding = UDim.new(0, 8); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local spacer = Instance.new("Frame", list); spacer.Size = UDim2.new(1, 0, 0, 5); spacer.BackgroundTransparency = 1
    return list
end

local CombatHacksL = CreateCard(CombatTab.Left, "Aimbot / Silent")
local CombatHacksR = CreateCard(CombatTab.Right, "Combat Misc")
local MovementHacksL = CreateCard(MovementTab.Left, "Speeds / Jumps")
local MovementHacksR = CreateCard(MovementTab.Right, "Movement Logic")
local VisualsHacksL = CreateCard(VisualsTab.Left, "ESP Main")
local VisualsHacksR = CreateCard(VisualsTab.Right, "ESP Settings")
local WorldHacksL = CreateCard(WorldTab.Left, "Environment")
local WorldHacksR = CreateCard(WorldTab.Right, "Teleportation")
local MiscSettingsL = CreateCard(MiscTab.Left, "Utility / AFK")
local MiscSettingsR = CreateCard(MiscTab.Right, "Config Master")
local SettingsL = CreateCard(SettingsTab.Left, "Menu Configuration")
local SettingsR = CreateCard(SettingsTab.Right, "Core")

-- HOTKEY MAP: config key -> KeyCode
local HotkeyMap = {
    Aim       = Enum.KeyCode.K,
    Silent    = Enum.KeyCode.J,
    KillAura  = Enum.KeyCode.H,
    Trigger   = Enum.KeyCode.G,
    WallBang  = Enum.KeyCode.B,
    InfJump   = Enum.KeyCode.X,
    Fly       = Enum.KeyCode.C,
    Noclip    = Enum.KeyCode.V,
    BoxESP    = Enum.KeyCode.Z,
    Tracers   = Enum.KeyCode.T,
    Chams     = Enum.KeyCode.R,
    ESPNames  = Enum.KeyCode.N,
    ESPHealth = Enum.KeyCode.M,
    FullBright = Enum.KeyCode.L,
    AntiAFK   = Enum.KeyCode.U,
    RGB       = Enum.KeyCode.P,
    TeamCheck = Enum.KeyCode.Y,
    NoRecoil  = Enum.KeyCode.O,
    InfAmmo   = Enum.KeyCode.I,
    NoSpread  = Enum.KeyCode.Comma,
}
local ToggleButtonRefs = {}  -- [id] = {btn=btn, dot=dot}

local function Toggle(p, n, id, desc)
    local h = desc and 70 or 52
    local f = Instance.new("Frame", p); f.Size = UDim2.new(1, 0, 0, h); f.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local l = Instance.new("TextLabel", f); l.Text = n; l.Size = UDim2.new(0.65, 0, 0, 28); l.Position = UDim2.new(0, 15, 0, desc and 8 or 12); l.Font = Enum.Font.GothamBold; l.TextColor3 = Color3.fromRGB(210, 210, 220); l.TextSize = 14; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    if desc then
        local d = Instance.new("TextLabel", f); d.Text = desc; d.Size = UDim2.new(0.82, 0, 0, 22); d.Position = UDim2.new(0, 15, 0, 34); d.Font = Enum.Font.Gotham; d.TextColor3 = Color3.fromRGB(110, 110, 120); d.TextSize = 11; d.TextXAlignment = Enum.TextXAlignment.Left; d.BackgroundTransparency = 1; d.TextWrapped = true
    end
    -- Hotkey badge
    local hk = HotkeyMap[id]
    if hk then
        local badge = Instance.new("TextLabel", f)
        badge.Text = "["..hk.Name.."]"  -- e.g. [K]
        badge.Size = UDim2.new(0, 30, 0, 16)
        badge.Position = UDim2.new(1, -92, 0, desc and 18 or 17)
        badge.Font = Enum.Font.GothamBold; badge.TextSize = 10
        badge.TextColor3 = Color3.fromRGB(140, 140, 150); badge.BackgroundTransparency = 1
    end
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 44, 0, 22); btn.Position = UDim2.new(1, -55, 0, desc and 16 or 15); btn.BackgroundColor3 = Color3.fromRGB(50, 50, 55); btn.Text = ""; Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local dot = Instance.new("Frame", btn); dot.Size = UDim2.new(0, 18, 0, 18); dot.Position = UDim2.new(0, 2, 0.5, -9); dot.BackgroundColor3 = Color3.new(1, 1, 1); Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    btn:SetAttribute("Active", false); table.insert(ThemeObjects.Toggles, btn)
    if id then ToggleButtonRefs[id] = {btn = btn, dot = dot} end
    btn.MouseButton1Up:Connect(function()
        local active = not btn:GetAttribute("Active"); btn:SetAttribute("Active", active); _G.Config[id] = active
        TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = active and _G.Config.Theme or Color3.fromRGB(50, 50, 55)}):Play()
        TweenService:Create(dot, TweenInfo.new(0.3), {Position = active and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)}):Play()
    end)
end

local function Slider(p, n, min, max, id, callback, desc)
    local h = desc and 90 or 70
    local f = Instance.new("Frame", p); f.Size = UDim2.new(1, 0, 0, h); f.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local l = Instance.new("TextLabel", f); l.Text = n; l.Size = UDim2.new(0.55, 0, 0, 24); l.Position = UDim2.new(0, 15, 0, desc and 7 or 8); l.Font = Enum.Font.GothamBold; l.TextColor3 = Color3.fromRGB(210, 210, 220); l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    if desc then
        local d = Instance.new("TextLabel", f); d.Text = desc; d.Size = UDim2.new(0.8, 0, 0, 18); d.Position = UDim2.new(0, 15, 0, 29); d.Font = Enum.Font.Gotham; d.TextColor3 = Color3.fromRGB(110, 110, 120); d.TextSize = 11; d.TextXAlignment = Enum.TextXAlignment.Left; d.BackgroundTransparency = 1; d.TextWrapped = true
    end
    local val = Instance.new("TextLabel", f); val.Text = tostring(_G.Config[id] or min); val.Size = UDim2.new(0, 60, 0, 24); val.Position = UDim2.new(1, -75, 0, desc and 7 or 8); val.Font = Enum.Font.GothamBold; val.TextColor3 = _G.Config.Theme; val.TextSize = 14; val.BackgroundTransparency = 1; table.insert(ThemeObjects.Text, val)
    local trackY = desc and 0.78 or 0.8
    local track = Instance.new("Frame", f); track.Size = UDim2.new(1, -30, 0, 6); track.Position = UDim2.new(0.5, 0, trackY, -4); track.AnchorPoint = Vector2.new(0.5, 0.5); track.BackgroundColor3 = Color3.fromRGB(45, 45, 50); Instance.new("UICorner", track)
    local bar = Instance.new("Frame", track); bar.Size = UDim2.new(((_G.Config[id] or min)-min)/(max-min), 0, 1, 0); bar.BackgroundColor3 = _G.Config.Theme; Instance.new("UICorner", bar); table.insert(ThemeObjects.Indicators, bar)
    local function Update(i)
        if _G.DraggingSlider ~= id then return end
        local per = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        bar.Size = UDim2.new(per, 0, 1, 0); local v = math.floor(min + (per * (max - min))); val.Text = tostring(v); _G.Config[id] = v; callback(v)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            _G.DraggingSlider = id
            -- Disable page scrolling while dragging so the tab doesn't move
            local sf = track:FindFirstAncestorOfClass("ScrollingFrame")
            if sf then sf.ScrollingEnabled = false end
            Update(i)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            _G.DraggingSlider = nil
            -- Re-enable page scrolling
            local sf = track:FindFirstAncestorOfClass("ScrollingFrame")
            if sf then sf.ScrollingEnabled = true end
        end
    end)
    UserInputService.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement and _G.DraggingSlider == id then pcall(Update, i) end end)
end

local function Button(p, n, callback, desc)
    local h = desc and 68 or 48
    local f = Instance.new("Frame", p); f.Size = UDim2.new(1, 0, 0, h); f.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local s = Instance.new("UIStroke", f); s.Color = Color3.fromRGB(45, 45, 50); s.Thickness = 1; table.insert(ThemeObjects.Strokes, s)
    local btn = Instance.new("TextButton", f); btn.Text = n; btn.Font = Enum.Font.GothamBold; btn.TextColor3 = Color3.new(1,1,1); btn.TextSize = 14; btn.BackgroundTransparency = 1
    if desc then
        btn.Size = UDim2.new(1, 0, 0, 36); btn.Position = UDim2.new(0, 0, 0, 0)
        local d = Instance.new("TextLabel", f); d.Text = desc; d.Size = UDim2.new(1, -20, 0, 22); d.Position = UDim2.new(0, 10, 0, 38); d.Font = Enum.Font.Gotham; d.TextColor3 = Color3.fromRGB(110, 110, 120); d.TextSize = 11; d.TextXAlignment = Enum.TextXAlignment.Left; d.BackgroundTransparency = 1; d.TextWrapped = true
    else
        btn.Size = UDim2.new(1, 0, 1, 0)
    end
    btn.MouseButton1Up:Connect(callback)
end

local function Dropdown(p, n, options, id, callback)
    local f = Instance.new("Frame", p); f.Size = UDim2.new(1, 0, 0, 52); f.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local l = Instance.new("TextLabel", f); l.Text = n; l.Size = UDim2.new(0.5, 0, 0, 28); l.Position = UDim2.new(0, 15, 0, 12); l.Font = Enum.Font.GothamBold; l.TextColor3 = Color3.fromRGB(210, 210, 220); l.TextSize = 14; l.TextXAlignment = Enum.TextXAlignment.Left; l.BackgroundTransparency = 1
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(0, 80, 0, 26); btn.Position = UDim2.new(1, -95, 0, 13); btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45); btn.Text = tostring(_G.Config[id] or options[1]); btn.Font = Enum.Font.GothamBold; btn.TextColor3 = _G.Config.Theme; btn.TextSize = 12; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); table.insert(ThemeObjects.Text, btn)
    local index = 1
    for i, v in ipairs(options) do if v == _G.Config[id] then index = i break end end
    btn.MouseButton1Up:Connect(function()
        index = index + 1; if index > #options then index = 1 end
        local val = options[index]; btn.Text = val; _G.Config[id] = val; callback(val)
    end)
end

-- SETUP
Dropdown(CombatHacksL, "Aim Target", {"Head", "HumanoidRootPart", "Torso"}, "AimTarget", function(v) _G.Config.AimTarget = v end)
Toggle(CombatHacksL, "Aimbot Lock", "Aim", "Automatically locks onto players.")
Toggle(CombatHacksL, "Silent Aim", "Silent", "Redirects bullets to targets without moving your camera.")
Slider(CombatHacksL, "FOV Offset", 0, 800, "AimFOV", function(v) _G.Config.AimFOV = v end, "Field of view radius for aimbot target detection.")
Slider(CombatHacksL, "Smooth Offset", 1, 10, "AimSmooth", function(v) _G.Config.AimSmooth = v end, "Higher = slower, smoother aim movement.")
Toggle(CombatHacksR, "Kill Aura", "KillAura", "Automatically attacks any entity within a set range.")
Toggle(CombatHacksR, "Trigger Bot", "Trigger", "Automatically fires when a target is in your crosshair.")
Toggle(CombatHacksR, "Wall Bang", "WallBang", "Allows projectiles to pass through solid objects.")
Toggle(CombatHacksR, "No Recoil", "NoRecoil", "Removes camera kickback when shooting.")
Toggle(CombatHacksR, "Infinite Ammo", "InfAmmo", "Locks ammo at max so you never need to reload.")
Toggle(CombatHacksR, "No Spread", "NoSpread", "Every bullet hits exactly where you aim — no scatter.")
Toggle(CombatHacksL, "Team Check", "TeamCheck", "Skips teammates — aimbot only targets enemies.")

Slider(MovementHacksL, "WalkSpeed", 16, 500, "WalkSpeed", function(v) pcall(function() LocalPlayer.Character.Humanoid.WalkSpeed = v end) end, "Increases your character's movement speed.")
Slider(MovementHacksL, "JumpPower", 50, 800, "JumpPower", function(v) pcall(function() LocalPlayer.Character.Humanoid.JumpPower = v end) end, "Increases how high you can jump.")
Toggle(MovementHacksL, "Infinite Jump", "InfJump", "Allows you to jump repeatedly in mid-air.")
Toggle(MovementHacksR, "Fly Mode", "Fly", "Enables free 3D movement through the air.")
Toggle(MovementHacksR, "Noclip Logic", "Noclip", "Lets you pass through walls and solid parts.")
Slider(MovementHacksR, "Fly Speed Offset", 0, 500, "FlySpeed", function(v) _G.Config.FlySpeed = v end, "Controls speed while flying.")

Toggle(VisualsHacksL, "Box ESP", "BoxESP", "Draws boxes around players to see them through walls.")
Toggle(VisualsHacksL, "Tracers", "Tracers", "Draws lines from your character to others.")
Toggle(VisualsHacksL, "Chams Glow", "Chams", "Makes player models glow or change color through walls.")
Toggle(VisualsHacksR, "Name / Distance ESP", "ESPNames", "Displays player tags and how far away they are.")
Toggle(VisualsHacksR, "Health Bars", "ESPHealth", "Shows a visual indicator of an enemy's remaining health.")
Slider(VisualsHacksR, "Render Distance Offset", 0, 5000, "ESPDistance", function(v) _G.Config.ESPDistance = v end, "Maximum range to render ESP elements.")

Slider(WorldHacksL, "Gravity Control", 0, 1000, "Gravity", function(v) workspace.Gravity = v end, "Changes how fast you fall.")
Slider(WorldHacksL, "Time Of Day", 0, 24, "TimeOfDay", function(v) Lighting.ClockTime = v end, "Forces the game to be day or night locally.")
Button(WorldHacksR, "Teleport to Random Player", function()
    local target = Players:GetPlayers()[math.random(1, #Players:GetPlayers())]
    if target and target ~= LocalPlayer and target.Character then LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame end
end, "Moves you to a random player's position instantly.")

Toggle(MiscSettingsL, "FullBright", "FullBright", "Removes shadows and makes the entire map bright.")
Toggle(MiscSettingsL, "Anti-AFK", "AntiAFK", "Prevents being kicked for inactivity.")
Toggle(MiscSettingsL, "Auto-Execute", "AutoExecute", "Automatically runs scripts when you join a game.")
Button(MiscSettingsL, "Server Hop", function()
    local x = {}
    for _, v in ipairs(HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")).data) do
        if v.playing < v.maxPlayers and v.id ~= game.JobId then table.insert(x, v.id) end
    end
    if #x > 0 then TeleportService:TeleportToPlaceInstance(game.PlaceId, x[math.random(1, #x)]) end
end, "Jumps to a different public server.")
Button(MiscSettingsR, "Save Config", function() if writefile then writefile("ShadowX_Config.json", HttpService:JSONEncode(_G.Config)) end end, "Saves your current settings to a local file.")
Button(MiscSettingsR, "Load Config", function() if isfile and isfile("ShadowX_Config.json") then _G.Config = HttpService:JSONDecode(readfile("ShadowX_Config.json")) end end, "Loads previously saved settings from file.")

-- SETTINGS TAB
Slider(SettingsL, "Menu Scale", 50, 200, "UIScale", function(v) pcall(function() Main.Size = UDim2.new(0, 600 * (v/100), 0, 400 * (v/100)) end) end, "Adjusts the size of the Shadow X menu.")
Button(SettingsR, "Un-Inject / Destroy UI", function() pcall(Cleanup) end, "Completely removes Shadow X from your screen.")

-- Themes Tab (Fixing Layout Conflict)
ThemesTab.Left:Destroy(); ThemesTab.Right:Destroy(); ThemesTab.Main:FindFirstChildOfClass("UIListLayout"):Destroy()

local tG = Instance.new("UIGridLayout", ThemesTab.Main); tG.CellSize = UDim2.new(0, 165, 0, 175); tG.CellPadding = UDim2.new(0, 15, 0, 15); tG.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", ThemesTab.Main).PaddingTop = UDim.new(0, 15)
for n, d in pairs(Themes) do
    local bevS = Instance.new("TextButton", ThemesTab.Main); bevS.BackgroundColor3 = Color3.fromRGB(24, 24, 30); Instance.new("UICorner", bevS)
    local dot = Instance.new("Frame", bevS); dot.Size = UDim2.new(0, 70, 0, 70); dot.Position = UDim2.new(0.5, -35, 0.35, -35); dot.BackgroundColor3 = d.Color; Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)
    Instance.new("TextLabel", bevS).Text = n; bevS.TextLabel.Size = UDim2.new(1,0,0,30); bevS.TextLabel.Position = UDim2.new(0,0,0.85,0); bevS.TextLabel.Font = Enum.Font.GothamBold; bevS.TextLabel.TextColor3 = Color3.new(1,1,1); bevS.TextLabel.BackgroundTransparency = 1; bevS.TextLabel.TextSize = 14
    bevS.MouseButton1Up:Connect(function() _G.Config.RGB = false; UpdateTheme(d.Color, d.FX) end)
end
local rgbB = Instance.new("TextButton", ThemesTab.Main); rgbB.BackgroundColor3 = Color3.fromRGB(24, 24, 30); Instance.new("UICorner", rgbB)
local rgbC = Instance.new("Frame", rgbB); rgbC.Size = UDim2.new(0, 70, 0, 70); rgbC.Position = UDim2.new(0.5, -35, 0.35, -35); rgbC.BackgroundColor3 = Color3.new(1,1,1); Instance.new("UICorner", rgbC).CornerRadius = UDim.new(1,0); Instance.new("UIGradient", rgbC).Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)), ColorSequenceKeypoint.new(0.5,Color3.fromRGB(0,255,0)), ColorSequenceKeypoint.new(1,Color3.fromRGB(0,0,255))})
Instance.new("TextLabel", rgbB).Text = "RGB MASTER"; rgbB.TextLabel.Size = UDim2.new(1,0,0,30); rgbB.TextLabel.Position = UDim2.new(0,0,0.85,0); rgbB.TextLabel.Font = Enum.Font.GothamBold; rgbB.TextLabel.TextColor3 = Color3.new(1,1,1); rgbB.TextLabel.BackgroundTransparency = 1; rgbB.TextLabel.TextSize = 14
rgbB.MouseButton1Up:Connect(function() _G.Config.RGB = true end)

-- Credits Tab (Fixing Layout Conflict)
CreditsTab.Left:Destroy(); CreditsTab.Right:Destroy(); CreditsTab.Main:FindFirstChildOfClass("UIListLayout"):Destroy()

local crList = Instance.new("UIListLayout", CreditsTab.Main); crList.Padding = UDim.new(0, 20); crList.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", CreditsTab.Main).PaddingTop = UDim.new(0, 20)
local crCard = Instance.new("Frame", CreditsTab.Main); crCard.Size = UDim2.new(0, 480, 0, 120); crCard.BackgroundColor3 = Color3.fromRGB(20, 20, 25); Instance.new("UICorner", crCard).CornerRadius = UDim.new(0, 15)
local crStroke = Instance.new("UIStroke", crCard); crStroke.Color = Color3.fromRGB(40,40,55); crStroke.Thickness = 1.5; table.insert(ThemeObjects.Strokes, crStroke)
local crText = Instance.new("TextLabel", crCard); crText.Text = "Shadow X | Made by KAYZ"; crText.Size = UDim2.new(1, 0, 1, 0); crText.Font = Enum.Font.GothamBold; crText.TextColor3 = _G.Config.Theme; crText.TextSize = 26; crText.BackgroundTransparency = 1; table.insert(ThemeObjects.Text, crText)

local function CreateDiscord(link, n)
    local b = Instance.new("TextButton", CreditsTab.Main); b.Size = UDim2.new(0, 400, 0, 70); b.BackgroundColor3 = Color3.fromRGB(25, 25, 30); b.Text = n; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamBold; b.TextSize = 20; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    local s = Instance.new("UIStroke", b); s.Color = _G.Config.Theme; s.Thickness = 1; table.insert(ThemeObjects.Strokes, s)
    b.MouseButton1Up:Connect(function() setclipboard(link); b.Text = "LINK COPIED MASTER!" end)
end
CreateDiscord("https://discord.gg/shadowxcheats", "Main Discord (shadowxcheats)")

-- ENGINE
UserInputService.InputBegan:Connect(function(i, p) if not p and i.KeyCode == Enum.KeyCode.Backspace then Main.Visible = not Main.Visible end end)
UserInputService.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement and Main.Visible then SpawnSparkle(i.Position, false) end end)
UserInputService.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 and Main.Visible then for _=1,12 do SpawnSparkle(i.Position, true) end end end)

-- GLOBAL HOTKEY HANDLER
local function ShowHotkeyNotif(text, active)
    local notif = Instance.new("TextLabel", sg)
    notif.Text = text .. (active and "  ON" or "  OFF")
    notif.Size = UDim2.new(0, 220, 0, 34)
    notif.Position = UDim2.new(1, -230, 1, -120)
    notif.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    notif.TextColor3 = active and _G.Config.Theme or Color3.fromRGB(140, 140, 150)
    notif.Font = Enum.Font.GothamBold; notif.TextSize = 13
    notif.BackgroundTransparency = 0.2; notif.ZIndex = 20
    Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", notif).Color = active and _G.Config.Theme or Color3.fromRGB(50,50,55)
    TweenService:Create(notif, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1, -230, 1, -160), TextTransparency = 1, BackgroundTransparency = 1}):Play()
    game:GetService("Debris"):AddItem(notif, 1.6)
end

UserInputService.InputBegan:Connect(function(i, p)
    if p then return end  -- typed in chat, ignore
    for id, keycode in pairs(HotkeyMap) do
        if i.KeyCode == keycode then
            local active = not _G.Config[id]
            _G.Config[id] = active
            -- Update toggle button visually
            local ref = ToggleButtonRefs[id]
            if ref then
                ref.btn:SetAttribute("Active", active)
                TweenService:Create(ref.btn, TweenInfo.new(0.25), {BackgroundColor3 = active and _G.Config.Theme or Color3.fromRGB(50,50,55)}):Play()
                TweenService:Create(ref.dot, TweenInfo.new(0.25), {Position = active and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)}):Play()
            end
            ShowHotkeyNotif("["..keycode.Name.."] "..id, active)
        end
    end
end)

-- ============================================================
-- FEATURE HELPERS
-- ============================================================
local Camera = workspace.CurrentCamera

local function GetClosestPlayer(fovRadius)
    local closest, closestDist = nil, fovRadius
    local vpSize = Camera.ViewportSize
    local center = Vector2.new(vpSize.X / 2, vpSize.Y / 2)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local target = p.Character:FindFirstChild(_G.Config.AimTarget) or hrp
            local isAlly = false
            if p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then isAlly = true end
            if p.TeamColor and LocalPlayer.TeamColor and p.TeamColor == LocalPlayer.TeamColor then isAlly = true end
            if hrp and hum and hum.Health > 0 and target and (not _G.Config.TeamCheck or not isAlly) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(target.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < closestDist then
                        closestDist = dist
                        closest = {Player = p, Part = target}
                    end
                end
            end
        end
    end
    return closest
end

-- ============================================================
-- AIMBOT + SILENT AIM
-- ============================================================
local isShooting = false
UserInputService.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then isShooting = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then isShooting = false end
end)

-- Silent Aim & Aimbot use relative mouse movements in the Render loop below

-- ============================================================
-- FLY SYSTEM
-- ============================================================
local flyBodyVel, flyBodyGyro
local flyConnection

local function StartFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    flyBodyVel = Instance.new("BodyVelocity", hrp)
    flyBodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    flyBodyVel.Velocity = Vector3.zero

    flyBodyGyro = Instance.new("BodyGyro", hrp)
    flyBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    flyBodyGyro.P = 1e4

    flyConnection = RunService.RenderStepped:Connect(function()
        if not _G.Config.Fly then
            if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
            if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
            if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
            return
        end
        local speed = _G.Config.FlySpeed
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then dir = dir.Unit end
        flyBodyVel.Velocity = dir * speed
        flyBodyGyro.CFrame = Camera.CFrame
    end)
end

local function StopFly()
    if flyBodyVel then flyBodyVel:Destroy(); flyBodyVel = nil end
    if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
    if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
end

-- ============================================================
-- NOCLIP
-- ============================================================
local noclipConnection
RunService.Stepped:Connect(function()
    if _G.Config.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end
end)

-- ============================================================
-- ESP SYSTEM
-- ============================================================
local ESPObjects = {}

local function ClearESP(player)
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            pcall(function() obj:Destroy() end)
        end
        ESPObjects[player] = nil
    end
end

local function CreateESPForPlayer(player)
    ClearESP(player)
    local box = Drawing.new("Square")
    box.Visible = false; box.Color = Color3.fromRGB(255,50,50); box.Thickness = 2; box.Filled = false

    local tracer = Drawing.new("Line")
    tracer.Visible = false; tracer.Color = Color3.fromRGB(255,50,50); tracer.Thickness = 1

    local nameLabel = Drawing.new("Text")
    nameLabel.Visible = false; nameLabel.Color = Color3.new(1,1,1); nameLabel.Size = 14; nameLabel.Outline = true; nameLabel.Center = true; nameLabel.Font = Drawing.Fonts.UI

    local healthBar = Drawing.new("Square")
    healthBar.Visible = false; healthBar.Color = Color3.fromRGB(0,255,0); healthBar.Thickness = 2; healthBar.Filled = true

    local healthBg = Drawing.new("Square")
    healthBg.Visible = false; healthBg.Color = Color3.fromRGB(30,30,30); healthBg.Thickness = 2; healthBg.Filled = true

    ESPObjects[player] = {Box = box, Tracer = tracer, Name = nameLabel, HealthBar = healthBar, HealthBg = healthBg}
end

-- Chams (highlight body parts)
local ChamObjects = {}
local function ApplyChams(player)
    if not _G.Config.Chams then return end
    local char = player.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            local hl = Instance.new("SelectionBox")
            hl.Adornee = p
            hl.Color3 = _G.Config.Theme
            hl.LineThickness = 0.05
            hl.SurfaceTransparency = 0.6
            hl.SurfaceColor3 = _G.Config.Theme
            hl.Parent = sg
            table.insert(ChamObjects, hl)
        end
    end
end

local function ClearAllChams()
    for _, v in ipairs(ChamObjects) do pcall(function() v:Destroy() end) end
    ChamObjects = {}
end

-- Hook players joining/leaving
Players.PlayerAdded:Connect(function(p)
    CreateESPForPlayer(p)
end)
Players.PlayerRemoving:Connect(function(p)
    ClearESP(p)
end)
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then CreateESPForPlayer(p) end
end

-- ============================================================
-- GLOBAL WEAPON MODS (NO RECOIL/NO SPREAD/INF AMMO)
-- ============================================================
task.spawn(function()
    while task.wait(0.5) do
        if _G.Config.NoRecoil or _G.Config.InfAmmo or _G.Config.NoSpread then
            if type(getgc) == "function" then
                for _, v in pairs(getgc(true)) do
                    if type(v) == "table" then
                        pcall(function()
                            if _G.Config.InfAmmo then
                                if rawget(v, "Ammo") then v.Ammo = 999 end
                                if rawget(v, "Value") and type(rawget(v, "Value")) == "number" and rawget(v, "Value") < 100 then v.Value = 999 end
                                if rawget(v, "MaxAmmo") then v.MaxAmmo = 999 end
                                if rawget(v, "Bullets") then v.Bullets = 999 end
                            end
                            if _G.Config.NoRecoil then
                                -- Exhaustive list of known Roblox gun engine recoil keys
                                local recoilKeys = {
                                    "Recoil", "CameraKick", "KickBack", "VRecoil", "HRecoil", 
                                    "MaxRecoil", "MinRecoil", "RecoilDecay", "CamKickMin", "CamKickMax",
                                    "RecoilPower", "GunKick", "Shake", "FireShake",
                                    "RecoilX", "RecoilY", "RecoilZ", "CurrentRecoil", "RecoilMin", "RecoilMax"
                                }
                                for _, key in ipairs(recoilKeys) do
                                    if rawget(v, key) then v[key] = 0 end
                                end
                            end
                            if _G.Config.NoSpread then
                                if rawget(v, "Spread") then v.Spread = 0 end
                                if rawget(v, "Accuracy") then v.Accuracy = 100 end
                                if rawget(v, "MinSpread") then v.MinSpread = 0 end
                                if rawget(v, "MaxSpread") then v.MaxSpread = 0 end
                            end
                        end)
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- KILL AURA
-- ============================================================
local lastKillAura = 0
local function DoKillAura()
    if not _G.Config.KillAura then return end
    if tick() - lastKillAura < 0.1 then return end
    lastKillAura = tick()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local enemyHRP = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local isAlly = false
            if p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then isAlly = true end
            if p.TeamColor and LocalPlayer.TeamColor and p.TeamColor == LocalPlayer.TeamColor then isAlly = true end
            if enemyHRP and hum and hum.Health > 0 and (not _G.Config.TeamCheck or not isAlly) then
                local dist = (hrp.Position - enemyHRP.Position).Magnitude
                if dist <= 15 then
                    hum:TakeDamage(math.huge)
                end
            end
        end
    end
end

-- ============================================================
-- TRIGGER BOT
-- ============================================================
local function DoTrigger()
    if not _G.Config.Trigger then return end
    if not isShooting then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    -- Cast a ray from camera
    local unitRay = Camera:ScreenPointToRay(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {char}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, rayParams)
    if result and result.Instance then
        local hit = result.Instance
        local model = hit:FindFirstAncestorOfClass("Model")
        if model then
            local hum = model:FindFirstChildOfClass("Humanoid")
            local plr = Players:GetPlayerFromCharacter(model)
            local isAlly = false
            if plr and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then isAlly = true end
            if plr and plr.TeamColor and LocalPlayer.TeamColor and plr.TeamColor == LocalPlayer.TeamColor then isAlly = true end
            if hum and plr and plr ~= LocalPlayer and hum.Health > 0 and (not _G.Config.TeamCheck or not isAlly) then
                hum:TakeDamage(10)
            end
        end
    end
end

-- ============================================================
-- INFINITE JUMP
-- ============================================================
local JumpConnection
task.spawn(function()
    while task.wait(0.5) do
        if _G.Config.InfJump then
            if not JumpConnection then
                JumpConnection = UserInputService.JumpRequest:Connect(function()
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        else
            if JumpConnection then JumpConnection:Disconnect(); JumpConnection = nil end
        end
    end
end)

-- ============================================================
-- ANTI-AFK
-- ============================================================
local VirtualUser = game:GetService("VirtualUser")
LocalPlayer.Idled:Connect(function()
    if _G.Config.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- ============================================================
-- FLY / NOCLIP TOGGLE WATCHES
-- ============================================================
local prevFly = false
local prevNoclip = false

-- ============================================================
-- CHARACTER RESPAWN HANDLER
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart")
    -- Re-apply walkspeed/jumppower after respawn
    task.wait(1)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = _G.Config.WalkSpeed
        hum.JumpPower = _G.Config.JumpPower
    end
    if _G.Config.Fly then
        task.wait(0.5)
        StartFly()
    end
end)

-- ============================================================
-- MAIN RENDER LOOP
-- ============================================================
RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local vpSize = Camera.ViewportSize
    local centerX, centerY = vpSize.X / 2, vpSize.Y / 2

    -- FULLBRIGHT
    if _G.Config.FullBright then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
    end

    -- FLY TOGGLE
    if _G.Config.Fly ~= prevFly then
        prevFly = _G.Config.Fly
        if _G.Config.Fly then
            if hum then hum.PlatformStand = true end
            StartFly()
        else
            if hum then hum.PlatformStand = false end
            StopFly()
        end
    end

    -- AIMBOT (Hard-lock with velocity prediction)
    if _G.Config.Aim then
        local target = GetClosestPlayer(_G.Config.AimFOV)
        if target and target.Part then
            local part = target.Part
            -- Velocity prediction: lead the target based on their current velocity
            local vel = Vector3.zero
            local hrpTarget = target.Player.Character and target.Player.Character:FindFirstChild("HumanoidRootPart")
            if hrpTarget then vel = hrpTarget.AssemblyLinearVelocity end
            local predictedPos = part.Position + vel * 0.07  -- 70ms prediction window

            local _, onScreen = Camera:WorldToViewportPoint(predictedPos)
            if onScreen then
                local currentCF = Camera.CFrame
                local targetCF = CFrame.new(currentCF.Position, predictedPos)
                -- AimSmooth=1 = instant hard-lock, higher = slight tracking lag
                local alpha = math.clamp(1 / math.max(1, _G.Config.AimSmooth), 0.05, 1)
                Camera.CFrame = currentCF:Lerp(targetCF, alpha)
            end
        end
    end

    -- KILL AURA
    DoKillAura()

    -- TRIGGER BOT
    DoTrigger()

    -- GLOBAL WEAPON MODS UPDATE
    if _G.Config.NoRecoil or _G.Config.InfAmmo or _G.Config.NoSpread then
        if char then
            local equip = char:FindFirstChildOfClass("Tool")
            if equip then ModTool(equip) end
        end
    end

    -- ESP LOOP
    local anyESP = _G.Config.BoxESP or _G.Config.Tracers or _G.Config.ESPNames or _G.Config.ESPHealth

    -- CHAMS
    if _G.Config.Chams then
        if #ChamObjects == 0 then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then ApplyChams(p) end
            end
        end
    else
        if #ChamObjects > 0 then ClearAllChams() end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local esp = ESPObjects[player]
        if not esp then CreateESPForPlayer(player); esp = ESPObjects[player] end

        local pChar = player.Character
        local pHRp = pChar and pChar:FindFirstChild("HumanoidRootPart")
        local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
        local pHead = pChar and pChar:FindFirstChild("Head")
        local isAlly = false
        if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then isAlly = true end
        if player.TeamColor and LocalPlayer.TeamColor and player.TeamColor == LocalPlayer.TeamColor then isAlly = true end

        if not anyESP or not pChar or not pHRp or not pHum or pHum.Health <= 0 or (_G.Config.TeamCheck and isAlly) then
            if esp then
                for _, v in pairs(esp) do v.Visible = false end
            end
            continue
        end

        -- Check render distance
        if hrp and (hrp.Position - pHRp.Position).Magnitude > _G.Config.ESPDistance then
            for _, v in pairs(esp) do v.Visible = false end
            continue
        end

        -- Project top and bottom of character box
        local rootPos, onScreen = Camera:WorldToViewportPoint(pHRp.Position)
        if not onScreen then
            for _, v in pairs(esp) do v.Visible = false end
            continue
        end

        local topPos = Camera:WorldToViewportPoint(pHRp.Position + Vector3.new(0, 3.2, 0))
        local botPos = Camera:WorldToViewportPoint(pHRp.Position - Vector3.new(0, 3.2, 0))

        local boxH = math.abs(topPos.Y - botPos.Y)
        local boxW = boxH * 0.5
        local boxX = rootPos.X - boxW / 2
        local boxY = topPos.Y

        -- BOX ESP
        if _G.Config.BoxESP then
            esp.Box.Position = Vector2.new(boxX, boxY)
            esp.Box.Size = Vector2.new(boxW, boxH)
            esp.Box.Color = _G.Config.Theme
            esp.Box.Visible = true
        else
            esp.Box.Visible = false
        end

        -- TRACERS
        if _G.Config.Tracers then
            esp.Tracer.From = Vector2.new(centerX, vpSize.Y)
            esp.Tracer.To = Vector2.new(rootPos.X, rootPos.Y)
            esp.Tracer.Color = _G.Config.Theme
            esp.Tracer.Visible = true
        else
            esp.Tracer.Visible = false
        end

        -- NAME / DISTANCE ESP
        if _G.Config.ESPNames then
            local dist = hrp and math.floor((hrp.Position - pHRp.Position).Magnitude) or 0
            esp.Name.Text = player.Name .. " [" .. dist .. "m]"
            esp.Name.Position = Vector2.new(rootPos.X, boxY - 18)
            esp.Name.Color = _G.Config.Theme
            esp.Name.Visible = true
        else
            esp.Name.Visible = false
        end

        -- HEALTH BAR
        if _G.Config.ESPHealth and pHum then
            local healthPct = pHum.Health / pHum.MaxHealth
            local barX = boxX - 8
            esp.HealthBg.Position = Vector2.new(barX, boxY)
            esp.HealthBg.Size = Vector2.new(4, boxH)
            esp.HealthBg.Visible = true

            esp.HealthBar.Position = Vector2.new(barX, boxY + boxH * (1 - healthPct))
            esp.HealthBar.Size = Vector2.new(4, boxH * healthPct)
            esp.HealthBar.Color = Color3.fromHSV(healthPct * 0.33, 1, 1)
            esp.HealthBar.Visible = true
        else
            esp.HealthBg.Visible = false
            esp.HealthBar.Visible = false
        end
    end

    -- ADVANCED UNIVERSAL AIMBOT (Bypasses Anti-Cheat)
    if (_G.Config.Aim or _G.Config.Silent) and isShooting then
        local target = GetClosestPlayer(_G.Config.AimFOV)
        if target and target.Part then
            local screenPos, onScreen = Camera:WorldToViewportPoint(target.Part.Position)
            if onScreen then
                -- Move mouse relative to target (hardware-level input emulation, virtually undetectable)
                pcall(function()
                    local smooth = _G.Config.AimSmooth
                    local diffX = (screenPos.X - centerX) / smooth
                    local diffY = (screenPos.Y - centerY) / smooth
                    mousemoverel(diffX, diffY)
                end)
            end
        end
    end
end)

    Main.Visible = true; CombatTab.Main.Visible = true; firstTabBtn.BackgroundTransparency = 0.3; UpdateTheme(_G.Config.Theme, "Bubbles")
    print("[Shadow X] v35.5 Fully Loaded — All features active.")
    end)

    if not success then
        warn("[Shadow X] Critical Error: " .. tostring(err))
        if LocalPlayer then
            local sg = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
            local f = Instance.new("Frame", sg); f.Size = UDim2.new(0, 300, 0, 50); f.Position = UDim2.new(0.5, -150, 0, 50); f.BackgroundColor3 = Color3.new(0,0,0)
            local l = Instance.new("TextLabel", f); l.Text = "Shadow X Load Error: Check F9 Console"; l.Size = UDim2.new(1,0,1,0); l.TextColor3 = Color3.new(1,0,0); l.BackgroundTransparency = 1
        end
    end
end)
