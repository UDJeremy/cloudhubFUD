local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- Wait for player
repeat task.wait() until LocalPlayer and LocalPlayer.Character
repeat task.wait() until game:IsLoaded()

-- ==================== OWNER SYSTEM ====================
local OWNER_USERNAME = "Jeremy2011239"
local TAG_COLOR = Color3.fromRGB(255, 215, 0)
local CROWN_ID = "rbxassetid://1073523"

local function isOwner(player)
    return player.Name:lower() == OWNER_USERNAME:lower()
end

local function applyOwnerEffects(player, character)
    if not isOwner(player) then return end
    local head = character:WaitForChild("Head", 10)
    if not head then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "OwnerTag"
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.Adornee = head
    billboard.ResetOnSpawn = true
    if player == LocalPlayer then billboard.Enabled = false end
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "👑 OWNER 👑"
    label.TextColor3 = TAG_COLOR
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.TextStrokeTransparency = 0
    label.Parent = billboard
    billboard.Parent = head
    local crownPart = Instance.new("Part")
    crownPart.Name = "OwnerCrown"
    crownPart.Size = Vector3.new(1, 1, 1)
    crownPart.CanCollide = false
    crownPart.CanQuery = false
    crownPart.Massless = true
    if player == LocalPlayer then crownPart.Transparency = 1 end
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshId = CROWN_ID
    mesh.Scale = Vector3.new(1.2, 1.2, 1.2)
    mesh.Parent = crownPart
    local weld = Instance.new("Weld")
    weld.Part0 = head
    weld.Part1 = crownPart
    weld.C0 = CFrame.new(0, 1.8, 0)
    weld.Parent = crownPart
    crownPart.Parent = character
end

local function checkAndTag(player)
    if isOwner(player) then
        if player.Character then applyOwnerEffects(player, player.Character) end
        player.CharacterAdded:Connect(function(char) applyOwnerEffects(player, char) end)
    end
end

for _, p in pairs(Players:GetPlayers()) do checkAndTag(p) end
Players.PlayerAdded:Connect(checkAndTag)

-- Collision Disabler
task.spawn(function()
    local function disablePlayerCollision(targetChar)
        for _, part in pairs(targetChar:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
        targetChar.DescendantAdded:Connect(function(part)
            if part:IsA("BasePart") then part.CanCollide = false end
        end)
    end
    local function onPlayerAdded(plr)
        if plr == LocalPlayer then return end
        if plr.Character then disablePlayerCollision(plr.Character) end
        plr.CharacterAdded:Connect(function(char) disablePlayerCollision(char) end)
    end
    for _, plr in pairs(Players:GetPlayers()) do onPlayerAdded(plr) end
    Players.PlayerAdded:Connect(onPlayerAdded)
    while true do
        task.wait(0.5)
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in pairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end
end)

-- Permanent Godmode
local PermanentGodmodeEnabled = true
local function applyGodmode(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.MaxHealth = math.huge
        hum.Health = math.huge
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("TouchTransmitter") then pcall(function() v:Destroy() end) end
    end
    char.DescendantAdded:Connect(function(v)
        if v:IsA("TouchTransmitter") then pcall(function() v:Destroy() end) end
    end)
end
LocalPlayer.CharacterAdded:Connect(function(char)
    if PermanentGodmodeEnabled then applyGodmode(char) end
end)
if LocalPlayer.Character and PermanentGodmodeEnabled then applyGodmode(LocalPlayer.Character) end

-- Config System
if not getgenv then getgenv = function() return _G end end
local ConfigFileName = "CloudHub_Config.json"

local Enabled = {
    DarkMode = false,
    SpeedBoost = false,
    InfinityJump = false,
    AntiRagdollV2 = false,
    OptimizerXray = false,
    Unwalk = false,
    ESP = false,
    AutoSteal = false,
    BestBrainrotESP = false,
    AntiBee = false,
    ESPBaseTimer = false,
    AntiLag = false,
    TeleportToHighest = true  -- AUTOMATISCH AKTIVIERT!
}

local Values = {
    NormalSpeed = 61,
    StealSpeed = 29,
    JumpForce = 50,
    ClampFallSpeed = 80,
    STEAL_RADIUS = 7,
    FOV_LOCK = 70
}

local KEYBINDS = {
    SPEED = Enum.KeyCode.Q,
    INFJUMP = Enum.KeyCode.J,
    TELEPORT = Enum.KeyCode.C
}

pcall(function()
    if readfile and isfile and isfile(ConfigFileName) then
        local data = HttpService:JSONDecode(readfile(ConfigFileName))
        if data then
            for k, v in pairs(data) do if Enabled[k] ~= nil then Enabled[k] = v end end
            for k, v in pairs(data) do if Values[k] ~= nil then Values[k] = v end end
            if data.KEY_SPEED then KEYBINDS.SPEED = Enum.KeyCode[data.KEY_SPEED] end
            if data.KEY_INFJUMP then KEYBINDS.INFJUMP = Enum.KeyCode[data.KEY_INFJUMP] end
            if data.KEY_TELEPORT then KEYBINDS.TELEPORT = Enum.KeyCode[data.KEY_TELEPORT] end
        end
    end
end)

local function SaveConfig()
    local data = {}
    for k, v in pairs(Enabled) do data[k] = v end
    for k, v in pairs(Values) do data[k] = v end
    data.KEY_SPEED = KEYBINDS.SPEED.Name
    data.KEY_INFJUMP = KEYBINDS.INFJUMP.Name
    data.KEY_TELEPORT = KEYBINDS.TELEPORT.Name
    local ok = false
    if writefile then pcall(function() writefile(ConfigFileName, HttpService:JSONEncode(data)) ok = true end) end
    return ok
end

-- Colors
local C = {
    bg = Color3.fromRGB(20, 20, 30),
    darkBg = Color3.fromRGB(30, 30, 40),
    accent = Color3.fromRGB(147, 112, 219),
    accentLight = Color3.fromRGB(186, 85, 211),
    accentDark = Color3.fromRGB(106, 90, 205),
    text = Color3.fromRGB(255, 255, 255),
    textDim = Color3.fromRGB(200, 200, 200),
    success = Color3.fromRGB(34, 197, 94),
    danger = Color3.fromRGB(239, 68, 68),
    cyan = Color3.fromRGB(0, 200, 255),
    yellow = Color3.fromRGB(255, 200, 80),
    surface = Color3.fromRGB(20, 20, 30),
    cloudBlue = Color3.fromRGB(135, 180, 255),
}

-- ==================== DARK MODE ====================
local originalLightingSettings = {}

local function applyDarkMode()
    if not Enabled.DarkMode then return end
    if not originalLightingSettings.Brightness then
        originalLightingSettings.Brightness = Lighting.Brightness
        originalLightingSettings.OutdoorAmbient = Lighting.OutdoorAmbient
        originalLightingSettings.Ambient = Lighting.Ambient
        originalLightingSettings.ColorShift_Top = Lighting.ColorShift_Top
        originalLightingSettings.ColorShift_Bottom = Lighting.ColorShift_Bottom
        originalLightingSettings.ClockTime = Lighting.ClockTime
    end
    Lighting.Brightness = 0.3
    Lighting.OutdoorAmbient = Color3.fromRGB(30, 30, 40)
    Lighting.Ambient = Color3.fromRGB(20, 20, 30)
    Lighting.ColorShift_Top = Color3.fromRGB(147, 112, 219)
    Lighting.ColorShift_Bottom = Color3.fromRGB(106, 90, 205)
    Lighting.ClockTime = 22
end

local function revertDarkMode()
    if originalLightingSettings.Brightness then
        Lighting.Brightness = originalLightingSettings.Brightness
        Lighting.OutdoorAmbient = originalLightingSettings.OutdoorAmbient
        Lighting.Ambient = originalLightingSettings.Ambient
        Lighting.ColorShift_Top = originalLightingSettings.ColorShift_Top
        Lighting.ColorShift_Bottom = originalLightingSettings.ColorShift_Bottom
        Lighting.ClockTime = originalLightingSettings.ClockTime
    end
end

local function ToggleDarkMode(state)
    Enabled.DarkMode = state
    if state then applyDarkMode() else revertDarkMode() end
end

-- ==================== OPTIMIZER + X-RAY ====================
local OptimizerXrayEnabled = false
local xrayConnection = nil
local optimizerConnection = nil

local function startXRay()
    if xrayConnection then xrayConnection:Disconnect() end
    xrayConnection = RunService.Heartbeat:Connect(function()
        local Plots = Workspace:FindFirstChild("Plots")
        if Plots then
            for _, Plot in ipairs(Plots:GetChildren()) do
                if Plot:IsA("Model") and Plot:FindFirstChild("Decorations") then
                    for _, Part in ipairs(Plot.Decorations:GetDescendants()) do
                        if Part:IsA("BasePart") then Part.Transparency = 0.8 end
                    end
                end
            end
        end
    end)
end

local function stopXRay()
    if xrayConnection then xrayConnection:Disconnect() xrayConnection = nil end
    local Plots = Workspace:FindFirstChild("Plots")
    if Plots then
        for _, Plot in ipairs(Plots:GetChildren()) do
            if Plot:IsA("Model") and Plot:FindFirstChild("Decorations") then
                for _, Part in ipairs(Plot.Decorations:GetDescendants()) do
                    if Part:IsA("BasePart") then Part.Transparency = 1 end
                end
            end
        end
    end
end

local function startOptimizer()
    if optimizerConnection then optimizerConnection:Disconnect() end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        Lighting.GlobalShadows = false
        Lighting.Brightness = 3
        Lighting.FogEnd = 9e9
    end)
    optimizerConnection = RunService.Heartbeat:Connect(function()
        pcall(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                    obj.Material = Enum.Material.Plastic
                end
            end
        end)
    end)
end

local function stopOptimizer()
    if optimizerConnection then optimizerConnection:Disconnect() optimizerConnection = nil end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        Lighting.GlobalShadows = true
        Lighting.Brightness = 1
        Lighting.FogEnd = 100000
    end)
end

local function ToggleOptimizerXray(state)
    OptimizerXrayEnabled = state
    Enabled.OptimizerXray = state
    if state then startOptimizer() startXRay() else stopOptimizer() stopXRay() end
end

-- ==================== AUTO STEAL ====================
local AutoStealEnabled = false
local AutoStealUI = nil
local AutoStealHeartbeatConnection = nil
local AutoStealScannerThread = nil
local allAnimalsCache = {}
local IsStealing = false
local barFill = nil

local AUTO_STEAL_PROX_RADIUS = Values.STEAL_RADIUS

local function getHRPSafe()
    local char = LocalPlayer.Character
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso"))
end

local function isMyBase(plotName)
    local plot = workspace.Plots and workspace.Plots:FindFirstChild(plotName)
    local sign = plot and plot:FindFirstChild("PlotSign")
    local yourBase = sign and sign:FindFirstChild("YourBase")
    return yourBase and yourBase:IsA("BillboardGui") and yourBase.Enabled == true
end

