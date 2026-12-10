-- CoordinatesFeatures.lua
-- SynceHub - Coordinate Tracker Features (Break & Eggs Pickaxe GUI Edition)
-- Universal features for any game (PC & Mobile / Delta Executor compatible)

local Feature = {}

-- ============================================
-- SERVICES
-- ============================================
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local TeleportService = game:GetService("TeleportService")

-- ============================================
-- STATE & CONSTANTS
-- ============================================
local DEFAULT_WALKSPEED = 16
local SOUND_NOTIFY = "rbxassetid://6026984224"
local ICON_SUCCESS = "rbxassetid://140507950554297"
local ICON_WARNING = "rbxassetid://118025272389341"

local Config, State
local Connections = {}
local notifCounter = 0
local currentWalkSpeed = DEFAULT_WALKSPEED
local isRejoining = false

-- ============================================
-- INTERNAL HELPERS
-- ============================================
local function getLocalPlayer()
    return Players.LocalPlayer
end

local function getCharacterParts()
    local player = getLocalPlayer()
    local character = player and player.Character
    if not character then
        return nil, nil, nil
    end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return character, hrp, humanoid
end

local function playNotifySound(isSuccess)
    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = SOUND_NOTIFY
        sound.Volume = isSuccess and 0.5 or 0.4
        sound.Parent = SoundService
        sound:Play()
        Debris:AddItem(sound, 2)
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

-- Parse X, Y, Z coordinates from flexible formats:
-- "X: 10.50 | Y: 20.00 | Z: -5.25", "10.5, 20, -5.25", "Vector3.new(10, 20, 30)", etc.
local function parseCoordinates(rawText)
    if type(rawText) ~= "string" then
        return nil, "empty"
    end

    local trimmed = rawText:match("^%s*(.-)%s*$")
    if trimmed == "" or trimmed == "Coordinates:" then
        return nil, "empty"
    end

    -- Strip common constructor prefixes so digits like "3" in Vector3 aren't parsed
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
    if not State or not State.NotifQueue then
        return
    end
    for idx, item in ipairs(State.NotifQueue) do
        if item == frame then
            table.remove(State.NotifQueue, idx)
            break
        end
    end
end

-- ============================================
-- INITIALIZE
-- ============================================
function Feature.init(config, state)
    Config = config
    State = state
    currentWalkSpeed = (config and tonumber(config.WalkSpeed)) or DEFAULT_WALKSPEED
    isRejoining = false
end

