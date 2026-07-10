-- Ultimate Backdoor Finder v2.0
-- Ищет все возможные уязвимости в плейсе

local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BackdoorGUI"
gui.Parent = game.CoreGui

-- Главное окно
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 420)
main.Position = UDim2.new(0.5, -150, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
main.BorderSizePixel = 0
main.Visible = false
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", main).Color = Color3.fromRGB(255, 50, 50)
main.UIStroke.Thickness = 2

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.Text = "ULTIMATE BACKDOOR FINDER"
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(255, 50, 50)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Parent = main

-- Иконка
local icon = Instance.new("TextButton")
icon.Size = UDim2.new(0, 45, 0, 45)
icon.Position = UDim2.new(0, 20, 0.5, -22)
icon.Text = "BD"
icon.TextSize = 18
icon.TextColor3 = Color3.fromRGB(255, 255, 255)
icon.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
icon.BorderSizePixel = 0
icon.Parent = gui

Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 22)

icon.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

-- Список результатов
local results = Instance.new("ScrollingFrame")
results.Size = UDim2.new(1, -20, 0, 280)
results.Position = UDim2.new(0, 10, 0, 30)
results.BackgroundColor3 = Color3.fromRGB(15, 10, 10)
results.BackgroundTransparency = 0.3
results.BorderSizePixel = 0
results.Parent = main

-- Статус
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.new(0, 10, 0, 315)
status.Text = "Ready. Click buttons below to scan."
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(255, 170, 170)
status.BackgroundTransparency = 1
status.Parent = main

