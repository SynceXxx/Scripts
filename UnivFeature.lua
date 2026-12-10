-- xCoordinatesFeature.lua
-- SynceHub - Universal Hub Features (Coordinates + Speed + Jump + Fly + NoClip + Overhead NameTag)
-- Lightweight, 0% idle CPU, unified Red / Matte Black / White notifications
-- PC & Mobile / Delta Executor / RuStudio compatible

local Feature = {}

-- ============================================
-- SERVICES
-- ============================================
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")

-- ============================================
-- CONSTANTS & AUTHENTIC ASSETS
-- ============================================
local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50
local DEFAULT_FLYSPEED = 60

local SOUND_SUCCESS = "rbxassetid://130378474223829"
local SOUND_ERROR = "rbxassetid://91501650514390"
local ICON_SUCCESS = "rbxassetid://90585062575678"
local ICON_WARNING = "rbxassetid://137563828235691"

-- UIverse Overhead NameTag authentic textures & icons
local TAG_TILE = "rbxassetid://6927295847"
local MIC_EMPTY = "rbxassetid://80823566171444"
local MIC_FILL = "rbxassetid://83738086212147"
local MIC_OFF = "rbxassetid://72527053858628"
local FILL_TOP, FILL_BOTTOM = 0.068, 0.662

Feature.BuiltInRoles = {
    { Key = "Owner",     Text = "👑 OWNER",     Icon = "rbxassetid://124446736009178", Plain = true, Color = Color3.fromRGB(255, 170, 0),  Light = Color3.fromRGB(255, 248, 170), Dark = Color3.fromRGB(110, 70, 0) },
    { Key = "Developer", Text = "💻 DEVELOPER", Icon = "rbxassetid://136873082687123", Plain = true, Color = Color3.fromRGB(170, 70, 255), Light = Color3.fromRGB(230, 200, 255), Dark = Color3.fromRGB(55, 10, 95) },
    { Key = "Admin",     Text = "🛡️ ADMIN",     Icon = "rbxassetid://110239817354277", Plain = true, Color = Color3.fromRGB(255, 35, 35),  Light = Color3.fromRGB(255, 170, 170), Dark = Color3.fromRGB(99, 13, 13) },
    { Key = "Staff",     Text = "🔧 STAFF",     Icon = "rbxassetid://100185106264434", Plain = true, Color = Color3.fromRGB(40, 120, 255), Light = Color3.fromRGB(150, 225, 255), Dark = Color3.fromRGB(10, 28, 75) },
    { Key = "YouTuber",  Text = "🎥 YOUTUBER",  Icon = "rbxassetid://116942013964611", Plain = true, Color = Color3.fromRGB(235, 0, 0),    Light = Color3.fromRGB(255, 110, 110), Dark = Color3.fromRGB(90, 0, 0) },
    { Key = "Member",    Text = "⭐ MEMBER",    Icon = "rbxassetid://82631651387408",  Plain = true, Color = Color3.fromRGB(40, 200, 80),  Light = Color3.fromRGB(190, 255, 190), Dark = Color3.fromRGB(10, 70, 25) },
}

Feature.CustomTagColors = {
    { Name = "Gold",   Color = Color3.fromRGB(255, 170, 0),   Light = Color3.fromRGB(255, 248, 170), Dark = Color3.fromRGB(110, 70, 0) },
    { Name = "Purple", Color = Color3.fromRGB(170, 70, 255),  Light = Color3.fromRGB(230, 200, 255), Dark = Color3.fromRGB(55, 10, 95) },
    { Name = "Red",    Color = Color3.fromRGB(220, 38, 38),   Light = Color3.fromRGB(255, 180, 180), Dark = Color3.fromRGB(115, 15, 15) },
    { Name = "Blue",   Color = Color3.fromRGB(40, 120, 255),  Light = Color3.fromRGB(150, 225, 255), Dark = Color3.fromRGB(10, 28, 75) },
    { Name = "Green",  Color = Color3.fromRGB(40, 200, 80),   Light = Color3.fromRGB(190, 255, 190), Dark = Color3.fromRGB(10, 70, 25) },
    { Name = "Pink",   Color = Color3.fromRGB(255, 70, 190),  Light = Color3.fromRGB(255, 200, 240), Dark = Color3.fromRGB(100, 10, 70) },
    { Name = "Cyan",   Color = Color3.fromRGB(0, 200, 230),   Light = Color3.fromRGB(190, 255, 255), Dark = Color3.fromRGB(0, 60, 80) },
    { Name = "White",  Color = Color3.fromRGB(210, 214, 222), Light = Color3.fromRGB(255, 255, 255), Dark = Color3.fromRGB(50, 52, 60) },
}

-- ============================================
-- STATE
-- ============================================
local Config, State
local Connections = {}
local notifCounter = 0
local currentWalkSpeed = DEFAULT_WALKSPEED
local currentJumpPower = DEFAULT_JUMPPOWER
local currentFlySpeed = DEFAULT_FLYSPEED
local flyEnabled = false
local noclipEnabled = false
local infJumpEnabled = false
local isRejoining = false

-- Overhead NameTag runtime state
local tagHolder = nil
local renderedTags = {}
local assignedRoles = {}
local assignedCountries = {}
local customTags = {}
local roleByKey = {}
local tagListeners = {}

-- ============================================
-- INTERNAL HELPERS
-- ============================================
local function getLocalPlayer()
    return Players.LocalPlayer
end

local function getCharacterParts(player)
    local p = player or getLocalPlayer()
    local character = p and p.Character
    if not character then
        return nil, nil, nil
    end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return character, hrp, humanoid
