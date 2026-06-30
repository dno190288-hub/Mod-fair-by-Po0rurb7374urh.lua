--[[
    Скрипт: Delta X Fire Menu
    Функционал: Стильное GUI, переключение огня на персонаже (красное пламя).
    Автор: [Ваше имя]
    GitHub: https://github.com/yourname/delta-x-fire
--]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeltaXFireGUI"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

-- Главное окно
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 360, 0, 480)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -240)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 35)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Закругление
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = mainFrame

-- Обводка (неоновый эффект)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 50, 50)
stroke.Thickness = 2.5
stroke.Transparency = 0.4
stroke.Parent = mainFrame

-- Градиент фона
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 20, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 30))
})
gradient.Parent = mainFrame

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 60)
title.Position = UDim2.new(0, 0, 0, 10)
title.BackgroundTransparency = 1
title.Text = "🔥 Delta X Fire"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- Кнопка закрытия (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.BackgroundTransparency = 0.3
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = mainFrame
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    removeFire()
end)

-- Основная кнопка "Зажечься"
local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 200, 0, 65)
button.Position = UDim2.new(0.5, -100, 0.5, 10)
button.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
button.BackgroundTransparency = 0.2
button.Text = "Зажечься!"
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextScaled = true
button.Font = Enum.Font.GothamBold
button.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 12)
btnCorner.Parent = button

-- Анимации кнопки (наведение)
local function animateButton(btn, scale, color, duration)
    local tween = TweenService:Create(btn, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 200 * scale, 0, 65 * scale),
        BackgroundColor3 = color
    })
    tween:Play()
end

button.MouseEnter:Connect(function()
    animateButton(button, 1.08, Color3.fromRGB(255, 80, 80), 0.15)
end)
button.MouseLeave:Connect(function()
    animateButton(button, 1, Color3.fromRGB(200, 30, 30), 0.15)
end)

-- Перетаскивание окна
local dragging = false
local dragStart, startPos

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

mainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Логика огня
local fireActive = false
local fireObjects = {}

-- Получение всех частей тела (кроме HumanoidRootPart)
local function getCharacterParts(char)
    local parts = {}
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
            table.insert(parts, child)
        end
    end
    return parts
end

-- Создание огня на всех частях
local function createFireOnCharacter(char)
    removeFire() -- очищаем старый огонь
    if not char then return end

    local parts = getCharacterParts(char)
    for _, part in ipairs(parts) do
        local fire = Instance.new("Fire")
        fire.Parent = part
        fire.Color = Color3.fromRGB(255, 0, 0)        -- основной красный
        fire.SecondaryColor = Color3.fromRGB(200, 50, 0) -- оранжевый оттенок
        fire.Enabled = true
        fire.Heat = 12
        fire.Size = math.random(6, 10) -- разнообразие
        table.insert(fireObjects, fire)
    end
end

-- Удаление всего огня
local function removeFire()
    for _, obj in ipairs(fireObjects) do
        obj:Destroy()
    end
    fireObjects = {}
end

-- Обработчик нажатия кнопки
button.MouseButton1Click:Connect(function()
    local char = player.Character
    if not char or not char.Parent then
        char = player.CharacterAdded:Wait()
    end
    if not char then return end

    if fireActive then
        removeFire()
        fireActive = false
        button.Text = "Зажечься!"
        button.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    else
        createFireOnCharacter(char)
        fireActive = true
        button.Text = "Потушить!"
        button.BackgroundColor3 = Color3.fromRGB(30, 150, 200) -- синеватый при активации
    end
end)

-- Автоматическое возобновление огня после респавна
player.CharacterAdded:Connect(function(newChar)
    if fireActive then
        task.wait(0.5) -- даём время на загрузку персонажа
        createFireOnCharacter(newChar)
    end
end)

-- Очистка при закрытии GUI
screenGui.AncestryChanged:Connect(function()
    if not screenGui.Parent then
        removeFire()
    end
end)

print("🔥 Delta X Fire Menu загружен! Нажми на кнопку, чтобы загореться.")
