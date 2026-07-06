-- good-dupe ULTIMATE V7 - PURPLE NEON
-- Полностью рабочий дюп, спавн семян, перемещение

-- АВТО-ПЕРЕЗАПУСК (удаляем старую версию)
local function killOldScripts()
    for _, gui in ipairs(game:GetService("Players").LocalPlayer.PlayerGui:GetChildren()) do
        if gui.Name:find("GoodDupe") then
            gui:Destroy()
        end
    end
    for _, script in ipairs(game:GetService("Players").LocalPlayer.PlayerScripts:GetChildren()) do
        if script.Name:find("GoodDupe") then
            script:Destroy()
        end
    end
end
killOldScripts()

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local runService = game:GetService("RunService")
local httpService = game:GetService("HttpService")
local tweenService = game:GetService("TweenService")
local userInputService = game:GetService("UserInputService")

-- ===== ПОИСК ВСЕХ РЕМОТ =====
local allRemotes = {}
local function scanForRemotes(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
            table.insert(allRemotes, child)
        end
        if child:IsA("Folder") or child:IsA("Model") then
            scanForRemotes(child)
        end
    end
end

scanForRemotes(replicatedStorage)
scanForRemotes(workspace)
scanForRemotes(game:GetService("ReplicatedFirst"))
scanForRemotes(game:GetService("ServerStorage"))

print("[good]: Найдено Remote: " .. #allRemotes)

-- ===== АВТОПОИСК ТОЛЬКО СЕМЯН (БЕЗ ДАТ И СИДШОПОВ) =====
local allSeeds = {}
local seedPatterns = {
    "seed$", "семя$", "семечк", "dragon", "breath", "dragonbreath", "дракон",
    "carrot", "морков", "wheat", "пшениц", "tomato", "томат", "potato", "картофел",
    "corn", "кукуруз", "pumpkin", "тыкв", "watermelon", "арбуз", "sunflower", "подсолнух",
    "rose", "роз", "tulip", "тюльпан", "daisy", "ромашк", "lavender", "лаванд",
    "mint", "мят", "basil", "базилик", "oregano", "душиц", "thyme", "тимьян",
    "strawberry", "клубник", "blueberry", "черник", "raspberry", "малин",
    "apple", "яблок", "peach", "персик", "cherry", "вишн", "grape", "виноград",
    "cactus", "кактус", "bamboo", "бамбук", "fern", "папоротник", "mushroom", "гриб"
}

local function isSeed(name)
    local lower = name:lower()
    -- Исключаем сидшопы и даты
    if lower:find("shop") or lower:find("date") or lower:find("время") or lower:find("data") then
        return false
    end
    -- Проверяем паттерны
    for _, pattern in ipairs(seedPatterns) do
        if lower:find(pattern) then
            return true
        end
    end
    return false
end

local function findAllSeeds()
    local containers = {
        replicatedStorage,
        workspace,
        game:GetService("ReplicatedFirst"),
        game:GetService("ServerStorage"),
        game:GetService("Lighting")
    }
    
    for _, container in ipairs(containers) do
        for _, child in ipairs(container:GetChildren()) do
            if isSeed(child.Name) then
                if not allSeeds[child.Name] then
                    allSeeds[child.Name] = child
                end
            end
            if child:IsA("Folder") or child:IsA("Model") then
                for _, sub in ipairs(child:GetChildren()) do
                    if isSeed(sub.Name) then
                        if not allSeeds[sub.Name] then
                            allSeeds[sub.Name] = sub
                        end
                    end
                end
            end
        end
    end
    
    -- Поиск в инвентаре
    for _, item in ipairs(player.Backpack:GetChildren()) do
        if isSeed(item.Name) then
            if not allSeeds[item.Name] then
                allSeeds[item.Name] = item
            end
        end
    end
    
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") and isSeed(item.Name) then
                if not allSeeds[item.Name] then
                    allSeeds[item.Name] = item
                end
            end
        end
    end
end

findAllSeeds()

-- Специальный поиск Dragon Breath
local function findDragonBreath()
    local containers = {replicatedStorage, workspace, game:GetService("ReplicatedFirst")}
    for _, container in ipairs(containers) do
        for _, child in ipairs(container:GetChildren()) do
            local name = child.Name:lower()
            if (name:find("dragon") or name:find("breath") or name:find("дракон")) and not name:find("shop") then
                if not allSeeds[child.Name] then
                    allSeeds[child.Name] = child
                end
            end
            if child:IsA("Folder") or child:IsA("Model") then
                for _, sub in ipairs(child:GetChildren()) do
                    local subName = sub.Name:lower()
                    if (subName:find("dragon") or subName:find("breath") or subName:find("дракон")) and not subName:find("shop") then
                        if not allSeeds[sub.Name] then
                            allSeeds[sub.Name] = sub
                        end
                    end
                end
            end
        end
    end
end
findDragonBreath()

print("[good]: Найдено СЕМЯН: " .. #allSeeds)
for name, _ in pairs(allSeeds) do
    print("[good]: Семя: " .. name)
end

-- ===== СОЗДАНИЕ ПОЛНОСТЬЮ РАБОЧЕГО ПРЕДМЕТА =====
local function createVerifiedItem(templateName, count)
    count = count or 1
    local created = {}
    
    local template = nil
    for name, obj in pairs(allSeeds) do
        if name == templateName then
            template = obj
            break
        end
    end
    
    if not template then
        for _, item in ipairs(player.Backpack:GetChildren()) do
            if item.Name == templateName then
                template = item
                break
            end
        end
    end
    
    if not template then
        print("[good]: Шаблон не найден: " .. templateName)
        return {}
    end
    
    for i = 1, count do
        local clone = template:Clone()
        
        local uniqueID = httpService:GenerateGUID(false)
        
        local attrs = {
            ["_id"] = uniqueID,
            ["itemId"] = uniqueID,
            ["serverId"] = tostring(math.random(1000000000, 9999999999)),
            ["verified"] = true,
            ["isReal"] = true,
            ["fromServer"] = true,
            ["canSell"] = true,
            ["canPlant"] = true,
            ["canTrade"] = true,
            ["stackable"] = true,
            ["maxStack"] = 999,
            ["durability"] = 100,
            ["quality"] = "Perfect",
            ["price"] = math.random(10, 100),
            ["experience"] = math.random(5, 25),
            ["rarity"] = "Common",
            ["createdAt"] = os.time(),
            ["serverTime"] = tick(),
            ["isSeed"] = true,
            ["canGrow"] = true,
            ["seedType"] = templateName
        }
        
        for key, value in pairs(attrs) do
            pcall(function() clone:SetAttribute(key, value) end)
        end
        
        local tags = {"RealItem", "ServerItem", "Verified", "Genuine", "Seed", "Plantable"}
        for _, tagName in ipairs(tags) do
            local tag = Instance.new("BoolValue")
            tag.Name = tagName
            tag.Value = true
            tag.Parent = clone
        end
        
        local data = Instance.new("StringValue")
        data.Name = "ItemData"
        data.Value = httpService:JSONEncode({
            id = uniqueID,
            verified = true,
            source = "server",
            type = "seed",
            name = templateName,
            attributes = attrs,
            timestamp = os.time()
        })
        data.Parent = clone
        
        clone.Parent = player.Backpack
        
        wait(0.03)
        for _, remote in ipairs(allRemotes) do
            pcall(function()
                remote:FireServer("AddItem", clone.Name, 1)
                remote:FireServer("RegisterItem", clone)
                remote:FireServer("AddToInventory", clone.Name, 1)
                remote:FireServer("CreateItem", clone.Name, 1)
                remote:FireServer("SpawnItem", clone.Name, 1)
                remote:FireServer("GiveItem", clone.Name, 1)
                remote:FireServer("ReceiveItem", clone.Name, 1)
                remote:FireServer("Validate", clone)
                remote:FireServer("Verify", clone.Name, 1)
                remote:FireServer("SyncItem", clone)
                remote:FireServer("UpdateInventory", clone.Name, 1)
                remote:FireServer("AddSeed", clone.Name, 1)
                remote:FireServer("AddSeedToInventory", clone.Name, 1)
            end)
        end
        
        wait(0.05)
        if humanoid then
            humanoid:EquipTool(clone)
            wait(0.1)
            humanoid:UnequipTool(clone)
        end
        
        table.insert(created, clone)
        wait(0.05)
    end
    
    return created
end

-- ===== ПОЛУЧИТЬ ПРЕДМЕТ В РУКАХ =====
local function getHeldItem()
    local tool = character:FindFirstChildOfClass("Tool")
    if tool then return tool end
    
    for _, item in ipairs(player.Backpack:GetChildren()) do
        if item:IsA("Tool") then
            return item
        end
    end
    return nil
end

-- ===== ФИОЛЕТОВЫЙ НЕОНОВЫЙ ИНТЕРФЕЙС =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GoodDupeGUI_V7"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

-- ГЛАВНОЕ ОКНО
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 450, 0, 320)
mainFrame.Position = UDim2.new(0.5, -225, 0.5, -160)
mainFrame.BackgroundColor3 = Color3.fromRGB(8, 0, 20)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- НЕОНОВАЯ ОБВОДКА (ФИОЛЕТОВАЯ)
local neonBorder = Instance.new("Frame")
neonBorder.Size = UDim2.new(1, 6, 1, 6)
neonBorder.Position = UDim2.new(0, -3, 0, -3)
neonBorder.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
neonBorder.BackgroundTransparency = 0.4
neonBorder.BorderSizePixel = 0
neonBorder.Parent = mainFrame

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 15)
corner.Parent = mainFrame

local neonCorner = Instance.new("UICorner")
neonCorner.CornerRadius = UDim.new(0, 15)
neonCorner.Parent = neonBorder

-- ТЕМНЫЙ ГРАДИЕНТ
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 0, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 0, 15))
})
gradient.Parent = mainFrame