local function scanPlotsAuto()
    allAnimalsCache = {}
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return end
    for _, plot in ipairs(plots:GetChildren()) do
        if not isMyBase(plot.Name) then
            local podiums = plot:FindFirstChild("AnimalPodiums")
            if podiums then
                for _, podium in ipairs(podiums:GetChildren()) do
                    if podium:IsA("Model") and podium:FindFirstChild("Base") then
                        table.insert(allAnimalsCache, {
                            plot = plot.Name,
                            slot = podium.Name,
                            worldPosition = podium:GetPivot().Position,
                            name = podium.Name
                        })
                    end
                end
            end
        end
    end
    table.sort(allAnimalsCache, function(a, b)
        return (a.value or 0) > (b.value or 0)
    end)
end

local function executeSteal(prompt)
    if IsStealing then return end
    IsStealing = true
    task.wait(0.2)
    if barFill then
        TweenService:Create(barFill, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    end
    local ok1, holdConns = pcall(getconnections, prompt.PromptButtonHoldBegan)
    local ok2, trigConns = pcall(getconnections, prompt.Triggered)
    if ok1 and holdConns then for _, c in ipairs(holdConns) do task.spawn(c.Function) end end
    if ok2 and trigConns then for _, c in ipairs(trigConns) do task.spawn(c.Function) end end
    task.delay(0.15, function()
        if barFill then barFill.Size = UDim2.new(0, 0, 1, 0) end
        IsStealing = false
    end)
end

local function createAutoStealUI()
    if AutoStealUI then pcall(function() AutoStealUI:Destroy() end) end
    AutoStealUI = Instance.new("ScreenGui")
    AutoStealUI.Name = "AutoStealUI"
    AutoStealUI.ResetOnSpawn = false
    AutoStealUI.DisplayOrder = 999999
    AutoStealUI.Parent = LocalPlayer:WaitForChild("PlayerGui")
    AutoStealUI.IgnoreGuiInset = true

    local mainContainer = Instance.new("Frame")
    mainContainer.Size = UDim2.new(0, 320, 0, 65)
    mainContainer.Position = UDim2.new(0.5, -160, 1, -195)
    mainContainer.BackgroundTransparency = 1
    mainContainer.Parent = AutoStealUI

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 30)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "CLOUD HUB"
    titleLabel.TextColor3 = C.accent
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 22
    titleLabel.TextStrokeTransparency = 0.6
    titleLabel.Parent = mainContainer
    
    task.spawn(function()
        while AutoStealUI and AutoStealUI.Parent do
            TweenService:Create(titleLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextColor3 = C.accentLight}):Play()
            task.wait(1)
            TweenService:Create(titleLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextColor3 = C.accent}):Play()
            task.wait(1)
        end
    end)

    local barBackground = Instance.new("Frame")
    barBackground.Size = UDim2.new(1, 0, 0, 14)
    barBackground.Position = UDim2.new(0, 0, 0, 38)
    barBackground.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    barBackground.BorderSizePixel = 0
    barBackground.Parent = mainContainer
    Instance.new("UICorner", barBackground).CornerRadius = UDim.new(1, 0)

    barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = C.accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBackground
    Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

    return barFill
end

local function startAutoSteal()
    if AutoStealEnabled then return end
    AutoStealEnabled = true
    IsStealing = false
    barFill = createAutoStealUI()
    scanPlotsAuto()
    AutoStealScannerThread = task.spawn(function()
        while AutoStealEnabled do scanPlotsAuto() task.wait(5) end
    end)
    AutoStealHeartbeatConnection = RunService.Heartbeat:Connect(function()
        if not AutoStealEnabled or IsStealing then return end
        local myHrp = getHRPSafe()
        if not myHrp then return end
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return end
        for _, animal in ipairs(allAnimalsCache) do
            if (myHrp.Position - animal.worldPosition).Magnitude <= AUTO_STEAL_PROX_RADIUS then
                local plot = plots:FindFirstChild(animal.plot)
                if not plot then continue end
                local podiums = plot:FindFirstChild("AnimalPodiums")
                if not podiums then continue end
                local podium = podiums:FindFirstChild(animal.slot)
                if not podium then continue end
                local base = podium:FindFirstChild("Base")
                if not base then continue end
                local spawn = base:FindFirstChild("Spawn")
                if not spawn then continue end
                local attach = spawn:FindFirstChild("PromptAttachment")
                if not attach then continue end
                local p = attach:FindFirstChildOfClass("ProximityPrompt")
                if p then task.spawn(executeSteal, p) break end
            end
        end
    end)
end

local function stopAutoSteal()
    AutoStealEnabled = false
    IsStealing = false
    if AutoStealScannerThread then task.cancel(AutoStealScannerThread) AutoStealScannerThread = nil end
    if AutoStealHeartbeatConnection then AutoStealHeartbeatConnection:Disconnect() AutoStealHeartbeatConnection = nil end
    if AutoStealUI then pcall(function() AutoStealUI:Destroy() end) AutoStealUI = nil end
    barFill = nil
    allAnimalsCache = {}
end

local function ToggleAutoSteal(state)
    Enabled.AutoSteal = state
    if state then startAutoSteal() else stopAutoSteal() end
end

-- ==================== TELEPORT SYSTEM (UNTER RECHTS) ====================
local teleportAnimals = {}
local teleportCooldown = false
local teleportPanel = nil
local teleportListFrame = nil
local teleportSearchBox = nil
local teleportSearchQuery = ""
local teleportScanInterval = 3
local teleportStatLabels = {}

local TELEPORT_CONFIG = {
    SAFE_TELEPORT = true,
}

local function getHRPTeleport()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
end

local function getSideBoundsTeleport(sideFolder)
    if not sideFolder then return nil end
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local found = false
    local function scan(obj)
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("BasePart") then
                found = true
                local p = child.Position
                minX = math.min(minX, p.X)
                minY = math.min(minY, p.Y)
                minZ = math.min(minZ, p.Z)
                maxX = math.max(maxX, p.X)
                maxY = math.max(maxY, p.Y)
                maxZ = math.max(maxZ, p.Z)
            else
                scan(child)
            end
        end
    end
    scan(sideFolder)
    if not found then return nil end
    local center = Vector3.new((minX + maxX) * 0.5, (minY + maxY) * 0.5, (minZ + maxZ) * 0.5)
    local halfSize = Vector3.new((maxX - minX) * 0.5, (maxY - minY) * 0.5, (maxZ - minZ) * 0.5)
    return {center = center, halfSize = halfSize}
end

local function getSafeOutsideDecorPosTeleport(plot, targetPos, fromPos)
    local decorations = plot:FindFirstChild("Decorations")
    if not decorations then return targetPos end
    local side3Folder = decorations:FindFirstChild("Side 3")
    if not side3Folder then return targetPos end
    local info = getSideBoundsTeleport(side3Folder)
    if not info then return targetPos end
    local center = info.center
    local halfSize = info.halfSize
    local MARGIN = 4
    local localTarget = targetPos - center
    local insideX = math.abs(localTarget.X) <= halfSize.X
    local insideZ = math.abs(localTarget.Z) <= halfSize.Z
    if not (insideX and insideZ) then return targetPos end
    local src = fromPos and (fromPos - center) or localTarget
    local dir = Vector3.new(src.X, 0, src.Z)
    if dir.Magnitude < 1e-3 then dir = Vector3.new(0, 0, 1) end
    local dirUnit = dir.Unit
    local tx, tz = math.huge, math.huge
    if dirUnit.X ~= 0 then
        local boundX = (dirUnit.X > 0) and halfSize.X or -halfSize.X
        tx = boundX / dirUnit.X
    end
    if dirUnit.Z ~= 0 then
        local boundZ = (dirUnit.Z > 0) and halfSize.Z or -halfSize.Z
        tz = boundZ / dirUnit.Z
    end
    local tHit = math.min(tx, tz)
    if tHit == math.huge then return targetPos end
    local boundaryLocal = dirUnit * (tHit + MARGIN)
    local worldPos = center + boundaryLocal
    return Vector3.new(worldPos.X, targetPos.Y, worldPos.Z)
end

local function getSmartCarpetPositionTeleport(carpetPart, fromPos)
    if not carpetPart or not fromPos then return nil end
    local cf = carpetPart.CFrame
    local size = carpetPart.Size
    local halfX = size.X / 2
    local halfZ = size.Z / 2
    local localPos = cf:PointToObjectSpace(fromPos)
    local clampedX = math.clamp(localPos.X, -halfX, halfX)
    local clampedZ = math.clamp(localPos.Z, -halfZ, halfZ)
    if math.abs(localPos.X) < halfX and math.abs(localPos.Z) < halfZ then
        local distToEdges = {
            north = halfZ - localPos.Z,
            south = halfZ + localPos.Z,
            east = halfX - localPos.X,
            west = halfX + localPos.X
        }
        local minDist = math.huge
        local nearestEdge = "north"
        for edge, dist in pairs(distToEdges) do
            if dist < minDist then
                minDist = dist
                nearestEdge = edge
            end
        end
        if nearestEdge == "north" then clampedZ = halfZ
        elseif nearestEdge == "south" then clampedZ = -halfZ
        elseif nearestEdge == "east" then clampedX = halfX
        else clampedX = -halfX end
    end
    local nearestPoint = cf:PointToWorldSpace(Vector3.new(clampedX, 0, clampedZ))
    local rayOrigin = nearestPoint + Vector3.new(0, 50, 0)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {workspace.Map}
    rayParams.FilterType = Enum.RaycastFilterType.Whitelist
    local result = workspace:Raycast(rayOrigin, Vector3.new(0, -100, 0), rayParams)
    local finalY = result and result.Position.Y or fromPos.Y
    return Vector3.new(nearestPoint.X, finalY, nearestPoint.Z)
end

local function tpNearPlotIfFarTeleport(animalData)
    local hrp = getHRPTeleport()
    if not hrp or not animalData or not animalData.plot then return end
    local plot = workspace.Plots:FindFirstChild(animalData.plot)
    if not plot then return end
    local plotPos = plot:GetPivot().Position
    if (hrp.Position - plotPos).Magnitude <= 100 then return end
    local decorations = plot:FindFirstChild("Decorations")
    local side3 = decorations and decorations:FindFirstChild("Side 3") or nil
    local info = side3 and getSideBoundsTeleport(side3) or nil
    local center = info and info.center or plotPos
    local dir = (hrp.Position - center).Unit
    local distanceFromPlot = 70
    local y = center.Y + 4
    local finalPos = Vector3.new(
        center.X + dir.X * distanceFromPlot,
        y,
        center.Z + dir.Z * distanceFromPlot
    )
    hrp.CFrame = CFrame.new(finalPos, center)
end

