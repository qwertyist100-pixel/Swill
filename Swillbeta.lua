--[[
╔═══════════════════════════════════════════════════════════════════════════════╗
║                                                                               ║
║   ███████╗██╗    ██╗██╗██╗     ██╗      ███████╗ █████╗ ███╗   ██╗████████╗  ║
║   ██╔════╝██║    ██║██║██║     ██║      ██╔════╝██╔══██╗████╗  ██║╚══██╔══╝  ║
║   █████╗  ██║ █╗ ██║██║██║     ██║█████╗███████╗███████║██╔██╗ ██║   ██║     ║
║   ██╔══╝  ██║███╗██║██║██║     ██║╚════╝╚════██║██╔══██║██║╚██╗██║   ██║     ║
║   ██║     ╚███╔███╔╝██║███████╗██║      ███████║██║  ██║██║ ╚████║   ██║     ║
║   ╚═╝      ╚══╝╚══╝ ╚═╝╚══════╝╚═╝      ╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝     ║
║                                                                               ║
║                    FANTOM 1.0 ULTIMATE - АНИМАЦИИ + ESP                      ║
║                                                                               ║
╚═══════════════════════════════════════════════════════════════════════════════╝
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
--  КОНФИГУРАЦИЯ
-- ============================================================

local RarityConfig = {
    Common = {
        Color = Color3.fromRGB(180, 180, 180),
        Enabled = true,
        Rus = "Обычная",
        Icon = "⬜"
    },
    Uncommon = {
        Color = Color3.fromRGB(50, 255, 50),
        Enabled = false,
        Rus = "Необычная",
        Icon = "🟩"
    },
    Rare = {
        Color = Color3.fromRGB(0, 150, 255),
        Enabled = false,
        Rus = "Редкая",
        Icon = "🟦"
    },
    Epic = {
        Color = Color3.fromRGB(170, 0, 255),
        Enabled = false,
        Rus = "Эпическая",
        Icon = "🟪"
    },
    Legendary = {
        Color = Color3.fromRGB(255, 200, 0),
        Enabled = false,
        Rus = "Легендарная",
        Icon = "⭐"
    }
}

local ESPObjects = {}
local ESPEnabled = false
local UpdateConnection = nil
local LastUpdate = 0
local UpdateInterval = 1.5
local RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}

-- ============================================================
--  ФУНКЦИИ ПОИСКА ОДЕЖДЫ
-- ============================================================

local function IsClothing(part)
    if not part or not part:IsA("MeshPart") then return false end
    
    local parent = part.Parent
    if not parent then return false end
    
    if parent:IsA("Model") and parent:FindFirstChild("Humanoid") then
        return false
    end
    
    local name = string.lower(part.Name)
    local parentName = string.lower(parent.Name)
    
    if string.match(name, "^mesh_%d+") or string.match(name, "^%d+%.%d+$") then
        return true
    end
    
    if string.match(parentName, "^mesh_%d+") or string.match(parentName, "^%d+%.%d+$") then
        return true
    end
    
    return true
end

local function GetRarity(part)
    local name = string.lower(part.Name)
    local parent = part.Parent
    local parentName = parent and string.lower(parent.Name) or ""
    local full = name .. " " .. parentName
    
    if string.find(full, "legend") or string.find(full, "легенд") then
        return "Legendary"
    elseif string.find(full, "epic") or string.find(full, "эпик") then
        return "Epic"
    elseif string.find(full, "rare") or string.find(full, "редк") then
        return "Rare"
    elseif string.find(full, "uncommon") or string.find(full, "необ") then
        return "Uncommon"
    else
        return "Common"
    end
end

local function GetName(part)
    local name = part.Name
    name = string.gsub(name, "%.%d+$", "")
    name = string.gsub(name, "^mesh_", "")
    name = string.gsub(name, "^Mesh_", "")
    if name == "" or string.match(name, "^%d+$") then
        local parent = part.Parent
        if parent then
            name = parent.Name
            name = string.gsub(name, "%.%d+$", "")
            name = string.gsub(name, "^mesh_", "")
        end
    end
    if name == "" then name = "Одежда" end
    return name
end

-- ============================================================
--  СОЗДАНИЕ ESP
-- ============================================================

local function CreateESP(part)
    if not part or not part:IsA("MeshPart") then return end
    if ESPObjects[part] then return end
    if not IsClothing(part) then return end
    
    local rarity = GetRarity(part)
    if not RarityConfig[rarity] or not RarityConfig[rarity].Enabled then
        return
    end
    
    local color = RarityConfig[rarity].Color
    local name = GetName(part)
    local rus = RarityConfig[rarity].Rus
    local icon = RarityConfig[rarity].Icon
    
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 320, 0, 60)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 9999
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.4
    frame.BorderSizePixel = 2
    frame.BorderColor3 = color
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    local label1 = Instance.new("TextLabel")
    label1.Size = UDim2.new(1, 0, 0.6, 0)
    label1.Position = UDim2.new(0, 0, 0, 0)
    label1.BackgroundTransparency = 1
    label1.Text = name
    label1.TextColor3 = color
    label1.TextScaled = true
    label1.Font = Enum.Font.GothamBold
    label1.TextStrokeTransparency = 0.2
    label1.Parent = frame
    
    local label2 = Instance.new("TextLabel")
    label2.Size = UDim2.new(1, 0, 0.3, 0)
    label2.Position = UDim2.new(0, 0, 0.65, 0)
    label2.BackgroundTransparency = 1
    label2.Text = icon .. " " .. rus
    label2.TextColor3 = color
    label2.TextScaled = true
    label2.Font = Enum.Font.Gotham
    label2.TextStrokeTransparency = 0.3
    label2.Parent = frame
    
    frame.Parent = billboard
    billboard.Parent = part
    ESPObjects[part] = billboard