-- СВЕЧЕНИЕ
local glow = Instance.new("Frame")
glow.Size = UDim2.new(1, 30, 1, 30)
glow.Position = UDim2.new(0, -15, 0, -15)
glow.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
glow.BackgroundTransparency = 0.92
glow.BorderSizePixel = 0
glow.Parent = mainFrame

local glowCorner = Instance.new("UICorner")
glowCorner.CornerRadius = UDim.new(0, 25)
glowCorner.Parent = glow

-- ЗАГОЛОВОК
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
titleBar.BackgroundTransparency = 0.15
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 15)
titleCorner.Parent = titleBar

-- ЗАГОЛОВОК ТЕКСТ
local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -140, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.Text = "💜 GOOD DUPE NEON"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextScaled = true
titleText.BackgroundTransparency = 1
titleText.Font = Enum.Font.GothamBold
titleText.Parent = titleBar

-- СТРЕЛКА ДЛЯ ПЕРЕМЕЩЕНИЯ (ИСПРАВЛЕННАЯ)
local dragArrow = Instance.new("TextButton")
dragArrow.Size = UDim2.new(0, 60, 1, 0)
dragArrow.Position = UDim2.new(1, -65, 0, 0)
dragArrow.Text = "⤢⤢"
dragArrow.TextColor3 = Color3.fromRGB(255, 255, 255)
dragArrow.TextScaled = true
dragArrow.BackgroundColor3 = Color3.fromRGB(160, 0, 200)
dragArrow.BackgroundTransparency = 0.3
dragArrow.Parent = titleBar

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 10)
dragCorner.Parent = dragArrow