local function teleportToAnimalTeleport(animalData)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return false
    end
    local humanoid = char:FindFirstChild("Humanoid")
    local hrp = char.HumanoidRootPart
    if not humanoid or not hrp then return false end
    local carpet = LocalPlayer.Backpack:FindFirstChild("Flying Carpet")
    if carpet then humanoid:EquipTool(carpet) end
    local plot = workspace.Plots:FindFirstChild(animalData.plot)
    if not plot then return false end
    local targetPos = Vector3.new(0, 10, 0)
    local podiums = plot:FindFirstChild("AnimalPodiums")
    local animalFolder = podiums and podiums:FindFirstChild(animalData.slot)
    local allParts = {}
    local function scan(obj)
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("BasePart") then
                table.insert(allParts, child)
            else
                scan(child)
            end
        end
    end
    if animalFolder then scan(animalFolder) end
    if #allParts > 0 then
        local closest, minDist = nil, math.huge
        local hrpPos = hrp.Position
        for _, part in ipairs(allParts) do
            local dist = (part.Position - hrpPos).Magnitude
            if dist < minDist then
                minDist = dist
                closest = part
            end
        end
        if closest then targetPos = closest.Position end
    end
    local animalY = targetPos.Y
    local highAnimal = animalY > 10
    local currentPos = hrp.Position
    if TELEPORT_CONFIG.SAFE_TELEPORT then
        local carpetPart = workspace.Map:FindFirstChild("Carpet")
        if carpetPart and carpetPart:IsA("BasePart") then
            local carpetPos = getSmartCarpetPositionTeleport(carpetPart, currentPos)
            if carpetPos then
                local state = humanoid:GetState()
                if state ~= Enum.HumanoidStateType.Jumping and state ~= Enum.HumanoidStateType.Freefall then
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    task.wait(0.05)
                end
                hrp.Velocity = Vector3.new(hrp.Velocity.X, 200, hrp.Velocity.Z)
                task.wait(0.1)
                hrp.CFrame = CFrame.new(carpetPos.X, hrp.Position.Y, carpetPos.Z)
                task.wait(0.3)
                tpNearPlotIfFarTeleport(animalData)
                task.wait(0.3)
            end
        end
    else
        if highAnimal then
            local state = humanoid:GetState()
            if state ~= Enum.HumanoidStateType.Jumping and state ~= Enum.HumanoidStateType.Freefall then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                task.wait(0.05)
            end
            hrp.Velocity = Vector3.new(hrp.Velocity.X, 200, hrp.Velocity.Z)
            task.wait(0.2)
        end
    end
    local finalPos = highAnimal and Vector3.new(targetPos.X, 20, targetPos.Z) or targetPos
    finalPos = getSafeOutsideDecorPosTeleport(plot, finalPos, currentPos)
    hrp.CFrame = CFrame.new(finalPos)
    return true
end

local function scanTeleportAnimals()
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return end
    local newCache = {}
    for _, plot in ipairs(plots:GetChildren()) do
        local podiums = plot:FindFirstChild("AnimalPodiums")
        if podiums then
            for _, podium in ipairs(podiums:GetChildren()) do
                if podium:IsA("Model") and podium:FindFirstChild("Base") then
                    local value = 0
                    local name = podium.Name
                    local debris = workspace:FindFirstChild("Debris")
                    if debris then
                        for _, item in ipairs(debris:GetChildren()) do
                            if item.Name == "FastOverheadTemplate" then
                                local surfaceGui = item:FindFirstChildOfClass("SurfaceGui")
                                if surfaceGui and surfaceGui.Adornee and surfaceGui.Adornee.Parent == podium then
                                    local genLabel = surfaceGui:FindFirstChild("Generation", true)
                                    if genLabel and genLabel:IsA("TextLabel") then
                                        local text = genLabel.Text
                                        local numStr = text:match("([%d%.]+)")
                                        if numStr then
                                            local num = tonumber(numStr) or 0
                                            local mult = 1
                                            if text:find("K") then mult = 1000
                                            elseif text:find("M") then mult = 1000000
                                            elseif text:find("B") then mult = 1000000000 end
                                            value = num * mult
                                        end
                                    end
                                end
                            end
                        end
                    end
                    table.insert(newCache, {
                        name = name,
                        genText = value > 0 and ("$" .. string.format("%.1f", value/1000) .. "K/s") or "???",
                        genValue = value,
                        plot = plot.Name,
                        slot = podium.Name,
                        uid = plot.Name .. "_" .. podium.Name,
                    })
                end
            end
        end
    end
    table.sort(newCache, function(a, b) return a.genValue > b.genValue end)
    teleportAnimals = newCache
    return newCache
end

local function refreshTeleportList()
    if not teleportListFrame then return end
    for _, child in ipairs(teleportListFrame:GetChildren()) do
        if child:IsA("Frame") and child.Name == "AnimalEntry" then
            child:Destroy()
        end
    end
    local displayCount = 0
    for _, animal in ipairs(teleportAnimals) do
        if teleportSearchQuery ~= "" then
            if not animal.name:lower():find(teleportSearchQuery:lower()) then
                continue
            end
        end
        local entry = Instance.new("Frame")
        entry.Name = "AnimalEntry"
        entry.Size = UDim2.new(1, -10, 0, 40)
        entry.BackgroundColor3 = C.surface
        entry.BackgroundTransparency = 0.3
        entry.LayoutOrder = displayCount
        entry.Parent = teleportListFrame
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = entry
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(0.55, 0, 1, 0)
        nameLabel.Position = UDim2.new(0, 8, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = animal.name
        nameLabel.TextColor3 = C.text
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 11
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = entry
        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0.3, 0, 1, 0)
        valueLabel.Position = UDim2.new(0.55, 0, 0, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = animal.genText
        valueLabel.TextColor3 = animal.genValue > 0 and C.cyan or C.textDim
        valueLabel.Font = Enum.Font.GothamMedium
        valueLabel.TextSize = 10
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.Parent = entry
        local tpButton = Instance.new("TextButton")
        tpButton.Size = UDim2.new(0, 45, 0, 26)
        tpButton.Position = UDim2.new(1, -53, 0.5, -13)
        tpButton.BackgroundColor3 = C.accent
        tpButton.BackgroundTransparency = 0.2
        tpButton.Text = "TP"
        tpButton.TextColor3 = C.text
        tpButton.Font = Enum.Font.GothamBold
        tpButton.TextSize = 10
        tpButton.Parent = entry
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = tpButton
        tpButton.MouseButton1Click:Connect(function()
            if teleportCooldown then return end
            teleportCooldown = true
            teleportToAnimalTeleport(animal)
            task.delay(2, function() teleportCooldown = false end)
        end)
        displayCount = displayCount + 1
    end
    local layout = teleportListFrame:FindFirstChild("UIListLayout")
    if layout then
        teleportListFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end
    if teleportStatLabels.total then
        teleportStatLabels.total.Text = tostring(#teleportAnimals)
        if #teleportAnimals > 0 then
            teleportStatLabels.best.Text = teleportAnimals[1].genText
        end
        local totalValue = 0
        for _, animal in ipairs(teleportAnimals) do
            totalValue = totalValue + animal.genValue
        end
        teleportStatLabels.value.Text = totalValue > 0 and ("$" .. string.format("%.1f", totalValue/1000) .. "K/s") or "$0/s"
    end
end

local function createTeleportPanel(parent)
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 280, 0, 340)
    panel.Position = UDim2.new(1, -295, 1, -355)
    panel.BackgroundColor3 = C.bg
    panel.BackgroundTransparency = 0.15
    panel.BorderSizePixel = 0
    panel.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = panel
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.5
    stroke.Color = C.accent
    stroke.Transparency = 0.5
    stroke.Parent = panel
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 32)
    title.BackgroundTransparency = 1
    title.Text = "🚀 TELEPORT TO HIGHEST"
    title.TextColor3 = C.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.Parent = panel
    
    -- Stats Bar
    local statsFrame = Instance.new("Frame")
    statsFrame.Size = UDim2.new(1, -16, 0, 50)
    statsFrame.Position = UDim2.new(0, 8, 0, 32)
    statsFrame.BackgroundColor3 = C.surface
    statsFrame.BackgroundTransparency = 0.3
    statsFrame.Parent = panel
    
    local statsCorner = Instance.new("UICorner")
    statsCorner.CornerRadius = UDim.new(0, 6)
    statsCorner.Parent = statsFrame
    
    teleportStatLabels.total = Instance.new("TextLabel")
    teleportStatLabels.total.Size = UDim2.new(0.33, 0, 0.5, 0)
    teleportStatLabels.total.Position = UDim2.new(0, 0, 0, 5)
    teleportStatLabels.total.BackgroundTransparency = 1
    teleportStatLabels.total.Text = "0"
    teleportStatLabels.total.TextColor3 = C.text
    teleportStatLabels.total.Font = Enum.Font.GothamBold
    teleportStatLabels.total.TextSize = 18
    teleportStatLabels.total.Parent = statsFrame
    
    local totalSub = Instance.new("TextLabel")
    totalSub.Size = UDim2.new(0.33, 0, 0.3, 0)
    totalSub.Position = UDim2.new(0, 0, 0.6, 0)
    totalSub.BackgroundTransparency = 1
    totalSub.Text = "ANIMALS"
    totalSub.TextColor3 = C.textDim
    totalSub.Font = Enum.Font.Gotham
    totalSub.TextSize = 9
    totalSub.Parent = statsFrame
    
    teleportStatLabels.best = Instance.new("TextLabel")
    teleportStatLabels.best.Size = UDim2.new(0.34, 0, 0.5, 0)
    teleportStatLabels.best.Position = UDim2.new(0.33, 0, 0, 5)
    teleportStatLabels.best.BackgroundTransparency = 1
    teleportStatLabels.best.Text = "$0/s"
    teleportStatLabels.best.TextColor3 = C.cyan
    teleportStatLabels.best.Font = Enum.Font.GothamBold
    teleportStatLabels.best.TextSize = 13
    teleportStatLabels.best.Parent = statsFrame
    
    local bestSub = Instance.new("TextLabel")
    bestSub.Size = UDim2.new(0.34, 0, 0.3, 0)
    bestSub.Position = UDim2.new(0.33, 0, 0.6, 0)
    bestSub.BackgroundTransparency = 1
    bestSub.Text = "HIGHEST"
    bestSub.TextColor3 = C.textDim
    bestSub.Font = Enum.Font.Gotham
    bestSub.TextSize = 9
    bestSub.Parent = statsFrame
    
    teleportStatLabels.value = Instance.new("TextLabel")
    teleportStatLabels.value.Size = UDim2.new(0.33, 0, 0.5, 0)
    teleportStatLabels.value.Position = UDim2.new(0.67, 0, 0, 5)
    teleportStatLabels.value.BackgroundTransparency = 1
    teleportStatLabels.value.Text = "$0/s"
    teleportStatLabels.value.TextColor3 = C.yellow
    teleportStatLabels.value.Font = Enum.Font.GothamBold
    teleportStatLabels.value.TextSize = 13
    teleportStatLabels.value.Parent = statsFrame
    
    local valueSub = Instance.new("TextLabel")
    valueSub.Size = UDim2.new(0.33, 0, 0.3, 0)
    valueSub.Position = UDim2.new(0.67, 0, 0.6, 0)
    valueSub.BackgroundTransparency = 1
    valueSub.Text = "TOTAL/s"
    valueSub.TextColor3 = C.textDim
    valueSub.Font = Enum.Font.Gotham
    valueSub.TextSize = 9
    valueSub.Parent = statsFrame
    
    teleportSearchBox = Instance.new("TextBox")
    teleportSearchBox.Size = UDim2.new(1, -16, 0, 28)
    teleportSearchBox.Position = UDim2.new(0, 8, 0, 88)
    teleportSearchBox.BackgroundColor3 = C.surface
    teleportSearchBox.BackgroundTransparency = 0.3
    teleportSearchBox.PlaceholderText = "🔍 Search animals..."
    teleportSearchBox.TextColor3 = C.text
    teleportSearchBox.PlaceholderColor3 = C.textDim
    teleportSearchBox.Font = Enum.Font.Gotham
    teleportSearchBox.TextSize = 11
    teleportSearchBox.Parent = panel
    
    local searchCorner = Instance.new("UICorner")
    searchCorner.CornerRadius = UDim.new(0, 6)
    searchCorner.Parent = teleportSearchBox
    
    teleportListFrame = Instance.new("ScrollingFrame")
    teleportListFrame.Size = UDim2.new(1, -16, 0, 160)
    teleportListFrame.Position = UDim2.new(0, 8, 0, 122)
    teleportListFrame.BackgroundColor3 = C.bg
    teleportListFrame.BackgroundTransparency = 0.8
    teleportListFrame.BorderSizePixel = 0
    teleportListFrame.ScrollBarThickness = 3
    teleportListFrame.ScrollBarImageColor3 = C.accent
    teleportListFrame.Parent = panel
    
    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 6)
    listCorner.Parent = teleportListFrame
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = teleportListFrame
    
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        teleportListFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
    end)
    
    local buttonsFrame = Instance.new("Frame")
    buttonsFrame.Size = UDim2.new(1, -16, 0, 36)
    buttonsFrame.Position = UDim2.new(0, 8, 1, -42)
    buttonsFrame.BackgroundTransparency = 1
    buttonsFrame.Parent = panel
    
    local tpButton = Instance.new("TextButton")
    tpButton.Size = UDim2.new(0.48, 0, 1, 0)
    tpButton.Position = UDim2.new(0, 0, 0, 0)
    tpButton.BackgroundColor3 = C.accent
    tpButton.BackgroundTransparency = 0.2
    tpButton.Text = "✨ TP"
    tpButton.TextColor3 = C.text
    tpButton.Font = Enum.Font.GothamBold
    tpButton.TextSize = 11
    tpButton.Parent = buttonsFrame
    
    local tpCorner = Instance.new("UICorner")
    tpCorner.CornerRadius = UDim.new(0, 6)
    tpCorner.Parent = tpButton
    
    tpButton.MouseButton1Click:Connect(function()
        if teleportCooldown then return end
        if #teleportAnimals == 0 then scanTeleportAnimals() end
        if #teleportAnimals == 0 then return end
        teleportCooldown = true
        teleportToAnimalTeleport(teleportAnimals[1])
        task.delay(2, function() teleportCooldown = false end)
    end)
    
    local refreshButton = Instance.new("TextButton")
    refreshButton.Size = UDim2.new(0.48, 0, 1, 0)
    refreshButton.Position = UDim2.new(0.52, 0, 0, 0)
    refreshButton.BackgroundColor3 = C.surface
    refreshButton.BackgroundTransparency = 0.3
    refreshButton.Text = "🔄"
    refreshButton.TextColor3 = C.text
    refreshButton.Font = Enum.Font.GothamBold
    refreshButton.TextSize = 12
    refreshButton.Parent = buttonsFrame
    
    local refreshCorner = Instance.new("UICorner")
    refreshCorner.CornerRadius = UDim.new(0, 6)
    refreshCorner.Parent = refreshButton
    
    refreshButton.MouseButton1Click:Connect(function()
        scanTeleportAnimals()
        refreshTeleportList()
    end)
    
    teleportSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        teleportSearchQuery = teleportSearchBox.Text
        refreshTeleportList()
    end)
    
    return panel