end

local cachedNotifySounds = {}
local function playNotifySound(isSuccess)
    pcall(function()
        local id = isSuccess and SOUND_SUCCESS or SOUND_ERROR
        local snd = cachedNotifySounds[id]
        if not snd then
            snd = Instance.new("Sound")
            snd.SoundId = id
            snd.Volume = isSuccess and 0.45 or 0.4
            snd.Parent = SoundService
            cachedNotifySounds[id] = snd
        end
        local ok = pcall(function() SoundService:PlayLocalSound(snd) end)
        if not ok then snd:Play() end
    end)
end

local function copyToClipboard(text)
    local copyFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if type(copyFn) ~= "function" then
        return false
    end
    local ok = pcall(copyFn, text)
    return ok
end

local function getTagRemote()
    if Config and Config.UseServerRemote == false then return nil end
    local folder = ReplicatedStorage:FindFirstChild("OverheadTags")
    local r = folder and folder:FindFirstChild("TagAdmin")
    if r and r:IsA("RemoteFunction") then return r end
    return nil
end

local function resolveTargets(token)
    local lp = getLocalPlayer()
    if not token or token == "" or token:lower() == "me" then
        return lp and { lp } or {}
    end
    local low = token:lower():gsub("^@", "")
    if low == "all" then
        return Players:GetPlayers()
    elseif low == "others" then
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then table.insert(list, p) end
        end
        return list
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower() == low or p.DisplayName:lower() == low then
            return { p }
        end
    end
    local partial = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #low) == low or p.DisplayName:lower():sub(1, #low) == low then
            table.insert(partial, p)
        end
    end
    return #partial > 0 and partial or (lp and { lp } or {})
end

local function parseCoordinates(rawText)
    if type(rawText) ~= "string" then
        return nil, "empty"
    end
    local trimmed = rawText:match("^%s*(.-)%s*$")
    if trimmed == "" or trimmed == "Coordinates:" then
        return nil, "empty"
    end
    local cleaned = trimmed
        :gsub("[Vv][Ee][Cc][Tt][Oo][Rr]3%.[Nn][Ee][Ww]", " ")
        :gsub("[Cc][Ff][Rr][Aa][Mm][Ee]%.[Nn][Ee][Ww]", " ")
    local coords = {}
    for token in cleaned:gmatch("[^%s,|%(%)%[%]%{%}:;=]+") do
        local num = tonumber(token)
        if num and num == num and math.abs(num) ~= math.huge then
            table.insert(coords, num)
        end
    end
    if #coords ~= 3 then
        return nil, "invalid"
    end
    return coords, nil
end

local function removeFromNotifQueue(frame)
    if not State or not State.NotifQueue then return end
    for idx, item in ipairs(State.NotifQueue) do
        if item == frame then
            table.remove(State.NotifQueue, idx)
            break
        end
    end
end

