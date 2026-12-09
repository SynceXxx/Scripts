-- CoordinatesTabs.lua
-- SynceHub - 3D Christmas Edition UI
-- Live 3D ViewportFrame models, custom 3D artwork loader (getcustomasset),
-- tactile 3D pushable buttons, twinkling lights, falling snow & Delta mobile support

local TabContent = {}

-- ============================================
-- SERVICES
-- ============================================
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

-- ============================================
-- CONSTANTS & ASSETS
-- ============================================
local SOUNDS = {
    Click = "rbxassetid://6895079853",
    Minimize = "rbxassetid://6895079853",
    Success = "rbxassetid://6026984224",
    Error = "rbxassetid://6026984224",
}

local ICONS = {
    Shadow = "rbxassetid://5554236805",
    DialogClose = "rbxassetid://101745201658882",
    GetPosition = "rbxassetid://131354680051916",
    Teleport = "rbxassetid://97702274768362",
    CopyCoords = "rbxassetid://122433689534467",
    CopyScript = "rbxassetid://116940961775460",
    Clear = "rbxassetid://119532706729140",
    Rejoin = "rbxassetid://106554243135514",
    Keybind = "rbxassetid://105330233440321",
    Destroy = "rbxassetid://137032142339509",
    MobileHide = "rbxassetid://114167695335193",
    MobileShow = "rbxassetid://99334701468696",
}

-- Custom 3D Christmas artwork URLs (auto-cached in Delta's workspace/SynceHub/)
-- Works automatically once uploaded to GitHub assets/ or copied to Delta workspace/SynceHub/
local CUSTOM_ART = {
    Header = {
        File = "christmas_header.jpg",
        Url = "https://raw.githubusercontent.com/SynceXxx/Scripts/refs/heads/main/assets/christmas_header.jpg",
    },
    Background = {
        File = "christmas_bg.jpg",
        Url = "https://raw.githubusercontent.com/SynceXxx/Scripts/refs/heads/main/assets/christmas_bg.jpg",
    },
    Badge = {
        File = "christmas_badge.jpg",
        Url = "https://raw.githubusercontent.com/SynceXxx/Scripts/refs/heads/main/assets/christmas_badge.jpg",
    },
}

-- 3D Christmas Color Palette
local THEME = {
    WindowBase = Color3.fromRGB(10, 14, 22),
    WindowTop = Color3.fromRGB(18, 30, 42),
    WindowBottom = Color3.fromRGB(14, 26, 28),
    HeaderTop = Color3.fromRGB(178, 28, 44),
    HeaderBottom = Color3.fromRGB(92, 14, 26),

    Gold = Color3.fromRGB(255, 214, 110),
    GoldBright = Color3.fromRGB(255, 238, 175),
    GoldDark = Color3.fromRGB(175, 128, 38),
    Snow = Color3.fromRGB(242, 248, 255),
    Ice = Color3.fromRGB(175, 220, 255),

    Text = Color3.fromRGB(255, 252, 245),
    TextSub = Color3.fromRGB(220, 228, 240),
    InputWell = Color3.fromRGB(12, 20, 28),
    InputWellStroke = Color3.fromRGB(92, 138, 168),

    Variants = {
        pine = {
            Base = Color3.fromRGB(11, 52, 34),
            Top = Color3.fromRGB(36, 132, 84),
            Bottom = Color3.fromRGB(18, 78, 50),
            HoverTop = Color3.fromRGB(46, 152, 98),
            HoverBottom = Color3.fromRGB(24, 96, 62),
            Stroke = Color3.fromRGB(120, 215, 165),
            Badge = Color3.fromRGB(255, 215, 115),
            Icon = Color3.fromRGB(255, 242, 195),
        },
        frost = {
            Base = Color3.fromRGB(13, 28, 46),
            Top = Color3.fromRGB(36, 68, 98),
            Bottom = Color3.fromRGB(20, 42, 66),
            HoverTop = Color3.fromRGB(48, 86, 122),
            HoverBottom = Color3.fromRGB(28, 56, 86),
            Stroke = Color3.fromRGB(140, 195, 238),
            Badge = Color3.fromRGB(175, 225, 255),
            Icon = Color3.fromRGB(235, 248, 255),
        },
        crimson = {
            Base = Color3.fromRGB(86, 14, 24),
            Top = Color3.fromRGB(198, 42, 58),
            Bottom = Color3.fromRGB(128, 20, 34),
            HoverTop = Color3.fromRGB(222, 54, 72),
            HoverBottom = Color3.fromRGB(150, 28, 44),
            Stroke = Color3.fromRGB(255, 200, 120),
            Badge = Color3.fromRGB(255, 215, 115),
            Icon = Color3.fromRGB(255, 244, 200),
        },
        gold = {
            Base = Color3.fromRGB(128, 86, 18),
            Top = Color3.fromRGB(238, 186, 68),
            Bottom = Color3.fromRGB(184, 130, 32),
            HoverTop = Color3.fromRGB(250, 202, 88),
            HoverBottom = Color3.fromRGB(204, 148, 44),
            Stroke = Color3.fromRGB(255, 242, 185),
            Badge = Color3.fromRGB(255, 255, 255),
            Icon = Color3.fromRGB(255, 250, 230),
        },
    },
}

-- ============================================
-- HELPERS
-- ============================================
local function playSound(soundId, volume)
    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Volume = volume or 0.5
        sound.Parent = SoundService
        sound:Play()
        Debris:AddItem(sound, 2)
    end)
end

local function getViewportSize()
    local camera = workspace.CurrentCamera or workspace:WaitForChild("CurrentCamera", 5)
    return camera and camera.ViewportSize or Vector2.new(800, 600)
end

-- Parent ScreenGui safely (prefers gethui on Delta Executor)
local function parentGui(gui, localPlayer)
    if type(gethui) == "function" then
        local ok = pcall(function()
            local hui = gethui()
            if hui then
                gui.Parent = hui
            end
        end)
        if ok and gui.Parent then
            return
        end
    end

    pcall(function()
        gui.Parent = game:GetService("CoreGui")
    end)

    if not gui.Parent and localPlayer then
        gui.Parent = localPlayer:WaitForChild("PlayerGui")
    end
end

local function isPointerInput(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

-- Check PNG or JPEG magic bytes so 404 HTML/text is never cached as an image
local function isValidImageData(data)
    if type(data) ~= "string" or #data < 128 then
        return false
    end
    local isPng = data:sub(1, 4) == "\137PNG"
    local isJpg = data:sub(1, 3) == "\255\216\255"
    return isPng or isJpg
end

-- Loads local or GitHub-hosted 3D Christmas artwork via Delta's getcustomasset
local function loadCustomAssetAsync(assetInfo, onLoaded)
    local getAssetFn = getcustomasset or getsynasset
    if type(getAssetFn) ~= "function" then
        return
    end

    task.spawn(function()
        local folder = "SynceHub"
        local filePath = folder .. "/" .. assetInfo.File

        local ok, assetId = pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" then
                if not isfolder(folder) then
                    makefolder(folder)
                end
            end

            local hasFile = type(isfile) == "function" and isfile(filePath)
            if not hasFile and assetInfo.Url and type(writefile) == "function" then
                local data = game:HttpGet(assetInfo.Url, true)
                if isValidImageData(data) then
                    writefile(filePath, data)
                    hasFile = true
                end
            end

            if hasFile then
                return getAssetFn(filePath)
            end
            return nil
        end)

        if ok and type(assetId) == "string" and assetId ~= "" and onLoaded then
            onLoaded(assetId)
        end
    end)
end

-- ============================================
-- LIVE 3D VIEWPORTFRAME BUILDERS (REAL 3D MODELS)
-- ============================================
local function make3DPart(parent, shape, size, cframe, color, material)
    local part = Instance.new("Part")
    part.Shape = shape or Enum.PartType.Block
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = false
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