end

local function teleportToHighest()
    if teleportCooldown then return end
    if #teleportAnimals == 0 then
        scanTeleportAnimals()
    end
    if #teleportAnimals == 0 then return end
    teleportCooldown = true
    teleportToAnimalTeleport(teleportAnimals[1])
    task.delay(2, function() teleportCooldown = false end)
end

local function ToggleTeleportToHighest(state)
    Enabled.TeleportToHighest = state
    if state and not teleportPanel then
        teleportPanel = createTeleportPanel(sg)
        scanTeleportAnimals()
        refreshTeleportList()
    elseif not state and teleportPanel then
        teleportPanel:Destroy()
        teleportPanel = nil
    end
end

-- Teleport Scanner Loop
task.spawn(function()
    while true do
        task.wait(teleportScanInterval)
        if Enabled.TeleportToHighest then
            scanTeleportAnimals()
            refreshTeleportList()
        end
    end
end)

-- ==================== SPEED BOOST ====================
local SpeedBoostEnabled = false
local StealSpeed = Values.StealSpeed
local NormalSpeed = Values.NormalSpeed

local function autoEquipFlyingCarpet()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or not SpeedBoostEnabled then return end
    if hum.WalkSpeed > 34 then
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in pairs(backpack:GetChildren()) do
                if tool:IsA("Tool") and (tool.Name:lower():find("carpet") or tool.Name:lower():find("flying")) then
                    if not char:FindFirstChild(tool.Name) then
                        hum:EquipTool(tool)
                    end
                    return
                end
            end
        end
    end
end

local function ToggleSpeedBoost(state)
    SpeedBoostEnabled = state
    Enabled.SpeedBoost = state
end

RunService.Heartbeat:Connect(function()
    if not SpeedBoostEnabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    local moveDir = hum.MoveDirection
    if moveDir.Magnitude > 0 then
        local isStealing = (hum.WalkSpeed < 25)
        local targetSpeed = isStealing and StealSpeed or NormalSpeed
        targetSpeed = math.clamp(targetSpeed, 1, 200)
        root.AssemblyLinearVelocity = Vector3.new(moveDir.X * targetSpeed, root.AssemblyLinearVelocity.Y, moveDir.Z * targetSpeed)
    end
end)

RunService.Heartbeat:Connect(function()
    if not SpeedBoostEnabled then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.WalkSpeed > 34 then autoEquipFlyingCarpet() end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if SpeedBoostEnabled then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed > 34 then autoEquipFlyingCarpet() end
    end
end)

-- ==================== INFINITY JUMP ====================
local InfinityJumpEnabled = false
local spacePressed = false
local jumpSpamConnection = nil
local JUMP_FORCE = Values.JumpForce

local function ToggleInfinityJump(state)
    InfinityJumpEnabled = state
    Enabled.InfinityJump = state
    if state then
        if not jumpSpamConnection then
            jumpSpamConnection = RunService.Heartbeat:Connect(function()
                if not InfinityJumpEnabled or not spacePressed then return end
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then root.Velocity = Vector3.new(root.Velocity.X, JUMP_FORCE, root.Velocity.Z) end
            end)
        end
    else
        if jumpSpamConnection then jumpSpamConnection:Disconnect() jumpSpamConnection = nil end
    end
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Space then spacePressed = true end
end)
UserInputService.InputEnded:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Space then spacePressed = false end
end)

-- ==================== ANTI RAGDOLL V2 ====================
local AntiRagdollV2Enabled = false
local arv2Running = false
local arv2Connections = {}
local arv2CharData = {}

local function arv2CacheChar()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return false end
    arv2CharData = { character = char, humanoid = hum, root = root }
    return true
end

local function arv2DisconnectAll()
    for _, conn in ipairs(arv2Connections) do
        if typeof(conn) == "RBXScriptConnection" then pcall(function() conn:Disconnect() end) end
    end
    arv2Connections = {}
end

local function arv2IsRagdolled()
    if not arv2CharData.humanoid then return false end
    local hum = arv2CharData.humanoid
    local state = hum:GetState()
    local ragdollStates = {
        [Enum.HumanoidStateType.Physics] = true,
        [Enum.HumanoidStateType.Ragdoll] = true,
        [Enum.HumanoidStateType.FallingDown] = true
    }
    if ragdollStates[state] then return true end
    local endTime = LocalPlayer:GetAttribute("RagdollEndTime")
    if endTime then
        local now = workspace:GetServerTimeNow()
        if (endTime - now) > 0 then return true end
    end
    return false
end

local function arv2RemoveConstraints()
    if not arv2CharData.character then return end
    for _, descendant in ipairs(arv2CharData.character:GetDescendants()) do
        if descendant:IsA("BallSocketConstraint") or (descendant:IsA("Attachment") and descendant.Name:find("RagdollAttachment")) then
            pcall(function() descendant:Destroy() end)
        end
    end
end

local function arv2ForceExit()
    if not arv2CharData.humanoid or not arv2CharData.root then return end
    local hum = arv2CharData.humanoid
    local root = arv2CharData.root
    pcall(function() LocalPlayer:SetAttribute("RagdollEndTime", workspace:GetServerTimeNow()) end)
    if hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Running) end
    root.Anchored = false
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function arv2SetupCamera()
    if not arv2CharData.humanoid then return end
    local conn = RunService.RenderStepped:Connect(function()
        if not arv2Running then return end
        local cam = workspace.CurrentCamera
        if cam and arv2CharData.humanoid and cam.CameraSubject ~= arv2CharData.humanoid then
            cam.CameraSubject = arv2CharData.humanoid
        end
    end)
    table.insert(arv2Connections, conn)
end

local function arv2HeartbeatLoop()
    while arv2Running and arv2CharData.humanoid do
        task.wait()
        if arv2IsRagdolled() then arv2RemoveConstraints() arv2ForceExit() end
    end
end

local function arv2OnCharAdded(char)
    task.wait(0.5)
    if arv2CacheChar() and arv2Running then arv2SetupCamera() task.spawn(arv2HeartbeatLoop) end
end

local function startAntiRagdollV2()
    if arv2Running then return end
    arv2Running = true
    if arv2CacheChar() then arv2SetupCamera() task.spawn(arv2HeartbeatLoop) end
    local charConn = LocalPlayer.CharacterAdded:Connect(arv2OnCharAdded)
    table.insert(arv2Connections, charConn)
end

local function stopAntiRagdollV2()
    arv2Running = false
    arv2DisconnectAll()
    arv2CharData = {}
end

local function ToggleAntiRagdollV2(state)
    AntiRagdollV2Enabled = state
    Enabled.AntiRagdollV2 = state
    if state then startAntiRagdollV2() else stopAntiRagdollV2() end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if AntiRagdollV2Enabled and not arv2Running then startAntiRagdollV2() end
end)