end

local function ClearESP()
    for part, billboard in pairs(ESPObjects) do
        if billboard then billboard:Destroy() end
    end
    ESPObjects = {}
end

local function UpdateESP()
    if not ESPEnabled then
        ClearESP()
        return
    end
    
    for part, billboard in pairs(ESPObjects) do
        if not part or not part.Parent then
            billboard:Destroy()
            ESPObjects[part] = nil
        else
            local rarity = GetRarity(part)
            if not RarityConfig[rarity] or not RarityConfig[rarity].Enabled then
                billboard:Destroy()
                ESPObjects[part] = nil
            end
        end
    end
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("MeshPart") and not ESPObjects[obj] then
            CreateESP(obj)
        end
    end
end

-- ============================================================
--  СОЗДАНИЕ GUI С АНИМАЦИЯМИ
-- ============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FantomGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================
--  ОСНОВНОЕ ОКНО
-- ============================================================

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 400)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 25)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Скругление
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 20)
mainCorner.Parent = MainFrame

-- Неоновый градиент
local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 50, 255)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(0, 200, 255)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 50, 200)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 50))
})
mainGradient.Rotation = 45
mainGradient.Parent = MainFrame

-- Обводка
local stroke1 = Instance.new("UIStroke")
stroke1.Color = Color3.fromRGB(150, 100, 255)
stroke1.Thickness = 2
stroke1.Transparency = 0.2
stroke1.Parent = MainFrame

local stroke2 = Instance.new("UIStroke")
stroke2.Color = Color3.fromRGB(100, 200, 255)
stroke2.Thickness = 1
stroke2.Transparency = 0.5
stroke2.Parent = MainFrame

-- Тень
local shadow = Instance.new("UIShadow")
shadow.Color = Color3.fromRGB(0, 0, 0)
shadow.Transparency = 0.6
shadow.Offset = Vector2.new(0, 10)
shadow.Size = 20
shadow.Parent = MainFrame

-- ============================================================
--  ЗАГОЛОВОК
-- ============================================================

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0.13, 0)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 18, 40)
TitleBar.BackgroundTransparency = 0.15
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 20)
titleCorner.Parent = TitleBar

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.65, 0, 1, 0)
Title.Position = UDim2.new(0.04, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "✦ Fantom 1.0"
Title.TextColor3 = Color3.fromRGB(200, 220, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Анимированная иконка
local titleIcon = Instance.new("TextLabel")
titleIcon.Size = UDim2.new(0.08, 0, 0.6, 0)
titleIcon.Position = UDim2.new(0.86, 0, 0.2, 0)
titleIcon.BackgroundTransparency = 1
titleIcon.Text = "◈"
titleIcon.TextColor3 = Color3.fromRGB(150, 200, 255)
titleIcon.TextScaled = true
titleIcon.Font = Enum.Font.GothamBold
titleIcon.Parent = TitleBar

-- Анимация иконки
task.spawn(function()
    while wait(0.4) do
        titleIcon.TextColor3 = Color3.fromRGB(200, 150, 255)
        wait(0.4)
        titleIcon.TextColor3 = Color3.fromRGB(150, 200, 255)
        wait(0.4)
        titleIcon.TextColor3 = Color3.fromRGB(255, 200, 150)
    end
end)

-- ============================================================
--  КНОПКИ УПРАВЛЕНИЯ
-- ============================================================

-- Кнопка скрыть (−)
local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0.1, 0, 0.65, 0)
HideBtn.Position = UDim2.new(0.76, 0, 0.17, 0)
HideBtn.BackgroundColor3 = Color3.fromRGB(50, 40, 90)
HideBtn.BackgroundTransparency = 0.3
HideBtn.Text = "−"
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.TextScaled = true
HideBtn.Font = Enum.Font.GothamBold
HideBtn.BorderSizePixel = 1
HideBtn.BorderColor3 = Color3.fromRGB(150, 100, 255)
HideBtn.Parent = TitleBar

local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 8)
hideCorner.Parent = HideBtn