-- ============================================
-- GLOSSY 3D METALLIC NOTIFICATION SYSTEM (PHOTOS 1-3 STYLE)
-- ============================================
function Feature.showNotification(message, isSuccess)
    if not State or not State.G or not State.G.Parent then
        return
    end

    playNotifySound(isSuccess)

    task.spawn(function()
        local gui = State and State.G
        if not gui or not gui.Parent then return end

        local container = gui:FindFirstChild("NotifContainer")
        if not container then
            container = Instance.new("Frame")
            container.Name = "NotifContainer"
            container.Size = UDim2.new(0, 260, 1, -20)
            container.Position = UDim2.new(1, -270, 0, 10)
            container.BackgroundTransparency = 1
            container.ZIndex = 1000
            container.Parent = gui

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 8)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.VerticalAlignment = Enum.VerticalAlignment.Top
            layout.Parent = container
        end

        notifCounter += 1

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 0)
        frame.Position = UDim2.new(1, 20, 0, 0)
        frame.BackgroundTransparency = 1
        frame.ZIndex = 1001
        frame.LayoutOrder = notifCounter
        frame.Parent = container
        table.insert(State.NotifQueue, frame)

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -6, 1, -6)
        card.Position = UDim2.new(0, 3, 0, 3)
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 1002
        card.Parent = frame

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 8)
        cardCorner.Parent = card

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Rotation = -90
        if isSuccess then
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 30)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 60, 72)),
            })
        else
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(164, 14, 24)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(242, 42, 54)),
            })
        end
        cardGrad.Parent = card

        local outerStroke = Instance.new("UIStroke")
        outerStroke.Color = Color3.fromRGB(10, 10, 12)
        outerStroke.Thickness = 2.6
        outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outerStroke.Parent = card

        local innerStroke = Instance.new("UIStroke")
        innerStroke.Color = isSuccess and Color3.fromRGB(238, 38, 50) or Color3.fromRGB(255, 255, 255)
        innerStroke.Thickness = 1.5
        innerStroke.Transparency = isSuccess and 0.2 or 0.35
        innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        pcall(function() innerStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
        innerStroke.Parent = card

        local studs = Instance.new("ImageLabel")
        studs.Size = UDim2.new(1, 0, 1, 0)
        studs.BackgroundTransparency = 1
        studs.Image = TAG_TILE
        studs.ImageTransparency = 0.80
        studs.ScaleType = Enum.ScaleType.Tile
        studs.TileSize = UDim2.new(0, 32, 0, 32)
        studs.ZIndex = 1003
        studs.Parent = card

        local glassTop = Instance.new("Frame")
        glassTop.Size = UDim2.new(1, -4, 0.46, 0)
        glassTop.Position = UDim2.new(0, 2, 0, 2)
        glassTop.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        glassTop.BackgroundTransparency = 0.84
        glassTop.BorderSizePixel = 0
        glassTop.ZIndex = 1003
        glassTop.Parent = card
        local gc = Instance.new("UICorner") gc.CornerRadius = UDim.new(0, 6) gc.Parent = glassTop
        local gg = Instance.new("UIGradient")
        gg.Rotation = 90
        gg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.92) })
        gg.Parent = glassTop

        -- 1-shot native TweenService diagonal glass sweep on arrival!
        local beamRig = Instance.new("Frame")
        beamRig.Size = UDim2.new(0.45, 0, 2.4, 0)
        beamRig.Position = UDim2.new(-0.55, 0, 0.5, 0)
        beamRig.AnchorPoint = Vector2.new(0.5, 0.5)
        beamRig.Rotation = 26
        beamRig.BackgroundTransparency = 1
        beamRig.ZIndex = 1003
        beamRig.Parent = card
        for _, sp in ipairs({ { 0.18, 0.24 }, { 0.54, 0.36 }, { 0.88, 0.16 } }) do
            local b = Instance.new("Frame")
            b.Size = UDim2.new(sp[2], 0, 1, 0)
            b.Position = UDim2.new(sp[1], 0, 0, 0)
            b.AnchorPoint = Vector2.new(0.5, 0)
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.BackgroundTransparency = 0.72
            b.BorderSizePixel = 0
            b.ZIndex = 1003
            b.Parent = beamRig
        end
        TweenService:Create(beamRig, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Position = UDim2.new(1.55, 0, 0.5, 0),
        }):Play()

        local badge = Instance.new("Frame")
        badge.Size = UDim2.new(0, 28, 0, 28)
        badge.Position = UDim2.new(0, 9, 0.5, -14)
        badge.BackgroundColor3 = isSuccess and Color3.fromRGB(220, 26, 38) or Color3.fromRGB(14, 14, 18)
        badge.BackgroundTransparency = isSuccess and 0.08 or 0.22
        badge.BorderSizePixel = 0
        badge.ZIndex = 1004
        badge.Parent = card
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = badge
        local bs = Instance.new("UIStroke") bs.Color = Color3.fromRGB(0, 0, 0) bs.Thickness = 1.8 bs.Parent = badge

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0, 18, 0, 18)
        icon.Position = UDim2.new(0.5, -9, 0.5, -9)
        icon.BackgroundTransparency = 1
        icon.Image = isSuccess and ICON_SUCCESS or ICON_WARNING
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ZIndex = 1005
        icon.Parent = badge

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -50, 1, 0)
        label.Position = UDim2.new(0, 44, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(message)
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        local okF = pcall(function()
            label.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
        end)
        if not okF then label.Font = Enum.Font.FredokaOne end
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextWrapped = true
        label.ZIndex = 1005
        label.Parent = card
        local ls = Instance.new("UIStroke")
        ls.Color = Color3.fromRGB(12, 12, 16)
        ls.Thickness = 2.0
        ls.Parent = label

        TweenService:Create(frame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(1, 0, 0, 48),
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()

        task.wait(2.3)
        if not frame.Parent then removeFromNotifQueue(frame) return end

        TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 20, 0, 0),
            Size = UDim2.new(1, 0, 0, 0),
        }):Play()

        task.wait(0.23)
        if frame.Parent then frame:Destroy() end
        removeFromNotifQueue(frame)
    end)
end

-- ============================================
-- 1. COORDINATES FEATURES
-- ============================================
function Feature.getPosition()
    local ok, result = pcall(function()
        local character, hrp = getCharacterParts()
        if not character or not hrp then
            Feature.showNotification("Character not found!", false)
            return nil
        end
        local pos = hrp.Position
        local coordText = string.format("X: %.2f | Y: %.2f | Z: %.2f", pos.X, pos.Y, pos.Z)
        if Config then Config.CoordinateText = coordText end
        Feature.showNotification("Position captured!", true)
        return coordText
    end)
    return ok and result or nil
end

function Feature.copyCoordinates()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err == "empty" then
        Feature.showNotification("No coordinates to copy!", false)
        return
    elseif err == "invalid" then
        Feature.showNotification("Invalid coordinates format!", false)
        return
    end
    local cleanCoords = string.format("%s, %s, %s", tostring(coords[1]), tostring(coords[2]), tostring(coords[3]))
    if copyToClipboard(cleanCoords) then
        Feature.showNotification("Coordinates copied!", true)
    else
        Feature.showNotification("Clipboard not supported!", false)
    end
end

function Feature.clearCoordinates()
    if Config then Config.CoordinateText = "" end
    Feature.showNotification("Coordinates cleared!", true)
end

function Feature.teleportToCoordinates()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err == "empty" then
        Feature.showNotification("No coordinates to teleport!", false)
        return
    elseif err == "invalid" then
        Feature.showNotification("Invalid coordinates format!", false)
        return
    end
    local ok, tpErr = pcall(function()
        local character, hrp, humanoid = getCharacterParts()
        if not character or not hrp then
            Feature.showNotification("Character not found!", false)
            return
        end
        if humanoid and humanoid.Sit then
            humanoid.Sit = false
            task.wait(0.05)
        end
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        hrp.CFrame = CFrame.new(coords[1], coords[2], coords[3])
        Feature.showNotification("Teleported successfully!", true)
    end)
    if not ok then
        Feature.showNotification("Teleport failed: " .. tostring(tpErr), false)
    end
end