-- ==================== UNWALK ====================
local UnwalkEnabled = false
local function ToggleUnwalk(state)
    UnwalkEnabled = state
    Enabled.Unwalk = state
    if state then
        local char = LocalPlayer.Character
        if not char then return end
        local anim = char:FindFirstChild("Animate")
        if anim then
            for _, name in pairs({"run","walk","jump","fall","climb","swim","sit","idle"}) do
                local folder = anim:FindFirstChild(name)
                if folder then for _, track in pairs(folder:GetChildren()) do if track:IsA("Animation") then track.AnimationId = "" end end end
            end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if UnwalkEnabled then ToggleUnwalk(true) end
end)

-- ==================== ESP SYSTEM ====================
local ESPEnabled = false
local ESPObjects = {}

local function getPlayerColor(playerName)
    local hash = 0
    for i = 1, #playerName do hash = (hash * 31 + string.byte(playerName, i)) % 0xFFFFFF end
    return Color3.fromHSV((hash % 360) / 360, 0.9, 0.9)
end

local function createESP(player)
    if not ESPEnabled or player == LocalPlayer then return end
    local character = player.Character
    if not character then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.ResetOnSpawn = false
    billboard.Adornee = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    
    local color = getPlayerColor(player.Name)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 25)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = color
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
    nameLabel.Parent = billboard
    
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(1, 0, 0, 20)
    distanceLabel.Position = UDim2.new(0, 0, 0, 25)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = ""
    distanceLabel.TextColor3 = Color3.new(1, 1, 1)
    distanceLabel.Font = Enum.Font.GothamMedium
    distanceLabel.TextSize = 12
    distanceLabel.TextXAlignment = Enum.TextXAlignment.Center
    distanceLabel.Parent = billboard
    billboard.Parent = billboard.Adornee
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight_" .. player.Name
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0.3
    highlight.FillColor = color
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.Parent = character
    
    ESPObjects[player] = { Billboard = billboard, Highlight = highlight, DistanceLabel = distanceLabel }
    
    local conn = RunService.Heartbeat:Connect(function()
        if not ESPEnabled or not ESPObjects[player] or not character or not character.Parent then
            if conn then conn:Disconnect() end
            return
        end
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
        if root and targetRoot then distanceLabel.Text = string.format("%.1f m", (root.Position - targetRoot.Position).Magnitude) end
    end)
    ESPObjects[player].Connection = conn
end

local function removeESP(player)
    local esp = ESPObjects[player]
    if esp then
        if esp.Billboard then esp.Billboard:Destroy() end
        if esp.Highlight then esp.Highlight:Destroy() end
        if esp.Connection then esp.Connection:Disconnect() end
        ESPObjects[player] = nil
    end
end

local function refreshESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then removeESP(player) if ESPEnabled then createESP(player) end end
    end
end

local function ToggleESP(state)
    ESPEnabled = state
    Enabled.ESP = state
    if state then refreshESP() else for player in pairs(ESPObjects) do removeESP(player) end end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer and ESPEnabled then
        player.CharacterAdded:Connect(function() removeESP(player) createESP(player) end)
    end
end)
Players.PlayerRemoving:Connect(removeESP)

-- ==================== BEST BRAINROT ESP ====================
getgenv().BestBrainrotESP = getgenv().BestBrainrotESP or {
    active = false,
    connection = nil,
    espInstance = nil
}

local BRAINROT_CONFIG = {
    ScanInterval = 0.5,
    TargetFolder = "Debris",
    TemplateName = "FastOverheadTemplate"
}

local function parseBrainrotValue(text)
    if not text then return 0 end
    text = tostring(text):gsub("%s", ""):gsub("/s", "")
    local numStr, suffix = text:match("([%d%.]+)([KkMmBbTtQq]?)")
    if not numStr then return 0 end
    local num = tonumber(numStr) or 0
    local multipliers = {K = 1e3, M = 1e6, B = 1e9}
    local mult = multipliers[(suffix or ""):upper()] or 1
    return num * mult
end