-- ============================================
-- BREAK & EGGS PICKAXE NOTIFICATION SYSTEM
-- ============================================
function Feature.showNotification(message, isSuccess)
    if not State or not State.G or not State.G.Parent then
        return
    end

    playNotifySound(isSuccess)

    task.spawn(function()
        local gui = State and State.G
        if not gui or not gui.Parent then
            return
        end

        local container = gui:FindFirstChild("NotifContainer")
        if not container then
            container = Instance.new("Frame")
            container.Name = "NotifContainer"
            container.Size = UDim2.new(0, 280, 1, -20)
            container.Position = UDim2.new(1, -290, 0, 10)
            container.BackgroundTransparency = 1
            container.ZIndex = 1000
            container.Parent = gui

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 8)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.VerticalAlignment = Enum.VerticalAlignment.Top
            layout.Parent = container
        end

        notifCounter = notifCounter + 1

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 0)
        frame.Position = UDim2.new(1, 20, 0, 0)
        frame.BackgroundTransparency = 1
        frame.ClipsDescendants = false
        frame.ZIndex = 1001
        frame.LayoutOrder = notifCounter
        frame.Parent = container

        table.insert(State.NotifQueue, frame)

        -- Break & Eggs Pickaxe GUI Studs Notification Card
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
            -- Sleek Obsidian-Black with White & Red accent (matches Red/Black/White palette)
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 28)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(54, 54, 62)),
            })
        else
            -- Vivid Crimson Red for errors/warnings
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 14, 24)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 38, 50)),
            })
        end
        cardGrad.Parent = card

        local outerStroke = Instance.new("UIStroke")
        outerStroke.Name = "Outer"
        outerStroke.Color = Color3.fromRGB(10, 10, 12)
        outerStroke.Thickness = 3
        outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outerStroke.Parent = card

        local innerStroke = Instance.new("UIStroke")
        innerStroke.Name = "Inner"
        innerStroke.Color = isSuccess and Color3.fromRGB(235, 42, 54) or Color3.fromRGB(255, 220, 222)
        innerStroke.Thickness = 1.6
        innerStroke.Transparency = 0.2
        innerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        pcall(function()
            innerStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
        end)
        innerStroke.Parent = card

        -- Exact Pickaxes Tiled Studs Texture
        local studs = Instance.new("ImageLabel")
        studs.Name = "Studs"
        studs.Size = UDim2.new(1, 0, 1, 0)
        studs.Position = UDim2.new(0.5, 0, 0.5, 0)
        studs.AnchorPoint = Vector2.new(0.5, 0.5)
        studs.BackgroundTransparency = 1
        studs.Image = "rbxassetid://71341488106671"
        studs.ImageColor3 = Color3.fromRGB(255, 255, 255)
        studs.ImageTransparency = 0.78
        studs.ScaleType = Enum.ScaleType.Tile
        studs.TileSize = UDim2.new(0, 36, 0, 36)
        studs.ZIndex = 1003
        studs.Parent = card

        local studsCorner = Instance.new("UICorner")
        studsCorner.CornerRadius = UDim.new(0, 8)
        studsCorner.Parent = studs

        -- Glossy glass top reflection
        local glassTop = Instance.new("Frame")
        glassTop.Size = UDim2.new(1, -4, 0.46, 0)
        glassTop.Position = UDim2.new(0, 2, 0, 2)
        glassTop.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        glassTop.BackgroundTransparency = 0.85
        glassTop.BorderSizePixel = 0
        glassTop.ZIndex = 1003
        glassTop.Parent = card

        local glassTopCorner = Instance.new("UICorner")
        glassTopCorner.CornerRadius = UDim.new(0, 6)
        glassTopCorner.Parent = glassTop

        -- Icon pill (Red badge on black toast, Black badge on red toast)
        local badge = Instance.new("Frame")
        badge.Size = UDim2.new(0, 30, 0, 30)
        badge.Position = UDim2.new(0, 10, 0.5, -15)
        badge.BackgroundColor3 = isSuccess and Color3.fromRGB(215, 28, 40) or Color3.fromRGB(14, 14, 18)
        badge.BackgroundTransparency = isSuccess and 0.1 or 0.28
        badge.BorderSizePixel = 0
        badge.ZIndex = 1004
        badge.Parent = card

        local badgeCorner = Instance.new("UICorner")
        badgeCorner.CornerRadius = UDim.new(0, 7)
        badgeCorner.Parent = badge

        local badgeStroke = Instance.new("UIStroke")
        badgeStroke.Color = Color3.fromRGB(0, 0, 0)
        badgeStroke.Thickness = 2
        badgeStroke.Parent = badge

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0, 18, 0, 18)
        icon.Position = UDim2.new(0.5, -9, 0.5, -9)
        icon.BackgroundTransparency = 1
        icon.Image = isSuccess and ICON_SUCCESS or ICON_WARNING
        icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        icon.ZIndex = 1005
        icon.Parent = badge

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -54, 1, 0)
        label.Position = UDim2.new(0, 48, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = tostring(message)
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        local okFont = pcall(function()
            label.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
        end)
        if not okFont then
            label.Font = Enum.Font.FredokaOne
        end
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextWrapped = true
        label.ZIndex = 1005
        label.Parent = card

        local labelStroke = Instance.new("UIStroke")
        labelStroke.Color = Color3.fromRGB(15, 15, 18)
        labelStroke.Thickness = 2.5
        labelStroke.Parent = label

        TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(1, 0, 0, 50),
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()

        task.wait(2.8)
        if not frame.Parent then
            removeFromNotifQueue(frame)
            return
        end

        TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(studs, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { ImageTransparency = 1 }):Play()
        TweenService:Create(glassTop, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(badge, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(badgeStroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(label, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { TextTransparency = 1 }):Play()
        TweenService:Create(labelStroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(icon, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { ImageTransparency = 1 }):Play()
        TweenService:Create(outerStroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
        TweenService:Create(innerStroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()

        task.wait(0.28)
        if not frame.Parent then
            removeFromNotifQueue(frame)
            return
        end

        TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
            Size = UDim2.new(1, 0, 0, 0),
        }):Play()

        task.wait(0.26)
        if frame.Parent then
            frame:Destroy()
        end

        removeFromNotifQueue(frame)
    end)
end

-- ============================================
-- COORDINATE TRACKER FEATURES
-- ============================================

-- Feature 1: Get Current Position
function Feature.getPosition()
    local success, result = pcall(function()
        local character, hrp = getCharacterParts()
        if not character then
            Feature.showNotification("Character not found!", false)
            return nil
        end
        if not hrp then
            Feature.showNotification("HumanoidRootPart not found!", false)
            return nil
        end

        local pos = hrp.Position
        local coordText = string.format("X: %.2f | Y: %.2f | Z: %.2f", pos.X, pos.Y, pos.Z)
        if Config then
            Config.CoordinateText = coordText
        end
        Feature.showNotification("Position captured!", true)
        return coordText
    end)

    return success and result or nil
end

-- Feature 2: Copy Coordinates to Clipboard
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

-- Feature 3: Clear Coordinates
function Feature.clearCoordinates()
    if Config then
        Config.CoordinateText = ""
    end
    Feature.showNotification("Coordinates cleared!", true)
end

-- Feature 4: Teleport to Coordinates
function Feature.teleportToCoordinates()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err == "empty" then
        Feature.showNotification("No coordinates to teleport!", false)
        return
    elseif err == "invalid" then
        Feature.showNotification("Invalid coordinates format!", false)
        return
    end

    local success, tpErr = pcall(function()
        local character, hrp, humanoid = getCharacterParts()
        if not character then
            Feature.showNotification("Character not found!", false)
            return
        end
        if not hrp then
            Feature.showNotification("HumanoidRootPart not found!", false)
            return
        end

        -- Unseat first so teleport isn't locked to a seat/vehicle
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

    if not success then
        Feature.showNotification("Teleport failed: " .. tostring(tpErr), false)
    end
end

-- Feature 5: Copy Teleport Script
function Feature.copyTeleportScript()
    local coords, err = parseCoordinates(Config and Config.CoordinateText)
    if err == "empty" then
        Feature.showNotification("No coordinates to copy script!", false)
        return
    elseif err == "invalid" then
        Feature.showNotification("Invalid coordinates format!", false)
        return
    end

    local scriptText = string.format(
        "local player = game:GetService(\"Players\").LocalPlayer\n"
            .. "local character = player.Character or player.CharacterAdded:Wait()\n"
            .. "local root = character:WaitForChild(\"HumanoidRootPart\")\n"
            .. "root.CFrame = CFrame.new(%s, %s, %s)\n",
        tostring(coords[1]),
        tostring(coords[2]),
        tostring(coords[3])
    )

    if copyToClipboard(scriptText) then
        Feature.showNotification("Teleport script copied!", true)
    else
        Feature.showNotification("Clipboard not supported!", false)
    end
end

-- Feature 6: Rejoin Server
function Feature.rejoinServer()
    if isRejoining then
        return
    end
    isRejoining = true

    Feature.showNotification("Rejoining server...", true)

    task.spawn(function()
        task.wait(0.8)

        local player = getLocalPlayer()
        if not player then
            isRejoining = false
            return
        end

        local ok, err = pcall(function()
            if #Players:GetPlayers() <= 1 or game.JobId == "" then
                TeleportService:Teleport(game.PlaceId, player)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
            end
        end)

        if not ok then
            -- Fallback to generic place teleport if instance rejoin fails
            local fallbackOk, fallbackErr = pcall(function()
                TeleportService:Teleport(game.PlaceId, player)
            end)

            if not fallbackOk then
                isRejoining = false
                Feature.showNotification("Rejoin failed: " .. tostring(fallbackErr or err), false)
            end
        end
    end)
end

-- Feature 7: Walk Speed
function Feature.setWalkSpeed(speed, silent)
    local parsedSpeed = tonumber(speed)
    if not parsedSpeed then
        return
    end

    currentWalkSpeed = parsedSpeed
    if Config then
        Config.WalkSpeed = parsedSpeed
    end

    local function applyWalkSpeed()
        local _, _, humanoid = getCharacterParts()
        if humanoid and humanoid.WalkSpeed ~= currentWalkSpeed then
            humanoid.WalkSpeed = currentWalkSpeed
        end
    end

    pcall(applyWalkSpeed)

    -- Disconnect Heartbeat loop when back at default WalkSpeed to save CPU/battery
    if currentWalkSpeed == DEFAULT_WALKSPEED then
        if Connections.WalkSpeed then
            Connections.WalkSpeed:Disconnect()
            Connections.WalkSpeed = nil
        end
    elseif not Connections.WalkSpeed then
        Connections.WalkSpeed = RunService.Heartbeat:Connect(function()
            pcall(applyWalkSpeed)
        end)
    end

    if not silent then
        Feature.showNotification("Walk Speed set to " .. tostring(currentWalkSpeed), true)
    end
end

-- ============================================
-- RESET & CLEANUP
-- ============================================
function Feature.resetAllFeatures(silent)
    if Connections.WalkSpeed then
        Connections.WalkSpeed:Disconnect()
        Connections.WalkSpeed = nil
    end

    currentWalkSpeed = DEFAULT_WALKSPEED

    pcall(function()
        local _, _, humanoid = getCharacterParts()
        if humanoid then
            humanoid.WalkSpeed = DEFAULT_WALKSPEED
        end
    end)

    if Config then
        Config.CoordinateText = ""
        Config.WalkSpeed = DEFAULT_WALKSPEED
    end

    if not silent then
        Feature.showNotification("All features reset!", false)
    end
end

function Feature.cleanup()
    for _, conn in pairs(Connections) do
        if conn and conn.Disconnect then
            pcall(function()
                conn:Disconnect()
            end)
        end
    end
    Connections = {}
    isRejoining = false
    currentWalkSpeed = DEFAULT_WALKSPEED
end

return Feature