function Feature.copyTeleportScript()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err then
        Feature.showNotification("No valid coordinates to copy!", false)
        return
    end
    local scriptText = string.format(
        "local player = game:GetService(\"Players\").LocalPlayer\n"
            .. "local character = player.Character or player.CharacterAdded:Wait()\n"
            .. "local root = character:WaitForChild(\"HumanoidRootPart\")\n"
            .. "root.CFrame = CFrame.new(%s, %s, %s)\n",
        tostring(coords[1]), tostring(coords[2]), tostring(coords[3])
    )
    if copyToClipboard(scriptText) then
        Feature.showNotification("Teleport script copied!", true)
    else
        Feature.showNotification("Clipboard not supported!", false)
    end
end

-- ============================================
-- 2. MOVEMENT FEATURES (SPEED, JUMP, INF JUMP, FLY, NOCLIP)
-- ============================================
function Feature.setWalkSpeed(speed, silent)
    local parsed = tonumber(speed)
    if not parsed then return end
    currentWalkSpeed = math.clamp(parsed, 8, 300)
    if Config then Config.WalkSpeed = currentWalkSpeed end

    local function apply()
        local _, _, hum = getCharacterParts()
        if hum and hum.WalkSpeed ~= currentWalkSpeed then
            hum.WalkSpeed = currentWalkSpeed
        end
    end
    pcall(apply)

    if currentWalkSpeed == DEFAULT_WALKSPEED then
        if Connections.WalkSpeed then
            Connections.WalkSpeed:Disconnect()
            Connections.WalkSpeed = nil
        end
    elseif not Connections.WalkSpeed then
        Connections.WalkSpeed = RunService.Heartbeat:Connect(function() pcall(apply) end)
    end

    if not silent then
        Feature.showNotification("WalkSpeed set to " .. tostring(currentWalkSpeed), true)
    end
end

function Feature.setJumpPower(power, silent)
    local parsed = tonumber(power)
    if not parsed then return end
    currentJumpPower = math.clamp(parsed, 20, 300)
    if Config then Config.JumpPower = currentJumpPower end

    local function apply()
        local _, _, hum = getCharacterParts()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = currentJumpPower
            hum.JumpHeight = math.max(1, currentJumpPower * 0.144)
        end
    end
    pcall(apply)

    if currentJumpPower == DEFAULT_JUMPPOWER then
        if Connections.JumpPower then
            Connections.JumpPower:Disconnect()
            Connections.JumpPower = nil
        end
    elseif not Connections.JumpPower then
        Connections.JumpPower = RunService.Heartbeat:Connect(function() pcall(apply) end)
    end

    if not silent then
        Feature.showNotification("JumpPower set to " .. tostring(currentJumpPower), true)
    end
end

