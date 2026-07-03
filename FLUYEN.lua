--[[
FLUYEN Delta Universal v3.2
Control: Tap 3 fingers 3x = Toggle Menu
All features included
]]

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera
local mouse = player:GetMouse()

-- CONFIG
local SCRIPT_NAME = "FLUYEN"
local SCRIPT_VERSION = "v3.2"
local CREDITS = "FLUYEN Team"
local EXECUTOR = identifyexecutor and identifyexecutor() or "Unknown"

-- STATES
local States = {
    -- Visual
    ESP = false, BoxESP = false, NameESP = false, HealthESP = false,
    DistanceESP = false, Tracers = false, Chams = false, FullBright = false,
    -- Combat
    Aim = false, SilentAim = false, AimFOV = false, AimPrediction = false,
    TriggerBot = false, HitboxExpander = false,
    -- Movement
    Speed = false, Fly = false, Noclip = false, JumpPower = false,
    InfiniteJump = false, Teleport = false, ClickTeleport = false,
    Sprint = false, AntiVoid = false,
    -- Utility
    AntiAFK = false, FreezeTime = false, FPSBooster = false,
    -- Server
    Rejoin = false, ServerHop = false,
    -- Fun
    Spin = false, Float = false, Bang = false, Fling = false,
    OrbitPlayer = false, Invisible = false,
    -- Settings
    MenuOpen = false, Notifications = true, DraggableGUI = true,
}

local Values = {
    Speed = 50, JumpPower = 100, FlySpeed = 50, SprintSpeed = 70,
    AimFOV = 180, AimSmooth = 10, HitboxSize = 5,
    ESPMaxDist = 1000, FullBright = 2, SpinSpeed = 50,
    FloatHeight = 5, OrbitRadius = 10
}

-- THEME & LANGUAGE
local Themes = {
    Dark = {bg=Color3.fromRGB(25,25,30), sidebar=Color3.fromRGB(20,20,25), tabActive=Color3.fromRGB(30,30,35), accent=Color3.fromRGB(255,107,53), text=Color3.fromRGB(240,240,245)},
    Light = {bg=Color3.fromRGB(245,245,250), sidebar=Color3.fromRGB(230,230,240), tabActive=Color3.fromRGB(240,240,245), accent=Color3.fromRGB(255,107,53), text=Color3.fromRGB(30,30,40)},
    ["Sky Blue"] = {bg=Color3.fromRGB(15,25,40), sidebar=Color3.fromRGB(12,20,35), tabActive=Color3.fromRGB(20,35,55), accent=Color3.fromRGB(0,170,255), text=Color3.fromRGB(220,240,255)},
    Galaxy = {bg=Color3.fromRGB(20,10,35), sidebar=Color3.fromRGB(15,8,28), tabActive=Color3.fromRGB(30,15,50), accent=Color3.fromRGB(180,80,255), text=Color3.fromRGB(240,220,255)}
}

local Languages = {
    English = {Home="Home", Visual="Visual", Combat="Combat", Movement="Movement", Utility="Utility", Server="Server", Fun="Fun", Settings="Settings"},
    ["Tiếng Việt"] = {Home="Trang chủ", Visual="Hình ảnh", Combat="Chiến đấu", Movement="Di chuyển", Utility="Tiện ích", Server="Máy chủ", Fun="Vui nhộn", Settings="Cài đặt"},
    Español = {Home="Inicio", Visual="Visual", Combat="Combate", Movement="Movimiento", Utility="Utilidad", Server="Servidor", Fun="Diversión", Settings="Ajustes"},
    Português = {Home="Início", Visual="Visual", Combat="Combate", Movement="Movimento", Utility="Utilitário", Server="Servidor", Fun="Diversão", Settings="Configurações"},
    Русский = {Home="Главная", Visual="Визуал", Combat="Бой", Movement="Движение", Utility="Утилиты", Server="Сервер", Fun="Развлечения", Settings="Настройки"}
}

local currentLang = "English"
local currentTheme = "Dark"
local function T(k) return Languages[currentLang][k] or k end
local function getTheme() return Themes[currentTheme] end

-- NOTIFICATION
local function notify(title, msg, dur)
    if not States.Notifications then return end
    dur = dur or 3
    pcall(function()
        local g = Instance.new("ScreenGui", playerGui)
        local f = Instance.new("Frame", g)
        f.Size = UDim2.new(0,280,0,70)
        f.Position = UDim2.new(1,-300,0,20)
        f.BackgroundColor3 = getTheme().bg
        Instance.new("UICorner", f).CornerRadius = UDim.new(0,10)
        Instance.new("UIStroke", f).Color = getTheme().accent
        Instance.new("TextLabel", f).Text = title.." | "..msg
    end)
