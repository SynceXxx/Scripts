-- CoordinatesXTabs.lua
-- SynceHub - Break & Eggs Pickaxe GUI Edition
-- Faithful recreation of Break and Steal a Egg's Pickaxes UI:
-- Charcoal Studs frame, overlapping orange-gold gleaming TopBar, double-layer embossed GothamSSm Heavy title,
-- Pickaxe display FontFace (12187365977 ExtraBold) with thick dark outlines, tiled Studs overlays,
-- double Outer+Inner borders, DamageInfo recessed pills, Sunray glow & full PC/Mobile (Delta) support.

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
-- ASSETS & EXACT BREAK AND EGGS PICKAXE PALETTE
-- ============================================
local SOUNDS = {
    Click = "rbxassetid://6895079853",
    Minimize = "rbxassetid://6895079853",
    Success = "rbxassetid://6026984224",
    Error = "rbxassetid://6026984224",
}

local ASSETS = {
    -- Exact Break and Steal a Egg Pickaxes GUI textures
    Studs = "rbxassetid://71341488106671",
    InnerShine = "rbxassetid://113798543900655",
    Sunray = "rbxassetid://77997392814219",
    -- Existing hub icons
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

-- Exact colors extracted from StarterGui/MainUI/Frame/Pickaxes
local THEME = {
    WindowBg = Color3.fromRGB(50, 50, 50),
    WindowOuterStroke = Color3.fromRGB(0, 0, 0),
    WindowInnerStroke = Color3.fromRGB(255, 255, 255),

    CardBg = Color3.fromRGB(100, 100, 100),
    DamageInfoBg = Color3.fromRGB(0, 0, 0),
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextOutline = Color3.fromRGB(22, 26, 33),
    DarkBorder = Color3.fromRGB(0, 0, 0),
    ButtonOuterDark = Color3.fromRGB(50, 50, 50),

    TopBarGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 94, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 204, 0)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 106, 0)),
    }),
    TopBarOuterStroke = Color3.fromRGB(22, 26, 33),
    TopBarInnerStroke = Color3.fromRGB(75, 75, 75),

    SectionGradients = {
        -- Uncommon Lime (Tier 3/4)
        uncommon = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(114, 255, 89)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 255, 89)),
        }),
        -- Rare Sky-Blue (Tier 5/6)
        rare = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(89, 164, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(89, 238, 255)),
        }),
        -- Celestial Gold (Tier 16/17)
        celestial = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(191, 155, 100)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 229, 148)),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 253, 232)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(242, 200, 115)),
        }),
    },

    Variants = {
        -- Exact Pickaxes Equip / Purchase Lime-Green button
        lime = {
            Bottom = Color3.fromRGB(51, 213, 78),
            Top = Color3.fromRGB(195, 255, 0),
            HoverBottom = Color3.fromRGB(68, 232, 95),
            HoverTop = Color3.fromRGB(215, 255, 58),
            Outer = Color3.fromRGB(50, 50, 50),
            Inner = Color3.fromRGB(212, 255, 0),
        },
        -- Exact Pickaxes Rare Sky-Blue card gradient
        blue = {
            Bottom = Color3.fromRGB(89, 164, 255),
            Top = Color3.fromRGB(89, 238, 255),
            HoverBottom = Color3.fromRGB(112, 182, 255),
            HoverTop = Color3.fromRGB(128, 245, 255),
            Outer = Color3.fromRGB(22, 26, 33),
            Inner = Color3.fromRGB(170, 246, 255),
        },
        -- Exact Pickaxes Robux / Epic Purple-Magenta button
        purple = {
            Bottom = Color3.fromRGB(191, 0, 255),
            Top = Color3.fromRGB(255, 114, 255),
            HoverBottom = Color3.fromRGB(212, 36, 255),
            HoverTop = Color3.fromRGB(255, 146, 255),
            Outer = Color3.fromRGB(50, 50, 50),
            Inner = Color3.fromRGB(255, 134, 253),
        },
        -- Exact Pickaxes Close Crimson-Red button
        red = {
            Bottom = Color3.fromRGB(188, 0, 0),
            Top = Color3.fromRGB(255, 42, 42),
            HoverBottom = Color3.fromRGB(214, 18, 18),
            HoverTop = Color3.fromRGB(255, 78, 78),
            Outer = Color3.fromRGB(68, 0, 0),
            Inner = Color3.fromRGB(255, 96, 96),
        },
        -- Exact Pickaxes TopBar Orange-Gold highlight
        gold = {
            Bottom = Color3.fromRGB(255, 94, 0),
            Top = Color3.fromRGB(255, 204, 0),
            HoverBottom = Color3.fromRGB(255, 118, 28),
            HoverTop = Color3.fromRGB(255, 220, 64),
            Outer = Color3.fromRGB(22, 26, 33),
            Inner = Color3.fromRGB(255, 235, 140),
        },
    },
}

-- ============================================
-- HELPERS (FONTS, STUDS, DOUBLE STROKES, SOUND)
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

-- Exact Pickaxes Display Font (rbxassetid://12187365977 ExtraBold) with safe fallback
local function setDisplayFont(guiText)
    local ok = pcall(function()
        guiText.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
    end)
    if not ok then
        guiText.Font = Enum.Font.FredokaOne
    end
end

-- Exact Pickaxes Header / DamageInfo Font (GothamSSm Heavy / ExtraBold)
local function setGothamFont(guiText, weight)
    local w = weight or Enum.FontWeight.ExtraBold
    local ok = pcall(function()
        guiText.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", w, Enum.FontStyle.Normal)
    end)
    if not ok then
        guiText.Font = (w == Enum.FontWeight.Heavy) and Enum.Font.GothamBlack or Enum.Font.GothamBold
    end
end

-- Add Pickaxes Outer + Inner border strokes safely
local function addDoubleStroke(parent, outerColor, outerThickness, innerColor, innerThickness, innerTransparency)
    local outer = Instance.new("UIStroke")
    outer.Name = "Outer"
    outer.Color = outerColor or THEME.DarkBorder
    outer.Thickness = outerThickness or 3
    outer.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outer.Parent = parent

    local inner = nil
    if innerColor then
        inner = Instance.new("UIStroke")
        inner.Name = "Inner"
        inner.Color = innerColor
        inner.Thickness = innerThickness or 2
        inner.Transparency = innerTransparency or 0
        inner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        local ok = pcall(function()
            inner.BorderStrokePosition = Enum.BorderStrokePosition.Inner
        end)
        if ok then
            inner.Parent = parent
        else
            inner:Destroy()
            inner = nil
        end
    end

    return outer, inner
end

-- Add Pickaxes Classic Tiled Studs overlay
local function addStudsOverlay(parent, tilePx, transparency, cornerRadius, zIndex)
    local studs = Instance.new("ImageLabel")
    studs.Name = "Studs"
    studs.Size = UDim2.new(1, 0, 1, 0)
    studs.Position = UDim2.new(0.5, 0, 0.5, 0)
    studs.AnchorPoint = Vector2.new(0.5, 0.5)
    studs.BackgroundTransparency = 1
    studs.Image = ASSETS.Studs
    studs.ImageColor3 = Color3.fromRGB(255, 255, 255)
    studs.ImageTransparency = transparency or 0.75
    studs.ScaleType = Enum.ScaleType.Tile
    studs.TileSize = UDim2.new(0, tilePx or 40, 0, tilePx or 40)
    studs.ZIndex = zIndex or 1
    studs.Parent = parent

    if cornerRadius and cornerRadius > 0 then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, cornerRadius)
        c.Parent = studs
    end

    return studs
