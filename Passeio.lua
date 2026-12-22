-- ============================================================
-- Will - Aimbot Rotação Pura + ESP Fino + WindUI Amarelo
-- ============================================================

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:AddTheme({
    Name = "YellowTheme",
    Accent = Color3.fromHex("#FFD700"),
    Background = Color3.fromHex("#1A1A00"),
    Outline = Color3.fromHex("#FFC800"),
    Text = Color3.fromHex("#FFF8DC"),
    Placeholder = Color3.fromHex("#B8A000"),
    Button = Color3.fromHex("#8B7500"),
    Icon = Color3.fromHex("#FFD700"),
})

local Window = WindUI:CreateWindow({
    Title = "Will",
    Author = "Will",
    Theme = "YellowTheme",
    Size = UDim2.fromOffset(360, 420),
    Transparent = true,
    Resizable = true,
    User = { Enabled = true, Anonymous = true },
})

local FPSTag = Window:Tag({ Title = "FPS: 0", Color = Color3.fromHex("#FFD700") })
local PingTag = Window:Tag({ Title = "Ping: 0ms", Color = Color3.fromHex("#FFD700") })

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ===== FPS =====
local lastUpdate, frameCount = tick(), 0
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastUpdate >= 1 then
        local fps = math.floor(frameCount / (now - lastUpdate))
        FPSTag:SetTitle("FPS: " .. fps)
        FPSTag:SetColor(fps >= 50 and Color3.fromHex("#00FF00")
            or fps >= 30 and Color3.fromHex("#FFD700")
            or Color3.fromHex("#FF0000"))
        frameCount, lastUpdate = 0, now
    end
end)

-- ===== Ping =====
task.spawn(function()
    while true do
        local ok, ping = pcall(function()
            return math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if ok and ping then
            PingTag:SetTitle("Ping: " .. ping .. "ms")
            PingTag:SetColor(ping <= 50 and Color3.fromHex("#00FF00")
                or ping <= 100 and Color3.fromHex("#FFD700")
                or ping <= 200 and Color3.fromHex("#FFA500")
                or ping <= 250 and Color3.fromHex("#FF0000"))
        end
        task.wait(2)
    end
end)

-- ===== Configurações =====
local Settings = {
    Enabled = false,
    AimPart = "UpperTorso",
    MaxDistance = 1000,
    MinTargetDistance = 15,
    FOV = 250,
    Target = nil,
    Locked = false,
    Prediction = 0.03,

    ESPEnabled = false,
    ESPColor = Color3.fromHex("#FF0000"),
}

local BodyParts = {
    Head = true,
    Torso = true,
    UpperTorso = true,
    LowerTorso = true,
    ["Left Arm"] = true,
    ["Right Arm"] = true,
    ["Left Leg"] = true,
    ["Right Leg"] = true,
    HumanoidRootPart = true,
}

-- ===== Reset de Segurança =====
local function ResetEverything()
    Settings.Enabled = false
    Settings.ESPEnabled = false
    Settings.Target = nil
    Settings.Locked = false

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then Camera.CameraSubject = hum end
    end
    Camera.CameraType = Enum.CameraType.Custom

    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            for _, part in ipairs(p.Character:GetChildren()) do
                if part:IsA("BasePart") then
                    for _, ch in ipairs(part:GetChildren()) do
                        if ch:IsA("BoxHandleAdornment") or ch:IsA("SelectionBox") then
                            ch:Destroy()
                        end
                    end
                end
            end
        end
    end
end

-- ===== ESP CONTORNO FINO =====
local ESPCache = {}

local function ClearESPForPlayer(player)
    local objects = ESPCache[player]
    if objects then
        for _, obj in ipairs(objects) do
            pcall(function()
                if obj and obj.Destroy then obj:Destroy() end
            end)
        end
        ESPCache[player] = nil
    end
end

local function CreateESPForChar(player, char)
    if player == LocalPlayer or not char then return end
    ClearESPForPlayer(player)

    local objects = {}

    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") and BodyParts[part.Name] then
            local box = Instance.new("BoxHandleAdornment")
            box.Size = part.Size
            box.Adornee = part
            box.AlwaysOnTop = false
            box.ZIndex = 2
            box.Transparency = 0.45
            box.Color3 = Settings.ESPColor
            box.Parent = part
            table.insert(objects, box)
        end
    end

    ESPCache[player] = objects
end

local function RefreshAllESP()
    for player, _ in pairs(ESPCache) do
        ClearESPForPlayer(player)
    end
    if not Settings.ESPEnabled then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            CreateESPForChar(player, player.Character)
        end
    end
end

local function UpdateESPVisibility()
    for player, objects in pairs(ESPCache) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local visible = Settings.ESPEnabled and char ~= nil and hum ~= nil and hum.Health > 0

        for _, obj in ipairs(objects) do
            pcall(function()
                if obj and obj.Parent and obj:IsA("BoxHandleAdornment") then
                    obj.Transparency = visible and 0.45 or 1
                    obj.Color3 = Settings.ESPColor
                end
            end)
        end
    end
end

for _, p in ipairs(Players:GetPlayers()) do
    if p.Character and Settings.ESPEnabled then CreateESPForChar(p, p.Character) end
    p.CharacterAdded:Connect(function(char)
        task.wait(0.2)
        if Settings.ESPEnabled then CreateESPForChar(p, char) end
    end)
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(char)
        task.wait(0.2)
        if Settings.ESPEnabled then CreateESPForChar(p, char) end
    end)