-- Функция поиска
local function addResult(text, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.Text = text
    label.TextSize = 10
    label.TextColor3 = color or Color3.fromRGB(255, 200, 200)
    label.BackgroundTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = results
    
    -- Обновляем размер канваса
    local count = 0
    for _, child in ipairs(results:GetChildren()) do
        if child:IsA("TextLabel") then count = count + 1 end
    end
    results.CanvasSize = UDim2.new(0, 0, 0, count * 20)
end

local function clearResults()
    for _, child in ipairs(results:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
end

-- СКАНЕРЫ

-- 1. Поиск RemoteEvent/RemoteFunction
local function scanRemotes()
    addResult("🔍 Scanning RemoteEvents/RemoteFunctions...", Color3.fromRGB(255, 255, 100))
    
    local suspicious = {}
    local allRemotes = {}
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            table.insert(allRemotes, obj:GetFullName())
            
            local name = obj.Name:lower()
            local parent = obj.Parent
            
            -- Подозрительные названия
            if name:find("fire") or name:find("exploit") or name:find("hack") or 
               name:find("backdoor") or name:find("exec") or name:find("run") or
               name:find("load") or name:find("require") or name:find("dofile") or
               name:find("script") or name:find("code") or name:find("cmd") or
               name:find("admin") or name:find("command") or name:find("exec") or
               name:find("eval") or name:find("inject") or name:find("bypass") then
                table.insert(suspicious, obj:GetFullName())
            end
            
            -- Проверка родителя
            if parent and (parent:IsA("Script") or parent:IsA("LocalScript") or parent:IsA("ModuleScript")) then
                table.insert(suspicious, obj:GetFullName() .. " (inside script!)")
            end
        end
    end
    
    addResult("✅ Total Remotes: " .. #allRemotes, Color3.fromRGB(100, 255, 100))
    
    if #suspicious > 0 then
        addResult("⚠️ Suspicious remotes found:", Color3.fromRGB(255, 100, 100))
        for _, name in ipairs(suspicious) do
            addResult("   • " .. name, Color3.fromRGB(255, 150, 150))
        end
    else
        addResult("No suspicious remotes found", Color3.fromRGB(255, 200, 200))
    end
    
    return allRemotes, suspicious
end

-- 2. Поиск уязвимых локальных скриптов
local function scanLocalScripts()
    addResult("", Color3.fromRGB(255, 255, 255))
    addResult("🔍 Scanning LocalScripts for vulnerabilities...", Color3.fromRGB(255, 255, 100))
    
    local found = false
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("LocalScript") then
            local source = obj.Source or ""
            local lowered = source:lower()
            
            -- Ищем require
            if lowered:find("require") and lowered:find("%d+") then
                addResult("⚠️ Require with IDs in: " .. obj:GetFullName(), Color3.fromRGB(255, 150, 100))
                found = true
            end
            
            -- Ищем loadstring
            if lowered:find("loadstring") then
                addResult("⚠️ loadstring in: " .. obj:GetFullName(), Color3.fromRGB(255, 100, 100))
                found = true
            end
            
            -- Ищем getfenv/setfenv
            if lowered:find("getfenv") or lowered:find("setfenv") then
                addResult("⚠️ getfenv/setfenv in: " .. obj:GetFullName(), Color3.fromRGB(255, 150, 100))
                found = true
            end
            
            -- Ищем game:GetService
            if lowered:find("game:getservice") then
                local services = {}
                for service in lowered:gmatch("game:getservice%(\"([^\"]+)\"%)") do
                    table.insert(services, service)
                end
                if #services > 0 then
                    addResult("📡 Uses services: " .. table.concat(services, ", ") .. " in: " .. obj:GetFullName(), Color3.fromRGB(150, 200, 255))
                    found = true
                end
            end
        end
    end
    
    if not found then
        addResult("No vulnerable LocalScripts found", Color3.fromRGB(255, 200, 200))
    end
end

-- 3. Поиск открытых портов/сервисов
local function scanServices()
    addResult("", Color3.fromRGB(255, 255, 255))
    addResult("🔍 Scanning Services...", Color3.fromRGB(255, 255, 100))
    
    local services = {
        "HttpService", "MarketplaceService", "DataStoreService",
        "MessagingService", "TeleportService", "StarterGui",
        "ReplicatedStorage", "ServerStorage", "ServerScriptService"
    }
    
    for _, serviceName in ipairs(services) do
        local success, service = pcall(function()
            return game:GetService(serviceName)
        end)
        if success and service then
            addResult("✅ " .. serviceName .. " - Accessible", Color3.fromRGB(100, 255, 100))
        end
    end
end

-- 4. Поиск подозрительных объектов
local function scanObjects()
    addResult("", Color3.fromRGB(255, 255, 255))
    addResult("🔍 Scanning for suspicious objects...", Color3.fromRGB(255, 255, 100))
    
    local found = false
    
    for _, obj in ipairs(game:GetDescendants()) do
        -- Ищем Hint/Message
        if obj:IsA("Hint") or obj:IsA("Message") then
            local text = obj.Text or ""
            if text:find("backdoor") or text:find("exploit") or text:find("hack") then
                addResult("⚠️ Suspicious text in " .. obj.ClassName .. ": " .. text, Color3.fromRGB(255, 150, 100))
                found = true
            end
        end
        
        -- Ищем StringValue с командами
        if obj:IsA("StringValue") then
            local val = obj.Value:lower()
            if val:find("loadstring") or val:find("require") or val:find("print") then
                addResult("⚠️ StringValue with code: " .. obj:GetFullName() .. " = " .. obj.Value, Color3.fromRGB(255, 100, 100))
                found = true
            end
        end
        
        -- Ищем скрытые скрипты
        if (obj:IsA("Script") or obj:IsA("LocalScript")) and obj.Disabled then
            addResult("💤 Disabled script: " .. obj:GetFullName(), Color3.fromRGB(200, 200, 100))
            found = true
        end
    end
    
    if not found then
        addResult("No suspicious objects found", Color3.fromRGB(255, 200, 200))
    end
end

-- 5. Поиск уязвимых ModuleScripts
local function scanModules()
    addResult("", Color3.fromRGB(255, 255, 255))
    addResult("🔍 Scanning ModuleScripts...", Color3.fromRGB(255, 255, 100))
    
    local found = false
    
    for _, obj in ipairs(game:GetDescendants()) do
        if obj:IsA("ModuleScript") then
            local source = obj.Source or ""
            local lowered = source:lower()
            
            if lowered:find("return") and lowered:find("function") then
                addResult("📦 Module with functions: " .. obj:GetFullName(), Color3.fromRGB(150, 200, 255))
                found = true
            end
        end
    end
    
    if not found then
        addResult("No interesting ModuleScripts found", Color3.fromRGB(255, 200, 200))
    end
end

-- 6. Полное сканирование
local function fullScan()
    clearResults()
    addResult("🚀 STARTING FULL SCAN...", Color3.fromRGB(255, 255, 100))
    addResult("=" .. string.rep("=", 40), Color3.fromRGB(100, 100, 100))
    
    local startTime = tick()
    
    scanRemotes()
    scanLocalScripts()
    scanServices()
    scanObjects()
    scanModules()
    
    local elapsed = tick() - startTime
    addResult("", Color3.fromRGB(255, 255, 255))
    addResult("=" .. string.rep("=", 40), Color3.fromRGB(100, 100, 100))
    addResult("✅ Scan completed in " .. string.format("%.2f", elapsed) .. " seconds", Color3.fromRGB(100, 255, 100))
    
    status.Text = "Scan complete! " .. string.format("%.2f", elapsed) .. "s"
end

-- Кнопки
local buttons = {
    {"Full Scan (All)", fullScan},
    {"Remotes Only", function() clearResults() scanRemotes() status.Text = "Remotes scan complete" end},
    {"LocalScripts", function() clearResults() scanLocalScripts() status.Text = "LocalScripts scan complete" end},
    {"Services", function() clearResults() scanServices() status.Text = "Services scan complete" end},
    {"Objects", function() clearResults() scanObjects() status.Text = "Objects scan complete" end},
    {"Modules", function() clearResults() scanModules() status.Text = "Modules scan complete" end},
    {"Clear Results", function() clearResults() status.Text = "Results cleared" end},
}

for i, btnData in ipairs(buttons) do
    local name, func = btnData[1], btnData[2]
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 24)
    btn.Position = UDim2.new(0, 10 + ((i-1)%2)*140, 0, 340 + math.floor((i-1)/2)*26)
    btn.Text = name
    btn.TextSize = 10
    btn.TextColor3 = Color3.fromRGB(255, 170, 170)
    btn.BackgroundColor3 = Color3.fromRGB(30, 10, 10)
    btn.BorderSizePixel = 0
    btn.Parent = main
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseButton1Click:Connect(func)
end

-- Авто-запуск полного скана
fullScan()

print("Ultimate Backdoor Finder Loaded!")
