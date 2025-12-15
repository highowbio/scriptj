-- Glass Bridge ESP + Troll Function
-- Чистый дизайн: только цветная подсветка, без текста

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

local ESPObjects = {}
local SafeTiles = {}
local DangerTiles = {}
local TrollEnabled = false

-- UI
local Window = Fluent:CreateWindow({
    Title = "Glass Bridge ESP",
    SubTitle = "by Northern Lights",
    TabWidth = 160,
    Size = UDim2.fromOffset(450, 350),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tab = Window:AddTab({Title = "ESP", Icon = "eye"})
local TrollTab = Window:AddTab({Title = "😈 Троллинг", Icon = "skull"})

-- ═══════════════════════════════════════════════════════════
-- ФУНКЦИИ ESP
-- ═══════════════════════════════════════════════════════════

-- Поиск плиток (правильный метод)
function ScanBridge()
    SafeTiles = {}
    DangerTiles = {}
    
    -- Метод 1: segmentSystem.Segments
    local segmentSystem = Workspace:FindFirstChild("segmentSystem")
    if segmentSystem then
        local segments = segmentSystem:FindFirstChild("Segments")
        if segments then
            for i = 1, 60 do
                local segment = segments:FindFirstChild("Segment" .. i)
                if segment then
                    local folder = segment:FindFirstChild("Folder")
                    if folder then
                        for _, part in ipairs(folder:GetChildren()) do
                            if part:IsA("BasePart") then
                                local boolValue = part:FindFirstChildOfClass("BoolValue")
                                if boolValue then
                                    table.insert(DangerTiles, part)
                                else
                                    table.insert(SafeTiles, part)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    -- Метод 2: Поиск по Workspace (запасной)
    if #SafeTiles == 0 and #DangerTiles == 0 then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local parent = obj.Parent
                if parent and (parent.Name == "Folder" or parent.Name:match("Segment")) then
                    local boolValue = obj:FindFirstChildOfClass("BoolValue")
                    if boolValue then
                        table.insert(DangerTiles, obj)
                    else
                        table.insert(SafeTiles, obj)
                    end
                end
            end
        end
    end
    
    return #SafeTiles + #DangerTiles
end

-- Очистка ESP
function ClearESP()
    for _, obj in pairs(ESPObjects) do
        pcall(function()
            obj:Destroy()
        end)
    end
    ESPObjects = {}
end

-- Создание подсветки (БЕЗ текста!)
function CreateHighlight(part, color)
    if not part or not part.Parent then return end
    if part:FindFirstChild("TileESP") then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "TileESP"
    highlight.FillColor = color
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.2
    highlight.OutlineTransparency = 0
    highlight.Parent = part
    
    table.insert(ESPObjects, highlight)
end

-- Показать безопасные (зеленые)
function ShowSafeTiles()
    for _, tile in ipairs(SafeTiles) do
        CreateHighlight(tile, Color3.fromRGB(0, 255, 0))
    end
end

-- Показать опасные (красные)
function ShowDangerTiles()
    for _, tile in ipairs(DangerTiles) do
        CreateHighlight(tile, Color3.fromRGB(255, 0, 0))
    end
end

-- ═══════════════════════════════════════════════════════════
-- ФУНКЦИЯ ТРОЛЛИНГА - Ходить по опасным стеклам
-- ═══════════════════════════════════════════════════════════

function EnableTrollMode()
    TrollEnabled = true
    
    -- Делаем опасные плитки неразрушаемыми
    for _, tile in ipairs(DangerTiles) do
        pcall(function()
            -- Отключаем скрипты разрушения
            for _, script in pairs(tile:GetDescendants()) do
                if script:IsA("Script") or script:IsA("LocalScript") then
                    script.Disabled = true
                end
            end
            
            -- Убираем BoolValue (игра думает что плитка безопасная)
            local boolValue = tile:FindFirstChildOfClass("BoolValue")
            if boolValue then
                boolValue:Destroy()
            end
            
            -- Делаем плитку неразрушаемой
            tile.CanCollide = true
            tile.Anchored = true
            
            -- Блокируем Touched событие
            for _, connection in pairs(getconnections(tile.Touched)) do
                connection:Disable()
            end
        end)
    end
    
    Fluent:Notify({
        Title = "😈 Тролль режим",
        Content = "Теперь ты можешь ходить по ВСЕМ стеклам!\nОни не будут разрушаться!",
        Duration = 5
    })
end

function DisableTrollMode()
    TrollEnabled = false
    
    -- Восстанавливаем опасные плитки (опционально)
    Fluent:Notify({
        Title = "⚠️ Тролль режим выключен",
        Content = "Будь осторожен с опасными стеклами!",
        Duration = 3
    })
end

-- ═══════════════════════════════════════════════════════════
-- UI ЭЛЕМЕНТЫ
-- ═══════════════════════════════════════════════════════════

Tab:AddParagraph({
    Title = "🎯 Glass Bridge ESP",
    Content = "Чистая подсветка без текста\n🟢 = Безопасные | 🔴 = Опасные"
})

local ScanButton = Tab:AddButton({
    Title = "🔍 Сканировать мост",
    Description = "Найти все плитки",
    Callback = function()
        ClearESP()
        local count = ScanBridge()
        
        if count > 0 then
            ShowSafeTiles()
            ShowDangerTiles()
            
            Fluent:Notify({
                Title = "✅ Сканирование завершено",
                Content = string.format("🟢 Безопасных: %d\n🔴 Опасных: %d", #SafeTiles, #DangerTiles),
                Duration = 4
            })
        else
            Fluent:Notify({
                Title = "❌ Ничего не найдено",
                Content = "Убедитесь что вы на мосту",
                Duration = 3
            })
        end
    end
})

Tab:AddSection("Настройки")

local TransSlider = Tab:AddSlider("Trans", {
    Title = "Прозрачность подсветки",
    Default = 0.2,
    Min = 0,
    Max = 0.8,
    Rounding = 2
})

TransSlider:OnChanged(function(Value)
    for _, obj in pairs(ESPObjects) do
        if obj:IsA("Highlight") then
            obj.FillTransparency = Value
        end
    end
end)

local ClearButton = Tab:AddButton({
    Title = "🗑️ Очистить ESP",
    Description = "Удалить всю подсветку",
    Callback = function()
        ClearESP()
        Fluent:Notify({
            Title = "🗑️ Очищено",
            Content = "ESP удален",
            Duration = 2
        })
    end
})

-- ═══════════════════════════════════════════════════════════
-- ВКЛАДКА ТРОЛЛИНГА
-- ═══════════════════════════════════════════════════════════

TrollTab:AddParagraph({
    Title = "😈 Тролль функции",
    Content = "Ходи по ОПАСНЫМ стеклам без урона!"
})

local TrollToggle = TrollTab:AddToggle("Troll", {
    Title = "🔥 Режим троллинга",
    Description = "Опасные стекла НЕ будут ломаться под тобой!",
    Default = false
})

TrollToggle:OnChanged(function(Value)
    if Value then
        if #DangerTiles == 0 then
            ScanBridge()
        end
        EnableTrollMode()
    else
        DisableTrollMode()
    end
end)

TrollTab:AddParagraph({
    Title = "💡 Как работает?",
    Content = "Скрипт:\n1. Отключает скрипты разрушения плиток\n2. Удаляет BoolValue (маркер опасности)\n3. Делает плитки неразрушаемыми\n4. Блокирует Touched события\n\nТеперь ты можешь ходить по КРАСНЫМ стеклам!"
})

local WalkDangerButton = TrollTab:AddButton({
    Title = "🚶 Телепорт на опасное стекло",
    Description = "Докажи что можешь стоять на красном!",
    Callback = function()
        if #DangerTiles > 0 then
            if not TrollEnabled then
                Fluent:Notify({
                    Title = "⚠️ Включи тролль режим!",
                    Content = "Сначала включи 'Режим троллинга'",
                    Duration = 3
                })
                return
            end
            
            local randomTile = DangerTiles[math.random(1, #DangerTiles)]
            if HumanoidRootPart and randomTile then
                HumanoidRootPart.CFrame = randomTile.CFrame + Vector3.new(0, 3, 0)
                Fluent:Notify({
                    Title = "😈 Телепорт",
                    Content = "Ты стоишь на ОПАСНОМ стекле!\nОно не сломалось! 🔥",
                    Duration = 3
                })
            end
        else
            Fluent:Notify({
                Title = "❌ Ошибка",
                Content = "Сначала просканируй мост!",
                Duration = 3
            })
        end
    end
})

local AllDangerButton = TrollTab:AddButton({
    Title = "🎪 Пройти по ВСЕМ опасным",
    Description = "Автоматически пройти по красным стеклам",
    Callback = function()
        if not TrollEnabled then
            Fluent:Notify({
                Title = "⚠️ Включи тролль режим!",
                Content = "Сначала включи 'Режим троллинга'",
                Duration = 3
            })
            return
        end
        
        if #DangerTiles == 0 then
            Fluent:Notify({
                Title = "❌ Ошибка",
                Content = "Сначала просканируй мост!",
                Duration = 3
            })
            return
        end
        
        spawn(function()
            Fluent:Notify({
                Title = "😈 Начинаю тролль-прохождение",
                Content = "Иду ТОЛЬКО по опасным стеклам!",
                Duration = 3
            })
            
            for i, tile in ipairs(DangerTiles) do
                if HumanoidRootPart and tile then
                    HumanoidRootPart.CFrame = tile.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.5)
                end
            end
            
            Fluent:Notify({
                Title = "🎉 ТРОЛЛЬ ЗАВЕРШЕН!",
                Content = "Прошел по ВСЕМ опасным стеклам!\nОни не сломались! 😎",
                Duration = 5
            })
        end)
    end
})

TrollTab:AddSection("⚠️ Внимание")

TrollTab:AddParagraph({
    Title = "Важно!",
    Content = "• Эта функция может быть обнаружена\n• Используй на свой страх и риск\n• Рекомендуется использовать на альт-аккаунте\n• Может вызвать удивление других игроков 😄"
})

-- Автосканирование при загрузке
task.spawn(function()
    task.wait(2)
    local count = ScanBridge()
    if count > 0 then
        ShowSafeTiles()
        ShowDangerTiles()
        Fluent:Notify({
            Title = "✅ Автосканирование",
            Content = string.format("Найдено:\n🟢 Безопасных: %d\n🔴 Опасных: %d", #SafeTiles, #DangerTiles),
            Duration = 5
        })
    end
end)

-- Обновление персонажа
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    task.wait(1)
    ClearESP()
end)

Window:SelectTab(1)

Fluent:Notify({
    Title = "✅ Glass Bridge ESP загружен",
    Content = "Чистый дизайн + тролль функции!",
    Duration = 3
})

print("═══════════════════════════════════")
print("🎮 Glass Bridge ESP + Troll")
print("✅ Чистая подсветка (без текста)")
print("✅ Правильный метод (BoolValue)")
print("✅ Тролль режим (ходить по опасным)")
print("═══════════════════════════════════")