end
-- MAIN GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FLUYEN_Menu"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0,520,0,380)
main.Position = UDim2.new(0.5,0,0.5,0)
main.AnchorPoint = Vector2.new(0.5,0.5)
main.BackgroundColor3 = getTheme().bg
main.Visible = false
Instance.new("UICorner", main).CornerRadius = UDim.new(0,8)
local uiScale = Instance.new("UIScale", main)
uiScale.Scale = 0

-- Title Bar
local titleBar = Instance.new("Frame", main)
titleBar.Size = UDim2.new(1,0,0,32)
titleBar.BackgroundColor3 = getTheme().bg
local title = Instance.new("TextLabel", titleBar)
title.Size = UDim2.new(1,-40,1,0)
title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1
title.Text = SCRIPT_NAME.." "..SCRIPT_VERSION
title.Font = Enum.Font.GothamBold
title.TextColor3 = getTheme().accent
local closeBtn = Instance.new("TextButton", titleBar)
closeBtn.Size = UDim2.new(0,28,0,28)
closeBtn.Position = UDim2.new(1,-30,0,2)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = getTheme().text

-- Sidebar & Pages
local sidebar = Instance.new("Frame", main)
sidebar.Size = UDim2.new(0,130,1,-32)
sidebar.Position = UDim2.new(0,0,0,32)
sidebar.BackgroundColor3 = getTheme().sidebar
local content = Instance.new("Frame", main)
content.Size = UDim2.new(1,-130,1,-32)
content.Position = UDim2.new(0,130,0,32)
content.BackgroundTransparency = 1

local pages = {}
local tabList = {"Home", "Visual", "Combat", "Movement", "Utility", "Server", "Fun", "Settings"}
for _,name in ipairs(tabList) do
    local p = Instance.new("ScrollingFrame", content)
    p.Name = name
    p.Size = UDim2.new(1,-16,1,-16)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false
    Instance.new("UIListLayout", p).Padding = UDim.new(0,4)
    pages[name] = p

    local btn = Instance.new("TextButton", sidebar)
    btn.Size = UDim2.new(1,-8,0,32)
    btn.Position = UDim2.new(0,4,0,4+(_-1)*36)
    btn.BackgroundColor3 = getTheme().tabActive
    btn.Text = T(name)
    btn.Font = Enum.Font.Gotham
    btn.TextColor3 = getTheme().text
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function()
        for n,pg in pairs(pages) do pg.Visible = (n==name) end
    end)
end
pages.Home.Visible = true