local function getBrainrotESPInstance()
    if getgenv().BestBrainrotESP.espInstance and getgenv().BestBrainrotESP.espInstance.Parent then
        return getgenv().BestBrainrotESP.espInstance
    end
    local bb = Instance.new("BillboardGui")
    bb.Name = "BestBrainrotESP"
    bb.Size = UDim2.new(0, 200, 0, 60)
    bb.AlwaysOnTop = true
    bb.StudsOffset = Vector3.new(0, -8, 0)
    bb.Parent = CoreGui
    local container = Instance.new("Frame", bb)
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    local nameLabel = Instance.new("TextLabel", container)
    nameLabel.Name = "BrainrotName"
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
    local valueLabel = Instance.new("TextLabel", container)
    valueLabel.Name = "BrainrotValue"
    valueLabel.Size = UDim2.new(1, 0, 0.5, 0)
    valueLabel.Position = UDim2.new(0, 0, 0.5, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextScaled = true
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
    getgenv().BestBrainrotESP.espInstance = bb
    return bb
end

local function updateBrainrotESP(targetPart, displayName, valueText)
    local esp = getBrainrotESPInstance()
    if targetPart then
        esp.Adornee = targetPart
        esp.Enabled = true
        local container = esp:FindFirstChild("Frame")
        if container then
            if container.BrainrotName then container.BrainrotName.Text = displayName end
            if container.BrainrotValue then container.BrainrotValue.Text = valueText end
        end
    else
        esp.Enabled = false
        esp.Adornee = nil
    end
end

local function scanForBestBrainrot()
    local debris = Workspace:FindFirstChild(BRAINROT_CONFIG.TargetFolder)
    if not debris then return end
    local bestBrainrot = {value = -1, part = nil, displayText = "None", rawText = ""}
    for _, item in ipairs(debris:GetChildren()) do
        if item.Name == BRAINROT_CONFIG.TemplateName then
            local surfaceGui = item:FindFirstChildOfClass("SurfaceGui")
            if surfaceGui and surfaceGui.Adornee then
                local genLabel = surfaceGui:FindFirstChild("Generation", true)
                if genLabel and genLabel:IsA("TextLabel") then
                    local text = genLabel.Text
                    local val = parseBrainrotValue(text)
                    if val > bestBrainrot.value then
                        local nameLabel = surfaceGui:FindFirstChild("DisplayName", true)
                        bestBrainrot.value = val
                        bestBrainrot.part = surfaceGui.Adornee
                        bestBrainrot.displayText = nameLabel and nameLabel.Text or "Unknown"
                        bestBrainrot.rawText = text
                    end
                end
            end
        end
    end
    if bestBrainrot.part then
        updateBrainrotESP(bestBrainrot.part, bestBrainrot.displayText, bestBrainrot.rawText)
    else
        updateBrainrotESP(nil, nil, nil)
    end
end

local function startBrainrotLoop()
    if getgenv().BestBrainrotESP.active then return end
    getgenv().BestBrainrotESP.active = true
    task.spawn(function()
        while getgenv().BestBrainrotESP.active do
            pcall(scanForBestBrainrot)
            task.wait(BRAINROT_CONFIG.ScanInterval)
        end
    end)
end

local function stopBrainrotLoop()
    getgenv().BestBrainrotESP.active = false
    updateBrainrotESP(nil, nil, nil)
end

local function ToggleBestBrainrotESP(state)
    Enabled.BestBrainrotESP = state
    if state then startBrainrotLoop() else stopBrainrotLoop() end
end

-- ==================== ANTI BEE ====================
local AntiBeeEnabled = false
local FOV_LOCK = Values.FOV_LOCK
local camera = workspace.CurrentCamera
local moveVector = Vector3.zero
local moveKeys = {
    [Enum.KeyCode.W] = false,
    [Enum.KeyCode.A] = false,
    [Enum.KeyCode.S] = false,
    [Enum.KeyCode.D] = false,
}

local blacklist = {
    "BlurEffect", "ColorCorrectionEffect", "BloomEffect", "SunRaysEffect", "DepthOfFieldEffect",
    "Atmosphere", "Sky", "Smoke", "ParticleEmitter", "Beam", "Trail", "Highlight", "SurfaceAppearance",
    "Fire", "Sparkles", "Explosion", "PointLight", "SpotLight", "SurfaceLight", "Shadows", "Fog",
    "ColorGradingEffect", "ToneMappingEffect", "VignetteEffect", "GodRays", "Glare", "ChromaticAberrationEffect",
    "DistortionEffect", "LensFlare", "SunFlare", "LightInfluence", "AmbientOcclusionEffect", "RefractionEffect",
    "HeatDistortion", "GlitchEffect", "ScreenSpaceReflection", "MotionBlur", "VolumetricLight", "RainEffect",
    "SnowEffect", "LightningEffect", "NeonGlow", "ContrastCorrection", "ShadowMap", "Clouds", "FogVolume",
    "WaterEffect", "WindEffect", "PixelateEffect", "FilmGrainEffect", "CRTShader", "NightVisionEffect",
    "InfraredEffect", "HazeEffect", "ColorBalanceEffect", "DynamicLight", "AmbientEffect", "ScreenDistortion",
    "ScanlineEffect", "UnderwaterEffect", "ThermalVision", "ShockwaveEffect", "FlashEffect", "ExplosionLight",
    "VFXPart", "GlitchScreen", "ScreenFlash", "OverlayEffect", "ShadowEffect", "GhostEffect", "FogEmitter",
    "WindEmitter", "HeatWave", "SunGlow", "ColorOverlay", "VisionDistort", "EchoEffect", "ScreenOverlay",
    "WeatherEffect", "SmokeTrail", "FireTrail", "NeonEffect", "RefractionLayer", "PostProcessingEffect",
    "VisualNoise", "ScreenNoise"
}

local function isBlacklisted(obj)
    for _, name in ipairs(blacklist) do
        if obj:IsA(name) then return true end
    end
    return false
end

local function clearEffects()
    for _, v in pairs(Lighting:GetDescendants()) do
        if isBlacklisted(v) then
            pcall(function() v:Destroy() end)
        end
    end
end

local function updateMoveVector()
    local move = Vector3.zero
    if moveKeys[Enum.KeyCode.W] then move = move + Vector3.new(0, 0, -1) end
    if moveKeys[Enum.KeyCode.S] then move = move + Vector3.new(0, 0, 1) end
    if moveKeys[Enum.KeyCode.A] then move = move + Vector3.new(-1, 0, 0) end
    if moveKeys[Enum.KeyCode.D] then move = move + Vector3.new(1, 0, 0) end
    moveVector = move.Magnitude > 0 and move.Unit or Vector3.zero
end

local function startAntiBee()
    if AntiBeeEnabled then return end
    AntiBeeEnabled = true
    clearEffects()
    Lighting.DescendantAdded:Connect(function(obj)
        if AntiBeeEnabled and isBlacklisted(obj) then
            task.wait()
            pcall(function() obj:Destroy() end)
        end
    end)
end

local function stopAntiBee()
    AntiBeeEnabled = false
end

local function ToggleAntiBee(state)
    Enabled.AntiBee = state
    if state then startAntiBee() else stopAntiBee() end
end

RunService.RenderStepped:Connect(function()
    if not Enabled.AntiBee then return end
    if camera and camera.FieldOfView ~= FOV_LOCK then
        camera.FieldOfView = FOV_LOCK
    end
    local char = LocalPlayer.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if moveVector.Magnitude > 0 then
            humanoid:Move(moveVector, true)
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if moveKeys[input.KeyCode] ~= nil then
        moveKeys[input.KeyCode] = true
        updateMoveVector()
    end
end)

UserInputService.InputEnded:Connect(function(input, gpe)
    if gpe then return end
    if moveKeys[input.KeyCode] ~= nil then
        moveKeys[input.KeyCode] = false
        updateMoveVector()
    end
end)

-- ==================== ESP BASE TIMER ====================
local ESPBaseTimerEnabled = false
local baseEspInstances = {}
local espBaseThread = nil

local function createBaseESP(plot, mainPart)
    if baseEspInstances[plot.Name] then
        baseEspInstances[plot.Name]:Destroy()
    end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BaseTimerESP_" .. plot.Name
    billboard.Size = UDim2.new(0, 50, 0, 25)
    billboard.StudsOffset = Vector3.new(0, 5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = mainPart
    billboard.MaxDistance = 1000
    billboard.Parent = plot
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextScaled = true
    label.Font = Enum.Font.Arcade
    label.TextColor3 = Color3.fromRGB(255, 255, 0)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.Parent = billboard
    baseEspInstances[plot.Name] = billboard
    return billboard
end

local function updateBaseESP()
    if not ESPBaseTimerEnabled then return end
    local plotsFolder = workspace:FindFirstChild("Plots")
    if not plotsFolder then return end
    for _, plot in ipairs(plotsFolder:GetChildren()) do
        local purchases = plot:FindFirstChild("Purchases")
        local plotBlock = purchases and purchases:FindFirstChild("PlotBlock")
        local mainPart = plotBlock and plotBlock:FindFirstChild("Main")
        local timeLabel = mainPart and mainPart:FindFirstChild("BillboardGui") and mainPart.BillboardGui:FindFirstChild("RemainingTime")
        if timeLabel and mainPart and ESPBaseTimerEnabled then
            local billboard = baseEspInstances[plot.Name] or createBaseESP(plot, mainPart)
            local label = billboard:FindFirstChildWhichIsA("TextLabel")
            if label then
                label.Text = timeLabel.Text
            end
        elseif baseEspInstances[plot.Name] then
            baseEspInstances[plot.Name]:Destroy()
            baseEspInstances[plot.Name] = nil
        end
    end
end

local function startBaseESP()
    if espBaseThread then return end
    espBaseThread = RunService.RenderStepped:Connect(updateBaseESP)
end

local function stopBaseESP()
    if espBaseThread then
        espBaseThread:Disconnect()
        espBaseThread = nil
    end
    for name, instance in pairs(baseEspInstances) do
        instance:Destroy()
    end
    table.clear(baseEspInstances)
end

local function ToggleESPBaseTimer(state)
    ESPBaseTimerEnabled = state
    Enabled.ESPBaseTimer = state
    if state then startBaseESP() else stopBaseESP() end
end

-- ==================== ANTI-LAG SYSTEM ====================
local AntiLagEnabled = false
local antiLagRunning = false
local antiLagConnections = {}
local cleanedCharacters = {}

local function destroyAllEquippableItems(character)
    if not character then return end
    if not AntiLagEnabled then return end
    
    pcall(function()
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") or child:IsA("Hat") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") then
                child:Destroy()
            end
        end
        
        local bodyColors = character:FindFirstChildOfClass("BodyColors")
        if bodyColors then bodyColors:Destroy() end
        
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("CharacterMesh") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child.ClassName == "LayeredClothing" or child.ClassName == "WrapLayer" then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("BasePart") then
                local mesh = child:FindFirstChildOfClass("SpecialMesh")
                if mesh then mesh:Destroy() end
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child:IsA("ParticleEmitter") or child:IsA("Trail") or child:IsA("Beam") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child:IsA("PointLight") or child:IsA("SpotLight") or child:IsA("SurfaceLight") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child:IsA("Fire") or child:IsA("Smoke") or child:IsA("Sparkles") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child:IsA("Highlight") then
                child:Destroy()
            end
        end
        
        for _, child in ipairs(character:GetDescendants()) do
            if child:IsA("Decal") or child:IsA("Texture") then
                if not (child.Name == "face" and child.Parent and child.Parent.Name == "Head") then
                    child:Destroy()
                end
            end
        end
    end)
end

local function destroyBackpackTools(player)
    if not AntiLagEnabled then return end
    pcall(function()
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, desc in ipairs(tool:GetDescendants()) do
                        if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or
                           desc:IsA("SpecialMesh") or desc:IsA("PointLight") or desc:IsA("SpotLight") or
                           desc:IsA("Fire") or desc:IsA("Smoke") or desc:IsA("Sparkles") then
                            desc:Destroy()
                        end
                    end
                end
            end
        end
    end)
end

local function destroyEquippedTools(character)
    if not character then return end
    if not AntiLagEnabled then return end
    pcall(function()
        for _, tool in ipairs(character:GetChildren()) do
            if tool:IsA("Tool") then
                for _, desc in ipairs(tool:GetDescendants()) do
                    if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or
                       desc:IsA("SpecialMesh") or desc:IsA("PointLight") or desc:IsA("SpotLight") or
                       desc:IsA("Fire") or desc:IsA("Smoke") or desc:IsA("Sparkles") then
                        desc:Destroy()
                    end
                end
            end
        end
    end)
end

local function antiLagCleanCharacter(char)
    if not char then return end
    destroyAllEquippableItems(char)
    destroyEquippedTools(char)
    cleanedCharacters[char] = true
end

local function antiLagDisconnectAll()
    for _, conn in ipairs(antiLagConnections) do
        if typeof(conn) == "RBXScriptConnection" then
            conn:Disconnect()
        end
    end
    antiLagConnections = {}
    cleanedCharacters = {}
end

local function startAntiLag()
    if antiLagRunning then return end
    antiLagRunning = true
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            antiLagCleanCharacter(plr.Character)
            destroyBackpackTools(plr)
        end
        
        if plr.Backpack then
            table.insert(antiLagConnections, plr.Backpack.ChildAdded:Connect(function()
                if antiLagRunning and AntiLagEnabled then
                    task.wait(0.1)
                    destroyBackpackTools(plr)
                end
            end))
        end
    end
    
    table.insert(antiLagConnections, Players.PlayerAdded:Connect(function(plr)
        table.insert(antiLagConnections, plr.CharacterAdded:Connect(function(char)
            if not antiLagRunning then return end
            task.wait(0.5)
            antiLagCleanCharacter(char)
            destroyBackpackTools(plr)
            
            table.insert(antiLagConnections, char.ChildAdded:Connect(function(child)
                if not antiLagRunning or not AntiLagEnabled then return end
                task.wait(0.1)
                if child:IsA("Accessory") or child:IsA("Hat") or child:IsA("Shirt") or 
                   child:IsA("Pants") or child:IsA("ShirtGraphic") then
                    child:Destroy()
                elseif child:IsA("Tool") then
                    destroyEquippedTools(char)
                end
            end))
        end))
        
        if plr.Character then
            antiLagCleanCharacter(plr.Character)
            destroyBackpackTools(plr)
        end
        
        if plr.Backpack then
            table.insert(antiLagConnections, plr.Backpack.ChildAdded:Connect(function()
                if antiLagRunning and AntiLagEnabled then
                    task.wait(0.1)
                    destroyBackpackTools(plr)
                end
            end))
        end
    end))
    
    for _, plr in ipairs(Players:GetPlayers()) do
        table.insert(antiLagConnections, plr.CharacterAdded:Connect(function(char)
            if antiLagRunning and AntiLagEnabled then
                task.wait(0.5)
                antiLagCleanCharacter(char)
                destroyBackpackTools(plr)
                
                table.insert(antiLagConnections, char.ChildAdded:Connect(function(child)
                    if not antiLagRunning or not AntiLagEnabled then return end
                    task.wait(0.1)
                    if child:IsA("Accessory") or child:IsA("Hat") or child:IsA("Shirt") or 
                       child:IsA("Pants") or child:IsA("ShirtGraphic") then
                        child:Destroy()
                    elseif child:IsA("Tool") then
                        destroyEquippedTools(char)
                    end
                end))
            end
        end))
    end
    
    table.insert(antiLagConnections, task.spawn(function()
        while antiLagRunning and AntiLagEnabled do
            task.wait(3)
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and not cleanedCharacters[plr.Character] then
                    antiLagCleanCharacter(plr.Character)
                    destroyBackpackTools(plr)
                end
            end
        end
    end))
end

local function stopAntiLag()
    if not antiLagRunning then return end
    antiLagRunning = false
    antiLagDisconnectAll()
end

local function ToggleAntiLag(state)
    AntiLagEnabled = state
    Enabled.AntiLag = state
    if state then startAntiLag() else stopAntiLag() end
end

-- ==================== GUI ====================
local sg = Instance.new("ScreenGui")
sg.Name = "CloudHub"
sg.ResetOnSpawn = false
sg.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function playSound(id, vol, spd)
    pcall(function()
        local s = Instance.new("Sound", SoundService)
        s.SoundId = id
        s.Volume = vol or 0.3
        s.PlaybackSpeed = spd or 1
        s:Play()
        game:GetService("Debris"):AddItem(s, 1)
    end)
end

local guiScale = 1

-- Hauptfenster (RECHTS OBEN - wie vorher)
local main = Instance.new("Frame", sg)
main.Name = "Main"
main.Size = UDim2.new(0, 360 * guiScale, 0, 520 * guiScale)
main.Position = UDim2.new(1, -380, 0, 20)  -- RECHTS OBEN!
main.BackgroundColor3 = C.bg
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12 * guiScale)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Thickness = 2
mainStroke.Color = C.accent

-- Header
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 60 * guiScale)
header.BackgroundTransparency = 1

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "CLOUD HUB"
title.TextColor3 = C.text
title.Font = Enum.Font.GothamBlack
title.TextSize = 24 * guiScale
title.TextXAlignment = Enum.TextXAlignment.Center

-- Animation für Titel
task.spawn(function()
    while main and main.Parent do
        TweenService:Create(title, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextColor3 = C.accentLight}):Play()
        task.wait(1.5)
        TweenService:Create(title, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextColor3 = C.accent}):Play()
        task.wait(1.5)
    end
end)

local subtitle = Instance.new("TextLabel", header)
subtitle.Size = UDim2.new(1, 0, 0, 18)
subtitle.Position = UDim2.new(0, 0, 1, -18)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Jeremy2011239 | Premium"
subtitle.TextColor3 = C.accentLight
subtitle.Font = Enum.Font.GothamBold
subtitle.TextSize = 10 * guiScale
subtitle.TextXAlignment = Enum.TextXAlignment.Center

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 30*guiScale, 0, 30*guiScale)
closeBtn.Position = UDim2.new(1, -38*guiScale, 0.5, -15*guiScale)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "×"
closeBtn.TextColor3 = C.textDim
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 20*guiScale
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)
closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = C.danger end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = C.textDim end)