function Feature.setInfiniteJump(enabled, silent)
    infJumpEnabled = enabled == true
    if Config then Config.InfiniteJump = infJumpEnabled end

    if Connections.InfJump then
        Connections.InfJump:Disconnect()
        Connections.InfJump = nil
    end

    if infJumpEnabled then
        Connections.InfJump = UserInputService.JumpRequest:Connect(function()
            local _, _, hum = getCharacterParts()
            if hum and hum.Health > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end

    if not silent then
        Feature.showNotification(infJumpEnabled and "Infinite Jump ON!" or "Infinite Jump OFF", true)
    end
end

function Feature.setFlySpeed(speed, silent)
    local parsed = tonumber(speed)
    if not parsed then return end
    currentFlySpeed = math.clamp(parsed, 15, 300)
    if Config then Config.FlySpeed = currentFlySpeed end
    if not silent then
        Feature.showNotification("Fly Speed set to " .. tostring(currentFlySpeed), true)
    end
end

function Feature.setFly(enabled, customSpeed, silent)
    if customSpeed and tonumber(customSpeed) then
        currentFlySpeed = math.clamp(tonumber(customSpeed), 15, 300)
        if Config then Config.FlySpeed = currentFlySpeed end
    end

    flyEnabled = enabled == true
    if Config then Config.FlyEnabled = flyEnabled end

    if Connections.Fly then
        Connections.Fly:Disconnect()
        Connections.Fly = nil
    end

    local char, hrp, hum = getCharacterParts()
    if not flyEnabled then
        if hum then pcall(function() hum.PlatformStand = false end) end
        if hrp then
            local bv = hrp:FindFirstChild("SynceFlyVel")
            if bv then bv:Destroy() end
            local bg = hrp:FindFirstChild("SynceFlyGyro")
            if bg then bg:Destroy() end
        end
        if not silent then Feature.showNotification("Fly OFF", true) end
        return
    end

    if not (char and hrp and hum) then
        flyEnabled = false
        if Config then Config.FlyEnabled = false end
        if not silent then Feature.showNotification("Character not ready!", false) end
        return
    end

    local function ensureFlightInstances(root)
        local bv = root:FindFirstChild("SynceFlyVel")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "SynceFlyVel"
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bv.Velocity = Vector3.zero
            bv.Parent = root
        end
        local bg = root:FindFirstChild("SynceFlyGyro")
        if not bg then
            bg = Instance.new("BodyGyro")
            bg.Name = "SynceFlyGyro"
            bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
            bg.P = 25000
            bg.D = 1200
            bg.CFrame = root.CFrame
            bg.Parent = root
        end
        return bv, bg
    end

    ensureFlightInstances(hrp)
    hum.PlatformStand = true

    Connections.Fly = RunService.RenderStepped:Connect(function()
        local c, root, h = getCharacterParts()
        if not (flyEnabled and c and root and h) then return end
        local cam = workspace.CurrentCamera
        if not cam then return end

        local bv, bg = ensureFlightInstances(root)
        h.PlatformStand = true
        bg.CFrame = cam.CFrame

        local move = Vector3.zero
        local moveDir = h.MoveDirection
        if moveDir.Magnitude > 0.05 then
            local camLook = cam.CFrame.LookVector
            local camRight = cam.CFrame.RightVector
            local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
            local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
            local fwdAmt = flatLook.Magnitude > 0.01 and moveDir:Dot(flatLook.Unit) or 0
            local rightAmt = flatRight.Magnitude > 0.01 and moveDir:Dot(flatRight.Unit) or 0
            move = camLook * fwdAmt + camRight * rightAmt
        end

        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
            move = move + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
            move = move - Vector3.new(0, 1, 0)
        end

        if move.Magnitude > 0.01 then
            bv.Velocity = move.Unit * currentFlySpeed
        else
            bv.Velocity = Vector3.zero
        end
    end)

    if not silent then
        Feature.showNotification("Fly ON (Speed " .. tostring(currentFlySpeed) .. ")", true)
    end
end

function Feature.setNoClip(enabled, silent)
    noclipEnabled = enabled == true
    if Config then Config.NoClip = noclipEnabled end

    if Connections.NoClip then
        Connections.NoClip:Disconnect()
        Connections.NoClip = nil
    end

    if not noclipEnabled then
        local char = getCharacterParts()
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    if p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head" then
                        p.CanCollide = true
                    end
                end
            end
        end
        if not silent then Feature.showNotification("NoClip OFF", true) end
        return
    end

    Connections.NoClip = RunService.Stepped:Connect(function()
        local char = getCharacterParts()
        if not char then return end
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                p.CanCollide = false
            end
        end
    end)

    if not silent then Feature.showNotification("NoClip ON!", true) end
end

-- ============================================
-- 3. OVERHEAD NAMETAG & ROLES ENGINE (UIVERSE PORT)
-- ============================================
local function rebuildRoleMap()
    table.clear(roleByKey)
    for _, r in ipairs(Feature.BuiltInRoles) do
        roleByKey[r.Key] = r
    end
    for _, c in ipairs(customTags) do
        local col = Feature.CustomTagColors[c.ColorIndex] or Feature.CustomTagColors[1]
        roleByKey[c.Key] = {
            Key = c.Key,
            Text = "⭐ " .. c.Name,
            Icon = c.Icon,
            Plain = Config and Config.BadgePlain ~= false,
            Color = col.Color,
            Light = col.Light,
            Dark = col.Dark,
            Custom = true,
        }
    end
end

local function flagEmoji(code)
    if type(code) ~= "string" or #code ~= 2 then return "🌐" end
    code = code:upper()
    local b1, b2 = code:byte(1), code:byte(2)
    if not (b1 and b2 and b1 >= 65 and b1 <= 90 and b2 >= 65 and b2 <= 90) then return "🌐" end
    return utf8.char(0x1F1E6 + b1 - 65, 0x1F1E6 + b2 - 65)
end

local function tagNew(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local TAG_FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)

local function buildTagText(parent, text, props)
    local t = tagNew("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextScaled = true,
        FontFace = TAG_FONT,
        TextColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 4,
    }, parent)
    for k, v in pairs(props or {}) do t[k] = v end
    tagNew("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, t)
    return t
end

local function buildBadge(parent, role, order)
    local usePlain = (Config == nil or Config.BadgePlain ~= false)
    local emoji, word = role.Text:match("^(%S+)%s+(.+)$")

    if usePlain then
        local wrap = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), LayoutOrder = order }, parent)
        tagNew("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0.015, 0),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, wrap)

        if role.Icon and role.Icon ~= "" then
            local ic = tagNew("ImageLabel", {
                BackgroundTransparency = 1,
                Image = role.Icon,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(0.15, 1.15),
                LayoutOrder = 1,
                ZIndex = 4,
            }, wrap)
            tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, ic)
        elseif emoji then
            local ic = tagNew("TextLabel", {
                BackgroundTransparency = 1,
                Text = emoji,
                TextScaled = true,
                Size = UDim2.fromScale(0.13, 1),
                LayoutOrder = 1,
                ZIndex = 4,
            }, wrap)
            tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, ic)
        end

        local labelStr = word or role.Text
        local width = math.min(0.86, 0.075 * (utf8.len(labelStr) or #labelStr))
        local box = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(width, 1), LayoutOrder = 2 }, wrap)
        local text = buildTagText(box, labelStr, {})
        text:FindFirstChildOfClass("UIStroke").Thickness = 2.5
        tagNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(role.Light, role.Color) }, text)

        local shineText = tagNew("TextLabel", {
            BackgroundTransparency = 1,
            Text = labelStr,
            TextScaled = true,
            FontFace = TAG_FONT,
            TextColor3 = Color3.new(1, 1, 1),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 5,
        }, box)
        local g = tagNew("UIGradient", {
            Rotation = 15,
            Offset = Vector2.new(-1.2, 0),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.4, 1),
                NumberSequenceKeypoint.new(0.5, 0.12),
                NumberSequenceKeypoint.new(0.6, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, shineText)
        TweenService:Create(g, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, 1.8), {
            Offset = Vector2.new(1.2, 0),
        }):Play()
        return wrap
    else
        local len = utf8.len(role.Text) or #role.Text
        local width = math.min(0.95, 0.12 + 0.045 * len)
        local lip = tagNew("Frame", { Size = UDim2.fromScale(width, 1), BackgroundColor3 = role.Dark, LayoutOrder = order }, parent)
        tagNew("UICorner", { CornerRadius = UDim.new(0.35, 0) }, lip)
        tagNew("UIStroke", { Thickness = 2, Color = Color3.new(0, 0, 0) }, lip)
        local bg = tagNew("ImageLabel", {
            Size = UDim2.fromScale(1, 0.86),
            Image = TAG_TILE,
            ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.fromOffset(32, 32),
            ImageTransparency = 0.46,
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
        }, lip)
        tagNew("UICorner", { CornerRadius = UDim.new(0.35, 0) }, bg)
        tagNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(role.Light, role.Color) }, bg)
        tagNew("UIStroke", { Thickness = 1.5, Color = Color3.new(1, 1, 1), Transparency = 0.15, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bg)
        buildTagText(bg, role.Text, { Size = UDim2.fromScale(0.86, 0.72), Position = UDim2.fromScale(0.07, 0.14) })
        return lip
    end
end

local function buildTagMic(row)
    local box = tagNew("Frame", { Size = UDim2.fromScale(1, 0.7), BackgroundTransparency = 1, LayoutOrder = 3 }, row)
    tagNew("UIAspectRatioConstraint", { AspectRatio = 1 }, box)
    local icon = tagNew("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = MIC_OFF,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 4,
    }, box)
    local clip = tagNew("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1 - FILL_BOTTOM),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 5,
        Visible = false,
    }, icon)
    local fill = tagNew("ImageLabel", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = MIC_FILL,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 5,
    }, clip)
    return { Box = box, Icon = icon, Clip = clip, Fill = fill, Level = 0, On = false }