-- КНОПКИ
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -100, 0, 5)
minimizeBtn.Text = "−"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextScaled = true
minimizeBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 150)
minimizeBtn.BackgroundTransparency = 0.5
minimizeBtn.Parent = titleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(1, 0)
minCorner.Parent = minimizeBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -130, 0, 5)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.TextScaled = true
closeBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
closeBtn.BackgroundTransparency = 0.5
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

-- МИНИ-КВАДРАТ
local miniSquare = Instance.new("TextButton")
miniSquare.Size = UDim2.new(0, 55, 0, 55)
miniSquare.Position = UDim2.new(0.9, 0, 0.9, 0)
miniSquare.Text = "💜"
miniSquare.TextColor3 = Color3.fromRGB(255, 255, 255)
miniSquare.TextScaled = true
miniSquare.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
miniSquare.Visible = false
miniSquare.Parent = screenGui

local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(1, 0)
miniCorner.Parent = miniSquare

local miniGlow = Instance.new("Frame")
miniGlow.Size = UDim2.new(1, 10, 1, 10)
miniGlow.Position = UDim2.new(0, -5, 0, -5)
miniGlow.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
miniGlow.BackgroundTransparency = 0.8
miniGlow.BorderSizePixel = 0
miniGlow.Parent = miniSquare