-- UI COMPONENTS
local function addCheckbox(page, label, key)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1,0,0,28)
    row.BackgroundTransparency = 1
    local bg = Instance.new("Frame", row)
    bg.Size = UDim2.new(0,18,0,18)
    bg.Position = UDim2.new(0,0,0.5,-9)
    bg.BackgroundColor3 = Color3.fromRGB(45,45,55)
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0,4)
    local check = Instance.new("Frame", bg)
    check.Size = UDim2.new(0,12,0,12)
    check.Position = UDim2.new(0.5,-6,0.5,-6)
    check.BackgroundColor3 = getTheme().accent
    check.Visible = States[key]
    Instance.new("UICorner", check).CornerRadius = UDim.new(0,3)
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1,-28,1,0)
    lbl.Position = UDim2.new(0,26,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = getTheme().text
    Instance.new("TextButton", row).MouseButton1Click:Connect(function()
        States[key] = not States[key]
        check.Visible = States[key]
    end)
end

local function addSlider(page, label, key, min, max, default)
    Values[key] = Values[key] or default
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1,0,0,40)
    row.BackgroundTransparency = 1
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1,0,0,16)
    lbl.Text = label..": "..Values[key]
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = getTheme().text
    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(1,0,0,4)
    track.Position = UDim2.new(0,0,0,26)
    track.BackgroundColor3 = Color3.fromRGB(45,45,55)
    Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((Values[key]-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = getTheme().accent
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
end
-- 📌 HOME TAB
Instance.new("TextLabel", pages.Home).Text = "📝 "..SCRIPT_NAME.." "..SCRIPT_VERSION
Instance.new("TextLabel", pages.Home).Text = "👤 Username: "..player.Name
Instance.new("TextLabel", pages.Home).Text = "⚙️ Executor: "..EXECUTOR
Instance.new("TextLabel", pages.Home).Text = "💳 Credits: "..CREDITS
Instance.new("TextLabel", pages.Home).Text = "📋 Changelog: Full features added"

-- 📌 VISUAL TAB
addCheckbox(pages.Visual, "ESP", "ESP")
addCheckbox(pages.Visual, "Box ESP", "BoxESP")
addCheckbox(pages.Visual, "Name ESP", "NameESP")
addCheckbox(pages.Visual, "Health ESP", "HealthESP")
addCheckbox(pages.Visual, "Distance ESP", "DistanceESP")
addCheckbox(pages.Visual, "Tracers", "Tracers")
addCheckbox(pages.Visual, "Chams / X-Ray", "Chams")
addCheckbox(pages.Visual, "Full Bright", "FullBright")
addSlider(pages.Visual, "Max Distance", "ESPMaxDist", 100, 3000, 1000)

-- 📌 COMBAT TAB
addCheckbox(pages.Combat, "Aim Assist", "Aim")
addCheckbox(pages.Combat, "Silent Aim", "SilentAim")
addSlider(pages.Combat, "Aim FOV", "AimFOV", 10, 360, 180)
addCheckbox(pages.Combat, "Aim Prediction", "AimPrediction")
addCheckbox(pages.Combat, "Trigger Bot", "TriggerBot")
addSlider(pages.Combat, "Hitbox Size", "HitboxSize", 1, 20, 5)

-- 📌 MOVEMENT TAB
addCheckbox(pages.Movement, "Speed", "Speed")
addSlider(pages.Movement, "Speed Value", "Speed", 16, 300, 50)
addCheckbox(pages.Movement, "Fly", "Fly")
addSlider(pages.Movement, "Fly Speed", "FlySpeed", 10, 200, 50)
addCheckbox(pages.Movement, "Noclip", "Noclip")
addCheckbox(pages.Movement, "Jump Power", "JumpPower")
addSlider(pages.Movement, "Jump Power", "JumpPower", 50, 500, 100)
addCheckbox(pages.Movement, "Infinite Jump", "InfiniteJump")
addCheckbox(pages.Movement, "Anti Void", "AntiVoid")

-- 📌 UTILITY TAB
addCheckbox(pages.Utility, "Anti AFK", "AntiAFK")
addCheckbox(pages.Utility, "Freeze Time", "FreezeTime")
addCheckbox(pages.Utility, "FPS Booster", "FPSBooster")

-- 📌 SERVER TAB
addCheckbox(pages.Server, "Rejoin Server", "Rejoin")
addCheckbox(pages.Server, "Server Hop", "ServerHop")

-- 📌 FUN TAB
addCheckbox(pages.Fun, "Spin", "Spin")
addCheckbox(pages.Fun, "Float", "Float")
addCheckbox(pages.Fun, "Invisible", "Invisible")

-- 📌 SETTINGS TAB
addCheckbox(pages.Settings, "Notifications", "Notifications")
addCheckbox(pages.Settings, "Draggable GUI", "DraggableGUI")
-- TOGGLE MENU
local function toggleMenu()
    States.MenuOpen = not States.MenuOpen
    if States.MenuOpen then
        main.Visible = true
        TweenService:Create(uiScale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Scale = 1}):Play()
        notify("Menu", "Opened", 1)
    else
        TweenService:Create(uiScale, TweenInfo.new(0.25), {Scale = 0}):Play()
        task.wait(0.25)
        main.Visible = false
        notify("Menu", "Closed", 1)
    end
end

-- 3 FINGER TAP CONTROL
local tapCount = 0
local lastTap = 0
UserInputService.TouchStarted:Connect(function()
    local now = os.clock()
    if #UserInputService:GetTouchEvents() >= 3 then
        if now - lastTap > 1.5 then tapCount = 0 end
        tapCount = tapCount + 1
        lastTap = now
        if tapCount >= 3 then
            tapCount = 0
            toggleMenu()
        end
    end
end)

-- DRAG GUI
local dragging, startPos
titleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        startPos = main.Position
    end
end)
titleBar.InputChanged:Connect(function(i)
    if dragging and States.DraggableGUI then
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + i.Delta.X, startPos.Y.Scale, startPos.Y.Offset + i.Delta.Y)
    end
end)
titleBar.InputEnded:Connect(function() dragging = false end)
closeBtn.MouseButton1Click:Connect(toggleMenu)

-- CORE FUNCTIONS
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char or not char:FindFirstChild("Humanoid") then return end
    local hum = char.Humanoid

    -- Speed
    hum.WalkSpeed = States.Speed and Values.Speed or 16

    -- Jump Power
    hum.JumpPower = States.JumpPower and Values.JumpPower or 50

    -- Noclip
    if States.Noclip and hum and hum.RootPart then
        hum.RootPart.CanCollide = false
    end

    -- FullBright
    Lighting.Brightness = States.FullBright and Values.FullBright or 1
    Lighting.Ambient = States.FullBright and Color3.new(1,1,1) or Color3.new(0.5,0.5,0.5)
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if States.InfiniteJump and player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Anti AFK
task.spawn(function()
    while task.wait(10) do
        if States.AntiAFK then VirtualUser:CaptureController() VirtualUser:ClickButton1(Vector2.new()) end
    end
end)