local minimizeBtn = Instance.new("TextButton", header)
minimizeBtn.Size = UDim2.new(0, 30*guiScale, 0, 30*guiScale)
minimizeBtn.Position = UDim2.new(1, -76*guiScale, 0.5, -15*guiScale)
minimizeBtn.BackgroundTransparency = 1
minimizeBtn.Text = "−"
minimizeBtn.TextColor3 = C.textDim
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 20*guiScale

-- Kategorie Buttons
local categoryBar = Instance.new("Frame", main)
categoryBar.Size = UDim2.new(1, 0, 0, 50 * guiScale)
categoryBar.Position = UDim2.new(0, 0, 0, 60 * guiScale)
categoryBar.BackgroundTransparency = 1

local categories = {
    {name = "⚡ STEALER", color = C.accent},
    {name = "🔧 HELPER", color = C.accentLight},
    {name = "👤 PLAYER", color = C.accentDark}
}

local categoryButtons = {}
local activeCategory = 1

-- Content Container mit Scrolling
local contentContainer = Instance.new("ScrollingFrame", main)
contentContainer.Size = UDim2.new(1, -10*guiScale, 0, 370 * guiScale)
contentContainer.Position = UDim2.new(0, 5*guiScale, 0, 115 * guiScale)
contentContainer.BackgroundTransparency = 1
contentContainer.BorderSizePixel = 0
contentContainer.ScrollBarThickness = 6
contentContainer.ScrollBarImageColor3 = C.accent
contentContainer.CanvasSize = UDim2.new(0, 0, 0, 0)

-- Kategorie Content Frames
local categoryContents = {}

for i, cat in ipairs(categories) do
    local content = Instance.new("Frame", contentContainer)
    content.Name = cat.name
    content.Size = UDim2.new(1, 0, 0, 0)
    content.Position = UDim2.new(0, 0, 0, 0)
    content.BackgroundTransparency = 1
    content.Visible = (i == 1)
    
    categoryContents[i] = content
    
    local btn = Instance.new("TextButton", categoryBar)
    btn.Size = UDim2.new(0.33, -5*guiScale, 1, -10*guiScale)
    btn.Position = UDim2.new((i-1) * 0.33 + 0.005, 0, 0, 5*guiScale)
    btn.BackgroundColor3 = (i == 1) and cat.color or Color3.fromRGB(40, 40, 50)
    btn.Text = cat.name
    btn.TextColor3 = C.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14 * guiScale
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8*guiScale)
    
    btn.MouseButton1Click:Connect(function()
        if activeCategory == i then return end
        playSound("rbxassetid://6895079813", 0.3, 1)
        for j, b in ipairs(categoryButtons) do
            b.BackgroundColor3 = (j == i) and categories[j].color or Color3.fromRGB(40, 40, 50)
        end
        for j, cont in ipairs(categoryContents) do
            cont.Visible = (j == i)
        end
        activeCategory = i
    end)
    
    categoryButtons[i] = btn
end

-- Helper Funktionen
local VisualSetters = {}
local SliderSetters = {}
local KeyButtons = {}
local waitingForKeybind = nil

local function createToggle(parent, yPos, labelText, enabledKey, callback, specialColor)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -10*guiScale, 0, 48 * guiScale)
    row.Position = UDim2.new(0, 5*guiScale, 0, yPos * guiScale)
    row.BackgroundTransparency = 1

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 10*guiScale, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 13*guiScale
    label.TextXAlignment = Enum.TextXAlignment.Left

    local onColor = specialColor or C.accent
    local defaultOn = Enabled[enabledKey] or false

    local toggleBg = Instance.new("Frame", row)
    toggleBg.Size = UDim2.new(0, 50*guiScale, 0, 26*guiScale)
    toggleBg.Position = UDim2.new(1, -58*guiScale, 0.5, -13*guiScale)
    toggleBg.BackgroundColor3 = defaultOn and onColor or Color3.fromRGB(60, 60, 70)
    Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

    local toggleCircle = Instance.new("Frame", toggleBg)
    toggleCircle.Size = UDim2.new(0, 20*guiScale, 0, 20*guiScale)
    toggleCircle.Position = defaultOn and UDim2.new(1,-23*guiScale,0.5,-10*guiScale) or UDim2.new(0,3*guiScale,0.5,-10*guiScale)
    toggleCircle.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", toggleCircle).CornerRadius = UDim.new(1, 0)

    local clickBtn = Instance.new("TextButton", row)
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""

    local isOn = defaultOn
    local function setVisual(state, skipCallback)
        isOn = state
        toggleBg.BackgroundColor3 = isOn and onColor or Color3.fromRGB(60, 60, 70)
        toggleCircle.Position = isOn and UDim2.new(1,-23*guiScale,0.5,-10*guiScale) or UDim2.new(0,3*guiScale,0.5,-10*guiScale)
        if not skipCallback then callback(isOn) end
    end
    VisualSetters[enabledKey] = setVisual

    clickBtn.MouseButton1Click:Connect(function()
        isOn = not isOn
        Enabled[enabledKey] = isOn
        setVisual(isOn)
        playSound("rbxassetid://6895079813", 0.4, 1)
    end)
    return row
end

local function createToggleWithKey(parent, yPos, labelText, keybindKey, enabledKey, callback, specialColor)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -10*guiScale, 0, 48 * guiScale)
    row.Position = UDim2.new(0, 5*guiScale, 0, yPos * guiScale)
    row.BackgroundTransparency = 1

    local keyBtn = Instance.new("TextButton", row)
    keyBtn.Size = UDim2.new(0, 36*guiScale, 0, 28*guiScale)
    keyBtn.Position = UDim2.new(0, 3*guiScale, 0.5, -14*guiScale)
    keyBtn.BackgroundColor3 = C.accent
    keyBtn.Text = KEYBINDS[keybindKey].Name
    keyBtn.TextColor3 = Color3.new(1,1,1)
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextSize = 11*guiScale
    Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 8*guiScale)
    KeyButtons[keybindKey] = keyBtn

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(0.55, 0, 1, 0)
    label.Position = UDim2.new(0, 45*guiScale, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 13*guiScale
    label.TextXAlignment = Enum.TextXAlignment.Left

    local onColor = specialColor or C.accent
    local defaultOn = Enabled[enabledKey] or false

    local toggleBg = Instance.new("Frame", row)
    toggleBg.Size = UDim2.new(0, 50*guiScale, 0, 26*guiScale)
    toggleBg.Position = UDim2.new(1, -58*guiScale, 0.5, -13*guiScale)
    toggleBg.BackgroundColor3 = defaultOn and onColor or Color3.fromRGB(60, 60, 70)
    Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

    local toggleCircle = Instance.new("Frame", toggleBg)
    toggleCircle.Size = UDim2.new(0, 20*guiScale, 0, 20*guiScale)
    toggleCircle.Position = defaultOn and UDim2.new(1,-23*guiScale,0.5,-10*guiScale) or UDim2.new(0,3*guiScale,0.5,-10*guiScale)
    toggleCircle.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", toggleCircle).CornerRadius = UDim.new(1, 0)

    local clickBtn = Instance.new("TextButton", row)
    clickBtn.Size = UDim2.new(0.6, 0, 1, 0)
    clickBtn.Position = UDim2.new(0.4, 0, 0, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""

    local isOn = defaultOn
    local function setVisual(state, skipCallback)
        isOn = state
        toggleBg.BackgroundColor3 = isOn and onColor or Color3.fromRGB(60, 60, 70)
        toggleCircle.Position = isOn and UDim2.new(1,-23*guiScale,0.5,-10*guiScale) or UDim2.new(0,3*guiScale,0.5,-10*guiScale)
        if not skipCallback then callback(isOn) end
    end
    VisualSetters[enabledKey] = setVisual

    clickBtn.MouseButton1Click:Connect(function()
        isOn = not isOn
        Enabled[enabledKey] = isOn
        setVisual(isOn)
        playSound("rbxassetid://6895079813", 0.4, 1)
    end)
    keyBtn.MouseButton1Click:Connect(function()
        waitingForKeybind = keybindKey
        keyBtn.Text = "..."
        playSound("rbxassetid://6895079813", 0.3, 1.5)
    end)
    return row
end

local function createSlider(parent, yPos, labelText, minVal, maxVal, valueKey, callback)
    local container = Instance.new("Frame", parent)
    container.Size = UDim2.new(1, -10*guiScale, 0, 56 * guiScale)
    container.Position = UDim2.new(0, 5*guiScale, 0, yPos * guiScale)
    container.BackgroundTransparency = 1

    local label = Instance.new("TextLabel", container)
    label.Size = UDim2.new(0.6, 0, 0, 20*guiScale)
    label.Position = UDim2.new(0, 10*guiScale, 0, 4*guiScale)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = C.textDim
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 11*guiScale
    label.TextXAlignment = Enum.TextXAlignment.Left

    local defaultVal = Values[valueKey] or minVal
    local valueInput = Instance.new("TextBox", container)
    valueInput.Size = UDim2.new(0, 50*guiScale, 0, 22*guiScale)
    valueInput.Position = UDim2.new(1, -58*guiScale, 0, 2*guiScale)
    valueInput.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    valueInput.Text = tostring(defaultVal)
    valueInput.TextColor3 = C.accentLight
    valueInput.Font = Enum.Font.GothamBold
    valueInput.TextSize = 12*guiScale
    valueInput.ClearTextOnFocus = false
    Instance.new("UICorner", valueInput).CornerRadius = UDim.new(0, 6*guiScale)

    local sliderBg = Instance.new("Frame", container)
    sliderBg.Size = UDim2.new(0.92, 0, 0, 8*guiScale)
    sliderBg.Position = UDim2.new(0.04, 0, 0, 32*guiScale)
    sliderBg.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)

    local pct = (defaultVal - minVal) / (maxVal - minVal)
    local sliderFill = Instance.new("Frame", sliderBg)
    sliderFill.Size = UDim2.new(pct, 0, 1, 0)
    sliderFill.BackgroundColor3 = C.accent
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

    local thumb = Instance.new("Frame", sliderBg)
    thumb.Size = UDim2.new(0, 14*guiScale, 0, 14*guiScale)
    thumb.Position = UDim2.new(pct, -7*guiScale, 0.5, -7*guiScale)
    thumb.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

    local sliderBtn = Instance.new("TextButton", sliderBg)
    sliderBtn.Size = UDim2.new(1, 0, 3, 0)
    sliderBtn.Position = UDim2.new(0, 0, -1, 0)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""

    local dragging = false
    local function updateSlider(rel)
        rel = math.clamp(rel, 0, 1)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -7*guiScale, 0.5, -7*guiScale)
        local val = math.floor(minVal + (maxVal - minVal) * rel)
        valueInput.Text = tostring(val)
        Values[valueKey] = val
        callback(val)
    end
    local function setSliderValue(val)
        val = math.clamp(val, minVal, maxVal)
        local rel = (val - minVal) / (maxVal - minVal)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        thumb.Position = UDim2.new(rel, -7*guiScale, 0.5, -7*guiScale)
        valueInput.Text = tostring(val)
        Values[valueKey] = val
        callback(val)
    end
    SliderSetters[valueKey] = setSliderValue

    sliderBtn.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement) then
            updateSlider((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X)
        end
    end)
    valueInput.FocusLost:Connect(function()
        local n = tonumber(valueInput.Text)
        if n then
            n = math.clamp(math.floor(n), minVal, maxVal)
            local r = (n - minVal) / (maxVal - minVal)
            sliderFill.Size = UDim2.new(r, 0, 1, 0)
            thumb.Position = UDim2.new(r, -7*guiScale, 0.5, -7*guiScale)
            valueInput.Text = tostring(n)
            Values[valueKey] = n
            callback(n)
        end
    end)
    return container