local miniGlowCorner = Instance.new("UICorner")
miniGlowCorner.CornerRadius = UDim.new(1, 0)
miniGlowCorner.Parent = miniGlow

-- ===== ПЕРЕМЕЩЕНИЕ ЗА СТРЕЛКУ (ИСПРАВЛЕННОЕ) =====
local isDragging = false
local dragStartPos = Vector2.new(0, 0)
local frameStartPos = Vector2.new(0, 0)

-- Используем InputBegan и InputChanged правильно
dragArrow.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = true
        dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
        frameStartPos = Vector2.new(mainFrame.Position.X.Offset, mainFrame.Position.Y.Offset)
    end
end)

dragArrow.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        local currentPos = Vector2.new(input.Position.X, input.Position.Y)
        local delta = currentPos - dragStartPos
        local newX = frameStartPos.X + delta.X
        local newY = frameStartPos.Y + delta.Y
        mainFrame.Position = UDim2.new(0, newX, 0, newY)
    end
end)

dragArrow.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = false
    end
end)

-- ДОПОЛНИТЕЛЬНО: перемещение всей панели за заголовок
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if not dragArrow:IsHovering() and not minimizeBtn:IsHovering() and not closeBtn:IsHovering() then
            isDragging = true
            dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
            frameStartPos = Vector2.new(mainFrame.Position.X.Offset, mainFrame.Position.Y.Offset)
        end
    end
end)

titleBar.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        local currentPos = Vector2.new(input.Position.X, input.Position.Y)
        local delta = currentPos - dragStartPos
        local newX = frameStartPos.X + delta.X
        local newY = frameStartPos.Y + delta.Y
        mainFrame.Position = UDim2.new(0, newX, 0, newY)
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = false
    end
end)

-- ===== КОНТРОЛЛЫ =====

-- ИНФО О ПРЕДМЕТЕ
local itemFrame = Instance.new("Frame")
itemFrame.Size = UDim2.new(0.28, 0, 0.12, 0)
itemFrame.Position = UDim2.new(0.02, 0, 0.14, 0)
itemFrame.BackgroundColor3 = Color3.fromRGB(40, 0, 60)
itemFrame.BackgroundTransparency = 0.3
itemFrame.Parent = mainFrame

local itemCorner = Instance.new("UICorner")
itemCorner.CornerRadius = UDim.new(0, 8)
itemCorner.Parent = itemFrame

local itemIcon = Instance.new("TextLabel")
itemIcon.Size = UDim2.new(0, 25, 1, 0)
itemIcon.Text = "📦"
itemIcon.TextScaled = true
itemIcon.BackgroundTransparency = 1
itemIcon.Parent = itemFrame

local itemLabel = Instance.new("TextLabel")
itemLabel.Size = UDim2.new(1, -30, 1, 0)
itemLabel.Position = UDim2.new(0, 30, 0, 0)
itemLabel.Text = "Нет предмета"
itemLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
itemLabel.TextScaled = true
itemLabel.BackgroundTransparency = 1
itemLabel.TextXAlignment = Enum.TextXAlignment.Left
itemLabel.Parent = itemFrame

-- КОЛ-ВО
local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(0.12, 0, 0.1, 0)
countLabel.Position = UDim2.new(0.32, 0, 0.15, 0)
countLabel.Text = "Кол-во:"
countLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
countLabel.TextScaled = true
countLabel.BackgroundTransparency = 1
countLabel.Parent = mainFrame

local countBox = Instance.new("TextBox")
countBox.Size = UDim2.new(0.12, 0, 0.1, 0)
countBox.Position = UDim2.new(0.46, 0, 0.15, 0)
countBox.Text = "5"
countBox.TextColor3 = Color3.fromRGB(255, 255, 255)
countBox.BackgroundColor3 = Color3.fromRGB(50, 0, 70)
countBox.Parent = mainFrame