end

-- Add Pickaxes Card InnerShine overlay
local function addInnerShine(parent, transparency, cornerRadius, zIndex)
    local shine = Instance.new("ImageLabel")
    shine.Name = "InnerShine"
    shine.Size = UDim2.new(1, 0, 1, 0)
    shine.Position = UDim2.new(0.5, 0, 0.5, 0)
    shine.AnchorPoint = Vector2.new(0.5, 0.5)
    shine.BackgroundTransparency = 1
    shine.Image = ASSETS.InnerShine
    shine.ImageColor3 = Color3.fromRGB(255, 255, 255)
    shine.ImageTransparency = transparency or 0.45
    shine.ScaleType = Enum.ScaleType.Stretch
    shine.ZIndex = zIndex or 1
    shine.Parent = parent

    if cornerRadius and cornerRadius > 0 then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, cornerRadius)
        c.Parent = shine
    end

    return shine
end

-- Add thick Break & Eggs text stroke (RGB 22, 26, 33)
local function addTextOutline(label, color, thickness, transparency)
    local st = Instance.new("UIStroke")
    st.Name = "Outer"
    st.Color = color or THEME.TextOutline
    st.Thickness = thickness or 2.5
    st.Transparency = transparency or 0
    st.Parent = label
    return st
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

    -- Responsive sizing (works on landscape & portrait Android screens + PC)
    local viewport = getViewportSize()
    local windowWidth = isMobile and math.max(276, math.min(340, viewport.X - 28)) or 348
    local windowHeight = isMobile and math.max(250, math.min(470, viewport.Y - 80)) or 486
    local topBarHeight = isMobile and 56 or 58
    local buttonHeight = isMobile and 44 or 44
    local pad = 12
    local fontSize = isMobile and 15 or 15

    -- ScreenGui root
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHub"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999

    -- ============================================
    -- MAIN WINDOW (EXACT PICKAXES CHARCOAL STUDS FRAME)
    -- ============================================
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
    mainFrame.Position = UDim2.new(1, 30, 0.5, -windowHeight / 2 + 12)
    mainFrame.BackgroundColor3 = THEME.WindowBg
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = false -- Allows overlapping floating TopBar just like Pickaxes!
    mainFrame.Active = true
    mainFrame.ZIndex = 2
    mainFrame.Parent = screenGui

    local mainOuterStroke, mainInnerStroke = addDoubleStroke(
        mainFrame,
        THEME.WindowOuterStroke,
        3,
        THEME.WindowInnerStroke,
        1.5,
        0.9
    )

    -- Soft ambient drop shadow behind window
    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Size = UDim2.new(1, 36, 1, 36)
    mainShadow.Position = UDim2.new(0, -18, 0, -14)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Image = ASSETS.Shadow
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.25
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(23, 23, 277, 277)
    mainShadow.ZIndex = 0
    mainShadow.Parent = mainFrame

    -- Clipped body layer for tiled Studs background (exact 50x50 TileSize from Pickaxes!)
    local bodyClip = Instance.new("Frame")
    bodyClip.Name = "BodyBackground"
    bodyClip.Size = UDim2.new(1, 0, 1, 0)
    bodyClip.BackgroundTransparency = 1
    bodyClip.ClipsDescendants = true
    bodyClip.ZIndex = 2
    bodyClip.Parent = mainFrame

    local mainStuds = addStudsOverlay(bodyClip, 50, 0.75, 0, 2)

    -- ============================================
    -- FLOATING OVERLAPPING ORANGE-GOLD TOPBAR (EXACT PICKAXES HEADER)
    -- ============================================
    local header = Instance.new("Frame")
    header.Name = "TopBar"
    header.Size = UDim2.new(1, 6, 0, topBarHeight)
    header.Position = UDim2.new(0.5, 0, 0, 0)
    header.AnchorPoint = Vector2.new(0.5, 0.5)
    header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    header.BorderSizePixel = 0
    header.ClipsDescendants = false
    header.Active = true
    header.ZIndex = 20
    header.Parent = mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 8)
    headerCorner.Parent = header

    local headerGrad = Instance.new("UIGradient")
    headerGrad.Name = "UiGradient"
    headerGrad.Rotation = 0
    headerGrad.Color = THEME.TopBarGrad
    headerGrad.Parent = header

    addDoubleStroke(header, THEME.TopBarOuterStroke, 3, THEME.TopBarInnerStroke, 2, 0)

    -- Exact Pickaxes 40x40 Studs on TopBar
    addStudsOverlay(header, 40, 0.75, 8, 21)

    -- Exact Pickaxes Diagonal Gleaming Shine CanvasGroup (3 angled bars @ 30 deg)
    local shineHolder = Instance.new("CanvasGroup")
    shineHolder.Name = "Shine"
    shineHolder.Size = UDim2.new(1, 0, 0.96, 0)
    shineHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
    shineHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    shineHolder.BackgroundTransparency = 1
    shineHolder.BorderSizePixel = 0
    shineHolder.ClipsDescendants = true
    shineHolder.ZIndex = 21
    shineHolder.Parent = header

    local shineCorner = Instance.new("UICorner")
    shineCorner.CornerRadius = UDim.new(0, 8)
    shineCorner.Parent = shineHolder

    local shineMaskGrad = Instance.new("UIGradient")
    shineMaskGrad.Rotation = -90
    shineMaskGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.0, 1.0),
        NumberSequenceKeypoint.new(0.5, 0.25),
        NumberSequenceKeypoint.new(1.0, 1.0),
    })
    shineMaskGrad.Parent = shineHolder

    local shineBars = {}
    local shineSpecs = {
        { x = 0.50, w = 0.050 },
        { x = 0.60, w = 0.075 },
        { x = 0.70, w = 0.050 },
    }
    for i, spec in ipairs(shineSpecs) do
        local bar = Instance.new("Frame")
        bar.Name = "Shine_" .. tostring(i)
        bar.Size = UDim2.new(spec.w, 0, 2, 0)
        bar.Position = UDim2.new(spec.x, 0, 0.5, 0)
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Rotation = 30
        bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        bar.BackgroundTransparency = 0.2
        bar.BorderSizePixel = 0
        bar.ZIndex = 21
        bar.Parent = shineHolder
        table.insert(shineBars, { frame = bar, offset = (spec.x - 0.60) })
    end

    -- Double-Layered Embossed 3D Title (exact Pickaxes TopBar.Title + Title.Inner!)
    local titleBack = Instance.new("TextLabel")
    titleBack.Name = "Title"
    titleBack.Size = UDim2.new(1, -104, 0, 28)
    titleBack.Position = UDim2.new(0, 14, 0, 6)
    titleBack.BackgroundTransparency = 1
    titleBack.Text = "SynceHub"
    titleBack.TextColor3 = THEME.TextOutline
    setGothamFont(titleBack, Enum.FontWeight.Heavy)
    titleBack.TextSize = 23
    titleBack.TextXAlignment = Enum.TextXAlignment.Left
    titleBack.TextYAlignment = Enum.TextYAlignment.Center
    titleBack.ZIndex = 23
    titleBack.Parent = header
    addTextOutline(titleBack, THEME.DarkBorder, 2.8, 0)

    local titleFront = Instance.new("TextLabel")
    titleFront.Name = "Inner"
    titleFront.Size = UDim2.new(1, 0, 1, 0)
    titleFront.Position = UDim2.new(0.5, 0, 0.42, 0)
    titleFront.AnchorPoint = Vector2.new(0.5, 0.5)
    titleFront.BackgroundTransparency = 1
    titleFront.Text = "SynceHub"
    titleFront.TextColor3 = THEME.TextWhite
    setGothamFont(titleFront, Enum.FontWeight.Heavy)
    titleFront.TextSize = 23
    titleFront.TextXAlignment = Enum.TextXAlignment.Left
    titleFront.TextYAlignment = Enum.TextYAlignment.Center
    titleFront.ZIndex = 24
    titleFront.Parent = titleBack
    addTextOutline(titleFront, THEME.DarkBorder, 2.4, 0)

    -- Compact DamageInfo-style Subtitle Pill under Title
    local subPill = Instance.new("Frame")
    subPill.Name = "SubtitlePill"
    subPill.Size = UDim2.new(0, 178, 0, 17)
    subPill.Position = UDim2.new(0, 14, 1, -21)
    subPill.BackgroundColor3 = THEME.DamageInfoBg
    subPill.BackgroundTransparency = 0.5
    subPill.BorderSizePixel = 0
    subPill.ZIndex = 23
    subPill.Parent = header

    local subPillCorner = Instance.new("UICorner")
    subPillCorner.CornerRadius = UDim.new(0, 6)
    subPillCorner.Parent = subPill

    local subPillStroke = Instance.new("UIStroke")
    subPillStroke.Color = THEME.DarkBorder
    subPillStroke.Thickness = 2
    subPillStroke.Parent = subPill

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -8, 1, 0)
    subtitleLabel.Position = UDim2.new(0, 4, 0, 0)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = (gameName or "Coordinate Tracker") .. " " .. tostring(version or "")
    subtitleLabel.TextColor3 = THEME.TextWhite
    setGothamFont(subtitleLabel, Enum.FontWeight.ExtraBold)
    subtitleLabel.TextSize = 10
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.ZIndex = 24
    subtitleLabel.Parent = subPill

    -- Exact Pickaxes Square Header Buttons (Minimize "-" & Close "X")
    local function createHeaderSquareBtn(name, symbolText, offsetX, variantKey, textOutlineColor)
        local style = THEME.Variants[variantKey]
        local btnSize = topBarHeight - 16

        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, btnSize, 0, btnSize)
        btn.Position = UDim2.new(1, offsetX, 0.5, 0)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 25
        btn.Parent = header

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn

        local btnGrad = Instance.new("UIGradient")
        btnGrad.Name = "UiGradient"
        btnGrad.Rotation = -90
        btnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Bottom),
            ColorSequenceKeypoint.new(1, style.Top),
        })
        btnGrad.Parent = btn

        addDoubleStroke(btn, style.Outer, 3, style.Inner, 1.5, 0)
        addStudsOverlay(btn, 40, 0.75, 6, 26)

        local btnScale = Instance.new("UIScale")
        btnScale.Scale = 1
        btnScale.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Title"
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.Position = UDim2.new(0.5, 0, 0.5, 0)
        lbl.AnchorPoint = Vector2.new(0.5, 0.5)
        lbl.BackgroundTransparency = 1
        lbl.Text = symbolText
        lbl.TextColor3 = THEME.TextWhite
        setGothamFont(lbl, Enum.FontWeight.ExtraBold)
        lbl.TextSize = 22
        lbl.ZIndex = 27
        lbl.Parent = btn
        addTextOutline(lbl, textOutlineColor or style.Outer, 3, 0.2)

        btn.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(btnScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.90 }):Play()
            end
        end)
        btn.InputEnded:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(btnScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
            end
        end)
        btn.MouseEnter:Connect(function()
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.HoverBottom),
                ColorSequenceKeypoint.new(1, style.HoverTop),
            })
            TweenService:Create(btnScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1.06 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Bottom),
                ColorSequenceKeypoint.new(1, style.Top),
            })
            TweenService:Create(btnScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
        end)

        return btn, lbl
    end

    local closeBtn = createHeaderSquareBtn("Close", "X", -(topBarHeight * 0.5) - 2, "red", Color3.fromRGB(68, 0, 0))
    local minimizeBtn, minimizeLbl = createHeaderSquareBtn("Minimize", "−", -(topBarHeight * 0.5) - (topBarHeight - 8), "blue", THEME.TextOutline)

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- SCROLL CONTAINER (EXACT PICKAXES SCROLLBAR)
    -- ============================================
    local contentTopOffset = math.floor(topBarHeight * 0.5) + 8
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ScrollingFrame"
    scrollFrame.Size = UDim2.new(1, -6, 1, -(contentTopOffset + 6))
    scrollFrame.Position = UDim2.new(0, 3, 0, contentTopOffset)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 5
    scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    scrollFrame.ScrollBarImageTransparency = 0.25
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ClipsDescendants = true
    scrollFrame.ZIndex = 6
    scrollFrame.Parent = mainFrame

    local scrollPadding = Instance.new("UIPadding")
    scrollPadding.PaddingLeft = UDim.new(0, pad)
    scrollPadding.PaddingRight = UDim.new(0, pad + 4)
    scrollPadding.PaddingTop = UDim.new(0, 6)
    scrollPadding.PaddingBottom = UDim.new(0, pad + 6)
    scrollPadding.Parent = scrollFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 10)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollFrame

    local layoutOrder = 0
    local function nextOrder()
        layoutOrder = layoutOrder + 1
        return layoutOrder
    end

    -- ============================================
    -- PICKAXE-STYLE CONFIRMATION DIALOG
    -- ============================================
    local confirmOpen = false

    local function showConfirmDialog()
        if confirmOpen or mainFrame:FindFirstChild("ConfirmOverlay") then
            return
        end
        confirmOpen = true

        if isMinimized then
            isMinimized = false
            scrollFrame.Visible = true
            bodyClip.Visible = true
            mainShadow.Visible = true
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.9 end
            TweenService:Create(mainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
                Size = fullSize,
            }):Play()
            minimizeLbl.Text = "−"
            task.wait(0.26)
        end

        if not mainFrame.Parent then
            confirmOpen = false
            return
        end

        local overlay = Instance.new("Frame")
        overlay.Name = "ConfirmOverlay"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 1
        overlay.BorderSizePixel = 0
        overlay.ZIndex = 2000
        overlay.Parent = mainFrame

        local blocker = Instance.new("TextButton")
        blocker.Size = UDim2.new(1, 0, 1, 0)
        blocker.BackgroundTransparency = 1
        blocker.Text = ""
        blocker.Active = true
        blocker.AutoButtonColor = false
        blocker.ZIndex = 2000
        blocker.Parent = overlay

        local dialogWidth = math.min(286, windowWidth - 24)
        local dialogHeight = 172

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, dialogWidth, 0, dialogHeight)
        dialog.Position = UDim2.new(0.5, 0, 0.5, 8)
        dialog.AnchorPoint = Vector2.new(0.5, 0.5)
        dialog.BackgroundColor3 = THEME.WindowBg
        dialog.BackgroundTransparency = 1
        dialog.BorderSizePixel = 0
        dialog.ClipsDescendants = false
        dialog.ZIndex = 2002
        dialog.Parent = overlay

        local dialogOuter, dialogInner = addDoubleStroke(
            dialog,
            THEME.WindowOuterStroke,
            3,
            THEME.WindowInnerStroke,
            1.5,
            0.9
        )
        dialogOuter.Transparency = 1
        if dialogInner then dialogInner.Transparency = 1 end

        local dialogBgClip = Instance.new("Frame")
        dialogBgClip.Size = UDim2.new(1, 0, 1, 0)
        dialogBgClip.BackgroundTransparency = 1
        dialogBgClip.ClipsDescendants = true
        dialogBgClip.ZIndex = 2002
        dialogBgClip.Parent = dialog

        local dialogStuds = addStudsOverlay(dialogBgClip, 44, 1, 0, 2002)

        -- Mini overlapping Pickaxes Orange-Gold TopBar on Dialog
        local dBar = Instance.new("Frame")
        dBar.Size = UDim2.new(1, 6, 0, 38)
        dBar.Position = UDim2.new(0.5, 0, 0, 0)
        dBar.AnchorPoint = Vector2.new(0.5, 0.5)
        dBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dBar.BorderSizePixel = 0
        dBar.ZIndex = 2004
        dBar.Parent = dialog

        local dBarCorner = Instance.new("UICorner")
        dBarCorner.CornerRadius = UDim.new(0, 8)
        dBarCorner.Parent = dBar

        local dBarGrad = Instance.new("UIGradient")
        dBarGrad.Color = THEME.TopBarGrad
        dBarGrad.Parent = dBar

        addDoubleStroke(dBar, THEME.TopBarOuterStroke, 3, THEME.TopBarInnerStroke, 2, 0)
        addStudsOverlay(dBar, 40, 0.75, 8, 2005)

        local dTitle = Instance.new("TextLabel")
        dTitle.Size = UDim2.new(1, -20, 1, 0)
        dTitle.Position = UDim2.new(0, 12, 0, 0)
        dTitle.BackgroundTransparency = 1
        dTitle.Text = "CLOSE SYNCEHUB?"
        dTitle.TextColor3 = THEME.TextWhite
        setGothamFont(dTitle, Enum.FontWeight.Heavy)
        dTitle.TextSize = 16
        dTitle.TextXAlignment = Enum.TextXAlignment.Left
        dTitle.ZIndex = 2006
        dTitle.Parent = dBar
        addTextOutline(dTitle, THEME.DarkBorder, 2.5, 0)

        -- Spinning Pickaxes Sunray Emblem + Icon
        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.new(0, 52, 0, 52)
        iconBox.Position = UDim2.new(0, 14, 0, 30)
        iconBox.BackgroundColor3 = THEME.CardBg
        iconBox.BorderSizePixel = 0
        iconBox.ClipsDescendants = true
        iconBox.ZIndex = 2004
        iconBox.Parent = dialog

        local iconBoxCorner = Instance.new("UICorner")
        iconBoxCorner.CornerRadius = UDim.new(0, 8)
        iconBoxCorner.Parent = iconBox

        local iconBoxGrad = Instance.new("UIGradient")
        iconBoxGrad.Rotation = -90
        iconBoxGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 89, 89)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 190)),
        })
        iconBoxGrad.Parent = iconBox

        local iconBoxStroke = Instance.new("UIStroke")
        iconBoxStroke.Color = THEME.DarkBorder
        iconBoxStroke.Thickness = 3
        iconBoxStroke.Parent = iconBox

        local sunray = Instance.new("ImageLabel")
        sunray.Size = UDim2.new(1.35, 0, 1.35, 0)
        sunray.Position = UDim2.new(0.5, 0, 0.5, 0)
        sunray.AnchorPoint = Vector2.new(0.5, 0.5)
        sunray.BackgroundTransparency = 1
        sunray.Image = ASSETS.Sunray
        sunray.ImageTransparency = 0.3
        sunray.ZIndex = 2005
        sunray.Parent = iconBox

        local dIcon = Instance.new("ImageLabel")
        dIcon.Size = UDim2.new(0, 28, 0, 28)
        dIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
        dIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        dIcon.BackgroundTransparency = 1
        dIcon.Image = ASSETS.DialogClose
        dIcon.ImageColor3 = THEME.TextWhite
        dIcon.ZIndex = 2006
        dIcon.Parent = iconBox

        local sunraySpinConn = RunService.RenderStepped:Connect(function(dt)
            if not overlay.Parent then
                return
            end
            sunray.Rotation = (sunray.Rotation + dt * 36) % 360
        end)

        -- Description inside DamageInfo pill
        local descBox = Instance.new("Frame")
        descBox.Size = UDim2.new(1, -88, 0, 52)
        descBox.Position = UDim2.new(0, 74, 0, 30)
        descBox.BackgroundColor3 = THEME.DamageInfoBg
        descBox.BackgroundTransparency = 0.5
        descBox.BorderSizePixel = 0
        descBox.ZIndex = 2004
        descBox.Parent = dialog

        local descCorner = Instance.new("UICorner")
        descCorner.CornerRadius = UDim.new(0, 8)
        descCorner.Parent = descBox

        local descStroke = Instance.new("UIStroke")
        descStroke.Color = THEME.DarkBorder
        descStroke.Thickness = 2.5
        descStroke.Parent = descBox

        local dialogDesc = Instance.new("TextLabel")
        dialogDesc.Size = UDim2.new(1, -12, 1, -6)
        dialogDesc.Position = UDim2.new(0, 6, 0, 3)
        dialogDesc.BackgroundTransparency = 1
        dialogDesc.Text = "Close window and reset WalkSpeed to default?"
        dialogDesc.TextColor3 = THEME.TextWhite
        setGothamFont(dialogDesc, Enum.FontWeight.ExtraBold)
        dialogDesc.TextSize = 12
        dialogDesc.TextWrapped = true
        dialogDesc.TextXAlignment = Enum.TextXAlignment.Left
        dialogDesc.TextYAlignment = Enum.TextYAlignment.Center
        dialogDesc.ZIndex = 2005
        dialogDesc.Parent = descBox

        -- Action buttons (Exact Pickaxes Blue Cancel & Red Close Studs Buttons)
        local btnContainer = Instance.new("Frame")
        btnContainer.Size = UDim2.new(1, -28, 0, 40)
        btnContainer.Position = UDim2.new(0, 14, 1, -54)
        btnContainer.BackgroundTransparency = 1
        btnContainer.ZIndex = 2004
        btnContainer.Parent = dialog

        local function makeDialogBtn(text, posX, variantKey)
            local st = THEME.Variants[variantKey]
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0.47, 0, 1, 0)
            btn.Position = UDim2.new(posX, 0, 0, 0)
            btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.ZIndex = 2005
            btn.Parent = btnContainer

            local bCorner = Instance.new("UICorner")
            bCorner.CornerRadius = UDim.new(0, 8)
            bCorner.Parent = btn

            local bGrad = Instance.new("UIGradient")
            bGrad.Rotation = -90
            bGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Bottom),
                ColorSequenceKeypoint.new(1, st.Top),
            })
            bGrad.Parent = btn

            addDoubleStroke(btn, st.Outer, 3, st.Inner, 2, 0)
            addStudsOverlay(btn, 40, 0.75, 8, 2006)

            local bScale = Instance.new("UIScale")
            bScale.Parent = btn

            local bLbl = Instance.new("TextLabel")
            bLbl.Size = UDim2.new(1, 0, 1, 0)
            bLbl.BackgroundTransparency = 1
            bLbl.Text = text
            bLbl.TextColor3 = THEME.TextWhite
            setDisplayFont(bLbl)
            bLbl.TextSize = 15
            bLbl.ZIndex = 2007
            bLbl.Parent = btn
            addTextOutline(bLbl, THEME.TextOutline, 2.5, 0)

            btn.InputBegan:Connect(function(input)
                if isPointerInput(input) then
                    TweenService:Create(bScale, TweenInfo.new(0.08), { Scale = 0.94 }):Play()
                end
            end)
            btn.InputEnded:Connect(function(input)
                if isPointerInput(input) then
                    TweenService:Create(bScale, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = 1 }):Play()
                end
            end)

            return btn
        end

        local cancelBtn = makeDialogBtn("Cancel", 0, "blue")
        local confirmBtn = makeDialogBtn("Close", 0.53, "red")

        -- Animate dialog in
        TweenService:Create(overlay, TweenInfo.new(0.2, Enum.EasingStyle.Quint), { BackgroundTransparency = 0.45 }):Play()
        TweenService:Create(dialog, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(dialogStuds, TweenInfo.new(0.2), { ImageTransparency = 0.75 }):Play()
        TweenService:Create(dialogOuter, TweenInfo.new(0.2), { Transparency = 0 }):Play()
        if dialogInner then
            TweenService:Create(dialogInner, TweenInfo.new(0.2), { Transparency = 0.9 }):Play()
        end

        playSound(SOUNDS.Click, 0.3)

        local isClosing = false
        local function dismissDialog(shouldDestroy)
            if isClosing then
                return
            end
            isClosing = true

            if sunraySpinConn then
                pcall(function() sunraySpinConn:Disconnect() end)
                sunraySpinConn = nil
            end

            playSound(SOUNDS.Click, shouldDestroy and 0.4 or 0.3)
            TweenService:Create(overlay, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialog, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialogStuds, TweenInfo.new(0.16), { ImageTransparency = 1 }):Play()
            TweenService:Create(dialogOuter, TweenInfo.new(0.16), { Transparency = 1 }):Play()
            if dialogInner then
                TweenService:Create(dialogInner, TweenInfo.new(0.16), { Transparency = 1 }):Play()
            end

            task.wait(0.17)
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

        if isMinimized then
            scrollFrame.Visible = false
            bodyClip.Visible = false
            mainShadow.Visible = false
            mainFrame.BackgroundTransparency = 1
            mainOuterStroke.Transparency = 1
            if mainInnerStroke then mainInnerStroke.Transparency = 1 end
            TweenService:Create(mainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, windowWidth, 0, math.floor(topBarHeight * 0.5) + 4),
            }):Play()
            minimizeLbl.Text = "+"
        else
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.9 end
            bodyClip.Visible = true
            mainShadow.Visible = true
            local tw = TweenService:Create(mainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = fullSize,
            })
            tw:Play()
            task.delay(0.08, function()
                if not isMinimized and scrollFrame.Parent then
                    scrollFrame.Visible = true
                end
            end)
            minimizeLbl.Text = "−"
        end
    end)

    -- ============================================
    -- BREAK & EGGS PICKAXE UI COMPONENT BUILDERS
    -- ============================================

    -- Section Divider styled like Pickaxes Rarity Header
    local function createSection(name, rarityKey)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 24)
        row.BackgroundTransparency = 1
        row.LayoutOrder = nextOrder()
        row.ZIndex = 7
        row.Parent = scrollFrame

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 140, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.upper(name)
        lbl.TextColor3 = THEME.TextWhite
        setDisplayFont(lbl)
        lbl.TextSize = 14
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 9
        lbl.Parent = row
        addTextOutline(lbl, THEME.TextOutline, 2.5, 0)

        local gradSeq = THEME.SectionGradients[rarityKey or "uncommon"]
        if gradSeq then
            local lblGrad = Instance.new("UIGradient")
            lblGrad.Rotation = -90
            lblGrad.Color = gradSeq
            lblGrad.Parent = lbl
        end

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, -102, 0, 4)
        line.Position = UDim2.new(0, 98, 0.5, -2)
        line.BackgroundColor3 = THEME.DamageInfoBg
        line.BackgroundTransparency = 0.45
        line.BorderSizePixel = 0
        line.ZIndex = 7
        line.Parent = row

        local lineCorner = Instance.new("UICorner")
        lineCorner.CornerRadius = UDim.new(1, 0)
        lineCorner.Parent = line

        local lineStroke = Instance.new("UIStroke")
        lineStroke.Color = THEME.DarkBorder
        lineStroke.Thickness = 1.5
        lineStroke.Parent = line

        return row
    end

    -- Exact Pickaxes Equip / Purchase / Robux / Close Studs Action Button
    local function createButton(labelText, onClick, iconId, variantKey)
        local style = THEME.Variants[variantKey or "lime"]

        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, buttonHeight + 4)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder()
        wrap.ZIndex = 7
        wrap.Parent = scrollFrame

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -4, 0, buttonHeight)
        btn.Position = UDim2.new(0.5, 0, 0.5, 0)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ClipsDescendants = true
        btn.ZIndex = 8
        btn.Parent = wrap

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn

        local btnGrad = Instance.new("UIGradient")
        btnGrad.Name = "UiGradient"
        btnGrad.Rotation = -90
        btnGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Bottom),
            ColorSequenceKeypoint.new(1, style.Top),
        })
        btnGrad.Parent = btn

        local outerStroke, innerStroke = addDoubleStroke(btn, style.Outer, 3, style.Inner, 2, 0)
        addStudsOverlay(btn, 40, 0.75, 8, 9)
        addInnerShine(btn, 0.65, 8, 9)

        local btnScale = Instance.new("UIScale")
        btnScale.Scale = 1
        btnScale.Parent = btn

        -- DamageInfo-style dark icon pill on the right
        if iconId then
            local badge = Instance.new("Frame")
            badge.Size = UDim2.new(0, 30, 0, 30)
            badge.Position = UDim2.new(1, -39, 0.5, -15)
            badge.BackgroundColor3 = THEME.DamageInfoBg
            badge.BackgroundTransparency = 0.5
            badge.BorderSizePixel = 0
            badge.ZIndex = 10
            badge.Parent = btn

            local badgeCorner = Instance.new("UICorner")
            badgeCorner.CornerRadius = UDim.new(0, 7)
            badgeCorner.Parent = badge

            local badgeStroke = Instance.new("UIStroke")
            badgeStroke.Color = THEME.DarkBorder
            badgeStroke.Thickness = 2
            badgeStroke.Parent = badge

            local icon = Instance.new("ImageLabel")
            icon.Size = UDim2.new(0, 18, 0, 18)
            icon.Position = UDim2.new(0.5, 0, 0.5, 0)
            icon.AnchorPoint = Vector2.new(0.5, 0.5)
            icon.BackgroundTransparency = 1
            icon.Image = iconId
            icon.ImageColor3 = THEME.TextWhite
            icon.ZIndex = 11
            icon.Parent = badge
        end

        local label = Instance.new("TextLabel")
        label.Name = "Title"
        label.Size = UDim2.new(1, -56, 1, 0)
        label.Position = UDim2.new(0, 14, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.ZIndex = 11
        label.Parent = btn
        addTextOutline(label, THEME.TextOutline, 2.5, 0)

        -- Snappy tactile Pickaxes bounce physics
        btn.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(btnScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.96 }):Play()
            end
        end)

        btn.InputEnded:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(btnScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
            end
        end)

        btn.MouseEnter:Connect(function()
            if btn:GetAttribute("LockColor") then return end
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.HoverBottom),
                ColorSequenceKeypoint.new(1, style.HoverTop),
            })
        end)

        btn.MouseLeave:Connect(function()
            if btn:GetAttribute("LockColor") then return end
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Bottom),
                ColorSequenceKeypoint.new(1, style.Top),
            })
            TweenService:Create(btnScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
        end)

        btn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.4)
            if onClick then
                onClick()
            end
        end)

        local function setHighlight(active)
            btn:SetAttribute("LockColor", active)
            local st = active and THEME.Variants.gold or style
            outerStroke.Color = st.Outer
            if innerStroke then innerStroke.Color = st.Inner end
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Bottom),
                ColorSequenceKeypoint.new(1, st.Top),
            })
        end

        return btn, label, setHighlight
    end

    -- Exact Pickaxes Container + DamageInfo Coordinate Input Card
    local coordTextBox = nil
    local function createCoordinateBox(labelText)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 86)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder()
        wrap.ZIndex = 7
        wrap.Parent = scrollFrame

        local card = Instance.new("Frame")
        card.Name = "Container"
        card.Size = UDim2.new(1, -4, 1, -4)
        card.Position = UDim2.new(0.5, 0, 0.5, 0)
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.BackgroundColor3 = THEME.CardBg
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 8
        card.Parent = wrap

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 8)
        cardCorner.Parent = card

        addDoubleStroke(card, THEME.DarkBorder, 3, Color3.fromRGB(255, 255, 255), 1.5, 0.85)
        addStudsOverlay(card, 40, 0.75, 8, 9)
        addInnerShine(card, 0.45, 8, 9)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -24, 0, 22)
        label.Position = UDim2.new(0, 12, 0, 8)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = 15
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 10
        label.Parent = card
        addTextOutline(label, THEME.TextOutline, 2.5, 0)

        -- Exact Pickaxes DamageInfo dark translucent pill for coordinate input
        local well = Instance.new("Frame")
        well.Name = "DamageInfo"
        well.Size = UDim2.new(1, -24, 0, 38)
        well.Position = UDim2.new(0, 12, 0, 34)
        well.BackgroundColor3 = THEME.DamageInfoBg
        well.BackgroundTransparency = 0.5
        well.BorderSizePixel = 0
        well.ClipsDescendants = true
        well.ZIndex = 10
        well.Parent = card

        local wellCorner = Instance.new("UICorner")
        wellCorner.CornerRadius = UDim.new(0, 8)
        wellCorner.Parent = well

        local wellStroke = Instance.new("UIStroke")
        wellStroke.Name = "Outer"
        wellStroke.Color = THEME.DarkBorder
        wellStroke.Thickness = 3
        wellStroke.Parent = well

        local textBox = Instance.new("TextBox")
        textBox.Size = UDim2.new(1, 0, 1, 0)
        textBox.BackgroundTransparency = 1
        textBox.Text = Config.CoordinateText or ""
        textBox.TextColor3 = THEME.TextWhite
        setGothamFont(textBox, Enum.FontWeight.ExtraBold)
        textBox.TextSize = 13
        textBox.PlaceholderText = "X: 0.00 | Y: 0.00 | Z: 0.00"
        textBox.PlaceholderColor3 = Color3.fromRGB(175, 185, 195)
        textBox.ClearTextOnFocus = false
        textBox.ClipsDescendants = true
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.ZIndex = 11
        textBox.Parent = well

        local boxPad = Instance.new("UIPadding")
        boxPad.PaddingLeft = UDim.new(0, 10)
        boxPad.PaddingRight = UDim.new(0, 10)
        boxPad.Parent = textBox

        textBox.Focused:Connect(function()
            TweenService:Create(wellStroke, TweenInfo.new(0.16), { Color = Color3.fromRGB(255, 204, 0) }):Play()
        end)
        textBox.FocusLost:Connect(function()
            TweenService:Create(wellStroke, TweenInfo.new(0.16), { Color = THEME.DarkBorder }):Play()
        end)

        textBox:GetPropertyChangedSignal("Text"):Connect(function()
            Config.CoordinateText = textBox.Text
        end)

        coordTextBox = textBox
        return textBox
    end

    -- Exact Pickaxes Container + DamageInfo WalkSpeed Slider Card
    local function createSlider(labelText, minVal, maxVal, configKey, onChange, onCommit)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 74)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder()
        wrap.ZIndex = 7
        wrap.Parent = scrollFrame

        local card = Instance.new("Frame")
        card.Name = "Container"
        card.Size = UDim2.new(1, -4, 1, -4)
        card.Position = UDim2.new(0.5, 0, 0.5, 0)
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.BackgroundColor3 = THEME.CardBg
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 8
        card.Parent = wrap

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 8)
        cardCorner.Parent = card

        addDoubleStroke(card, THEME.DarkBorder, 3, Color3.fromRGB(255, 255, 255), 1.5, 0.85)
        addStudsOverlay(card, 40, 0.75, 8, 9)
        addInnerShine(card, 0.45, 8, 9)

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 24)
        label.Position = UDim2.new(0, 12, 0, 8)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = 15
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 10
        label.Parent = card
        addTextOutline(label, THEME.TextOutline, 2.5, 0)

        local initialVal = math.clamp(tonumber(Config[configKey]) or minVal, minVal, maxVal)
        Config[configKey] = initialVal

        -- Exact DamageInfo dark pill for numeric speed display/input
        local valueBox = Instance.new("TextBox")
        valueBox.Name = "DamageInfo"
        valueBox.Size = UDim2.new(0, 62, 0, 24)
        valueBox.Position = UDim2.new(1, -74, 0, 8)
        valueBox.BackgroundColor3 = THEME.DamageInfoBg
        valueBox.BackgroundTransparency = 0.5
        valueBox.Text = tostring(initialVal)
        valueBox.TextColor3 = THEME.TextWhite
        setGothamFont(valueBox, Enum.FontWeight.ExtraBold)
        valueBox.TextSize = 14
        valueBox.TextXAlignment = Enum.TextXAlignment.Center
        valueBox.ClearTextOnFocus = false
        valueBox.ZIndex = 10
        valueBox.Parent = card

        local valueCorner = Instance.new("UICorner")
        valueCorner.CornerRadius = UDim.new(0, 8)
        valueCorner.Parent = valueBox

        local valueStroke = Instance.new("UIStroke")
        valueStroke.Color = THEME.DarkBorder
        valueStroke.Thickness = 2.5
        valueStroke.Parent = valueBox

        -- Wide mobile touch hit-area (prevents ScrollingFrame from stealing touch drag)
        local hitArea = Instance.new("TextButton")
        hitArea.Size = UDim2.new(1, -24, 0, 28)
        hitArea.Position = UDim2.new(0, 12, 1, -30)
        hitArea.BackgroundTransparency = 1
        hitArea.Text = ""
        hitArea.AutoButtonColor = false
        hitArea.ZIndex = 10
        hitArea.Parent = card

        -- Dark DamageInfo-styled slider track
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 10)
        bar.Position = UDim2.new(0, 0, 0.5, -5)
        bar.BackgroundColor3 = THEME.DamageInfoBg
        bar.BackgroundTransparency = 0.5
        bar.BorderSizePixel = 0
        bar.ZIndex = 10
        bar.Parent = hitArea

        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(1, 0)
        barCorner.Parent = bar

        local barStroke = Instance.new("UIStroke")
        barStroke.Color = THEME.DarkBorder
        barStroke.Thickness = 2.5
        barStroke.Parent = bar

        local initialPct = (initialVal - minVal) / (maxVal - minVal)

        -- Pickaxes Lime-Green Equip Gradient Fill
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
            ColorSequenceKeypoint.new(0, Color3.fromRGB(51, 213, 78)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 255, 0)),
        })
        fillGrad.Parent = fill

        -- Pickaxes Orange-Gold TopBar Thumb Knob
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 20, 0, 20)
        knob.Position = UDim2.new(initialPct, -10, 0.5, -10)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.ZIndex = 12
        knob.Parent = bar

        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(0, 6)
        knobCorner.Parent = knob

        local knobGrad = Instance.new("UIGradient")
        knobGrad.Rotation = -90
        knobGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 94, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 204, 0)),
        })
        knobGrad.Parent = knob

        addDoubleStroke(knob, THEME.DarkBorder, 2.5, Color3.fromRGB(255, 240, 175), 1.5, 0)

        local function applyValue(val, isLiveDrag)
            val = math.clamp(math.floor(val + 0.5), minVal, maxVal)
            local changed = (val ~= Config[configKey])
            Config[configKey] = val
            valueBox.Text = tostring(val)

            local pct = (val - minVal) / (maxVal - minVal)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, -10, 0.5, -10)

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
    createSection("TELEPORT", "uncommon")

    createCoordinateBox("Coordinates")

    createButton("Get Position", function()
        local pos = Feature.getPosition()
        if coordTextBox and pos then
            coordTextBox.Text = pos
        end
    end, ASSETS.GetPosition, "lime")

    createButton("Teleport to Coordinates", function()
        Feature.teleportToCoordinates()
    end, ASSETS.Teleport, "lime")

    createButton("Copy Coordinates", function()
        Feature.copyCoordinates()
    end, ASSETS.CopyCoords, "blue")

    createButton("Copy Teleport Script", function()
        Feature.copyTeleportScript()
    end, ASSETS.CopyScript, "blue")

    createButton("Clear Coordinates", function()
        Feature.clearCoordinates()
        if coordTextBox then
            coordTextBox.Text = ""
        end
    end, ASSETS.Clear, "red")

    createSection("PLAYER", "rare")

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

    createSection("ACTIONS", "celestial")

    createButton("Rejoin Server", function()
        Feature.rejoinServer()
    end, ASSETS.Rejoin, "blue")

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
    end, ASSETS.Keybind, "purple")

    createButton("Destroy UI", function()
        destroyHub()
    end, ASSETS.Destroy, "red")

    -- ============================================
    -- WINDOW DRAGGING (MULTI-TOUCH & BOUNDS CLAMPED)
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

            local halfTop = math.ceil(topBarHeight * 0.5) + 4
            local clampedX = math.clamp(rawX, -absSize.X + 84, bounds.X - 84)
            local clampedY = math.clamp(rawY, halfTop, math.max(halfTop, bounds.Y - halfTop))

            mainFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
        end
    end))

    trackConnection("DragEnd", UserInputService.InputEnded:Connect(function(input)
        if windowDragInput and (input == windowDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            windowDragInput = nil
        end
    end))

    -- ============================================
    -- TOPBAR DIAGONAL SHINE SWEEP ANIMATION
    -- ============================================
    local shineClock = 0
    trackConnection("TopBarShine", RunService.RenderStepped:Connect(function(dt)
        if not screenGui.Parent or not mainFrame.Visible then
            return
        end
        shineClock = (shineClock + dt * 0.24) % 1.8
        local center = -0.35 + shineClock
        for _, item in ipairs(shineBars) do
            item.frame.Position = UDim2.new(center + item.offset, 0, 0.5, 0)
        end
    end))

    -- ============================================
    -- PARENT GUI
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    -- ============================================
    -- PICKAXE-STYLE MOBILE FLOATING SHOW/HIDE BUTTON
    -- ============================================
    local mobileBtnText = nil
    local mobileBtnIcon = nil

    local function syncMobileButton()
        if not mobileBtnText or not mobileBtnIcon then
            return
        end
        if mainFrame.Visible then
            mobileBtnText.Text = "Hide"
            mobileBtnIcon.Image = ASSETS.MobileHide
        else
            mobileBtnText.Text = "Show"
            mobileBtnIcon.Image = ASSETS.MobileShow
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
        mobileBtn.Size = UDim2.new(0, 112, 0, 40)
        mobileBtn.Position = UDim2.new(0, -130, 0, 14)
        mobileBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        mobileBtn.BackgroundTransparency = 1
        mobileBtn.BorderSizePixel = 0
        mobileBtn.ClipsDescendants = true
        mobileBtn.ZIndex = 50
        mobileBtn.Parent = screenGui

        local mCorner = Instance.new("UICorner")
        mCorner.CornerRadius = UDim.new(0, 8)
        mCorner.Parent = mobileBtn

        local mGrad = Instance.new("UIGradient")
        mGrad.Rotation = 0
        mGrad.Color = THEME.TopBarGrad
        mGrad.Parent = mobileBtn

        local mOuter, mInner = addDoubleStroke(mobileBtn, THEME.TopBarOuterStroke, 3, Color3.fromRGB(255, 232, 148), 1.5, 0)
        mOuter.Transparency = 1
        if mInner then mInner.Transparency = 1 end

        local mStuds = addStudsOverlay(mobileBtn, 40, 1, 8, 51)

        local mScale = Instance.new("UIScale")
        mScale.Parent = mobileBtn

        local mIconBg = Instance.new("Frame")
        mIconBg.Size = UDim2.new(0, 26, 0, 26)
        mIconBg.Position = UDim2.new(0, 7, 0.5, -13)
        mIconBg.BackgroundColor3 = THEME.DamageInfoBg
        mIconBg.BackgroundTransparency = 1
        mIconBg.BorderSizePixel = 0
        mIconBg.ZIndex = 52
        mIconBg.Parent = mobileBtn

        local mIconBgCorner = Instance.new("UICorner")
        mIconBgCorner.CornerRadius = UDim.new(0, 6)
        mIconBgCorner.Parent = mIconBg

        local mIconBgStroke = Instance.new("UIStroke")
        mIconBgStroke.Color = THEME.DarkBorder
        mIconBgStroke.Thickness = 2
        mIconBgStroke.Transparency = 1
        mIconBgStroke.Parent = mIconBg

        mobileBtnIcon = Instance.new("ImageLabel")
        mobileBtnIcon.Size = UDim2.new(0, 16, 0, 16)
        mobileBtnIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
        mobileBtnIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        mobileBtnIcon.BackgroundTransparency = 1
        mobileBtnIcon.Image = ASSETS.MobileHide
        mobileBtnIcon.ImageColor3 = THEME.TextWhite
        mobileBtnIcon.ImageTransparency = 1
        mobileBtnIcon.ZIndex = 53
        mobileBtnIcon.Parent = mIconBg

        mobileBtnText = Instance.new("TextLabel")
        mobileBtnText.Size = UDim2.new(1, -40, 1, 0)
        mobileBtnText.Position = UDim2.new(0, 36, 0, 0)
        mobileBtnText.BackgroundTransparency = 1
        mobileBtnText.Text = "Hide"
        mobileBtnText.TextColor3 = THEME.TextWhite
        mobileBtnText.TextTransparency = 1
        setDisplayFont(mobileBtnText)
        mobileBtnText.TextSize = 16
        mobileBtnText.TextXAlignment = Enum.TextXAlignment.Center
        mobileBtnText.TextYAlignment = Enum.TextYAlignment.Center
        mobileBtnText.ZIndex = 53
        mobileBtnText.Parent = mobileBtn

        local mTextStroke = addTextOutline(mobileBtnText, THEME.TextOutline, 2.5, 1)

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
                TweenService:Create(mScale, TweenInfo.new(0.08), { Scale = 0.93 }):Play()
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
                    local clampedX = math.clamp(rawX, 6, math.max(6, bounds.X - 118))
                    local clampedY = math.clamp(rawY, 6, math.max(6, bounds.Y - 46))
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

                TweenService:Create(mScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Scale = 1,
                }):Play()

                if not didDrag then
                    State.ToggleUI()
                    playSound(SOUNDS.Click, mainFrame.Visible and 0.5 or 0.4)
                end
            end
        end))

        State.Mb = mobileBtn

        task.delay(0.22, function()
            if not mobileBtn.Parent then return end
            TweenService:Create(mobileBtn, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 14, 0, 14),
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(mStuds, TweenInfo.new(0.35), { ImageTransparency = 0.75 }):Play()
            TweenService:Create(mOuter, TweenInfo.new(0.35), { Transparency = 0 }):Play()
            if mInner then TweenService:Create(mInner, TweenInfo.new(0.35), { Transparency = 0 }):Play() end
            TweenService:Create(mIconBg, TweenInfo.new(0.35), { BackgroundTransparency = 0.5 }):Play()
            TweenService:Create(mIconBgStroke, TweenInfo.new(0.35), { Transparency = 0 }):Play()
            TweenService:Create(mobileBtnText, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()
            TweenService:Create(mTextStroke, TweenInfo.new(0.35), { Transparency = 0 }):Play()
            TweenService:Create(mobileBtnIcon, TweenInfo.new(0.35), { ImageTransparency = 0 }):Play()
        end)
    end

    -- ============================================
    -- ENTRANCE ANIMATION
    -- ============================================
    task.wait(0.1)
    if not mainFrame.Parent then
        return
    end

    local halfTopPad = math.ceil(topBarHeight * 0.5)
    local targetY = math.max(halfTopPad + 6, math.floor((viewport.Y - windowHeight) * 0.5 + 10))
    TweenService:Create(mainFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -windowWidth / 2, 0, targetY),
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
    Feature.showNotification("SynceHub ready!", true)
end

return TabContent