end

-- ========== ⚡ STEALER KATEGORIE ==========
local stealContent = categoryContents[1]
createToggle(stealContent, 0, "Auto Steal", "AutoSteal", function(s) ToggleAutoSteal(s) end)
createSlider(stealContent, 52, "Steal Radius", 3, 15, "STEAL_RADIUS", function(v) AUTO_STEAL_PROX_RADIUS = v Values.STEAL_RADIUS = v end)
createToggleWithKey(stealContent, 104, "Teleport to Highest", "TELEPORT", "TeleportToHighest", function(s) ToggleTeleportToHighest(s) end, C.accentLight)
stealContent.Size = UDim2.new(1, 0, 0, 180)

-- ========== 🔧 HELPER KATEGORIE ==========
local helperContent = categoryContents[2]
createToggle(helperContent, 0, "Anti Ragdoll V2", "AntiRagdollV2", function(s) ToggleAntiRagdollV2(s) end)
createToggle(helperContent, 52, "Unwalk", "Unwalk", function(s) ToggleUnwalk(s) end)
createToggle(helperContent, 104, "Anti Bee", "AntiBee", function(s) ToggleAntiBee(s) end, C.accentLight)
createToggle(helperContent, 156, "ESP Base Timer", "ESPBaseTimer", function(s) ToggleESPBaseTimer(s) end, C.accentLight)
createToggle(helperContent, 208, "Anti-Lag (Optimized)", "AntiLag", function(s) ToggleAntiLag(s) end, C.accentLight)
helperContent.Size = UDim2.new(1, 0, 0, 280)

-- ========== 👤 PLAYER KATEGORIE ==========
local playerContent = categoryContents[3]
createToggle(playerContent, 0, "Dark Mode", "DarkMode", function(s) ToggleDarkMode(s) end)
createToggle(playerContent, 52, "ESP (Player Highlight)", "ESP", function(s) ToggleESP(s) end)
createToggle(playerContent, 104, "Best Brainrot ESP", "BestBrainrotESP", function(s) ToggleBestBrainrotESP(s) end, C.accentLight)
createToggle(playerContent, 156, "Optimizer / X-Ray", "OptimizerXray", function(s) ToggleOptimizerXray(s) end, C.accentLight)
createToggleWithKey(playerContent, 208, "Speed Boost", "SPEED", "SpeedBoost", function(s) ToggleSpeedBoost(s) end)
createSlider(playerContent, 260, "Normal Speed", 1, 200, "NormalSpeed", function(v) NormalSpeed = v Values.NormalSpeed = v end)
createSlider(playerContent, 320, "Steal Speed", 1, 200, "StealSpeed", function(v) StealSpeed = v Values.StealSpeed = v end)
createToggleWithKey(playerContent, 380, "Infinity Jump (Hold Space)", "INFJUMP", "InfinityJump", function(s) ToggleInfinityJump(s) end)
createSlider(playerContent, 436, "Jump Force", 20, 150, "JumpForce", function(v) JUMP_FORCE = v Values.JumpForce = v end)
createSlider(playerContent, 492, "FOV Lock", 50, 120, "FOV_LOCK", function(v) FOV_LOCK = v Values.FOV_LOCK = v end)
playerContent.Size = UDim2.new(1, 0, 0, 560)

-- Canvas Größe setzen
contentContainer.CanvasSize = UDim2.new(0, 0, 0, 560)

-- Save Button
local SaveBtn = Instance.new("TextButton", main)
SaveBtn.Size = UDim2.new(0.92, 0, 0, 40*guiScale)
SaveBtn.Position = UDim2.new(0.04, 0, 1, -48*guiScale)
SaveBtn.BackgroundColor3 = C.accent
SaveBtn.Text = "💾 SAVE CONFIG"
SaveBtn.TextColor3 = Color3.new(1,1,1)
SaveBtn.Font = Enum.Font.GothamBold
SaveBtn.TextSize = 13*guiScale
Instance.new("UICorner", SaveBtn).CornerRadius = UDim.new(0, 8*guiScale)
SaveBtn.MouseButton1Click:Connect(function()
    local ok = SaveConfig()
    SaveBtn.Text = ok and "✅ SAVED!" or "❌ FAILED"
    SaveBtn.BackgroundColor3 = ok and C.success or C.danger
    task.delay(1.5, function() SaveBtn.Text = "💾 SAVE CONFIG" SaveBtn.BackgroundColor3 = C.accent end)
end)

-- Minimize Function für Hauptfenster
local isMinimized = false
local originalSize = main.Size
minimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        originalSize = main.Size
        main:TweenSize(UDim2.new(0, 360*guiScale, 0, 80*guiScale), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        minimizeBtn.Text = "+"
        categoryBar.Visible = false
        contentContainer.Visible = false
        SaveBtn.Visible = false
    else
        main:TweenSize(originalSize, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        minimizeBtn.Text = "−"
        categoryBar.Visible = true
        contentContainer.Visible = true
        SaveBtn.Visible = true
    end
end)

-- Apply saved settings
task.spawn(function()
    for key, btn in pairs(KeyButtons) do
        if btn and KEYBINDS[key] then btn.Text = KEYBINDS[key].Name end
    end
    for key, setter in pairs(SliderSetters) do
        if Values[key] then setter(Values[key]) end
    end
    if Enabled.DarkMode then ToggleDarkMode(true) if VisualSetters.DarkMode then VisualSetters.DarkMode(true, true) end end
    if Enabled.SpeedBoost then ToggleSpeedBoost(true) if VisualSetters.SpeedBoost then VisualSetters.SpeedBoost(true, true) end end
    if Enabled.InfinityJump then ToggleInfinityJump(true) if VisualSetters.InfinityJump then VisualSetters.InfinityJump(true, true) end end
    if Enabled.AntiRagdollV2 then ToggleAntiRagdollV2(true) if VisualSetters.AntiRagdollV2 then VisualSetters.AntiRagdollV2(true, true) end end
    if Enabled.OptimizerXray then ToggleOptimizerXray(true) if VisualSetters.OptimizerXray then VisualSetters.OptimizerXray(true, true) end end
    if Enabled.Unwalk then ToggleUnwalk(true) if VisualSetters.Unwalk then VisualSetters.Unwalk(true, true) end end
    if Enabled.ESP then ToggleESP(true) if VisualSetters.ESP then VisualSetters.ESP(true, true) end end
    if Enabled.AutoSteal then ToggleAutoSteal(true) if VisualSetters.AutoSteal then VisualSetters.AutoSteal(true, true) end end
    if Enabled.BestBrainrotESP then ToggleBestBrainrotESP(true) if VisualSetters.BestBrainrotESP then VisualSetters.BestBrainrotESP(true, true) end end
    if Enabled.AntiBee then ToggleAntiBee(true) if VisualSetters.AntiBee then VisualSetters.AntiBee(true, true) end end
    if Enabled.ESPBaseTimer then ToggleESPBaseTimer(true) if VisualSetters.ESPBaseTimer then VisualSetters.ESPBaseTimer(true, true) end end
    if Enabled.AntiLag then ToggleAntiLag(true) if VisualSetters.AntiLag then VisualSetters.AntiLag(true, true) end end
    if Enabled.TeleportToHighest then ToggleTeleportToHighest(true) if VisualSetters.TeleportToHighest then VisualSetters.TeleportToHighest(true, true) end end
end)

-- Keybind handler
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if waitingForKeybind and input.KeyCode ~= Enum.KeyCode.Unknown then
        local k = input.KeyCode
        KEYBINDS[waitingForKeybind] = k
        if KeyButtons[waitingForKeybind] then KeyButtons[waitingForKeybind].Text = k.Name end
        waitingForKeybind = nil
        return
    end
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
        main.Visible = not main.Visible
        return
    end
    if input.KeyCode == KEYBINDS.SPEED then
        Enabled.SpeedBoost = not Enabled.SpeedBoost
        if VisualSetters.SpeedBoost then VisualSetters.SpeedBoost(Enabled.SpeedBoost) end
        ToggleSpeedBoost(Enabled.SpeedBoost)
    end
    if input.KeyCode == KEYBINDS.INFJUMP then
        Enabled.InfinityJump = not Enabled.InfinityJump
        if VisualSetters.InfinityJump then VisualSetters.InfinityJump(Enabled.InfinityJump) end
        ToggleInfinityJump(Enabled.InfinityJump)
    end
    if input.KeyCode == KEYBINDS.TELEPORT and Enabled.TeleportToHighest then
        teleportToHighest()
    end
end)

-- Stats display
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "CloudStats"
statsGui.ResetOnSpawn = false
statsGui.DisplayOrder = 999997
statsGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
statsGui.IgnoreGuiInset = true

local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.new(0, 160, 0, 45)
statsFrame.Position = UDim2.new(1, -170, 0, 10)
statsFrame.BackgroundColor3 = C.bg
statsFrame.BackgroundTransparency = 0.3
statsFrame.BorderSizePixel = 0
statsFrame.Parent = statsGui
Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 8)

local statsStroke = Instance.new("UIStroke", statsFrame)
statsStroke.Thickness = 1
statsStroke.Color = C.accent

local pingLabel = Instance.new("TextLabel")
pingLabel.Size = UDim2.new(1, 0, 0, 22)
pingLabel.Position = UDim2.new(0, 5, 0, 0)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "PING: 0ms"
pingLabel.TextColor3 = C.accentLight
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextSize = 14
pingLabel.TextXAlignment = Enum.TextXAlignment.Left
pingLabel.Parent = statsFrame

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(1, 0, 0, 22)
fpsLabel.Position = UDim2.new(0, 5, 0, 22)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS: 60"
fpsLabel.TextColor3 = C.accentLight
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextSize = 14
fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
fpsLabel.Parent = statsFrame

local lastTime = tick()
local frameCount = 0
local fps = 60
RunService.RenderStepped:Connect(function() frameCount += 1 end)
task.spawn(function()
    while statsFrame and statsFrame.Parent do
        task.wait(0.5)
        local now = tick()
        fps = math.floor(frameCount / math.max(now - lastTime, 0.001))
        frameCount = 0
        lastTime = now
        local ping = 0
        pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        pingLabel.Text = "PING: " .. math.floor(ping) .. "ms"
        fpsLabel.Text = "FPS: " .. fps
    end
end)