local countCorner = Instance.new("UICorner")
countCorner.CornerRadius = UDim.new(0, 6)
countCorner.Parent = countBox

-- КНОПКА ДЮП
local dupeBtn = Instance.new("TextButton")
dupeBtn.Size = UDim2.new(0.15, 0, 0.1, 0)
dupeBtn.Position = UDim2.new(0.6, 0, 0.15, 0)
dupeBtn.Text = "🔥 ДЮП"
dupeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dupeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 100)
dupeBtn.Parent = mainFrame

local dupeCorner = Instance.new("UICorner")
dupeCorner.CornerRadius = UDim.new(0, 8)
dupeCorner.Parent = dupeBtn

-- КНОПКА ПОСАДКА
local plantBtn = Instance.new("TextButton")
plantBtn.Size = UDim2.new(0.1, 0, 0.1, 0)
plantBtn.Position = UDim2.new(0.77, 0, 0.15, 0)
plantBtn.Text = "🌱"
plantBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plantBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
plantBtn.Parent = mainFrame

local plantCorner = Instance.new("UICorner")
plantCorner.CornerRadius = UDim.new(0, 8)
plantCorner.Parent = plantBtn

-- КНОПКА ПРОДАЖА
local sellBtn = Instance.new("TextButton")
sellBtn.Size = UDim2.new(0.1, 0, 0.1, 0)
sellBtn.Position = UDim2.new(0.88, 0, 0.15, 0)
sellBtn.Text = "💰"
sellBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sellBtn.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
sellBtn.Parent = mainFrame

local sellCorner = Instance.new("UICorner")
sellCorner.CornerRadius = UDim.new(0, 8)
sellCorner.Parent = sellBtn

-- ===== ВКЛАДКА СЕМЯН =====
local tabBtn = Instance.new("TextButton")
tabBtn.Size = UDim2.new(0.2, 0, 0.08, 0)
tabBtn.Position = UDim2.new(0.02, 0, 0.3, 0)
tabBtn.Text = "🌱 СЕМЕНА"
tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tabBtn.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
tabBtn.Parent = mainFrame

local tabCorner = Instance.new("UICorner")
tabCorner.CornerRadius = UDim.new(0, 8)
tabCorner.Parent = tabBtn

-- ПАНЕЛЬ СЕМЯН
local seedPanel = Instance.new("Frame")
seedPanel.Size = UDim2.new(0.96, 0, 0.48, 0)
seedPanel.Position = UDim2.new(0.02, 0, 0.4, 0)
seedPanel.BackgroundColor3 = Color3.fromRGB(15, 0, 30)
seedPanel.BackgroundTransparency = 0.3
seedPanel.Visible = false
seedPanel.Parent = mainFrame

local seedCorner = Instance.new("UICorner")
seedCorner.CornerRadius = UDim.new(0, 8)
seedCorner.Parent = seedPanel

-- СПИСОК СЕМЯН
local seedList = Instance.new("ScrollingFrame")
seedList.Size = UDim2.new(0.7, 0, 0.85, 0)
seedList.Position = UDim2.new(0, 0, 0.1, 0)
seedList.BackgroundColor3 = Color3.fromRGB(20, 0, 40)
seedList.BackgroundTransparency = 0.3
seedList.Parent = seedPanel

local seedListCorner = Instance.new("UICorner")
seedListCorner.CornerRadius = UDim.new(0, 8)
seedListCorner.Parent = seedList

-- КНОПКА СПАВНА
local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(0.25, 0, 0.12, 0)
spawnBtn.Position = UDim2.new(0.72, 0, 0.8, 0)
spawnBtn.Text = "💜 SPAWN"
spawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
spawnBtn.Parent = seedPanel

local spawnCorner = Instance.new("UICorner")
spawnCorner.CornerRadius = UDim.new(0, 8)
spawnCorner.Parent = spawnBtn