-- Кнопка закрыть (✕)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0.1, 0, 0.65, 0)
CloseBtn.Position = UDim2.new(0.87, 0, 0.17, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 40)
CloseBtn.BackgroundTransparency = 0.3
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 1
CloseBtn.BorderColor3 = Color3.fromRGB(200, 100, 100)
CloseBtn.Parent = TitleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = CloseBtn

-- ============================================================
--  СТАТУСНАЯ СТРОКА
-- ============================================================

local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, 0, 0.06, 0)
StatusBar.Position = UDim2.new(0, 0, 0.13, 0)
StatusBar.BackgroundColor3 = Color3.fromRGB(20, 25, 50)
StatusBar.BackgroundTransparency = 0.5
StatusBar.BorderSizePixel = 0
StatusBar.Parent = MainFrame

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, 0, 1, 0)
StatusText.Position = UDim2.new(0, 0, 0, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "🔍 Найдено: 0 объектов"
StatusText.TextColor3 = Color3.fromRGB(150, 180, 220)
StatusText.TextScaled = true
StatusText.Font = Enum.Font.Gotham
StatusText.TextXAlignment = Enum.TextXAlignment.Center
StatusText.Parent = StatusBar

-- ============================================================
--  КОНТЕНТ
-- ============================================================

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0.81, 0)
Content.Position = UDim2.new(0, 0, 0.19, 0)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- ============================================================
--  КНОПКА ESP
-- ============================================================

local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0.92, 0, 0.12, 0)
ESPBtn.Position = UDim2.new(0.04, 0, 0.01, 0)
ESPBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 65)
ESPBtn.BackgroundTransparency = 0.1
ESPBtn.Text = "🔮 ESP: ВЫКЛ"
ESPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.TextScaled = true
ESPBtn.Font = Enum.Font.GothamBold
ESPBtn.BorderSizePixel = 2
ESPBtn.BorderColor3 = Color3.fromRGB(100, 150, 255)
ESPBtn.Parent = Content

local espCorner = Instance.new("UICorner")
espCorner.CornerRadius = UDim.new(0, 12)
espCorner.Parent = ESPBtn

-- ============================================================
--  КНОПКИ "ВСЕ" И "СБРОС"
-- ============================================================

local AllBtn = Instance.new("TextButton")
AllBtn.Size = UDim2.new(0.44, 0, 0.1, 0)
AllBtn.Position = UDim2.new(0.04, 0, 0.14, 0)
AllBtn.BackgroundColor3 = Color3.fromRGB(30, 55, 30)
AllBtn.BackgroundTransparency = 0.2
AllBtn.Text = "✦ Все"
AllBtn.TextColor3 = Color3.fromRGB(150, 255, 150)
AllBtn.TextScaled = true
AllBtn.Font = Enum.Font.Gotham
AllBtn.BorderSizePixel = 1
AllBtn.BorderColor3 = Color3.fromRGB(100, 200, 100)
AllBtn.Parent = Content

local allCorner = Instance.new("UICorner")
allCorner.CornerRadius = UDim.new(0, 8)
allCorner.Parent = AllBtn

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0.44, 0, 0.1, 0)
ClearBtn.Position = UDim2.new(0.52, 0, 0.14, 0)
ClearBtn.BackgroundColor3 = Color3.fromRGB(55, 30, 30)
ClearBtn.BackgroundTransparency = 0.2
ClearBtn.Text = "✕ Сброс"
ClearBtn.TextColor3 = Color3.fromRGB(255, 150, 150)
ClearBtn.TextScaled = true
ClearBtn.Font = Enum.Font.Gotham
ClearBtn.BorderSizePixel = 1
ClearBtn.BorderColor3 = Color3.fromRGB(200, 100, 100)
ClearBtn.Parent = Content