-- Real 3D Spinning Christmas Tree with Neon Star & Glowing Ornaments
local function create3DChristmasTreeViewport(parent, sizeUDim, positionUDim, zIndex)
    local vp = Instance.new("ViewportFrame")
    vp.Name = "Tree3DViewport"
    vp.Size = sizeUDim
    vp.Position = positionUDim
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(220, 232, 250)
    vp.LightColor = Color3.fromRGB(255, 244, 214)
    vp.LightDirection = Vector3.new(-1, -1.2, -1)
    vp.ZIndex = zIndex or 12
    vp.Parent = parent

    local world = Instance.new("WorldModel")
    world.Parent = vp

    local rotCyl = CFrame.Angles(0, 0, math.rad(90))

    -- Snowy base mound
    make3DPart(world, Enum.PartType.Cylinder, Vector3.new(0.32, 3.1, 3.1), CFrame.new(0, -1.52, 0) * rotCyl, Color3.fromRGB(235, 245, 255), Enum.Material.SmoothPlastic)

    -- Tree trunk
    make3DPart(world, Enum.PartType.Cylinder, Vector3.new(0.75, 0.68, 0.68), CFrame.new(0, -1.12, 0) * rotCyl, Color3.fromRGB(115, 68, 36), Enum.Material.SmoothPlastic)

    -- Tapered 3D foliage tiers + snow frost highlights
    local tiers = {
        { y = -0.68, h = 0.56, d = 2.65, c = Color3.fromRGB(18, 108, 56) },
        { y = -0.39, h = 0.11, d = 2.38, c = Color3.fromRGB(232, 244, 255) },
        { y = -0.10, h = 0.54, d = 2.15, c = Color3.fromRGB(24, 132, 68) },
        { y = 0.18, h = 0.10, d = 1.88, c = Color3.fromRGB(232, 244, 255) },
        { y = 0.46, h = 0.50, d = 1.60, c = Color3.fromRGB(32, 154, 78) },
        { y = 0.72, h = 0.09, d = 1.32, c = Color3.fromRGB(235, 246, 255) },
        { y = 0.96, h = 0.44, d = 1.02, c = Color3.fromRGB(40, 170, 88) },
        { y = 1.24, h = 0.34, d = 0.56, c = Color3.fromRGB(46, 182, 96) },
    }
    for _, tier in ipairs(tiers) do
        make3DPart(
            world,
            Enum.PartType.Cylinder,
            Vector3.new(tier.h, tier.d, tier.d),
            CFrame.new(0, tier.y, 0) * rotCyl,
            tier.c,
            Enum.Material.SmoothPlastic
        )
    end

    -- Glowing 3D Golden Star on top (two crossed 45-deg diamonds)
    local starColor = Color3.fromRGB(255, 220, 80)
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.56, 0.56, 0.22), CFrame.new(0, 1.68, 0) * CFrame.Angles(0, 0, math.rad(45)), starColor, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.56, 0.56, 0.22), CFrame.new(0, 1.68, 0) * CFrame.Angles(0, math.rad(90), math.rad(45)), starColor, Enum.Material.Neon)

    -- Glowing 3D Ornaments around the foliage
    local ornamentColors = {
        Color3.fromRGB(255, 58, 72),
        Color3.fromRGB(255, 214, 72),
        Color3.fromRGB(98, 224, 255),
    }
    local ornamentRings = {
        { y = -0.62, r = 1.28, count = 6, offset = 0 },
        { y = -0.05, r = 1.04, count = 5, offset = 0.5 },
        { y = 0.50, r = 0.76, count = 4, offset = 1.1 },
    }
    local colorIdx = 0
    for _, ring in ipairs(ornamentRings) do
        for k = 1, ring.count do
            colorIdx = (colorIdx % #ornamentColors) + 1
            local angle = (k / ring.count) * math.pi * 2 + ring.offset
            local ox = math.cos(angle) * ring.r
            local oz = math.sin(angle) * ring.r
            make3DPart(
                world,
                Enum.PartType.Ball,
                Vector3.new(0.28, 0.28, 0.28),
                CFrame.new(ox, ring.y, oz),
                ornamentColors[colorIdx],
                Enum.Material.Neon
            )
        end
    end

    local camera = Instance.new("Camera")
    camera.FieldOfView = 42
    camera.CFrame = CFrame.lookAt(Vector3.new(0, 1.25, 5.2), Vector3.new(0, 0.15, 0))
    camera.Parent = vp
    vp.CurrentCamera = camera

    return vp, camera
end

-- Real 3D Spinning Christmas Gift Box (for Close Confirmation Dialog fallback)
local function create3DGiftBoxViewport(parent, sizeUDim, positionUDim, zIndex)
    local vp = Instance.new("ViewportFrame")
    vp.Name = "Gift3DViewport"
    vp.Size = sizeUDim
    vp.Position = positionUDim
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(235, 232, 240)
    vp.LightColor = Color3.fromRGB(255, 242, 210)
    vp.LightDirection = Vector3.new(-1, -1.2, -1)
    vp.ZIndex = zIndex or 2002
    vp.Parent = parent

    local world = Instance.new("WorldModel")
    world.Parent = vp

    local redBox = Color3.fromRGB(212, 34, 52)
    local redLid = Color3.fromRGB(234, 48, 66)
    local goldRibbon = Color3.fromRGB(255, 212, 82)

    -- Box body & lid
    make3DPart(world, Enum.PartType.Block, Vector3.new(2.0, 1.65, 2.0), CFrame.new(0, -0.15, 0), redBox)
    make3DPart(world, Enum.PartType.Block, Vector3.new(2.22, 0.42, 2.22), CFrame.new(0, 0.82, 0), redLid)

    -- Crossed golden ribbons
    make3DPart(world, Enum.PartType.Block, Vector3.new(2.30, 0.46, 0.42), CFrame.new(0, 0.82, 0), goldRibbon, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.42, 0.46, 2.30), CFrame.new(0, 0.82, 0), goldRibbon, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Block, Vector3.new(2.08, 1.68, 0.40), CFrame.new(0, -0.15, 0), goldRibbon, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.40, 1.68, 2.08), CFrame.new(0, -0.15, 0), goldRibbon, Enum.Material.Neon)

    -- 3D Golden Bow on top
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.82, 0.42, 0.34), CFrame.new(-0.42, 1.24, 0) * CFrame.Angles(0, 0, math.rad(25)), goldRibbon, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Block, Vector3.new(0.82, 0.42, 0.34), CFrame.new(0.42, 1.24, 0) * CFrame.Angles(0, 0, math.rad(-25)), goldRibbon, Enum.Material.Neon)
    make3DPart(world, Enum.PartType.Ball, Vector3.new(0.42, 0.42, 0.42), CFrame.new(0, 1.18, 0), Color3.fromRGB(255, 232, 130), Enum.Material.Neon)

    local camera = Instance.new("Camera")
    camera.FieldOfView = 42
    camera.CFrame = CFrame.lookAt(Vector3.new(3.2, 2.0, 3.2), Vector3.new(0, 0.2, 0))
    camera.Parent = vp
    vp.CurrentCamera = camera

    return vp, camera
end