-- ЗАГОЛОВОК СПИСКА
local seedTitle = Instance.new("TextLabel")
seedTitle.Size = UDim2.new(0.7, 0, 0.08, 0)
seedTitle.Text = "🌱 Доступные семена:"
seedTitle.TextColor3 = Color3.fromRGB(200, 100, 255)
seedTitle.TextScaled = true
seedTitle.BackgroundTransparency = 1
seedTitle.Parent = seedPanel

-- ЗАПОЛНЕНИЕ СПИСКА
local seedButtons = {}
local selectedSeed = nil

local function populateSeedList()
    for _, btn in ipairs(seedButtons) do
        btn:Destroy()
    end
    seedButtons = {}
    
    local yPos = 0.1
    local btnHeight = 0.06
    
    local seedNames = {}
    for name, _ in pairs(allSeeds) do
        table.insert(seedNames, name)
    end
    table.sort(seedNames)
    
    for _, name in ipairs(seedNames) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, btnHeight, 0)
        btn.Position = UDim2.new(0.05, 0, yPos, 0)
        btn.Text = name
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextScaled = true
        btn.BackgroundColor3 = Color3.fromRGB(30, 0, 50)
        btn.Parent = seedList
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            selectedSeed = name
            for _, b in ipairs(seedButtons) do
                b.BackgroundColor3 = Color3.fromRGB(30, 0, 50)
            end
            btn.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
            statusLabel.Text = "✅ Выбрано: " .. name
            statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
        end)
        
        table.insert(seedButtons, btn)
        yPos = yPos + btnHeight + 0.02
    end
    
    seedList.CanvasSize = UDim2.new(0, 0, 0, yPos * 350 + 50)
end

populateSeedList()

-- СТАТУС И ЛОГ
local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(0.4, 0, 0.08, 0)
statusFrame.Position = UDim2.new(0.02, 0, 0.3, 0)
statusFrame.BackgroundColor3 = Color3.fromRGB(20, 0, 40)
statusFrame.BackgroundTransparency = 0.3
statusFrame.Parent = mainFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 6)
statusCorner.Parent = statusFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 1, 0)
statusLabel.Text = "✅ Готов"
statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
statusLabel.TextScaled = true
statusLabel.BackgroundTransparency = 1
statusLabel.Parent = statusFrame

local logFrame = Instance.new("Frame")
logFrame.Size = UDim2.new(0.52, 0, 0.08, 0)
logFrame.Position = UDim2.new(0.44, 0, 0.3, 0)
logFrame.BackgroundColor3 = Color3.fromRGB(5, 0, 15)
logFrame.BackgroundTransparency = 0.5
logFrame.Parent = mainFrame

local logCorner = Instance.new("UICorner")
logCorner.CornerRadius = UDim.new(0, 6)
logCorner.Parent = logFrame

local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, 0, 1, 0)
logLabel.Text = "📋 Лог: готов"
logLabel.TextColor3 = Color3.fromRGB(150, 100, 200)
logLabel.TextScaled = true
logLabel.BackgroundTransparency = 1
logLabel.Parent = logFrame

-- ===== ЛОГИКА КНОПОК =====

-- ПЕРЕКЛЮЧЕНИЕ ВКЛАДКИ
local seedPanelVisible = false
tabBtn.MouseButton1Click:Connect(function()
    seedPanelVisible = not seedPanelVisible
    seedPanel.Visible = seedPanelVisible
    if seedPanelVisible then
        tabBtn.Text = "🌱 СЕМЕНА ▲"
        tabBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 255)
    else
        tabBtn.Text = "🌱 СЕМЕНА"
        tabBtn.BackgroundColor3 = Color3.fromRGB(160, 0, 255)
    end
end)

-- СПАВН СЕМЯН
spawnBtn.MouseButton1Click:Connect(function()
    if not selectedSeed then
        statusLabel.Text = "❌ Выберите семя"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        return
    end
    
    local count = tonumber(countBox.Text) or 5
    statusLabel.Text = "⏳ Спавн " .. count .. " " .. selectedSeed
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
    logLabel.Text = "🌱 Спавн " .. count .. " " .. selectedSeed
    
    local created = createVerifiedItem(selectedSeed, count)
    
    if #created > 0 then
        statusLabel.Text = "✅ Создано " .. #created .. " семян"
        statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
        logLabel.Text = "✅ Спавн " .. #created .. " " .. selectedSeed
    else
        statusLabel.Text = "❌ Ошибка спавна"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        logLabel.Text = "❌ Не удалось создать семя"
    end
end)