end)

Players.PlayerRemoving:Connect(ClearESPForPlayer)

RunService.Heartbeat:Connect(function()
    if not Settings.ESPEnabled then
        UpdateESPVisibility()
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if not ESPCache[player] then
                CreateESPForChar(player, player.Character)
            end
        end
    end
    UpdateESPVisibility()
end)

-- ===== Alvo do Aimbot =====
local function GetTarget()
    local mouse = UserInputService:GetMouseLocation()
    local best, bestDist = nil, Settings.FOV
    local myPos = Camera.CFrame.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character then continue end

        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local part = player.Character:FindFirstChild(Settings.AimPart)
        if not part then continue end

        local distToMe = (myPos - part.Position).Magnitude
        if distToMe < Settings.MinTargetDistance or distToMe > Settings.MaxDistance then continue end

        local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - mouse).Magnitude
        if dist < bestDist then
            bestDist = dist
            best = player
        end
    end
    return best
end

local lastPing = 30
task.spawn(function()
    while true do
        pcall(function()
            lastPing = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        task.wait(1)
    end
end)

local function GetPredictedPosition(part)
    local velocity = part.AssemblyLinearVelocity
    if velocity.Magnitude < 1 then return part.Position end
    local leadTime = Settings.Prediction + (lastPing / 1000) * 0.4
    return part.Position + (velocity * leadTime)
end

-- ===== Aimbot Rotação Pura =====
RunService.RenderStepped:Connect(function()
    if not Settings.Enabled then
        Settings.Target = nil
        Settings.Locked = false
        return
    end

    local validTarget = Settings.Target
        and Settings.Target.Character
        and Settings.Target.Character:FindFirstChild("Humanoid")
        and Settings.Target.Character.Humanoid.Health > 0

    if not validTarget then
        Settings.Target = GetTarget()
        Settings.Locked = Settings.Target ~= nil
    end

    local target = Settings.Target
    if not target or not target.Character then return end

    local aimPart = target.Character:FindFirstChild(Settings.AimPart)
    if not aimPart then return end

    local predictedPos = GetPredictedPosition(aimPart)
    local camPos = Camera.CFrame.Position
    local dist = (camPos - predictedPos).Magnitude

    if dist < Settings.MinTargetDistance then
        Settings.Target = nil
        Settings.Locked = false
        return
    end

    local lookDir = (predictedPos - camPos).Unit
    local targetYaw = math.atan2(lookDir.X, lookDir.Z)
    local targetPitch = math.asin(lookDir.Y)

    local newCFrame = CFrame.new(camPos) * CFrame.Angles(-targetPitch, targetYaw + math.pi, 0)
    Camera.CFrame = newCFrame
end)

-- ===== Interface =====
local Tab = Window:Tab({ Title = "Aimbot", Icon = "crosshair" })
local Section = Tab:Section({ Title = "Configurações" })

Section:Toggle({
    Title = "Ativar Aimbot",
    Value = false,
    Callback = function(v) Settings.Enabled = v end,
})

Section:Toggle({
    Title = "Ativar ESP Vermelho",
    Desc = "Contorno vermelho só no corpo",
    Value = false,
    Callback = function(v)
        Settings.ESPEnabled = v
        RefreshAllESP()
    end,
})

Section:Dropdown({
    Title = "Parte do corpo",
    Values = {"Head", "UpperTorso", "HumanoidRootPart"},
    Value = {"UpperTorso"},
    Callback = function(v) Settings.AimPart = v[1] end,
})

Section:Slider({
    Title = "Predição (Lead)",
    Desc = "Baixo = mais grudado",
    Min = 0.0, Max = 0.3, Value = 0.03,
    Callback = function(v) Settings.Prediction = v end,
})

Section:Slider({
    Title = "FOV (pixels)",
    Min = 20, Max = 500, Value = 250,
    Callback = function(v) Settings.FOV = v end,
})

Section:Slider({
    Title = "Distância máxima",
    Min = 50, Max = 3000, Value = 1000,
    Callback = function(v) Settings.MaxDistance = v end,
})

Section:Button({
    Title = "Resetar Tudo (Emergência)",
    Desc = "Desliga aimbot/ESP e volta a câmera ao normal",
    Callback = function()
        ResetEverything()
        WindUI:Notify({
            Title = "Will",
            Content = "Tudo resetado!",
            Icon = "check",
            Duration = 2,
        })
    end,
})

WindUI:Notify({
    Title = "Will",
    Content = "Aimbot rotação pura + ESP fino carregados!",
    Icon = "check",
    Duration = 3,
})