end

local function applyMicStaticLook(mic)
    if not (mic and mic.Icon and mic.Clip) then return end
    local mode = Config and Config.MicMode or "off"
    local isOn = (mode == "on" or mode == "talk")
    mic.On = isOn
    mic.Icon.Image = isOn and MIC_EMPTY or MIC_OFF
    mic.Clip.Visible = isOn
    if not isOn then
        mic.Level = 0
        mic.Clip.Size = UDim2.fromScale(1, 1 - FILL_BOTTOM)
    end
end

local function updateMicLoopState()
    local needLoop = Config and Config.TagsEnabled and Config.ShowMic and Config.MicMode == "talk"
    if not needLoop then
        if Connections.MicAnimLoop then
            Connections.MicAnimLoop:Disconnect()
            Connections.MicAnimLoop = nil
        end
        for _, tag in pairs(renderedTags) do
            applyMicStaticLook(tag.Mic)
        end
        return
    end
    if not Connections.MicAnimLoop then
        Connections.MicAnimLoop = RunService.RenderStepped:Connect(function(dt)
            local t = os.clock()
            for _, tag in pairs(renderedTags) do
                local mic = tag.Mic
                if mic and mic.Icon and mic.Clip and mic.Fill then
                    if not mic.On then applyMicStaticLook(mic) end
                    local syll = math.abs(math.sin(t * 9)) * (0.55 + 0.45 * math.sin(t * 2.3))
                    local pause = math.sin(t * 0.9) > -0.6 and 1 or 0
                    local target = math.clamp(syll * pause * 1.1, 0, 1)
                    local spd = target > mic.Level and 22 or 9
                    mic.Level = mic.Level + (target - mic.Level) * math.min(1, dt * spd)
                    local h = (1 - FILL_BOTTOM) + mic.Level * (FILL_BOTTOM - FILL_TOP)
                    mic.Clip.Size = UDim2.fromScale(1, h)
                    mic.Fill.Size = UDim2.fromScale(1, 1 / h)
                end
            end
        end)
    end
end

local function renderTagInstance(tag)
    local player = tag.Player
    if not (player and tag.Gui and tag.Gui.Parent) then return end

    for _, child in ipairs(tag.Badges:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local key = assignedRoles[player.UserId]
    if key == nil then
        local srvAttr = player:GetAttribute("TagRoles")
        if type(srvAttr) == "string" and srvAttr ~= "" then
            key = srvAttr:match("^[^,]+")
        end
    end

    local role = (key and key ~= "") and roleByKey[key] or nil
    if role then
        buildBadge(tag.Badges, role, 1)
    end

    local sz = (Config and tonumber(Config.TagSize)) or 0.85
    local hOff = (Config and tonumber(Config.HeightOffset)) or 1.6
    tag.Gui.Size = UDim2.fromScale(7 * sz, 2.1 * sz)
    tag.Gui.StudsOffset = Vector3.new(0, hOff + 0.55, 0)

    local cCode = assignedCountries[player.UserId]
        or (player == getLocalPlayer() and Config and Config.CountryCode)
        or player:GetAttribute("TagCountry")
        or "ID"
    tag.Flag.Text = flagEmoji(cCode)
    tag.FlagBox.Visible = (Config == nil or Config.ShowCountry ~= false) and cCode ~= ""

    local topCol = role and role.Light or Color3.new(1, 1, 1)
    tag.NameGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), topCol)

    if tag.Mic and tag.Mic.Box then
        tag.Mic.Box.Visible = (Config == nil or Config.ShowMic ~= false)
        applyMicStaticLook(tag.Mic)
    end
end

local function removeOverheadTag(player)
    local tag = renderedTags[player]
    if not tag then return end
    renderedTags[player] = nil
    if tag.Gui and tag.Gui.Parent then
        pcall(function() tag.Gui:Destroy() end)
    end
end