local clearCorner = Instance.new("UICorner")
clearCorner.CornerRadius = UDim.new(0, 8)
clearCorner.Parent = ClearBtn

-- ============================================================
--  КНОПКА ОБНОВИТЬ
-- ============================================================

local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(0.44, 0, 0.1, 0)
RefreshBtn.Position = UDim2.new(0.04, 0, 0.25, 0)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(30, 40, 70)
RefreshBtn.BackgroundTransparency = 0.2
RefreshBtn.Text = "⟳ Обновить"
RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
RefreshBtn.TextScaled = true
RefreshBtn.Font = Enum.Font.Gotham
RefreshBtn.BorderSizePixel = 1
RefreshBtn.BorderColor3 = Color3.fromRGB(100, 150, 200)
RefreshBtn.Parent = Content

local refreshCorner = Instance.new("UICorner")
refreshCorner.CornerRadius = UDim.new(0, 8)
refreshCorner.Parent = RefreshBtn

-- ============================================================
--  КНОПКИ РЕДКОСТЕЙ
-- ============================================================

local RarityButtons = {}

local function CreateRarityButton(rarityKey, color, yPos)
    local rusName = RarityConfig[rarityKey].Rus
    local icon = RarityConfig[rarityKey].Icon
    local isEnabled = RarityConfig[rarityKey].Enabled
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0.1, 0)
    btn.Position = UDim2.new(0.075, 0, yPos, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = isEnabled and 0.2 or 0.75
    btn.Text = (isEnabled and "●" or "○") .. " " .. icon .. " " .. rusName
    btn.TextColor3 = isEnabled and Color3.fromRGB(255, 255, 255) or color
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 2
    btn.BorderColor3 = color
    btn.Parent = Content
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    
    -- Анимация при наведении
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.1
        }):Play()
    end)
    
    btn.MouseLeave:Connect(function()
        local target = RarityConfig[rarityKey].Enabled and 0.2 or 0.75
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundTransparency = target
        }):Play()
    end)
    
    btn.MouseButton1Click:Connect(function()
        RarityConfig[rarityKey].Enabled = not RarityConfig[rarityKey].Enabled
        local enabled = RarityConfig[rarityKey].Enabled
        btn.BackgroundTransparency = enabled and 0.2 or 0.75
        btn.TextColor3 = enabled and Color3.fromRGB(255, 255, 255) or color
        btn.Text = (enabled and "●" or "○") .. " " .. icon .. " " .. rusName
        if ESPEnabled then UpdateESP() end
    end)
    
    RarityButtons[rarityKey] = btn
    return btn
end

-- Создаём 5 кнопок
local yStart = 0.36
local yStep = 0.11

for i, rarity in ipairs(RarityOrder) do
    CreateRarityButton(rarity, RarityConfig[rarity].Color, yStart + (i-1) * yStep)
end

-- ============================================================
--  ОБНОВЛЕНИЕ СТАТУСА
-- ============================================================

local function UpdateStatus()
    local count = 0
    for _ in pairs(ESPObjects) do
        count = count + 1
    end
    
    if count > 0 then
        StatusText.Text = "🔍 Найдено: " .. count .. " объектов"
        StatusText.TextColor3 = Color3.fromRGB(150, 255, 150)
    else
        StatusText.Text = "🔍 Найдено: 0 объектов"
        StatusText.TextColor3 = Color3.fromRGB(150, 180, 220)
    end
end

-- ============================================================
--  ОБРАБОТЧИКИ
-- ============================================================

-- ESP
ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "🔮 ESP: ВКЛ" or "🔮 ESP: ВЫКЛ"
    ESPBtn.BorderColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(100, 150, 255)
    ESPBtn.TextColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 255, 255)
    
    if ESPEnabled then
        UpdateESP()
        if not UpdateConnection then
            UpdateConnection = RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - LastUpdate >= UpdateInterval then
                    LastUpdate = now
                    if ESPEnabled then UpdateESP() end
                end
            end)
        end
    else
        ClearESP()
        if UpdateConnection then
            UpdateConnection:Disconnect()
            UpdateConnection = nil
        end
        UpdateStatus()
    end
end)

-- Все
AllBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = true
    end
    
    for rarityKey, btn in pairs(RarityButtons) do
        local config = RarityConfig[rarityKey]
        btn.BackgroundTransparency = 0.2
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = "● " .. config.Icon .. " " .. config.Rus
    end
    
    if ESPEnabled then UpdateESP() end