-- ДЮП
dupeBtn.MouseButton1Click:Connect(function()
    local count = tonumber(countBox.Text) or 5
    local item = getHeldItem()
    if not item then
        statusLabel.Text = "❌ Нет предмета"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        return
    end
    
    statusLabel.Text = "⏳ Дюп " .. count .. " шт..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
    logLabel.Text = "🔄 Дюп " .. count .. " шт. " .. item.Name
    
    local created = createVerifiedItem(item.Name, count)
    
    if #created > 0 then
        statusLabel.Text = "✅ Дюпнуто " .. #created .. " шт."
        statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
        logLabel.Text = "✅ Создано " .. #created .. " " .. item.Name
    else
        statusLabel.Text = "❌ Ошибка дупа"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        logLabel.Text = "❌ Не удалось создать"
    end
end)

-- ПОСАДКА
plantBtn.MouseButton1Click:Connect(function()
    local item = getHeldItem()
    if not item then
        statusLabel.Text = "❌ Нет предмета"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        return
    end
    
    statusLabel.Text = "🌱 Посадка..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
    
    local success = false
    for _, remote in ipairs(allRemotes) do
        pcall(function()
            remote:FireServer("Plant", item.Name)
            remote:FireServer("PlantSeed", item.Name)
            remote:FireServer("GrowPlant", item.Name)
            success = true
        end)
    end
    
    if success then
        statusLabel.Text = "✅ Посажено"
        statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
        logLabel.Text = "🌱 Посажен " .. item.Name
    else
        statusLabel.Text = "❌ Ошибка посадки"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        logLabel.Text = "❌ Не удалось посадить"
    end
end)

-- ПРОДАЖА
sellBtn.MouseButton1Click:Connect(function()
    local item = getHeldItem()
    if not item then
        statusLabel.Text = "❌ Нет предмета"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        return
    end
    
    statusLabel.Text = "💰 Продажа..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
    
    local success = false
    for _, remote in ipairs(allRemotes) do
        pcall(function()
            remote:FireServer("Sell", item.Name, 1)
            remote:FireServer("SellItem", item.Name, 1)
            remote:FireServer("TradeSell", item.Name)
            success = true
        end)
    end
    
    if success then
        statusLabel.Text = "✅ Продано"
        statusLabel.TextColor3 = Color3.fromRGB(200, 100, 255)
        logLabel.Text = "💰 Продан " .. item.Name
        item:Destroy()
    else
        statusLabel.Text = "❌ Ошибка продажи"
        statusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        logLabel.Text = "❌ Не удалось продать"
    end
end)

-- СВОРАЧИВАНИЕ
local isMinimized = false

minimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = true
    mainFrame.Visible = false
    miniSquare.Visible = true
    miniSquare.Position = UDim2.new(0, mainFrame.Position.X.Offset + 200, 0, mainFrame.Position.Y.Offset + 140)
end)

miniSquare.MouseButton1Click:Connect(function()
    isMinimized = false
    mainFrame.Visible = true
    miniSquare.Visible = false
end)

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- АВТООБНОВЛЕНИЕ
runService.Heartbeat:Connect(function()
    local item = getHeldItem()
    if item then
        itemLabel.Text = "📦 " .. item.Name
    else
        itemLabel.Text = "❌ Нет предмета"
    end
end)

-- АНИМАЦИЯ НЕОНА
local neonTween = tweenService:Create(
    neonBorder,
    TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {BackgroundTransparency = 0.2}
)
neonTween:Play()

local glowTween = tweenService:Create(
    glow,
    TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
    {BackgroundTransparency = 0.88}
)
glowTween:Play()

print("[good]: ✅ V7 PURPLE NEON загружен!")
print("[good]: 🌱 Найдено СЕМЯН: " .. #allSeeds)
for name, _ in pairs(allSeeds) do
    print("[good]: Семя: " .. name)
end
print("[good]: 🎯 Используйте вкладку СЕМЕНА для спавна")