local function createOverheadTag(player)
    if not Config or Config.TagsEnabled == false then return end
    local lp = getLocalPlayer()
    if player == lp and Config.ShowOwnTag == false then
        removeOverheadTag(player)
        return
    end

    local char = player.Character
    local head = char and char:WaitForChild("Head", 5)
    if not head then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
    end

    local old = renderedTags[player]
    if old and old.Gui and old.Gui.Parent then
        old.Gui.Adornee = head
        renderTagInstance(old)
        return
    end

    if not tagHolder or not tagHolder.Parent then
        local pg = lp and lp:WaitForChild("PlayerGui", 5)
        if not pg then return end
        tagHolder = pg:FindFirstChild("SynceHubOverheadTags") or Instance.new("Folder")
        tagHolder.Name = "SynceHubOverheadTags"
        tagHolder.Parent = pg
    end

    local sz = (Config and tonumber(Config.TagSize)) or 0.85
    local hOff = (Config and tonumber(Config.HeightOffset)) or 1.6

    local gui = tagNew("BillboardGui", {
        Name = player.Name,
        Adornee = head,
        Size = UDim2.fromScale(7 * sz, 2.1 * sz),
        LightInfluence = 0,
        AlwaysOnTop = true,
        MaxDistance = 90,
        ResetOnSpawn = false,
        StudsOffset = Vector3.new(0, hOff + 0.55, 0),
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, tagHolder)

    local badges = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.4) }, gui)
    tagNew("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0.02, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, badges)

    local row = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.5), Position = UDim2.fromScale(0, 0.48) }, gui)
    tagNew("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0.035, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)

    local flagBox = tagNew("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.9), LayoutOrder = 1 }, row)
    tagNew("UIAspectRatioConstraint", { AspectRatio = 1.25 }, flagBox)
    local flagLabel = tagNew("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        TextScaled = true,
        Text = "🌐",
        ZIndex = 4,
    }, flagBox)

    local nameText = player.DisplayName
    local name = buildTagText(row, nameText, {
        LayoutOrder = 2,
        Size = UDim2.fromScale(math.clamp(0.06 * (utf8.len(nameText) or #nameText), 0.22, 0.62), 0.85),
    })
    local nameGrad = tagNew("UIGradient", { Rotation = 90 }, name)
    local mic = buildTagMic(row)

    local tag = {
        Player = player,
        Gui = gui,
        Badges = badges,
        Flag = flagLabel,
        FlagBox = flagBox,
        NameLabel = name,
        NameGrad = nameGrad,
        Mic = mic,
    }
    renderedTags[player] = tag
    renderTagInstance(tag)
end

local function watchPlayerForTags(player)
    if tagListeners[player] then return end
    local conns = {}
    table.insert(conns, player.CharacterAdded:Connect(function()
        task.wait(0.25)
        if Config and Config.TagsEnabled then
            createOverheadTag(player)
        end
    end))
    if player.Character and Config and Config.TagsEnabled then
        task.spawn(createOverheadTag, player)
    end
    tagListeners[player] = conns
end

function Feature.refreshAllTags()
    rebuildRoleMap()
    if not Config or Config.TagsEnabled == false then
        for p in pairs(renderedTags) do removeOverheadTag(p) end
        updateMicLoopState()
        return
    end
    local lp = getLocalPlayer()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp and Config.ShowOwnTag == false then
            removeOverheadTag(p)
        else
            if renderedTags[p] and renderedTags[p].Gui and renderedTags[p].Gui.Parent then
                renderTagInstance(renderedTags[p])
            else
                task.spawn(createOverheadTag, p)
            end
        end
    end
    updateMicLoopState()
end

function Feature.setTagsEnabled(enabled, silent)
    if Config then Config.TagsEnabled = enabled == true end
    Feature.refreshAllTags()
    if not silent then
        Feature.showNotification(enabled and "NameTags ON!" or "NameTags OFF", true)
    end
end

function Feature.setPlayerTag(targetOrName, roleKey, silent)
    local targets = type(targetOrName) == "userdata" and { targetOrName } or resolveTargets(tostring(targetOrName or "me"))
    if #targets == 0 then
        if not silent then Feature.showNotification("Player not found!", false) end
        return false
    end
    local isNone = (roleKey == "None" or roleKey == "" or roleKey == nil)

    local tagRem = getTagRemote()
    if tagRem then
        for _, p in ipairs(targets) do
            pcall(function() tagRem:InvokeServer("Set", p.UserId, isNone and "None" or roleKey) end)
        end
    end

    for _, p in ipairs(targets) do
        assignedRoles[p.UserId] = isNone and "" or roleKey
        if Config and Config.TagsEnabled then
            task.spawn(createOverheadTag, p)
        end
    end
    Feature.refreshAllTags()

    local displayTarget = #targets == 1 and targets[1].DisplayName or (#targets .. " players")
    local roleObj = roleKey and roleByKey[roleKey]
    local label = isNone and "Removed tag" or ("Applied " .. (roleObj and roleObj.Text or tostring(roleKey)))
    if not silent then
        Feature.showNotification(label .. " -> " .. displayTarget, true)
    end
    return true
end

function Feature.createCustomTag(nameText, iconInput, colorIndex, silent)
    local clean = tostring(nameText or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then
        if not silent then Feature.showNotification("Type a tag name first!", false) end
        return false, nil
    end
    clean = clean:sub(1, 14):upper()

    local id = tostring(iconInput or ""):match("(%d+)")
    local iconStr = id and ("rbxassetid://" .. id) or nil
    local cIdx = math.clamp(tonumber(colorIndex) or 3, 1, #Feature.CustomTagColors)

    local tagRem = getTagRemote()
    if tagRem then
        pcall(function() tagRem:InvokeServer("CreateTag", clean, id or "", cIdx) end)
    end

    local key = "C" .. tostring(math.random(100000, 999999))
    table.insert(customTags, { Key = key, Name = clean, Icon = iconStr, ColorIndex = cIdx })
    rebuildRoleMap()
    if not silent then
        Feature.showNotification("Custom Tag created: " .. clean, true)
    end
    return true, key
end

function Feature.deleteCustomTag(key, silent)
    for i, c in ipairs(customTags) do
        if c.Key == key then
            local name = c.Name
            table.remove(customTags, i)
            for uid, rKey in pairs(assignedRoles) do
                if rKey == key then assignedRoles[uid] = "" end
            end
            local tagRem = getTagRemote()
            if tagRem then pcall(function() tagRem:InvokeServer("DeleteTag", key) end) end
            Feature.refreshAllTags()
            if not silent then Feature.showNotification("Deleted tag: " .. name, true) end
            return true
        end
    end
    return false
end

function Feature.getCustomTags()
    return customTags
end

function Feature.setCountryCode(code, targetOrName, silent)
    local clean = tostring(code or ""):upper():gsub("[^A-Z]", ""):sub(1, 2)
    if #clean ~= 2 then
        if not silent then Feature.showNotification("Use 2-letter code (ex: ID, US, JP)", false) end
        return false
    end
    local targets = targetOrName and resolveTargets(targetOrName) or { getLocalPlayer() }
    for _, p in ipairs(targets) do
        if p then
            assignedCountries[p.UserId] = clean
            if p == getLocalPlayer() and Config then Config.CountryCode = clean end
        end
    end
    Feature.refreshAllTags()
    if not silent then Feature.showNotification("Flag set to " .. flagEmoji(clean) .. " (" .. clean .. ")", true) end
    return true
end

function Feature.setMicMode(mode, silent)
    if Config then Config.MicMode = mode end
    updateMicLoopState()
    if not silent then Feature.showNotification("Mic Bubble: " .. tostring(mode):upper(), true) end
end

-- ============================================
-- 4. HUB UTILITIES (REJOIN, INIT, RESET, CLEANUP)
-- ============================================
function Feature.rejoinServer()
    if isRejoining then return end
    isRejoining = true
    Feature.showNotification("Rejoining server...", true)
    task.spawn(function()
        task.wait(0.6)
        local lp = getLocalPlayer()
        if not lp then isRejoining = false return end
        local ok = pcall(function()
            if #Players:GetPlayers() <= 1 or game.JobId == "" then
                TeleportService:Teleport(game.PlaceId, lp)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
            end
        end)
        if not ok then
            local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId, lp) end)
            if not ok2 then
                isRejoining = false
                Feature.showNotification("Rejoin failed: " .. tostring(err2), false)
            end
        end
    end)
end

function Feature.init(config, state)
    Config = config
    State = state
    currentWalkSpeed = (config and tonumber(config.WalkSpeed)) or DEFAULT_WALKSPEED
    currentJumpPower = (config and tonumber(config.JumpPower)) or DEFAULT_JUMPPOWER
    currentFlySpeed = (config and tonumber(config.FlySpeed)) or DEFAULT_FLYSPEED
    isRejoining = false

    rebuildRoleMap()

    local lp = getLocalPlayer()
    if lp then
        assignedRoles[lp.UserId] = (config and config.DefaultSelfRole) or "Owner"
        task.spawn(function()
            local ok, code = pcall(LocalizationService.GetCountryRegionForPlayerAsync, LocalizationService, lp)
            if ok and type(code) == "string" and #code == 2 and (not Config or not Config.CountryCode or Config.CountryCode == "") then
                assignedCountries[lp.UserId] = code
                if Config then Config.CountryCode = code end
                Feature.refreshAllTags()
            end
        end)
    end

    Connections.TagPlayerAdded = Players.PlayerAdded:Connect(watchPlayerForTags)
    Connections.TagPlayerRemoving = Players.PlayerRemoving:Connect(function(p)
        removeOverheadTag(p)
        if tagListeners[p] then
            for _, c in ipairs(tagListeners[p]) do pcall(function() c:Disconnect() end) end
            tagListeners[p] = nil
        end
    end)
    for _, p in ipairs(Players:GetPlayers()) do
        watchPlayerForTags(p)
    end
    updateMicLoopState()
end

function Feature.resetAllFeatures(silent)
    Feature.setFly(false, nil, true)
    Feature.setNoClip(false, true)
    Feature.setInfiniteJump(false, true)
    Feature.setWalkSpeed(DEFAULT_WALKSPEED, true)
    Feature.setJumpPower(DEFAULT_JUMPPOWER, true)
    Feature.setFlySpeed(DEFAULT_FLYSPEED, true)
    if Config then
        Config.CoordinateText = ""
    end
    if not silent then
        Feature.showNotification("All features reset!", true)
    end
end

function Feature.cleanup()
    Feature.resetAllFeatures(true)

    for p in pairs(renderedTags) do
        removeOverheadTag(p)
        local char = p and p.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end)
        end
    end
    for _, conns in pairs(tagListeners) do
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    end
    table.clear(tagListeners)
    if tagHolder and tagHolder.Parent then
        pcall(function() tagHolder:Destroy() end)
    end
    tagHolder = nil

    for _, conn in pairs(Connections) do
        if conn and conn.Disconnect then
            pcall(function() conn:Disconnect() end)
        end
    end
    Connections = {}
    isRejoining = false
end

return Feature