-- ============================================
-- UI CREATION
-- ============================================
function TabContent.createUI(Config, State, version, isMobile, Feature, getKeyName, gameName)
    local LocalPlayer = Players.LocalPlayer

    if State.G then
        pcall(function()
            State.G:Destroy()
        end)
        State.G = nil
    end

    -- Track all UI connections in State.Co so cleanup disconnects everything cleanly
    local connIndex = 0
    local function trackConnection(keyOrConn, maybeConn)
        local key, conn
        if maybeConn ~= nil then
            key = keyOrConn
            conn = maybeConn
        else
            connIndex = connIndex + 1
            key = "UI_" .. tostring(connIndex)
            conn = keyOrConn
        end

        if State.Co[key] and State.Co[key].Disconnect then
            pcall(function()
                State.Co[key]:Disconnect()
            end)
        end
        State.Co[key] = conn
        return conn
    end

    -- Unified destroy handler (resets WalkSpeed and cleans all connections)
    local function destroyHub()
        if type(State.Cleanup) == "function" then
            State.Cleanup(true)
            return
        end

        State.U = true
        _G.SynceHubCoordinateLoaded = nil

        if Feature and type(Feature.resetAllFeatures) == "function" then
            pcall(Feature.resetAllFeatures, true)
        end
        if Feature and type(Feature.cleanup) == "function" then
            pcall(Feature.cleanup)
        end
        for _, conn in pairs(State.Co) do
            if conn and conn.Disconnect then
                pcall(function()
                    conn:Disconnect()
                end)
            end
        end
        State.Co = {}

        if State.Mb then
            pcall(function() State.Mb:Destroy() end)
            State.Mb = nil
        end
        if State.G then
            pcall(function() State.G:Destroy() end)
            State.G = nil
        end
    end

    -- Responsive sizing (works on landscape & portrait Android screens)
    local viewport = getViewportSize()
    local windowWidth = isMobile and math.max(268, math.min(324, viewport.X - 24)) or 336
    local windowHeight = isMobile and math.max(240, math.min(490, viewport.Y - 64)) or 484
    local headerHeight = 82
    local buttonHeight = isMobile and 48 or 46
    local pad = 12
    local fontSize = isMobile and 14 or 13

    -- ScreenGui root
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHub"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999

    -- Outer Main frame (holds 3D drop pedestal + rounded inner shell)
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
    mainFrame.Position = UDim2.new(1, 24, 0.5, -windowHeight / 2)
    mainFrame.BackgroundTransparency = 1
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    -- Soft ambient drop shadow
    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Size = UDim2.new(1, 34, 1, 34)
    mainShadow.Position = UDim2.new(0, -17, 0, -13)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Image = ICONS.Shadow
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.25
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(23, 23, 277, 277)
    mainShadow.ZIndex = 0
    mainShadow.Parent = mainFrame

    -- 3D Extruded Bottom Pedestal (gives thick physical 3D window depth)
    local windowBase3D = Instance.new("Frame")
    windowBase3D.Name = "WindowBase3D"
    windowBase3D.Size = UDim2.new(1, 0, 1, -6)
    windowBase3D.Position = UDim2.new(0, 0, 0, 6)
    windowBase3D.BackgroundColor3 = Color3.fromRGB(110, 72, 22)
    windowBase3D.BorderSizePixel = 0
    windowBase3D.ZIndex = 1
    windowBase3D.Parent = mainFrame

    local base3DCorner = Instance.new("UICorner")
    base3DCorner.CornerRadius = UDim.new(0, 18)
    base3DCorner.Parent = windowBase3D

    -- Inner Window Shell
    local windowShell = Instance.new("Frame")
    windowShell.Name = "Shell"
    windowShell.Size = UDim2.new(1, 0, 1, -6)
    windowShell.Position = UDim2.new(0, 0, 0, 0)
    windowShell.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    windowShell.BorderSizePixel = 0
    windowShell.ClipsDescendants = true
    windowShell.ZIndex = 2
    windowShell.Parent = mainFrame

    local shellCorner = Instance.new("UICorner")
    shellCorner.CornerRadius = UDim.new(0, 18)
    shellCorner.Parent = windowShell

    local shellGradient = Instance.new("UIGradient")
    shellGradient.Rotation = 135
    shellGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.WindowTop),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(15, 28, 36)),
        ColorSequenceKeypoint.new(1, THEME.WindowBottom),
    })
    shellGradient.Parent = windowShell

    -- Metallic Gold-Frost 3D Border Trim
    local shellStroke = Instance.new("UIStroke")
    shellStroke.Color = Color3.fromRGB(255, 255, 255)
    shellStroke.Thickness = 2
    shellStroke.Transparency = 0.12
    shellStroke.Parent = windowShell

    local shellStrokeGrad = Instance.new("UIGradient")
    shellStrokeGrad.Rotation = 45
    shellStrokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.GoldBright),
        ColorSequenceKeypoint.new(0.45, THEME.Gold),
        ColorSequenceKeypoint.new(0.75, THEME.Ice),
        ColorSequenceKeypoint.new(1, THEME.Gold),
    })
    shellStrokeGrad.Parent = shellStroke

    -- Custom 3D Christmas Backdrop Image (auto-loaded if available)
    local panelBgImage = Instance.new("ImageLabel")
    panelBgImage.Name = "ChristmasBackdrop"
    panelBgImage.Size = UDim2.new(1, 0, 1, 0)
    panelBgImage.BackgroundTransparency = 1
    panelBgImage.Image = ""
    panelBgImage.ImageTransparency = 0.26
    panelBgImage.ScaleType = Enum.ScaleType.Crop
    panelBgImage.ZIndex = 2
    panelBgImage.Parent = windowShell

    -- Animated Falling Snowflakes Container (behind buttons, above backdrop)
    local snowLayer = Instance.new("Frame")
    snowLayer.Name = "SnowLayer"
    snowLayer.Size = UDim2.new(1, 0, 1, -headerHeight)
    snowLayer.Position = UDim2.new(0, 0, 0, headerHeight)
    snowLayer.BackgroundTransparency = 1
    snowLayer.ClipsDescendants = true
    snowLayer.ZIndex = 3
    snowLayer.Parent = windowShell

    local snowflakes = {}
    for idx = 1, 14 do
        local sizePx = (idx % 3 == 0) and 5 or ((idx % 2 == 0) and 4 or 3)
        local flake = Instance.new("Frame")
        flake.Size = UDim2.new(0, sizePx, 0, sizePx)
        flake.BackgroundColor3 = (idx % 4 == 0) and THEME.GoldBright or THEME.Snow
        flake.BackgroundTransparency = 0.35 + (idx % 4) * 0.12
        flake.BorderSizePixel = 0
        flake.ZIndex = 3
        flake.Parent = snowLayer

        local flakeCorner = Instance.new("UICorner")
        flakeCorner.CornerRadius = UDim.new(1, 0)
        flakeCorner.Parent = flake

        local xBase = ((idx * 73) % 94 + 3) / 100
        local yPos = ((idx * 41) % 100) / 100
        flake.Position = UDim2.new(xBase, 0, yPos, 0)

        table.insert(snowflakes, {
            frame = flake,
            xBase = xBase,
            y = yPos,
            speed = 0.08 + (idx % 5) * 0.025,
            swayAmp = 0.02 + (idx % 3) * 0.012,
            phase = idx * 0.9,
        })
    end

    -- ============================================
    -- 3D CHRISTMAS HERO HEADER
    -- ============================================
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, headerHeight)
    header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    header.BorderSizePixel = 0
    header.ClipsDescendants = true
    header.Active = true
    header.ZIndex = 10
    header.Parent = windowShell

    local headerGrad = Instance.new("UIGradient")
    headerGrad.Rotation = 90
    headerGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.HeaderTop),
        ColorSequenceKeypoint.new(0.65, Color3.fromRGB(128, 18, 34)),
        ColorSequenceKeypoint.new(1, THEME.HeaderBottom),
    })
    headerGrad.Parent = header

    -- Custom 3D Christmas Banner Image (auto-loaded via getcustomasset)
    local headerArt = Instance.new("ImageLabel")
    headerArt.Name = "ChristmasHeaderArt"
    headerArt.Size = UDim2.new(1, 0, 1, 0)
    headerArt.BackgroundTransparency = 1
    headerArt.Image = ""
    headerArt.ImageTransparency = 0.12
    headerArt.ScaleType = Enum.ScaleType.Crop
    headerArt.ZIndex = 10
    headerArt.Parent = header

    -- Left readability scrim so title always stands out sharply over artwork
    local headerScrim = Instance.new("Frame")
    headerScrim.Size = UDim2.new(1, 0, 1, 0)
    headerScrim.BackgroundColor3 = Color3.fromRGB(18, 8, 16)
    headerScrim.BackgroundTransparency = 0
    headerScrim.BorderSizePixel = 0
    headerScrim.ZIndex = 11
    headerScrim.Parent = header

    local scrimGrad = Instance.new("UIGradient")
    scrimGrad.Rotation = 0
    scrimGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(0.55, 0.58),
        NumberSequenceKeypoint.new(1, 0.82),
    })
    scrimGrad.Parent = headerScrim

    -- Glossy top reflection arc
    local headerGloss = Instance.new("Frame")
    headerGloss.Size = UDim2.new(1, -12, 0, 22)
    headerGloss.Position = UDim2.new(0, 6, 0, 3)
    headerGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    headerGloss.BackgroundTransparency = 0.88
    headerGloss.BorderSizePixel = 0
    headerGloss.ZIndex = 11
    headerGloss.Parent = header

    local headerGlossCorner = Instance.new("UICorner")
    headerGlossCorner.CornerRadius = UDim.new(0, 12)
    headerGlossCorner.Parent = headerGloss

    -- 3D Snow Drift Caps draped across top edge of header
    local snowDrifts = {
        { x = -0.02, w = 0.24, h = 14 },
        { x = 0.18, w = 0.20, h = 11 },
        { x = 0.34, w = 0.22, h = 13 },
        { x = 0.53, w = 0.24, h = 10 },
        { x = 0.74, w = 0.29, h = 15 },
    }
    for _, drift in ipairs(snowDrifts) do
        local moundShadow = Instance.new("Frame")
        moundShadow.Size = UDim2.new(drift.w, 0, 0, drift.h + 2)
        moundShadow.Position = UDim2.new(drift.x, 0, 0, -6)
        moundShadow.BackgroundColor3 = THEME.Ice
        moundShadow.BackgroundTransparency = 0.45
        moundShadow.BorderSizePixel = 0
        moundShadow.ZIndex = 12
        moundShadow.Parent = header

        local msCorner = Instance.new("UICorner")
        msCorner.CornerRadius = UDim.new(1, 0)
        msCorner.Parent = moundShadow

        local mound = Instance.new("Frame")
        mound.Size = UDim2.new(drift.w, 0, 0, drift.h)
        mound.Position = UDim2.new(drift.x, 0, 0, -7)
        mound.BackgroundColor3 = THEME.Snow
        mound.BackgroundTransparency = 0.08
        mound.BorderSizePixel = 0
        mound.ZIndex = 13
        mound.Parent = header

        local mCorner = Instance.new("UICorner")
        mCorner.CornerRadius = UDim.new(1, 0)
        mCorner.Parent = mound
    end

    -- LIVE 3D Snow-Globe Emblem with Real Spinning 3D Christmas Tree
    local globeBase = Instance.new("Frame")
    globeBase.Name = "SnowGlobeBase"
    globeBase.Size = UDim2.new(0, 52, 0, 52)
    globeBase.Position = UDim2.new(0, pad, 0, 16)
    globeBase.BackgroundColor3 = Color3.fromRGB(115, 78, 20)
    globeBase.BorderSizePixel = 0
    globeBase.ZIndex = 13
    globeBase.Parent = header

    local globeBaseCorner = Instance.new("UICorner")
    globeBaseCorner.CornerRadius = UDim.new(1, 0)
    globeBaseCorner.Parent = globeBase

    local globe = Instance.new("Frame")
    globe.Name = "SnowGlobe"
    globe.Size = UDim2.new(0, 52, 0, 52)
    globe.Position = UDim2.new(0, pad, 0, 13)
    globe.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    globe.BorderSizePixel = 0
    globe.ClipsDescendants = true
    globe.ZIndex = 14
    globe.Parent = header

    local globeCorner = Instance.new("UICorner")
    globeCorner.CornerRadius = UDim.new(1, 0)
    globeCorner.Parent = globe

    local globeGrad = Instance.new("UIGradient")
    globeGrad.Rotation = 135
    globeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 68, 108)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 24, 42)),
    })
    globeGrad.Parent = globe

    local globeStroke = Instance.new("UIStroke")
    globeStroke.Color = THEME.Gold
    globeStroke.Thickness = 2
    globeStroke.Parent = globe

    local _, treeCamera = create3DChristmasTreeViewport(
        globe,
        UDim2.new(1, 4, 1, 4),
        UDim2.new(0, -2, 0, -2),
        15
    )

    -- Glossy glass shine on Snow-Globe
    local globeShine = Instance.new("Frame")
    globeShine.Size = UDim2.new(0, 20, 0, 10)
    globeShine.Position = UDim2.new(0, 8, 0, 6)
    globeShine.Rotation = -22
    globeShine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    globeShine.BackgroundTransparency = 0.74
    globeShine.BorderSizePixel = 0
    globeShine.ZIndex = 16
    globeShine.Parent = globe

    local globeShineCorner = Instance.new("UICorner")
    globeShineCorner.CornerRadius = UDim.new(1, 0)
    globeShineCorner.Parent = globeShine

    -- 3D Embossed Title & Festive Subtitle
    local titleX = pad + 62
    local titleShadow = Instance.new("TextLabel")
    titleShadow.Size = UDim2.new(1, -(titleX + 84), 0, 24)
    titleShadow.Position = UDim2.new(0, titleX + 1, 0, 17)
    titleShadow.BackgroundTransparency = 1
    titleShadow.Text = "SynceHub"
    titleShadow.TextColor3 = Color3.fromRGB(20, 6, 10)
    titleShadow.TextTransparency = 0.35
    titleShadow.Font = Enum.Font.GothamBlack
    titleShadow.TextSize = 19
    titleShadow.TextXAlignment = Enum.TextXAlignment.Left
    titleShadow.ZIndex = 14
    titleShadow.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -(titleX + 84), 0, 24)
    titleLabel.Position = UDim2.new(0, titleX, 0, 15)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "SynceHub"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.Font = Enum.Font.GothamBlack
    titleLabel.TextSize = 19
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 15
    titleLabel.Parent = header

    local titleGrad = Instance.new("UIGradient")
    titleGrad.Rotation = 90
    titleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, THEME.GoldBright),
    })
    titleGrad.Parent = titleLabel

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -(titleX + 84), 0, 15)
    subtitleLabel.Position = UDim2.new(0, titleX, 0, 39)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = "❄ " .. (gameName or "Coordinate Tracker")
    subtitleLabel.TextColor3 = THEME.GoldBright
    subtitleLabel.Font = Enum.Font.GothamBold
    subtitleLabel.TextSize = 11
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.ZIndex = 15
    subtitleLabel.Parent = header

    -- Version Pill Badge
    local verPill = Instance.new("TextLabel")
    verPill.Size = UDim2.new(0, 96, 0, 15)
    verPill.Position = UDim2.new(0, titleX, 0, 56)
    verPill.BackgroundColor3 = Color3.fromRGB(16, 46, 36)
    verPill.BackgroundTransparency = 0.25
    verPill.Text = "CHRISTMAS " .. tostring(version or "")
    verPill.TextColor3 = THEME.Snow
    verPill.Font = Enum.Font.GothamBold
    verPill.TextSize = 9
    verPill.ZIndex = 15
    verPill.Parent = header

    local verPillCorner = Instance.new("UICorner")
    verPillCorner.CornerRadius = UDim.new(1, 0)
    verPillCorner.Parent = verPill

    local verPillStroke = Instance.new("UIStroke")
    verPillStroke.Color = THEME.Gold
    verPillStroke.Thickness = 1
    verPillStroke.Transparency = 0.4
    verPillStroke.Parent = verPill

    -- Helper for 3D Pushable Header Buttons (− and ×)
    local function create3DHeaderButton(name, text, posX, variantKey, textSize)
        local style = THEME.Variants[variantKey]

        local holder = Instance.new("TextButton")
        holder.Name = name
        holder.Size = UDim2.new(0, 34, 0, 36)
        holder.Position = UDim2.new(1, posX, 0, 18)
        holder.BackgroundTransparency = 1
        holder.Text = ""
        holder.AutoButtonColor = false
        holder.ZIndex = 16
        holder.Parent = header

        local base = Instance.new("Frame")
        base.Size = UDim2.new(1, 0, 0, 32)
        base.Position = UDim2.new(0, 0, 0, 4)
        base.BackgroundColor3 = style.Base
        base.BorderSizePixel = 0
        base.ZIndex = 16
        base.Parent = holder

        local baseCorner = Instance.new("UICorner")
        baseCorner.CornerRadius = UDim.new(0, 10)
        baseCorner.Parent = base

        local cap = Instance.new("Frame")
        cap.Size = UDim2.new(1, 0, 0, 32)
        cap.Position = UDim2.new(0, 0, 0, 0)
        cap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cap.BorderSizePixel = 0
        cap.ClipsDescendants = true
        cap.ZIndex = 17
        cap.Parent = holder

        local capCorner = Instance.new("UICorner")
        capCorner.CornerRadius = UDim.new(0, 10)
        capCorner.Parent = cap

        local capGrad = Instance.new("UIGradient")
        capGrad.Rotation = 90
        capGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Top),
            ColorSequenceKeypoint.new(1, style.Bottom),
        })
        capGrad.Parent = cap

        local capStroke = Instance.new("UIStroke")
        capStroke.Color = style.Stroke
        capStroke.Thickness = 1.2
        capStroke.Transparency = 0.25
        capStroke.Parent = cap

        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -6, 0, 10)
        gloss.Position = UDim2.new(0, 3, 0, 2)
        gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gloss.BackgroundTransparency = 0.78
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 18
        gloss.Parent = cap

        local glossCorner = Instance.new("UICorner")
        glossCorner.CornerRadius = UDim.new(0, 6)
        glossCorner.Parent = gloss

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = THEME.Text
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = textSize
        lbl.ZIndex = 19
        lbl.Parent = cap

        holder.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(cap, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
                    Position = UDim2.new(0, 0, 0, 3),
                }):Play()
            end
        end)

        holder.InputEnded:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(cap, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 0, 0, 0),
                }):Play()
            end
        end)

        holder.MouseEnter:Connect(function()
            capGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.HoverTop),
                ColorSequenceKeypoint.new(1, style.HoverBottom),
            })
        end)

        holder.MouseLeave:Connect(function()
            capGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Top),
                ColorSequenceKeypoint.new(1, style.Bottom),
            })
            TweenService:Create(cap, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
                Position = UDim2.new(0, 0, 0, 0),
            }):Play()
        end)

        return holder, lbl
    end

    local closeBtn = create3DHeaderButton("CloseButton", "×", -pad - 34, "crimson", 20)
    local minimizeBtn, minimizeLbl = create3DHeaderButton("MinimizeButton", "−", -pad - 74, "pine", 18)

    -- Animated Glowing Christmas String Lights along bottom of header
    local fairyBulbs = {}
    local bulbColors = {
        Color3.fromRGB(255, 72, 86),
        Color3.fromRGB(255, 222, 92),
        Color3.fromRGB(68, 232, 138),
        Color3.fromRGB(108, 224, 255),
    }

    local wire = Instance.new("Frame")
    wire.Size = UDim2.new(1, 0, 0, 2)
    wire.Position = UDim2.new(0, 0, 1, -8)
    wire.BackgroundColor3 = Color3.fromRGB(22, 46, 30)
    wire.BorderSizePixel = 0
    wire.ZIndex = 16
    wire.Parent = header

    local bulbCount = 10
    for b = 1, bulbCount do
        local bx = (b - 0.5) / bulbCount
        local bulbColor = bulbColors[((b - 1) % #bulbColors) + 1]

        local halo = Instance.new("Frame")
        halo.Size = UDim2.new(0, 16, 0, 16)
        halo.Position = UDim2.new(bx, -8, 1, -15)
        halo.BackgroundColor3 = bulbColor
        halo.BackgroundTransparency = 0.65
        halo.BorderSizePixel = 0
        halo.ZIndex = 16
        halo.Parent = header

        local haloCorner = Instance.new("UICorner")
        haloCorner.CornerRadius = UDim.new(1, 0)
        haloCorner.Parent = halo

        local bulb = Instance.new("Frame")
        bulb.Size = UDim2.new(0, 7, 0, 7)
        bulb.Position = UDim2.new(bx, -3.5, 1, -10.5)
        bulb.BackgroundColor3 = bulbColor
        bulb.BorderSizePixel = 0
        bulb.ZIndex = 17
        bulb.Parent = header

        local bulbCorner = Instance.new("UICorner")
        bulbCorner.CornerRadius = UDim.new(1, 0)
        bulbCorner.Parent = bulb

        table.insert(fairyBulbs, { halo = halo, bulb = bulb, phase = b * 0.85 })
    end

    -- Candy-Cane Striped Festive Divider Strip
    local dividerStrip = Instance.new("Frame")
    dividerStrip.Name = "CandyDivider"
    dividerStrip.Size = UDim2.new(1, 0, 0, 4)
    dividerStrip.Position = UDim2.new(0, 0, 0, headerHeight)
    dividerStrip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dividerStrip.BorderSizePixel = 0
    dividerStrip.ZIndex = 15
    dividerStrip.Parent = windowShell

    local candyGrad = Instance.new("UIGradient")
    candyGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(220, 38, 56)),
        ColorSequenceKeypoint.new(0.14, Color3.fromRGB(248, 250, 255)),
        ColorSequenceKeypoint.new(0.28, Color3.fromRGB(220, 38, 56)),
        ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 214, 110)),
        ColorSequenceKeypoint.new(0.56, Color3.fromRGB(34, 152, 86)),
        ColorSequenceKeypoint.new(0.70, Color3.fromRGB(248, 250, 255)),
        ColorSequenceKeypoint.new(0.84, Color3.fromRGB(220, 38, 56)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 214, 110)),
    })
    candyGrad.Parent = dividerStrip

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- 3D CHRISTMAS CONFIRMATION DIALOG
    -- ============================================
    local confirmOpen = false
    local cachedBadgeAsset = nil

    local function showConfirmDialog()
        if confirmOpen or windowShell:FindFirstChild("ConfirmBlur") then
            return
        end
        confirmOpen = true

        if isMinimized then
            isMinimized = false
            TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
                Size = fullSize,
            }):Play()
            minimizeLbl.Text = "−"
            task.wait(0.28)
        end

        if not windowShell.Parent then
            confirmOpen = false
            return
        end

        local overlay = Instance.new("Frame")
        overlay.Name = "ConfirmBlur"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(8, 12, 20)
        overlay.BackgroundTransparency = 1
        overlay.BorderSizePixel = 0
        overlay.ZIndex = 2000
        overlay.Parent = windowShell

        local overlayCorner = Instance.new("UICorner")
        overlayCorner.CornerRadius = UDim.new(0, 18)
        overlayCorner.Parent = overlay

        local blocker = Instance.new("TextButton")
        blocker.Size = UDim2.new(1, 0, 1, 0)
        blocker.BackgroundTransparency = 1
        blocker.Text = ""
        blocker.Active = true
        blocker.AutoButtonColor = false
        blocker.ZIndex = 2000
        blocker.Parent = overlay

        local dialogWidth = math.min(284, windowWidth - 24)
        local dialogHeight = 162

        local dialogWrap = Instance.new("Frame")
        dialogWrap.Size = UDim2.new(0, dialogWidth, 0, dialogHeight)
        dialogWrap.Position = UDim2.new(0.5, -dialogWidth / 2, 0.5, -dialogHeight / 2)
        dialogWrap.BackgroundTransparency = 1
        dialogWrap.ZIndex = 2001
        dialogWrap.Parent = overlay

        -- 3D dialog bottom base
        local dialogBase = Instance.new("Frame")
        dialogBase.Size = UDim2.new(1, 0, 1, -5)
        dialogBase.Position = UDim2.new(0, 0, 0, 5)
        dialogBase.BackgroundColor3 = Color3.fromRGB(98, 22, 32)
        dialogBase.BackgroundTransparency = 1
        dialogBase.BorderSizePixel = 0
        dialogBase.ZIndex = 2001
        dialogBase.Parent = dialogWrap

        local dialogBaseCorner = Instance.new("UICorner")
        dialogBaseCorner.CornerRadius = UDim.new(0, 16)
        dialogBaseCorner.Parent = dialogBase

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(1, 0, 1, -5)
        dialog.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dialog.BackgroundTransparency = 1
        dialog.BorderSizePixel = 0
        dialog.ClipsDescendants = true
        dialog.ZIndex = 2002
        dialog.Parent = dialogWrap

        local dialogCorner = Instance.new("UICorner")
        dialogCorner.CornerRadius = UDim.new(0, 16)
        dialogCorner.Parent = dialog

        local dialogGrad = Instance.new("UIGradient")
        dialogGrad.Rotation = 135
        dialogGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 22, 34)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 34, 42)),
        })
        dialogGrad.Parent = dialog

        local dialogStroke = Instance.new("UIStroke")
        dialogStroke.Color = THEME.Gold
        dialogStroke.Thickness = 1.8
        dialogStroke.Transparency = 1
        dialogStroke.Parent = dialog

        -- 3D Gift Badge (uses generated 3D artwork if available, else live 3D Gift ViewportFrame)
        local badgeHolder = Instance.new("Frame")
        badgeHolder.Size = UDim2.new(0, 44, 0, 44)
        badgeHolder.Position = UDim2.new(0, 14, 0, 14)
        badgeHolder.BackgroundColor3 = Color3.fromRGB(36, 16, 26)
        badgeHolder.BackgroundTransparency = 0.2
        badgeHolder.BorderSizePixel = 0
        badgeHolder.ClipsDescendants = true
        badgeHolder.ZIndex = 2003
        badgeHolder.Parent = dialog

        local bhCorner = Instance.new("UICorner")
        bhCorner.CornerRadius = UDim.new(1, 0)
        bhCorner.Parent = badgeHolder

        local bhStroke = Instance.new("UIStroke")
        bhStroke.Color = THEME.Gold
        bhStroke.Thickness = 1.5
        bhStroke.Parent = badgeHolder

        local giftCam = nil
        local giftSpinConn = nil
        if cachedBadgeAsset then
            local badgeImg = Instance.new("ImageLabel")
            badgeImg.Size = UDim2.new(1, 0, 1, 0)
            badgeImg.BackgroundTransparency = 1
            badgeImg.Image = cachedBadgeAsset
            badgeImg.ScaleType = Enum.ScaleType.Crop
            badgeImg.ZIndex = 2004
            badgeImg.Parent = badgeHolder
        else
            _, giftCam = create3DGiftBoxViewport(badgeHolder, UDim2.new(1, 4, 1, 4), UDim2.new(0, -2, 0, -2), 2004)
            local gAngle = 0
            giftSpinConn = RunService.RenderStepped:Connect(function(dt)
                if not overlay.Parent then
                    if giftSpinConn then giftSpinConn:Disconnect() end
                    return
                end
                gAngle = gAngle + dt * 1.4
                giftCam.CFrame = CFrame.lookAt(
                    Vector3.new(math.sin(gAngle) * 4.4, 1.9, math.cos(gAngle) * 4.4),
                    Vector3.new(0, 0.2, 0)
                )
            end)
        end

        local dialogTitle = Instance.new("TextLabel")
        dialogTitle.Size = UDim2.new(1, -74, 0, 22)
        dialogTitle.Position = UDim2.new(0, 68, 0, 16)
        dialogTitle.BackgroundTransparency = 1
        dialogTitle.Text = "Close SynceHub?"
        dialogTitle.TextColor3 = THEME.GoldBright
        dialogTitle.TextTransparency = 1
        dialogTitle.Font = Enum.Font.GothamBlack
        dialogTitle.TextSize = 16
        dialogTitle.TextXAlignment = Enum.TextXAlignment.Left
        dialogTitle.ZIndex = 2003
        dialogTitle.Parent = dialog

        local dialogDesc = Instance.new("TextLabel")
        dialogDesc.Size = UDim2.new(1, -32, 0, 38)
        dialogDesc.Position = UDim2.new(0, 16, 0, 64)
        dialogDesc.BackgroundTransparency = 1
        dialogDesc.Text = "Do you want to close this window?\nWalkSpeed will be reset to default."
        dialogDesc.TextColor3 = THEME.Text
        dialogDesc.TextTransparency = 1
        dialogDesc.Font = Enum.Font.GothamMedium
        dialogDesc.TextSize = 12
        dialogDesc.TextWrapped = true
        dialogDesc.TextXAlignment = Enum.TextXAlignment.Left
        dialogDesc.TextYAlignment = Enum.TextYAlignment.Top
        dialogDesc.ZIndex = 2003
        dialogDesc.Parent = dialog

        local btnContainer = Instance.new("Frame")
        btnContainer.Size = UDim2.new(1, -32, 0, 40)
        btnContainer.Position = UDim2.new(0, 16, 1, -50)
        btnContainer.BackgroundTransparency = 1
        btnContainer.ZIndex = 2003
        btnContainer.Parent = dialog

        local function makeDialog3DBtn(text, posX, variantKey)
            local st = THEME.Variants[variantKey]
            local wrap = Instance.new("TextButton")
            wrap.Size = UDim2.new(0.47, 0, 1, 0)
            wrap.Position = UDim2.new(posX, 0, 0, 0)
            wrap.BackgroundTransparency = 1
            wrap.Text = ""
            wrap.AutoButtonColor = false
            wrap.ZIndex = 2004
            wrap.Parent = btnContainer

            local bBase = Instance.new("Frame")
            bBase.Size = UDim2.new(1, 0, 1, -4)
            bBase.Position = UDim2.new(0, 0, 0, 4)
            bBase.BackgroundColor3 = st.Base
            bBase.BorderSizePixel = 0
            bBase.ZIndex = 2004
            bBase.Parent = wrap

            local bBaseC = Instance.new("UICorner")
            bBaseC.CornerRadius = UDim.new(0, 10)
            bBaseC.Parent = bBase

            local bCap = Instance.new("Frame")
            bCap.Size = UDim2.new(1, 0, 1, -4)
            bCap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            bCap.BorderSizePixel = 0
            bCap.ClipsDescendants = true
            bCap.ZIndex = 2005
            bCap.Parent = wrap

            local bCapC = Instance.new("UICorner")
            bCapC.CornerRadius = UDim.new(0, 10)
            bCapC.Parent = bCap

            local bGrad = Instance.new("UIGradient")
            bGrad.Rotation = 90
            bGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Top),
                ColorSequenceKeypoint.new(1, st.Bottom),
            })
            bGrad.Parent = bCap

            local bStroke = Instance.new("UIStroke")
            bStroke.Color = st.Stroke
            bStroke.Thickness = 1.2
            bStroke.Transparency = 0.25
            bStroke.Parent = bCap

            local bGloss = Instance.new("Frame")
            bGloss.Size = UDim2.new(1, -6, 0, 11)
            bGloss.Position = UDim2.new(0, 3, 0, 2)
            bGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            bGloss.BackgroundTransparency = 0.8
            bGloss.BorderSizePixel = 0
            bGloss.ZIndex = 2006
            bGloss.Parent = bCap

            local bGlossC = Instance.new("UICorner")
            bGlossC.CornerRadius = UDim.new(0, 7)
            bGlossC.Parent = bGloss

            local bLbl = Instance.new("TextLabel")
            bLbl.Size = UDim2.new(1, 0, 1, 0)
            bLbl.BackgroundTransparency = 1
            bLbl.Text = text
            bLbl.TextColor3 = THEME.Text
            bLbl.Font = Enum.Font.GothamBold
            bLbl.TextSize = 13
            bLbl.ZIndex = 2007
            bLbl.Parent = bCap

            wrap.InputBegan:Connect(function(input)
                if isPointerInput(input) then
                    TweenService:Create(bCap, TweenInfo.new(0.08), { Position = UDim2.new(0, 0, 0, 3) }):Play()
                end
            end)
            wrap.InputEnded:Connect(function(input)
                if isPointerInput(input) then
                    TweenService:Create(bCap, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Position = UDim2.new(0, 0, 0, 0) }):Play()
                end
            end)

            return wrap
        end

        local cancelBtn = makeDialog3DBtn("Cancel", 0, "frost")
        local confirmBtn = makeDialog3DBtn("Close", 0.53, "crimson")

        -- Animate dialog in
        TweenService:Create(overlay, TweenInfo.new(0.22, Enum.EasingStyle.Quint), { BackgroundTransparency = 0.42 }):Play()
        TweenService:Create(dialogBase, TweenInfo.new(0.22), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(dialog, TweenInfo.new(0.22), { BackgroundTransparency = 0.04 }):Play()
        TweenService:Create(dialogStroke, TweenInfo.new(0.22), { Transparency = 0.15 }):Play()
        TweenService:Create(dialogTitle, TweenInfo.new(0.26), { TextTransparency = 0 }):Play()
        TweenService:Create(dialogDesc, TweenInfo.new(0.26), { TextTransparency = 0 }):Play()

        playSound(SOUNDS.Click, 0.3)

        local isClosing = false
        local function dismissDialog(shouldDestroy)
            if isClosing then
                return
            end
            isClosing = true

            if giftSpinConn then
                pcall(function() giftSpinConn:Disconnect() end)
                giftSpinConn = nil
            end

            playSound(SOUNDS.Click, shouldDestroy and 0.4 or 0.3)

            TweenService:Create(overlay, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialogBase, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialog, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialogStroke, TweenInfo.new(0.18), { Transparency = 1 }):Play()
            TweenService:Create(dialogTitle, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
            TweenService:Create(dialogDesc, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()

            task.wait(0.18)
            if overlay.Parent then
                overlay:Destroy()
            end
            confirmOpen = false

            if shouldDestroy then
                destroyHub()
            end
        end

        cancelBtn.MouseButton1Click:Connect(function()
            dismissDialog(false)
        end)
        confirmBtn.MouseButton1Click:Connect(function()
            dismissDialog(true)
        end)
    end

    -- Header button events
    closeBtn.MouseButton1Click:Connect(showConfirmDialog)

    minimizeBtn.MouseButton1Click:Connect(function()
        if confirmOpen then
            return
        end
        playSound(SOUNDS.Minimize, 0.3)
        isMinimized = not isMinimized
        local targetSize = isMinimized and UDim2.new(0, windowWidth, 0, headerHeight + 10) or fullSize
        TweenService:Create(mainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quint), {
            Size = targetSize,
        }):Play()
        minimizeLbl.Text = isMinimized and "+" or "−"
    end)

    -- ============================================
    -- SCROLL CONTAINER
    -- ============================================
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "Content"
    scrollFrame.Size = UDim2.new(1, -4, 1, -(headerHeight + 10))
    scrollFrame.Position = UDim2.new(0, 2, 0, headerHeight + 8)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 3
    scrollFrame.ScrollBarImageColor3 = THEME.Gold
    scrollFrame.ScrollBarImageTransparency = 0.45
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ClipsDescendants = true
    scrollFrame.ZIndex = 6
    scrollFrame.Parent = windowShell

    local scrollPadding = Instance.new("UIPadding")
    scrollPadding.PaddingLeft = UDim.new(0, pad - 2)
    scrollPadding.PaddingRight = UDim.new(0, pad + 2)
    scrollPadding.PaddingTop = UDim.new(0, 4)
    scrollPadding.PaddingBottom = UDim.new(0, pad + 4)
    scrollPadding.Parent = scrollFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 8)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollFrame

    local layoutOrder = 0
    local function nextOrder()
        layoutOrder = layoutOrder + 1
        return layoutOrder
    end

    -- ============================================
    -- 3D CHRISTMAS UI COMPONENT BUILDERS
    -- ============================================
    local function createSection(name)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 22)
        row.BackgroundTransparency = 1
        row.LayoutOrder = nextOrder()
        row.ZIndex = 7
        row.Parent = scrollFrame

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 140, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "❄  " .. string.upper(name)
        lbl.TextColor3 = THEME.GoldBright
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 8
        lbl.Parent = row

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, -110, 0, 1)
        line.Position = UDim2.new(0, 108, 0.5, 0)
        line.BackgroundColor3 = THEME.Gold
        line.BackgroundTransparency = 0.6
        line.BorderSizePixel = 0
        line.ZIndex = 7
        line.Parent = row

        local lineGrad = Instance.new("UIGradient")
        lineGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        lineGrad.Parent = line

        return row
    end

    -- Tactile 3D Raised Button with physical press-down animation
    local function createButton(labelText, onClick, iconId, variantKey)
        local style = THEME.Variants[variantKey or "frost"]

        local holder = Instance.new("TextButton")
        holder.Size = UDim2.new(1, 0, 0, buttonHeight + 4)
        holder.BackgroundTransparency = 1
        holder.Text = ""
        holder.AutoButtonColor = false
        holder.LayoutOrder = nextOrder()
        holder.ZIndex = 7
        holder.Parent = scrollFrame

        -- 3D Extruded Bottom Lip
        local base3D = Instance.new("Frame")
        base3D.Name = "Base3D"
        base3D.Size = UDim2.new(1, 0, 0, buttonHeight)
        base3D.Position = UDim2.new(0, 0, 0, 4)
        base3D.BackgroundColor3 = style.Base
        base3D.BorderSizePixel = 0
        base3D.ZIndex = 7
        base3D.Parent = holder

        local baseCorner = Instance.new("UICorner")
        baseCorner.CornerRadius = UDim.new(0, 13)
        baseCorner.Parent = base3D

        -- 3D Top Glossy Face (moves down physically on press)
        local topCap = Instance.new("Frame")
        topCap.Name = "TopCap"
        topCap.Size = UDim2.new(1, 0, 0, buttonHeight)
        topCap.Position = UDim2.new(0, 0, 0, 0)
        topCap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        topCap.BorderSizePixel = 0
        topCap.ClipsDescendants = true
        topCap.ZIndex = 8
        topCap.Parent = holder

        local capCorner = Instance.new("UICorner")
        capCorner.CornerRadius = UDim.new(0, 13)
        capCorner.Parent = topCap

        local capGrad = Instance.new("UIGradient")
        capGrad.Rotation = 90
        capGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Top),
            ColorSequenceKeypoint.new(1, style.Bottom),
        })
        capGrad.Parent = topCap

        local capStroke = Instance.new("UIStroke")
        capStroke.Color = style.Stroke
        capStroke.Thickness = 1.3
        capStroke.Transparency = 0.28
        capStroke.Parent = topCap

        -- Glossy 3D top specular highlight
        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -8, 0, 15)
        gloss.Position = UDim2.new(0, 4, 0, 2)
        gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gloss.BackgroundTransparency = 0.83
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 9
        gloss.Parent = topCap

        local glossCorner = Instance.new("UICorner")
        glossCorner.CornerRadius = UDim.new(0, 10)
        glossCorner.Parent = gloss

        -- Right-side 3D Circular Icon Medallion
        if iconId then
            local badge = Instance.new("Frame")
            badge.Size = UDim2.new(0, 32, 0, 32)
            badge.Position = UDim2.new(1, -42, 0.5, -16)
            badge.BackgroundColor3 = style.Badge
            badge.BackgroundTransparency = 0.8
            badge.BorderSizePixel = 0
            badge.ZIndex = 9
            badge.Parent = topCap

            local badgeCorner = Instance.new("UICorner")
            badgeCorner.CornerRadius = UDim.new(1, 0)
            badgeCorner.Parent = badge

            local badgeStroke = Instance.new("UIStroke")
            badgeStroke.Color = style.Badge
            badgeStroke.Thickness = 1.1
            badgeStroke.Transparency = 0.4
            badgeStroke.Parent = badge

            local icon = Instance.new("ImageLabel")
            icon.Size = UDim2.new(0, 19, 0, 19)
            icon.Position = UDim2.new(0.5, -9.5, 0.5, -9.5)
            icon.BackgroundTransparency = 1
            icon.Image = iconId
            icon.ImageColor3 = style.Icon
            icon.ZIndex = 10
            icon.Parent = badge
        end

        -- Embossed text + subtle shadow
        local labelShadow = Instance.new("TextLabel")
        labelShadow.Size = UDim2.new(1, -60, 1, 0)
        labelShadow.Position = UDim2.new(0, 15, 0, 1)
        labelShadow.BackgroundTransparency = 1
        labelShadow.Text = labelText
        labelShadow.TextColor3 = Color3.fromRGB(0, 0, 0)
        labelShadow.TextTransparency = 0.52
        labelShadow.Font = Enum.Font.GothamBold
        labelShadow.TextSize = fontSize
        labelShadow.TextXAlignment = Enum.TextXAlignment.Left
        labelShadow.ZIndex = 9
        labelShadow.Parent = topCap

        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.Size = UDim2.new(1, -60, 1, 0)
        label.Position = UDim2.new(0, 14, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.Text
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 10
        label.Parent = topCap

        -- Keep shadow synced when label text updates (e.g. keybind picker)
        label:GetPropertyChangedSignal("Text"):Connect(function()
            labelShadow.Text = label.Text
        end)

        -- 3D Push-Down Press Physics
        holder.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(topCap, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
                    Position = UDim2.new(0, 0, 0, 3),
                }):Play()
            end
        end)

        holder.InputEnded:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(topCap, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 0, 0, 0),
                }):Play()
            end
        end)

        holder.MouseEnter:Connect(function()
            if holder:GetAttribute("LockColor") then
                return
            end
            capGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.HoverTop),
                ColorSequenceKeypoint.new(1, style.HoverBottom),
            })
        end)

        holder.MouseLeave:Connect(function()
            if holder:GetAttribute("LockColor") then
                return
            end
            capGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Top),
                ColorSequenceKeypoint.new(1, style.Bottom),
            })
            TweenService:Create(topCap, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
                Position = UDim2.new(0, 0, 0, 0),
            }):Play()
        end)

        holder.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.4)
            if onClick then
                onClick()
            end
        end)

        local function setHighlight(active)
            holder:SetAttribute("LockColor", active)
            local st = active and THEME.Variants.gold or style
            base3D.BackgroundColor3 = st.Base
            capStroke.Color = st.Stroke
            capGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Top),
                ColorSequenceKeypoint.new(1, st.Bottom),
            })
        end

        return holder, label, setHighlight
    end

    -- 3D Recessed Coordinate Card
    local coordTextBox = nil
    local function createCoordinateBox(labelText)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, buttonHeight + 46)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder()
        wrap.ZIndex = 7
        wrap.Parent = scrollFrame

        -- 3D bottom lip
        local base3D = Instance.new("Frame")
        base3D.Size = UDim2.new(1, 0, 1, -4)
        base3D.Position = UDim2.new(0, 0, 0, 4)
        base3D.BackgroundColor3 = Color3.fromRGB(10, 22, 34)
        base3D.BorderSizePixel = 0
        base3D.ZIndex = 7
        base3D.Parent = wrap

        local baseC = Instance.new("UICorner")
        baseC.CornerRadius = UDim.new(0, 14)
        baseC.Parent = base3D

        -- Frosted 3D Card Body
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 1, -4)
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 8
        card.Parent = wrap

        local cardC = Instance.new("UICorner")
        cardC.CornerRadius = UDim.new(0, 14)
        cardC.Parent = card

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Rotation = 115
        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 56, 78)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 34, 48)),
        })
        cardGrad.Parent = card

        local cardStroke = Instance.new("UIStroke")
        cardStroke.Color = THEME.Gold
        cardStroke.Thickness = 1.4
        cardStroke.Transparency = 0.32
        cardStroke.Parent = card

        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -8, 0, 16)
        gloss.Position = UDim2.new(0, 4, 0, 2)
        gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gloss.BackgroundTransparency = 0.87
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 9
        gloss.Parent = card

        local glossC = Instance.new("UICorner")
        glossC.CornerRadius = UDim.new(0, 10)
        glossC.Parent = gloss

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -28, 0, 20)
        label.Position = UDim2.new(0, 14, 0, 10)
        label.BackgroundTransparency = 1
        label.Text = "★  " .. labelText
        label.TextColor3 = THEME.GoldBright
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 10
        label.Parent = card

        -- Recessed 3D Inner Well
        local well = Instance.new("Frame")
        well.Size = UDim2.new(1, -26, 0, 38)
        well.Position = UDim2.new(0, 13, 0, 38)
        well.BackgroundColor3 = THEME.InputWell
        well.BorderSizePixel = 0
        well.ClipsDescendants = true
        well.ZIndex = 9
        well.Parent = card

        local wellC = Instance.new("UICorner")
        wellC.CornerRadius = UDim.new(0, 10)
        wellC.Parent = well

        local wellStroke = Instance.new("UIStroke")
        wellStroke.Color = THEME.InputWellStroke
        wellStroke.Thickness = 1.2
        wellStroke.Transparency = 0.35
        wellStroke.Parent = well

        -- Top inner shadow inside well to emphasize carved 3D depth
        local innerShadow = Instance.new("Frame")
        innerShadow.Size = UDim2.new(1, 0, 0, 4)
        innerShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        innerShadow.BackgroundTransparency = 0.65
        innerShadow.BorderSizePixel = 0
        innerShadow.ZIndex = 10
        innerShadow.Parent = well

        local textBox = Instance.new("TextBox")
        textBox.Size = UDim2.new(1, 0, 1, 0)
        textBox.BackgroundTransparency = 1
        textBox.Text = Config.CoordinateText or ""
        textBox.TextColor3 = THEME.Snow
        textBox.Font = Enum.Font.GothamBold
        textBox.TextSize = fontSize - 1
        textBox.PlaceholderText = "X: 0.00 | Y: 0.00 | Z: 0.00"
        textBox.PlaceholderColor3 = Color3.fromRGB(130, 158, 182)
        textBox.ClearTextOnFocus = false
        textBox.ClipsDescendants = true
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.ZIndex = 11
        textBox.Parent = well

        local boxPad = Instance.new("UIPadding")
        boxPad.PaddingLeft = UDim.new(0, 11)
        boxPad.PaddingRight = UDim.new(0, 11)
        boxPad.Parent = textBox

        textBox.Focused:Connect(function()
            TweenService:Create(wellStroke, TweenInfo.new(0.18), { Color = THEME.Gold, Transparency = 0 }):Play()
        end)
        textBox.FocusLost:Connect(function()
            TweenService:Create(wellStroke, TweenInfo.new(0.18), { Color = THEME.InputWellStroke, Transparency = 0.35 }):Play()
        end)

        textBox:GetPropertyChangedSignal("Text"):Connect(function()
            Config.CoordinateText = textBox.Text
        end)

        coordTextBox = textBox
        return textBox
    end

    -- 3D Christmas Ornament Slider (wide mobile touch area + scroll lock + zero toast spam)
    local function createSlider(labelText, minVal, maxVal, configKey, onChange, onCommit)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, buttonHeight + 22)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder()
        wrap.ZIndex = 7
        wrap.Parent = scrollFrame

        local base3D = Instance.new("Frame")
        base3D.Size = UDim2.new(1, 0, 1, -4)
        base3D.Position = UDim2.new(0, 0, 0, 4)
        base3D.BackgroundColor3 = Color3.fromRGB(11, 24, 38)
        base3D.BorderSizePixel = 0
        base3D.ZIndex = 7
        base3D.Parent = wrap

        local baseC = Instance.new("UICorner")
        baseC.CornerRadius = UDim.new(0, 14)
        baseC.Parent = base3D

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 1, -4)
        card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 8
        card.Parent = wrap

        local cardC = Instance.new("UICorner")
        cardC.CornerRadius = UDim.new(0, 14)
        cardC.Parent = card

        local cardGrad = Instance.new("UIGradient")
        cardGrad.Rotation = 115
        cardGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 58, 76)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 36, 48)),
        })
        cardGrad.Parent = card

        local cardStroke = Instance.new("UIStroke")
        cardStroke.Color = THEME.Ice
        cardStroke.Thickness = 1.3
        cardStroke.Transparency = 0.35
        cardStroke.Parent = card

        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -8, 0, 14)
        gloss.Position = UDim2.new(0, 4, 0, 2)
        gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gloss.BackgroundTransparency = 0.87
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 9
        gloss.Parent = card

        local glossC = Instance.new("UICorner")
        glossC.CornerRadius = UDim.new(0, 10)
        glossC.Parent = gloss

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 22)
        label.Position = UDim2.new(0, 14, 0, 9)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.Text
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 10
        label.Parent = card

        local initialVal = math.clamp(tonumber(Config[configKey]) or minVal, minVal, maxVal)
        Config[configKey] = initialVal

        local valueBox = Instance.new("TextBox")
        valueBox.Size = UDim2.new(0, 62, 0, 24)
        valueBox.Position = UDim2.new(1, -76, 0, 8)
        valueBox.BackgroundColor3 = THEME.InputWell
        valueBox.Text = tostring(initialVal)
        valueBox.TextColor3 = THEME.GoldBright
        valueBox.Font = Enum.Font.GothamBlack
        valueBox.TextSize = fontSize
        valueBox.TextXAlignment = Enum.TextXAlignment.Center
        valueBox.ClearTextOnFocus = false
        valueBox.ZIndex = 10
        valueBox.Parent = card

        local valueCorner = Instance.new("UICorner")
        valueCorner.CornerRadius = UDim.new(0, 8)
        valueCorner.Parent = valueBox

        local valueStroke = Instance.new("UIStroke")
        valueStroke.Color = THEME.Gold
        valueStroke.Thickness = 1.2
        valueStroke.Transparency = 0.35
        valueStroke.Parent = valueBox

        -- Wider touch hit-area (TextButton prevents ScrollingFrame from stealing touch drag)
        local hitArea = Instance.new("TextButton")
        hitArea.Size = UDim2.new(1, -28, 0, 26)
        hitArea.Position = UDim2.new(0, 14, 1, -30)
        hitArea.BackgroundTransparency = 1
        hitArea.Text = ""
        hitArea.AutoButtonColor = false
        hitArea.ZIndex = 10
        hitArea.Parent = card

        -- Recessed 3D Icy Slider Track
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 8)
        bar.Position = UDim2.new(0, 0, 0.5, -4)
        bar.BackgroundColor3 = THEME.InputWell
        bar.BorderSizePixel = 0
        bar.ZIndex = 10
        bar.Parent = hitArea

        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(1, 0)
        barCorner.Parent = bar

        local barStroke = Instance.new("UIStroke")
        barStroke.Color = Color3.fromRGB(90, 130, 155)
        barStroke.Thickness = 1
        barStroke.Transparency = 0.45
        barStroke.Parent = bar

        local initialPct = (initialVal - minVal) / (maxVal - minVal)

        -- Glowing Festive Candy-to-Gold Fill
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(initialPct, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        fill.BorderSizePixel = 0
        fill.ZIndex = 11
        fill.Parent = bar

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fill

        local fillGrad = Instance.new("UIGradient")
        fillGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(218, 42, 62)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(244, 128, 52)),
            ColorSequenceKeypoint.new(1, THEME.Gold),
        })
        fillGrad.Parent = fill

        -- 3D Glossy Christmas Ornament Bauble Knob
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 18, 0, 18)
        knob.Position = UDim2.new(initialPct, -9, 0.5, -9)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.ZIndex = 12
        knob.Parent = bar

        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(1, 0)
        knobCorner.Parent = knob

        local knobGrad = Instance.new("UIGradient")
        knobGrad.Rotation = 135
        knobGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 92, 106)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(210, 30, 48)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 14, 28)),
        })
        knobGrad.Parent = knob

        local knobStroke = Instance.new("UIStroke")
        knobStroke.Color = THEME.GoldBright
        knobStroke.Thickness = 1.8
        knobStroke.Parent = knob

        -- Tiny golden ornament crown & white 3D specular dot
        local knobCrown = Instance.new("Frame")
        knobCrown.Size = UDim2.new(0, 6, 0, 3)
        knobCrown.Position = UDim2.new(0.5, -3, 0, -2)
        knobCrown.BackgroundColor3 = THEME.Gold
        knobCrown.BorderSizePixel = 0
        knobCrown.ZIndex = 13
        knobCrown.Parent = knob

        local knobSpec = Instance.new("Frame")
        knobSpec.Size = UDim2.new(0, 5, 0, 5)
        knobSpec.Position = UDim2.new(0, 3, 0, 3)
        knobSpec.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knobSpec.BackgroundTransparency = 0.25
        knobSpec.BorderSizePixel = 0
        knobSpec.ZIndex = 13
        knobSpec.Parent = knob

        local knobSpecC = Instance.new("UICorner")
        knobSpecC.CornerRadius = UDim.new(1, 0)
        knobSpecC.Parent = knobSpec

        local function applyValue(val, isLiveDrag)
            val = math.clamp(math.floor(val + 0.5), minVal, maxVal)
            local changed = (val ~= Config[configKey])
            Config[configKey] = val
            valueBox.Text = tostring(val)

            local pct = (val - minVal) / (maxVal - minVal)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, -9, 0.5, -9)

            if changed and onChange then
                onChange(val, isLiveDrag)
            end
            return changed
        end

        local function valueFromScreenX(screenX)
            local barWidth = bar.AbsoluteSize.X
            if barWidth <= 0 then
                return Config[configKey]
            end
            local pct = math.clamp((screenX - bar.AbsolutePosition.X) / barWidth, 0, 1)
            return minVal + (maxVal - minVal) * pct
        end

        valueBox.FocusLost:Connect(function()
            local typed = tonumber(valueBox.Text)
            if typed then
                applyValue(typed, false)
                if onCommit then
                    onCommit(Config[configKey])
                end
            else
                valueBox.Text = tostring(Config[configKey])
            end
        end)

        local activeDragInput = nil
        local startVal = initialVal

        hitArea.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                activeDragInput = input
                startVal = Config[configKey]
                scrollFrame.ScrollingEnabled = false
                playSound(SOUNDS.Click, 0.2)
                applyValue(valueFromScreenX(input.Position.X), true)
            end
        end)

        trackConnection(UserInputService.InputChanged:Connect(function(input)
            if not activeDragInput then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input == activeDragInput then
                applyValue(valueFromScreenX(input.Position.X), true)
            end
        end))

        trackConnection(UserInputService.InputEnded:Connect(function(input)
            if activeDragInput and (input == activeDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                activeDragInput = nil
                scrollFrame.ScrollingEnabled = true
                if onCommit and Config[configKey] ~= startVal then
                    onCommit(Config[configKey])
                end
            end
        end))

        return wrap
    end

    -- ============================================
    -- COORDINATE TRACKER CONTENT
    -- ============================================
    createSection("TELEPORT")

    createCoordinateBox("Coordinates")

    createButton("Get Position", function()
        local pos = Feature.getPosition()
        if coordTextBox and pos then
            coordTextBox.Text = pos
        end
    end, ICONS.GetPosition, "pine")

    createButton("Teleport to Coordinates", function()
        Feature.teleportToCoordinates()
    end, ICONS.Teleport, "pine")

    createButton("Copy Coordinates", function()
        Feature.copyCoordinates()
    end, ICONS.CopyCoords, "frost")

    createButton("Copy Teleport Script", function()
        Feature.copyTeleportScript()
    end, ICONS.CopyScript, "frost")

    createButton("Clear Coordinates", function()
        Feature.clearCoordinates()
        if coordTextBox then
            coordTextBox.Text = ""
        end
    end, ICONS.Clear, "crimson")

    createSection("PLAYER")

    createSlider(
        "Walk Speed",
        16,
        200,
        "WalkSpeed",
        function(val)
            Feature.setWalkSpeed(val, true)
        end,
        function(val)
            Feature.setWalkSpeed(val, false)
        end
    )

    createSection("ACTIONS")

    createButton("Rejoin Server", function()
        Feature.rejoinServer()
    end, ICONS.Rejoin, "frost")

    local _, keybindLabel, setKeybindHighlight
    _, keybindLabel, setKeybindHighlight = createButton("Set Keybind: " .. getKeyName(Config.Keybind), function()
        if State.WaitingKey then
            return
        end
        State.WaitingKey = true

        keybindLabel.Text = "Press any key... (ESC cancel)"
        setKeybindHighlight(true)

        local function finishKeybindCapture()
            State.WaitingKey = false
            setKeybindHighlight(false)
            keybindLabel.Text = "Set Keybind: " .. getKeyName(Config.Keybind)

            if State.Co.KeybindListen then
                pcall(function()
                    State.Co.KeybindListen:Disconnect()
                end)
                State.Co.KeybindListen = nil
            end
            if State.KeybindTimeout then
                pcall(task.cancel, State.KeybindTimeout)
                State.KeybindTimeout = nil
            end
        end

        State.KeybindTimeout = task.delay(8, function()
            if State.WaitingKey then
                State.KeybindTimeout = nil
                finishKeybindCapture()
                Feature.showNotification("Keybind timeout!", false)
            end
        end)

        trackConnection("KeybindListen", UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if input.KeyCode == Enum.KeyCode.Unknown then
                return
            end

            if input.KeyCode == Enum.KeyCode.Escape then
                finishKeybindCapture()
                Feature.showNotification("Keybind canceled", false)
                return
            end

            Config.Keybind = input.KeyCode
            finishKeybindCapture()
            Feature.showNotification("Keybind set to " .. getKeyName(Config.Keybind), true)
        end))
    end, ICONS.Keybind, "frost")

    createButton("Destroy UI", function()
        destroyHub()
    end, ICONS.Destroy, "crimson")

    -- ============================================
    -- WINDOW DRAGGING (MULTI-TOUCH & GUI-BOUNDS CLAMPED)
    -- ============================================
    local windowDragInput = nil
    local windowDragStart = nil
    local windowStartPos = nil

    local function getGuiBounds()
        local abs = screenGui.AbsoluteSize
        if abs.X > 0 and abs.Y > 0 then
            return abs
        end
        return getViewportSize()
    end

    header.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            windowDragInput = input
            windowDragStart = input.Position
            windowStartPos = mainFrame.Position
        end
    end)

    trackConnection("DragMove", UserInputService.InputChanged:Connect(function(input)
        if not windowDragInput then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == windowDragInput then
            local delta = input.Position - windowDragStart
            local bounds = getGuiBounds()
            local absSize = mainFrame.AbsoluteSize

            local rawX = windowStartPos.X.Scale * bounds.X + windowStartPos.X.Offset + delta.X
            local rawY = windowStartPos.Y.Scale * bounds.Y + windowStartPos.Y.Offset + delta.Y

            local clampedX = math.clamp(rawX, -absSize.X + 80, bounds.X - 80)
            local clampedY = math.clamp(rawY, 0, math.max(0, bounds.Y - headerHeight))

            mainFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
        end
    end))

    trackConnection("DragEnd", UserInputService.InputEnded:Connect(function(input)
        if windowDragInput and (input == windowDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            windowDragInput = nil
        end
    end))

    -- ============================================
    -- LIVE ANIMATION LOOP (3D TREE + SNOW + TWINKLE LIGHTS)
    -- ============================================
    local animClock = 0
    trackConnection("ChristmasAnim", RunService.RenderStepped:Connect(function(dt)
        if not screenGui.Parent or not mainFrame.Visible then
            return
        end

        animClock = animClock + dt

        -- Rotate camera gently around live 3D Christmas tree
        local angle = animClock * 0.85
        treeCamera.CFrame = CFrame.lookAt(
            Vector3.new(math.sin(angle) * 5.2, 1.25 + math.sin(animClock * 1.4) * 0.12, math.cos(angle) * 5.2),
            Vector3.new(0, 0.15, 0)
        )

        -- Subtle twinkling Christmas string lights
        for _, item in ipairs(fairyBulbs) do
            local pulse = 0.5 + 0.5 * math.sin(animClock * 3.0 + item.phase)
            item.halo.BackgroundTransparency = 0.45 + (1 - pulse) * 0.45
        end

        -- Gentle falling snowflakes (skip when minimized to save mobile battery)
        if not isMinimized then
            for _, flake in ipairs(snowflakes) do
                flake.y = flake.y + flake.speed * dt
                if flake.y > 1.04 then
                    flake.y = -0.04
                end
                local swayX = flake.xBase + math.sin(animClock * 1.5 + flake.phase) * flake.swayAmp
                flake.frame.Position = UDim2.new(math.clamp(swayX, 0.01, 0.98), 0, flake.y, 0)
            end
        end
    end))

    -- ============================================
    -- LOAD CUSTOM 3D CHRISTMAS ARTWORK (ASYNC)
    -- ============================================
    loadCustomAssetAsync(CUSTOM_ART.Header, function(assetId)
        if headerArt.Parent then
            headerArt.Image = assetId
        end
    end)

    loadCustomAssetAsync(CUSTOM_ART.Background, function(assetId)
        if panelBgImage.Parent then
            panelBgImage.Image = assetId
        end
    end)

    loadCustomAssetAsync(CUSTOM_ART.Badge, function(assetId)
        cachedBadgeAsset = assetId
    end)

    -- ============================================
    -- PARENT GUI
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    -- ============================================
    -- 3D CHRISTMAS MOBILE FLOATING SHOW/HIDE BUTTON
    -- ============================================
    local mobileBtnText = nil
    local mobileBtnIcon = nil

    local function syncMobileButton()
        if not mobileBtnText or not mobileBtnIcon then
            return
        end
        if mainFrame.Visible then
            mobileBtnText.Text = "Hide"
            mobileBtnIcon.Image = ICONS.MobileHide
        else
            mobileBtnText.Text = "Show"
            mobileBtnIcon.Image = ICONS.MobileShow
        end
    end

    State.ToggleUI = function(visible)
        if not mainFrame or not mainFrame.Parent then
            return
        end
        if type(visible) == "boolean" then
            mainFrame.Visible = visible
        else
            mainFrame.Visible = not mainFrame.Visible
        end
        syncMobileButton()
    end

    if isMobile then
        local mobileBtn = Instance.new("Frame")
        mobileBtn.Name = "MobileToggle"
        mobileBtn.Size = UDim2.new(0, 110, 0, 38)
        mobileBtn.Position = UDim2.new(0, -120, 0, 12)
        mobileBtn.BackgroundTransparency = 1
        mobileBtn.BorderSizePixel = 0
        mobileBtn.ZIndex = 50
        mobileBtn.Parent = screenGui

        -- 3D extruded crimson base
        local mBase = Instance.new("Frame")
        mBase.Size = UDim2.new(1, 0, 1, -4)
        mBase.Position = UDim2.new(0, 0, 0, 4)
        mBase.BackgroundColor3 = Color3.fromRGB(92, 14, 26)
        mBase.BackgroundTransparency = 1
        mBase.BorderSizePixel = 0
        mBase.ZIndex = 50
        mBase.Parent = mobileBtn

        local mBaseCorner = Instance.new("UICorner")
        mBaseCorner.CornerRadius = UDim.new(0, 17)
        mBaseCorner.Parent = mBase

        -- 3D glossy top pill face
        local mCap = Instance.new("Frame")
        mCap.Size = UDim2.new(1, 0, 1, -4)
        mCap.Position = UDim2.new(0, 0, 0, 0)
        mCap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        mCap.BackgroundTransparency = 1
        mCap.BorderSizePixel = 0
        mCap.ClipsDescendants = true
        mCap.ZIndex = 51
        mCap.Parent = mobileBtn

        local mCapCorner = Instance.new("UICorner")
        mCapCorner.CornerRadius = UDim.new(0, 17)
        mCapCorner.Parent = mCap

        local mCapGrad = Instance.new("UIGradient")
        mCapGrad.Rotation = 90
        mCapGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 40, 58)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(132, 18, 34)),
        })
        mCapGrad.Parent = mCap

        local mStroke = Instance.new("UIStroke")
        mStroke.Color = THEME.Gold
        mStroke.Thickness = 1.6
        mStroke.Transparency = 1
        mStroke.Parent = mCap

        local mGloss = Instance.new("Frame")
        mGloss.Size = UDim2.new(1, -10, 0, 11)
        mGloss.Position = UDim2.new(0, 5, 0, 2)
        mGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        mGloss.BackgroundTransparency = 1
        mGloss.BorderSizePixel = 0
        mGloss.ZIndex = 52
        mGloss.Parent = mCap

        local mGlossCorner = Instance.new("UICorner")
        mGlossCorner.CornerRadius = UDim.new(1, 0)
        mGlossCorner.Parent = mGloss

        -- Golden icon badge inside mobile pill
        local mIconBg = Instance.new("Frame")
        mIconBg.Size = UDim2.new(0, 24, 0, 24)
        mIconBg.Position = UDim2.new(0, 7, 0.5, -12)
        mIconBg.BackgroundColor3 = THEME.Gold
        mIconBg.BackgroundTransparency = 1
        mIconBg.BorderSizePixel = 0
        mIconBg.ZIndex = 52
        mIconBg.Parent = mCap

        local mIconBgCorner = Instance.new("UICorner")
        mIconBgCorner.CornerRadius = UDim.new(1, 0)
        mIconBgCorner.Parent = mIconBg

        mobileBtnIcon = Instance.new("ImageLabel")
        mobileBtnIcon.Size = UDim2.new(0, 16, 0, 16)
        mobileBtnIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
        mobileBtnIcon.BackgroundTransparency = 1
        mobileBtnIcon.Image = ICONS.MobileHide
        mobileBtnIcon.ImageColor3 = THEME.GoldBright
        mobileBtnIcon.ImageTransparency = 1
        mobileBtnIcon.ZIndex = 53
        mobileBtnIcon.Parent = mIconBg

        mobileBtnText = Instance.new("TextLabel")
        mobileBtnText.Size = UDim2.new(1, -40, 1, 0)
        mobileBtnText.Position = UDim2.new(0, 34, 0, 0)
        mobileBtnText.BackgroundTransparency = 1
        mobileBtnText.Text = "Hide"
        mobileBtnText.TextColor3 = THEME.Text
        mobileBtnText.TextTransparency = 1
        mobileBtnText.Font = Enum.Font.GothamBlack
        mobileBtnText.TextSize = 14
        mobileBtnText.TextXAlignment = Enum.TextXAlignment.Center
        mobileBtnText.TextYAlignment = Enum.TextYAlignment.Center
        mobileBtnText.ZIndex = 53
        mobileBtnText.Parent = mCap

        local touchArea = Instance.new("TextButton")
        touchArea.Size = UDim2.new(1, 0, 1, 0)
        touchArea.BackgroundTransparency = 1
        touchArea.Text = ""
        touchArea.AutoButtonColor = false
        touchArea.ZIndex = 54
        touchArea.Parent = mobileBtn

        local btnDragInput = nil
        local btnDragStart = nil
        local btnStartPos = nil
        local btnWasDragged = false

        touchArea.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                btnDragInput = input
                btnDragStart = input.Position
                btnStartPos = mobileBtn.Position
                btnWasDragged = false
                TweenService:Create(mCap, TweenInfo.new(0.08), { Position = UDim2.new(0, 0, 0, 3) }):Play()
            end
        end)

        trackConnection("MobileBtnMove", UserInputService.InputChanged:Connect(function(input)
            if not btnDragInput then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input == btnDragInput then
                local delta = input.Position - btnDragStart
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
                    btnWasDragged = true
                end

                if btnWasDragged then
                    local bounds = getGuiBounds()
                    local rawX = btnStartPos.X.Offset + delta.X
                    local rawY = btnStartPos.Y.Offset + delta.Y
                    local clampedX = math.clamp(rawX, 6, math.max(6, bounds.X - 116))
                    local clampedY = math.clamp(rawY, 6, math.max(6, bounds.Y - 44))
                    mobileBtn.Position = UDim2.new(0, clampedX, 0, clampedY)
                end
            end
        end))

        trackConnection("MobileBtnEnd", UserInputService.InputEnded:Connect(function(input)
            if not btnDragInput then
                return
            end
            if input == btnDragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
                local didDrag = btnWasDragged
                btnDragInput = nil
                btnWasDragged = false

                TweenService:Create(mCap, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 0, 0, 0),
                }):Play()

                if not didDrag then
                    State.ToggleUI()
                    playSound(SOUNDS.Click, mainFrame.Visible and 0.5 or 0.4)
                end
            end
        end))

        State.Mb = mobileBtn

        task.delay(0.25, function()
            if not mobileBtn.Parent then return end
            TweenService:Create(mobileBtn, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 12, 0, 12),
            }):Play()
            TweenService:Create(mBase, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
            TweenService:Create(mCap, TweenInfo.new(0.4), { BackgroundTransparency = 0.04 }):Play()
            TweenService:Create(mGloss, TweenInfo.new(0.4), { BackgroundTransparency = 0.78 }):Play()
            TweenService:Create(mIconBg, TweenInfo.new(0.4), { BackgroundTransparency = 0.76 }):Play()
            TweenService:Create(mobileBtnText, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
            TweenService:Create(mobileBtnIcon, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
            TweenService:Create(mStroke, TweenInfo.new(0.4), { Transparency = 0.15 }):Play()
        end)
    end

    -- ============================================
    -- ENTRANCE ANIMATION
    -- ============================================
    task.wait(0.1)
    if not mainFrame.Parent then
        return
    end

    TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -windowWidth / 2, 0.5, -windowHeight / 2),
    }):Play()

    task.wait(0.3)
    if not mainFrame.Parent then
        return
    end
    playSound(SOUNDS.Success, 0.4)

    task.wait(0.2)
    if not mainFrame.Parent then
        return
    end
    Feature.showNotification("Merry Christmas! SynceHub ready ❄", true)
end

return TabContent