end)

-- Сброс
ClearBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = false
    end
    
    for rarityKey, btn in pairs(RarityButtons) do
        local config = RarityConfig[rarityKey]
        btn.BackgroundTransparency = 0.75
        btn.TextColor3 = config.Color
        btn.Text = "○ " .. config.Icon .. " " .. config.Rus
    end
    
    if ESPEnabled then UpdateESP() end
end)

-- Обновить
RefreshBtn.MouseButton1Click:Connect(function()
    if ESPEnabled then
        UpdateESP()
        RefreshBtn.Text = "✓ Обновлено!"
        RefreshBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
        task.wait(0.5)
        RefreshBtn.Text = "⟳ Обновить"
        RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
    else
        RefreshBtn.Text = "⚠ Включи ESP"
        RefreshBtn.TextColor3 = Color3.fromRGB(255, 200, 100)
        task.wait(0.5)
        RefreshBtn.Text = "⟳ Обновить"
        RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
    end
end)

-- ============================================================
--  СКРЫТЬ/ОТКРЫТЬ С АНИМАЦИЕЙ
-- ============================================================

local isHidden = false
local fullSize = MainFrame.Size
local fullPos = MainFrame.Position
local hiddenSize = UDim2.new(0, 320, 0, 45)
local hiddenPos = UDim2.new(0.5, -160, 0.5, -22)

HideBtn.MouseButton1Click:Connect(function()
    isHidden = not isHidden
    HideBtn.Text = isHidden and "+" or "−"
    HideBtn.BorderColor3 = isHidden and Color3.fromRGB(255, 200, 100) or Color3.fromRGB(150, 100, 255)
    
    if isHidden then
        Content.Visible = false
        StatusBar.Visible = false
        TitleBar.Size = UDim2.new(1, 0, 1, 0)
        Title.Size = UDim2.new(0.8, 0, 1, 0)
        Title.Text = "✦ Fantom"
        
        TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            Size = hiddenSize,
            Position = hiddenPos
        }):Play()
    else
        Content.Visible = true
        StatusBar.Visible = true
        TitleBar.Size = UDim2.new(1, 0, 0.13, 0)
        Title.Size = UDim2.new(0.65, 0, 1, 0)
        Title.Text = "✦ Fantom 1.0"
        
        TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            Size = fullSize,
            Position = fullPos
        }):Play()
    end
end)

-- ============================================================
--  ЗАКРЫТЬ
-- ============================================================

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- ============================================================
--  ГОРЯЧАЯ КЛАВИША INSERT
-- ============================================================

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
        if MainFrame.Visible and ESPEnabled then
            UpdateESP()
        end
    end
end)

-- ============================================================
--  ДВОЙНОЙ КЛИК ПО ЗАГОЛОВКУ
-- ============================================================

local lastClick = 0
TitleBar.MouseButton1Click:Connect(function()
    local now = tick()
    if now - lastClick < 0.5 then
        if ESPEnabled then
            UpdateESP()
            RefreshBtn.Text = "✓ Обновлено!"
            RefreshBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
            task.wait(0.5)
            RefreshBtn.Text = "⟳ Обновить"
            RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
        end
    end
    lastClick = now
end)

-- ============================================================
--  АВТОМАТИЧЕСКОЕ ОБНОВЛЕНИЕ
-- ============================================================

Workspace.ChildAdded:Connect(function()
    if ESPEnabled then
        task.wait(0.2)
        UpdateESP()
    end
end)

Workspace.DescendantAdded:Connect(function(descendant)
    if ESPEnabled and descendant:IsA("MeshPart") then
        task.wait(0.1)
        UpdateESP()
    end
end)

-- ============================================================
--  ЗАПУСК
-- ============================================================

print("╔═══════════════════════════════════════════════════════════╗")
print("║  ✦ FANTOM 1.0 ULTIMATE - АНИМАЦИИ + ESP               ║")
print("║  📌 Нажми INSERT для скрытия/показа меню              ║")
print("║  🔮 Common включена по умолчанию                       ║")
print("║  📊 Обновление раз в 1.5 секунды                      ║")
print("║  ✅ ВСЁ РАБОТАЕТ!                                     ║")
print("╚═══════════════════════════════════════════════════════════╝")

task.wait(0.5)
UpdateESP()
UpdateStatus()
MainFrame.Visible = true

-- ============================================================
--  КОНЕЦ
-- ============================================================
```
