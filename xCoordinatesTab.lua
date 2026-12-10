-- CoordinatesXTabs.lua
-- SynceHub - Break & Eggs Pickaxe GUI Edition (Crimson Red / Black / White Glass Theme)
-- Compact PC & Mobile layout, unrestricted screen-wide dragging (IgnoreGuiInset),
-- smooth Pop-In/Pop-Out open/close animations, diagonal glass-shine sweeps on TopBar,
-- Open/Close toggle, and every feature button.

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
-- ASSETS & UNIFIED RED / BLACK / WHITE PALETTE
-- ============================================
local SOUNDS = {
    Click = "rbxassetid://6895079853",
    Minimize = "rbxassetid://6895079853",
    Success = "rbxassetid://6026984224",
    Error = "rbxassetid://6026984224",
}

local ASSETS = {
    -- Authentic Break & Eggs Pickaxes GUI textures
    Studs = "rbxassetid://71341488106671",
    InnerShine = "rbxassetid://113798543900655",
    Sunray = "rbxassetid://77997392814219",
    -- Hub icons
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

local THEME = {
    -- Core Red / Black / White Pickaxes Studs palette
    WindowBg = Color3.fromRGB(26, 26, 30),
    WindowOuterStroke = Color3.fromRGB(0, 0, 0),
    WindowInnerStroke = Color3.fromRGB(255, 255, 255),

    CardBg = Color3.fromRGB(42, 42, 48),
    DamageInfoBg = Color3.fromRGB(10, 10, 14),
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextOutline = Color3.fromRGB(14, 14, 18),
    DarkBorder = Color3.fromRGB(0, 0, 0),
    AccentRed = Color3.fromRGB(235, 36, 48),

    -- Crimson Red horizontal TopBar gradient (Pickaxes style)
    TopBarGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(162, 12, 22)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(238, 38, 50)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(158, 12, 22)),
    }),
    TopBarOuterStroke = Color3.fromRGB(12, 12, 15),
    TopBarInnerStroke = Color3.fromRGB(255, 220, 222),

    -- Section headers (White to crisp Light-Red)
    SectionGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 118, 126)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    }),

    -- Strictly Red / Black / White button variants
    Variants = {
        -- Primary Vivid Crimson Red
        crimson = {
            Bottom = Color3.fromRGB(164, 14, 24),
            Top = Color3.fromRGB(238, 40, 52),
            HoverBottom = Color3.fromRGB(186, 22, 34),
            HoverTop = Color3.fromRGB(255, 64, 76),
            Outer = Color3.fromRGB(12, 12, 14),
            Inner = Color3.fromRGB(255, 196, 200),
            InnerTrans = 0.28,
            BadgeBg = Color3.fromRGB(14, 14, 18),
            BadgeTrans = 0.35,
            TextColor = Color3.fromRGB(255, 255, 255),
        },
        -- Secondary Obsidian Black with Crisp White Trim
        obsidian = {
            Bottom = Color3.fromRGB(24, 24, 30),
            Top = Color3.fromRGB(58, 58, 68),
            HoverBottom = Color3.fromRGB(36, 36, 44),
            HoverTop = Color3.fromRGB(76, 76, 88),
            Outer = Color3.fromRGB(0, 0, 0),
            Inner = Color3.fromRGB(255, 255, 255),
            InnerTrans = 0.55,
            BadgeBg = Color3.fromRGB(198, 22, 34),
            BadgeTrans = 0.12,
            TextColor = Color3.fromRGB(255, 255, 255),
        },
        -- Destructive Deep Dark Red
        darkred = {
            Bottom = Color3.fromRGB(115, 6, 14),
            Top = Color3.fromRGB(185, 18, 30),
            HoverBottom = Color3.fromRGB(138, 12, 22),
            HoverTop = Color3.fromRGB(215, 32, 44),
            Outer = Color3.fromRGB(22, 0, 4),
            Inner = Color3.fromRGB(255, 130, 136),
            InnerTrans = 0.32,
            BadgeBg = Color3.fromRGB(12, 10, 12),
            BadgeTrans = 0.32,
            TextColor = Color3.fromRGB(255, 255, 255),
        },
        -- Active Highlight (Pure Crisp White with Red/Black Contrast)
        white = {
            Bottom = Color3.fromRGB(215, 215, 222),
            Top = Color3.fromRGB(255, 255, 255),
            HoverBottom = Color3.fromRGB(228, 228, 235),
            HoverTop = Color3.fromRGB(255, 255, 255),
            Outer = Color3.fromRGB(15, 15, 18),
            Inner = Color3.fromRGB(235, 36, 48),
            InnerTrans = 0.1,
            BadgeBg = Color3.fromRGB(215, 24, 36),
            BadgeTrans = 0.05,
            TextColor = Color3.fromRGB(255, 255, 255),
        },
    },
}

-- ============================================
-- HELPERS (FONTS, STUDS, GLASS SHINE, STROKES)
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
    outer.Thickness = outerThickness or 2.6
    outer.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outer.Parent = parent

    local inner = nil
    if innerColor then
        inner = Instance.new("UIStroke")
        inner.Name = "Inner"
        inner.Color = innerColor
        inner.Thickness = innerThickness or 1.5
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
    studs.ImageTransparency = transparency or 0.78
    studs.ScaleType = Enum.ScaleType.Tile
    studs.TileSize = UDim2.new(0, tilePx or 36, 0, tilePx or 36)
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
    shine.ImageTransparency = transparency or 0.55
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

-- Add thick Break & Eggs text stroke
local function addTextOutline(label, color, thickness, transparency)
    local st = Instance.new("UIStroke")
    st.Name = "Outer"
    st.Color = color or THEME.TextOutline
    st.Thickness = thickness or 2.2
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

    -- Registry of all animated glass-shine sweeps (TopBar + Open/Close + Feature Buttons)
    local glassSweepGroups = {}
    local function addGlassEffect(parent, cornerRadius, zIndex, opts)
        opts = opts or {}
        local clip = Instance.new("Frame")
        clip.Name = "GlassLayer"
        clip.Size = UDim2.new(1, 0, 1, 0)
        clip.Position = UDim2.new(0.5, 0, 0.5, 0)
        clip.AnchorPoint = Vector2.new(0.5, 0.5)
        clip.BackgroundTransparency = 1
        clip.BorderSizePixel = 0
        clip.ClipsDescendants = true
        clip.ZIndex = zIndex or 10
        clip.Parent = parent

        if cornerRadius and cornerRadius > 0 then
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, cornerRadius)
            c.Parent = clip
        end

        -- Upper glass reflection sheen (gives crisp glossy glass surface)
        local topGloss = Instance.new("Frame")
        topGloss.Name = "TopGlass"
        topGloss.Size = UDim2.new(1, -4, 0.46, 0)
        topGloss.Position = UDim2.new(0, 2, 0, 2)
        topGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        topGloss.BackgroundTransparency = opts.glossTransparency or 0.84
        topGloss.BorderSizePixel = 0
        topGloss.ZIndex = zIndex or 10
        topGloss.Parent = clip

        local topGlossCorner = Instance.new("UICorner")
        topGlossCorner.CornerRadius = UDim.new(0, math.max(2, (cornerRadius or 8) - 2))
        topGlossCorner.Parent = topGloss

        local topGlossGrad = Instance.new("UIGradient")
        topGlossGrad.Rotation = 90
        topGlossGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.0),
            NumberSequenceKeypoint.new(1, 0.88),
        })
        topGlossGrad.Parent = topGloss

        -- Diagonal sweeping Pickaxes glass bars (3 angled beams @ 30 deg)
        local barOpacity = opts.barTransparency or 0.58
        local specs = opts.compact and {
            { offset = -0.10, w = 0.14 },
            { offset = 0.08, w = 0.08 },
        } or {
            { offset = -0.09, w = 0.048 },
            { offset = 0.00, w = 0.078 },
            { offset = 0.09, w = 0.045 },
        }

        local bars = {}
        for i, spec in ipairs(specs) do
            local bar = Instance.new("Frame")
            bar.Name = "GlassBar_" .. tostring(i)
            bar.Size = UDim2.new(spec.w, 0, 2.4, 0)
            bar.Position = UDim2.new(-0.4 + spec.offset, 0, 0.5, 0)
            bar.AnchorPoint = Vector2.new(0.5, 0.5)
            bar.Rotation = 28
            bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            bar.BackgroundTransparency = barOpacity
            bar.BorderSizePixel = 0
            bar.ZIndex = zIndex or 10
            bar.Parent = clip

            local barGrad = Instance.new("UIGradient")
            barGrad.Rotation = -90
            barGrad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.0, 1.0),
                NumberSequenceKeypoint.new(0.5, 0.15),
                NumberSequenceKeypoint.new(1.0, 1.0),
            })
            barGrad.Parent = bar

            table.insert(bars, { frame = bar, offset = spec.offset })
        end

        table.insert(glassSweepGroups, {
            owner = parent,
            bars = bars,
            phase = opts.phase or (#glassSweepGroups * 0.18),
            speed = opts.speed or 0.36,
            cycle = opts.cycle or 2.4,
            alwaysAnimate = opts.alwaysAnimate == true,
        })

        return clip, topGloss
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

    -- Compact responsive sizing (sleek & comfortable on both Mobile & PC)
    local viewport = getViewportSize()
    local windowWidth = isMobile and math.clamp(viewport.X - 48, 236, 272) or 286
    local windowHeight = isMobile and math.clamp(viewport.Y - 96, 224, 344) or 384
    local topBarHeight = isMobile and 44 or 46
    local buttonHeight = 36
    local pad = 10
    local fontSize = 13

    -- ScreenGui root with IgnoreGuiInset = true so dragging works freely all the way to the top edge!
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHub"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999

    -- ============================================
    -- MAIN WINDOW (COMPACT BLACK STUDS PICKAXES FRAME)
    -- ============================================
    local halfTopPad = math.ceil(topBarHeight * 0.5)
    local initialX = math.floor((viewport.X - windowWidth) * 0.5)
    local initialY = math.max(halfTopPad + 12, math.floor((viewport.Y - windowHeight) * 0.5 + 8))

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
    mainFrame.Position = UDim2.new(0, initialX, 0, initialY)
    mainFrame.BackgroundColor3 = THEME.WindowBg
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = false
    mainFrame.Active = true
    mainFrame.Visible = false
    mainFrame.ZIndex = 2
    mainFrame.Parent = screenGui

    -- UIScale drives smooth Pop-In / Pop-Out Open & Close animations
    local mainScale = Instance.new("UIScale")
    mainScale.Name = "PopScale"
    mainScale.Scale = 0.72
    mainScale.Parent = mainFrame

    local mainOuterStroke, mainInnerStroke = addDoubleStroke(
        mainFrame,
        THEME.WindowOuterStroke,
        3,
        THEME.WindowInnerStroke,
        1.5,
        0.84
    )

    -- Soft drop shadow
    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Size = UDim2.new(1, 32, 1, 32)
    mainShadow.Position = UDim2.new(0, -16, 0, -12)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Image = ASSETS.Shadow
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.25
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(23, 23, 277, 277)
    mainShadow.ZIndex = 0
    mainShadow.Parent = mainFrame

    -- Clipped background for tiled Studs (exact Pickaxes texture)
    local bodyClip = Instance.new("Frame")
    bodyClip.Name = "BodyBackground"
    bodyClip.Size = UDim2.new(1, 0, 1, 0)
    bodyClip.BackgroundTransparency = 1
    bodyClip.ClipsDescendants = true
    bodyClip.ZIndex = 2
    bodyClip.Parent = mainFrame

    addStudsOverlay(bodyClip, 44, 0.78, 0, 2)

    -- ============================================
    -- FLOATING OVERLAPPING CRIMSON RED TOPBAR + GLASS SHINE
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

    addDoubleStroke(header, THEME.TopBarOuterStroke, 2.8, THEME.TopBarInnerStroke, 1.5, 0.35)
    addStudsOverlay(header, 36, 0.78, 8, 21)
    addGlassEffect(header, 8, 22, {
        glossTransparency = 0.80,
        barTransparency = 0.42,
        phase = 0,
        speed = 0.42,
        cycle = 2.2,
    })

    -- Double-layered Embossed Title (GothamSSm Heavy — White over Black)
    local titleBack = Instance.new("TextLabel")
    titleBack.Name = "Title"
    titleBack.Size = UDim2.new(1, -78, 0, 22)
    titleBack.Position = UDim2.new(0, 11, 0, 4)
    titleBack.BackgroundTransparency = 1
    titleBack.Text = "SynceHub"
    titleBack.TextColor3 = THEME.TextOutline
    setGothamFont(titleBack, Enum.FontWeight.Heavy)
    titleBack.TextSize = 18
    titleBack.TextXAlignment = Enum.TextXAlignment.Left
    titleBack.TextYAlignment = Enum.TextYAlignment.Center
    titleBack.ZIndex = 23
    titleBack.Parent = header
    addTextOutline(titleBack, THEME.DarkBorder, 2.4, 0)

    local titleFront = Instance.new("TextLabel")
    titleFront.Name = "Inner"
    titleFront.Size = UDim2.new(1, 0, 1, 0)
    titleFront.Position = UDim2.new(0.5, 0, 0.42, 0)
    titleFront.AnchorPoint = Vector2.new(0.5, 0.5)
    titleFront.BackgroundTransparency = 1
    titleFront.Text = "SynceHub"
    titleFront.TextColor3 = THEME.TextWhite
    setGothamFont(titleFront, Enum.FontWeight.Heavy)
    titleFront.TextSize = 18
    titleFront.TextXAlignment = Enum.TextXAlignment.Left
    titleFront.TextYAlignment = Enum.TextYAlignment.Center
    titleFront.ZIndex = 24
    titleFront.Parent = titleBack
    addTextOutline(titleFront, THEME.DarkBorder, 2.0, 0)

    -- Compact Black Subtitle Pill
    local subPill = Instance.new("Frame")
    subPill.Name = "SubtitlePill"
    subPill.Size = UDim2.new(0, 146, 0, 14)
    subPill.Position = UDim2.new(0, 11, 1, -17)
    subPill.BackgroundColor3 = THEME.DamageInfoBg
    subPill.BackgroundTransparency = 0.35
    subPill.BorderSizePixel = 0
    subPill.ZIndex = 23
    subPill.Parent = header

    local subPillCorner = Instance.new("UICorner")
    subPillCorner.CornerRadius = UDim.new(0, 5)
    subPillCorner.Parent = subPill

    local subPillStroke = Instance.new("UIStroke")
    subPillStroke.Color = THEME.DarkBorder
    subPillStroke.Thickness = 1.6
    subPillStroke.Parent = subPill

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -6, 1, 0)
    subtitleLabel.Position = UDim2.new(0, 3, 0, 0)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = (gameName or "Coordinate Tracker") .. " " .. tostring(version or "")
    subtitleLabel.TextColor3 = THEME.TextWhite
    setGothamFont(subtitleLabel, Enum.FontWeight.ExtraBold)
    subtitleLabel.TextSize = 9
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.ZIndex = 24
    subtitleLabel.Parent = subPill

    -- Compact Header Square Buttons (26x26 Close "X" & Minimize "−" with Glass Effect)
    local function createHeaderSquareBtn(name, symbolText, offsetX, variantKey)
        local style = THEME.Variants[variantKey]
        local btnSize = 26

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

        addDoubleStroke(btn, style.Outer, 2.2, style.Inner, 1.2, style.InnerTrans or 0.25)
        addStudsOverlay(btn, 28, 0.78, 6, 26)
        addGlassEffect(btn, 6, 26, {
            compact = true,
            glossTransparency = 0.78,
            barTransparency = 0.52,
            speed = 0.45,
            cycle = 2.6,
        })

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
        lbl.TextSize = 15
        lbl.ZIndex = 28
        lbl.Parent = btn
        addTextOutline(lbl, THEME.DarkBorder, 2.2, 0.1)

        btn.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(btnScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad), { Scale = 0.88 }):Play()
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
            TweenService:Create(btnScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1.07 }):Play()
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

    local closeBtn = createHeaderSquareBtn("Close", "X", -20, "darkred")
    local minimizeBtn, minimizeLbl = createHeaderSquareBtn("Minimize", "−", -52, "obsidian")

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- SCROLL CONTAINER
    -- ============================================
    local contentTopOffset = math.floor(topBarHeight * 0.5) + 7
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ScrollingFrame"
    scrollFrame.Size = UDim2.new(1, -4, 1, -(contentTopOffset + 5))
    scrollFrame.Position = UDim2.new(0, 2, 0, contentTopOffset)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(235, 36, 48)
    scrollFrame.ScrollBarImageTransparency = 0.25
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ClipsDescendants = true
    scrollFrame.ZIndex = 6
    scrollFrame.Parent = mainFrame

    local scrollPadding = Instance.new("UIPadding")
    scrollPadding.PaddingLeft = UDim.new(0, pad)
    scrollPadding.PaddingRight = UDim.new(0, pad + 3)
    scrollPadding.PaddingTop = UDim.new(0, 5)
    scrollPadding.PaddingBottom = UDim.new(0, pad + 4)
    scrollPadding.Parent = scrollFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 7)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollFrame

    local layoutOrder = 0
    local function nextOrder()
        layoutOrder = layoutOrder + 1
        return layoutOrder
    end

    -- ============================================
    -- RED / BLACK / WHITE CONFIRMATION DIALOG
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
            if mainInnerStroke then mainInnerStroke.Transparency = 0.84 end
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

        local dialogWidth = math.min(238, windowWidth - 20)
        local dialogHeight = 148

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, dialogWidth, 0, dialogHeight)
        dialog.Position = UDim2.new(0.5, 0, 0.5, 6)
        dialog.AnchorPoint = Vector2.new(0.5, 0.5)
        dialog.BackgroundColor3 = THEME.WindowBg
        dialog.BackgroundTransparency = 1
        dialog.BorderSizePixel = 0
        dialog.ClipsDescendants = false
        dialog.ZIndex = 2002
        dialog.Parent = overlay

        local dialogScale = Instance.new("UIScale")
        dialogScale.Scale = 0.8
        dialogScale.Parent = dialog

        local dialogOuter, dialogInner = addDoubleStroke(
            dialog,
            THEME.WindowOuterStroke,
            3,
            THEME.WindowInnerStroke,
            1.5,
            0.84
        )
        dialogOuter.Transparency = 1
        if dialogInner then dialogInner.Transparency = 1 end

        local dialogBgClip = Instance.new("Frame")
        dialogBgClip.Size = UDim2.new(1, 0, 1, 0)
        dialogBgClip.BackgroundTransparency = 1
        dialogBgClip.ClipsDescendants = true
        dialogBgClip.ZIndex = 2002
        dialogBgClip.Parent = dialog

        local dialogStuds = addStudsOverlay(dialogBgClip, 38, 1, 0, 2002)

        -- Mini Crimson TopBar on Dialog
        local dBar = Instance.new("Frame")
        dBar.Size = UDim2.new(1, 6, 0, 32)
        dBar.Position = UDim2.new(0.5, 0, 0, 0)
        dBar.AnchorPoint = Vector2.new(0.5, 0.5)
        dBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dBar.BorderSizePixel = 0
        dBar.ZIndex = 2004
        dBar.Parent = dialog

        local dBarCorner = Instance.new("UICorner")
        dBarCorner.CornerRadius = UDim.new(0, 7)
        dBarCorner.Parent = dBar

        local dBarGrad = Instance.new("UIGradient")
        dBarGrad.Color = THEME.TopBarGrad
        dBarGrad.Parent = dBar

        addDoubleStroke(dBar, THEME.TopBarOuterStroke, 2.5, THEME.TopBarInnerStroke, 1.4, 0.35)
        addStudsOverlay(dBar, 32, 0.78, 7, 2005)
        addGlassEffect(dBar, 7, 2005, { glossTransparency = 0.82, barTransparency = 0.50 })

        local dTitle = Instance.new("TextLabel")
        dTitle.Size = UDim2.new(1, -16, 1, 0)
        dTitle.Position = UDim2.new(0, 10, 0, 0)
        dTitle.BackgroundTransparency = 1
        dTitle.Text = "CLOSE SYNCEHUB?"
        dTitle.TextColor3 = THEME.TextWhite
        setGothamFont(dTitle, Enum.FontWeight.Heavy)
        dTitle.TextSize = 13
        dTitle.TextXAlignment = Enum.TextXAlignment.Left
        dTitle.ZIndex = 2006
        dTitle.Parent = dBar
        addTextOutline(dTitle, THEME.DarkBorder, 2.2, 0)

        -- Spinning Sunray Red Emblem + Icon
        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.new(0, 42, 0, 42)
        iconBox.Position = UDim2.new(0, 12, 0, 26)
        iconBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        iconBox.BorderSizePixel = 0
        iconBox.ClipsDescendants = true
        iconBox.ZIndex = 2004
        iconBox.Parent = dialog

        local iconBoxCorner = Instance.new("UICorner")
        iconBoxCorner.CornerRadius = UDim.new(0, 7)
        iconBoxCorner.Parent = iconBox

        local iconBoxGrad = Instance.new("UIGradient")
        iconBoxGrad.Rotation = -90
        iconBoxGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 10, 20)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 40, 52)),
        })
        iconBoxGrad.Parent = iconBox

        local iconBoxStroke = Instance.new("UIStroke")
        iconBoxStroke.Color = THEME.DarkBorder
        iconBoxStroke.Thickness = 2.5
        iconBoxStroke.Parent = iconBox

        local sunray = Instance.new("ImageLabel")
        sunray.Size = UDim2.new(1.35, 0, 1.35, 0)
        sunray.Position = UDim2.new(0.5, 0, 0.5, 0)
        sunray.AnchorPoint = Vector2.new(0.5, 0.5)
        sunray.BackgroundTransparency = 1
        sunray.Image = ASSETS.Sunray
        sunray.ImageTransparency = 0.35
        sunray.ZIndex = 2005
        sunray.Parent = iconBox

        local dIcon = Instance.new("ImageLabel")
        dIcon.Size = UDim2.new(0, 22, 0, 22)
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

        -- Description inside dark pill
        local descBox = Instance.new("Frame")
        descBox.Size = UDim2.new(1, -72, 0, 42)
        descBox.Position = UDim2.new(0, 62, 0, 26)
        descBox.BackgroundColor3 = THEME.DamageInfoBg
        descBox.BackgroundTransparency = 0.35
        descBox.BorderSizePixel = 0
        descBox.ZIndex = 2004
        descBox.Parent = dialog

        local descCorner = Instance.new("UICorner")
        descCorner.CornerRadius = UDim.new(0, 7)
        descCorner.Parent = descBox

        local descStroke = Instance.new("UIStroke")
        descStroke.Color = THEME.DarkBorder
        descStroke.Thickness = 2
        descStroke.Parent = descBox

        local dialogDesc = Instance.new("TextLabel")
        dialogDesc.Size = UDim2.new(1, -10, 1, -4)
        dialogDesc.Position = UDim2.new(0, 5, 0, 2)
        dialogDesc.BackgroundTransparency = 1
        dialogDesc.Text = "Close window & reset WalkSpeed?"
        dialogDesc.TextColor3 = THEME.TextWhite
        setGothamFont(dialogDesc, Enum.FontWeight.ExtraBold)
        dialogDesc.TextSize = 11
        dialogDesc.TextWrapped = true
        dialogDesc.TextXAlignment = Enum.TextXAlignment.Left
        dialogDesc.TextYAlignment = Enum.TextYAlignment.Center
        dialogDesc.ZIndex = 2005
        dialogDesc.Parent = descBox

        -- Action buttons (Obsidian Black Cancel & Crimson Red Close with Glass Effect)
        local btnContainer = Instance.new("Frame")
        btnContainer.Size = UDim2.new(1, -24, 0, 34)
        btnContainer.Position = UDim2.new(0, 12, 1, -44)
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
            bCorner.CornerRadius = UDim.new(0, 7)
            bCorner.Parent = btn

            local bGrad = Instance.new("UIGradient")
            bGrad.Rotation = -90
            bGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Bottom),
                ColorSequenceKeypoint.new(1, st.Top),
            })
            bGrad.Parent = btn

            addDoubleStroke(btn, st.Outer, 2.4, st.Inner, 1.4, st.InnerTrans)
            addStudsOverlay(btn, 32, 0.78, 7, 2006)
            addGlassEffect(btn, 7, 2006, { compact = true, glossTransparency = 0.82, barTransparency = 0.56 })

            local bScale = Instance.new("UIScale")
            bScale.Parent = btn

            local bLbl = Instance.new("TextLabel")
            bLbl.Size = UDim2.new(1, 0, 1, 0)
            bLbl.BackgroundTransparency = 1
            bLbl.Text = text
            bLbl.TextColor3 = THEME.TextWhite
            setDisplayFont(bLbl)
            bLbl.TextSize = 13
            bLbl.ZIndex = 2008
            bLbl.Parent = btn
            addTextOutline(bLbl, THEME.TextOutline, 2.2, 0)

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

        local cancelBtn = makeDialogBtn("Cancel", 0, "obsidian")
        local confirmBtn = makeDialogBtn("Close", 0.53, "crimson")

        -- Animate dialog pop-in
        TweenService:Create(overlay, TweenInfo.new(0.2, Enum.EasingStyle.Quint), { BackgroundTransparency = 0.48 }):Play()
        TweenService:Create(dialogScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        TweenService:Create(dialog, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(dialogStuds, TweenInfo.new(0.2), { ImageTransparency = 0.78 }):Play()
        TweenService:Create(dialogOuter, TweenInfo.new(0.2), { Transparency = 0 }):Play()
        if dialogInner then
            TweenService:Create(dialogInner, TweenInfo.new(0.2), { Transparency = 0.84 }):Play()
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
            TweenService:Create(dialogScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.78 }):Play()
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
            TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, windowWidth, 0, math.floor(topBarHeight * 0.5) + 4),
            }):Play()
            minimizeLbl.Text = "+"
        else
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.84 end
            bodyClip.Visible = true
            mainShadow.Visible = true
            TweenService:Create(mainFrame, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = fullSize,
            }):Play()
            task.delay(0.08, function()
                if not isMinimized and scrollFrame.Parent then
                    scrollFrame.Visible = true
                end
            end)
            minimizeLbl.Text = "−"
        end
    end)

    -- ============================================
    -- RED / BLACK / WHITE GLASS COMPONENT BUILDERS
    -- ============================================

    -- Section Divider (White-to-Red bold Pickaxes header + crimson/black rule)
    local function createSection(name)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 20)
        row.BackgroundTransparency = 1
        row.LayoutOrder = nextOrder()
        row.ZIndex = 7
        row.Parent = scrollFrame

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 120, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.upper(name)
        lbl.TextColor3 = THEME.TextWhite
        setDisplayFont(lbl)
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 9
        lbl.Parent = row
        addTextOutline(lbl, THEME.TextOutline, 2.2, 0)

        local lblGrad = Instance.new("UIGradient")
        lblGrad.Rotation = -90
        lblGrad.Color = THEME.SectionGrad
        lblGrad.Parent = lbl

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, -86, 0, 3)
        line.Position = UDim2.new(0, 82, 0.5, -1)
        line.BackgroundColor3 = THEME.AccentRed
        line.BackgroundTransparency = 0.35
        line.BorderSizePixel = 0
        line.ZIndex = 7
        line.Parent = row

        local lineCorner = Instance.new("UICorner")
        lineCorner.CornerRadius = UDim.new(1, 0)
        lineCorner.Parent = line

        local lineStroke = Instance.new("UIStroke")
        lineStroke.Color = THEME.DarkBorder
        lineStroke.Thickness = 1.2
        lineStroke.Parent = line

        return row
    end

    -- Glossy Glass-Over-Studs Feature Button (Red / Black / White)
    local function createButton(labelText, onClick, iconId, variantKey)
        local style = THEME.Variants[variantKey or "crimson"]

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

        local outerStroke, innerStroke = addDoubleStroke(btn, style.Outer, 2.5, style.Inner, 1.5, style.InnerTrans or 0.3)
        addStudsOverlay(btn, 34, 0.80, 8, 9)
        addInnerShine(btn, 0.68, 8, 9)

        -- Glass sheen + animated diagonal glass sweep on EVERY feature button!
        addGlassEffect(btn, 8, 10, {
            glossTransparency = 0.84,
            barTransparency = 0.56,
            speed = 0.38,
            cycle = 2.6,
        })

        local btnScale = Instance.new("UIScale")
        btnScale.Scale = 1
        btnScale.Parent = btn

        -- Compact Icon Badge on Right
        local badge = nil
        if iconId then
            badge = Instance.new("Frame")
            badge.Size = UDim2.new(0, 24, 0, 24)
            badge.Position = UDim2.new(1, -31, 0.5, -12)
            badge.BackgroundColor3 = style.BadgeBg
            badge.BackgroundTransparency = style.BadgeTrans or 0.3
            badge.BorderSizePixel = 0
            badge.ZIndex = 11
            badge.Parent = btn

            local badgeCorner = Instance.new("UICorner")
            badgeCorner.CornerRadius = UDim.new(0, 6)
            badgeCorner.Parent = badge

            local badgeStroke = Instance.new("UIStroke")
            badgeStroke.Color = THEME.DarkBorder
            badgeStroke.Thickness = 1.6
            badgeStroke.Parent = badge

            local icon = Instance.new("ImageLabel")
            icon.Size = UDim2.new(0, 15, 0, 15)
            icon.Position = UDim2.new(0.5, 0, 0.5, 0)
            icon.AnchorPoint = Vector2.new(0.5, 0.5)
            icon.BackgroundTransparency = 1
            icon.Image = iconId
            icon.ImageColor3 = THEME.TextWhite
            icon.ZIndex = 12
            icon.Parent = badge
        end

        local label = Instance.new("TextLabel")
        label.Name = "Title"
        label.Size = UDim2.new(1, -46, 1, 0)
        label.Position = UDim2.new(0, 11, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = style.TextColor or THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.ZIndex = 12
        label.Parent = btn
        addTextOutline(label, THEME.TextOutline, 2.2, 0)

        -- Snappy press & hover feedback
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
            local st = active and THEME.Variants.white or style
            outerStroke.Color = st.Outer
            if innerStroke then
                innerStroke.Color = st.Inner
                innerStroke.Transparency = st.InnerTrans or 0.25
            end
            if badge then
                badge.BackgroundColor3 = st.BadgeBg
                badge.BackgroundTransparency = st.BadgeTrans or 0.3
            end
            btnGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Bottom),
                ColorSequenceKeypoint.new(1, st.Top),
            })
        end

        return btn, label, setHighlight
    end

    -- Compact Black-Charcoal Studs Coordinate Card + Glass Sheen
    local coordTextBox = nil
    local function createCoordinateBox(labelText)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 72)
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

        addDoubleStroke(card, THEME.DarkBorder, 2.6, Color3.fromRGB(255, 255, 255), 1.4, 0.78)
        addStudsOverlay(card, 34, 0.80, 8, 9)
        addInnerShine(card, 0.58, 8, 9)
        addGlassEffect(card, 8, 9, { glossTransparency = 0.88, barTransparency = 0.72, speed = 0.30, cycle = 3.2 })

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 18)
        label.Position = UDim2.new(0, 10, 0, 6)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 11
        label.Parent = card
        addTextOutline(label, THEME.TextOutline, 2.2, 0)

        -- Recessed Black Input Well
        local well = Instance.new("Frame")
        well.Name = "DamageInfo"
        well.Size = UDim2.new(1, -20, 0, 32)
        well.Position = UDim2.new(0, 10, 0, 28)
        well.BackgroundColor3 = THEME.DamageInfoBg
        well.BackgroundTransparency = 0.25
        well.BorderSizePixel = 0
        well.ClipsDescendants = true
        well.ZIndex = 11
        well.Parent = card

        local wellCorner = Instance.new("UICorner")
        wellCorner.CornerRadius = UDim.new(0, 7)
        wellCorner.Parent = well

        local wellStroke = Instance.new("UIStroke")
        wellStroke.Name = "Outer"
        wellStroke.Color = THEME.DarkBorder
        wellStroke.Thickness = 2.4
        wellStroke.Parent = well

        local textBox = Instance.new("TextBox")
        textBox.Size = UDim2.new(1, 0, 1, 0)
        textBox.BackgroundTransparency = 1
        textBox.Text = Config.CoordinateText or ""
        textBox.TextColor3 = THEME.TextWhite
        setGothamFont(textBox, Enum.FontWeight.ExtraBold)
        textBox.TextSize = 12
        textBox.PlaceholderText = "X: 0.00 | Y: 0.00 | Z: 0.00"
        textBox.PlaceholderColor3 = Color3.fromRGB(155, 155, 165)
        textBox.ClearTextOnFocus = false
        textBox.ClipsDescendants = true
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.ZIndex = 12
        textBox.Parent = well

        local boxPad = Instance.new("UIPadding")
        boxPad.PaddingLeft = UDim.new(0, 9)
        boxPad.PaddingRight = UDim.new(0, 9)
        boxPad.Parent = textBox

        textBox.Focused:Connect(function()
            TweenService:Create(wellStroke, TweenInfo.new(0.16), { Color = THEME.AccentRed }):Play()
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

    -- Compact Red / Black / White WalkSpeed Slider Card + Glass Sheen
    local function createSlider(labelText, minVal, maxVal, configKey, onChange, onCommit)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 64)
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

        addDoubleStroke(card, THEME.DarkBorder, 2.6, Color3.fromRGB(255, 255, 255), 1.4, 0.78)
        addStudsOverlay(card, 34, 0.80, 8, 9)
        addInnerShine(card, 0.58, 8, 9)
        addGlassEffect(card, 8, 9, { glossTransparency = 0.88, barTransparency = 0.72, speed = 0.30, cycle = 3.2 })

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 20)
        label.Position = UDim2.new(0, 10, 0, 6)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.TextWhite
        setDisplayFont(label)
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 11
        label.Parent = card
        addTextOutline(label, THEME.TextOutline, 2.2, 0)

        local initialVal = math.clamp(tonumber(Config[configKey]) or minVal, minVal, maxVal)
        Config[configKey] = initialVal

        local valueBox = Instance.new("TextBox")
        valueBox.Name = "DamageInfo"
        valueBox.Size = UDim2.new(0, 52, 0, 20)
        valueBox.Position = UDim2.new(1, -62, 0, 6)
        valueBox.BackgroundColor3 = THEME.DamageInfoBg
        valueBox.BackgroundTransparency = 0.25
        valueBox.Text = tostring(initialVal)
        valueBox.TextColor3 = THEME.TextWhite
        setGothamFont(valueBox, Enum.FontWeight.ExtraBold)
        valueBox.TextSize = 12
        valueBox.TextXAlignment = Enum.TextXAlignment.Center
        valueBox.ClearTextOnFocus = false
        valueBox.ZIndex = 11
        valueBox.Parent = card

        local valueCorner = Instance.new("UICorner")
        valueCorner.CornerRadius = UDim.new(0, 6)
        valueCorner.Parent = valueBox

        local valueStroke = Instance.new("UIStroke")
        valueStroke.Color = THEME.DarkBorder
        valueStroke.Thickness = 2
        valueStroke.Parent = valueBox

        -- Wide mobile touch hit-area
        local hitArea = Instance.new("TextButton")
        hitArea.Size = UDim2.new(1, -20, 0, 24)
        hitArea.Position = UDim2.new(0, 10, 1, -27)
        hitArea.BackgroundTransparency = 1
        hitArea.Text = ""
        hitArea.AutoButtonColor = false
        hitArea.ZIndex = 11
        hitArea.Parent = card

        -- Dark track
        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 8)
        bar.Position = UDim2.new(0, 0, 0.5, -4)
        bar.BackgroundColor3 = THEME.DamageInfoBg
        bar.BackgroundTransparency = 0.25
        bar.BorderSizePixel = 0
        bar.ZIndex = 11
        bar.Parent = hitArea

        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(1, 0)
        barCorner.Parent = bar

        local barStroke = Instance.new("UIStroke")
        barStroke.Color = THEME.DarkBorder
        barStroke.Thickness = 2
        barStroke.Parent = bar

        local initialPct = (initialVal - minVal) / (maxVal - minVal)

        -- Crimson Red Gradient Fill
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(initialPct, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        fill.BorderSizePixel = 0
        fill.ZIndex = 12
        fill.Parent = bar

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fill

        local fillGrad = Instance.new("UIGradient")
        fillGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 14, 24)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(250, 56, 68)),
        })
        fillGrad.Parent = fill

        -- Crisp White Thumb Knob with Red Inner Rim & Black Border
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = UDim2.new(initialPct, -8, 0.5, -8)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.ZIndex = 13
        knob.Parent = bar

        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(0, 5)
        knobCorner.Parent = knob

        addDoubleStroke(knob, THEME.DarkBorder, 2.2, THEME.AccentRed, 1.3, 0)

        local function applyValue(val, isLiveDrag)
            val = math.clamp(math.floor(val + 0.5), minVal, maxVal)
            local changed = (val ~= Config[configKey])
            Config[configKey] = val
            valueBox.Text = tostring(val)

            local pct = (val - minVal) / (maxVal - minVal)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, -8, 0.5, -8)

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
    -- COORDINATE TRACKER CONTENT (COHESIVE RED / BLACK / WHITE)
    -- ============================================
    createSection("TELEPORT")

    createCoordinateBox("Coordinates")

    createButton("Get Position", function()
        local pos = Feature.getPosition()
        if coordTextBox and pos then
            coordTextBox.Text = pos
        end
    end, ASSETS.GetPosition, "crimson")

    createButton("Teleport to Coordinates", function()
        Feature.teleportToCoordinates()
    end, ASSETS.Teleport, "crimson")

    createButton("Copy Coordinates", function()
        Feature.copyCoordinates()
    end, ASSETS.CopyCoords, "obsidian")

    createButton("Copy Teleport Script", function()
        Feature.copyTeleportScript()
    end, ASSETS.CopyScript, "obsidian")

    createButton("Clear Coordinates", function()
        Feature.clearCoordinates()
        if coordTextBox then
            coordTextBox.Text = ""
        end
    end, ASSETS.Clear, "darkred")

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
    end, ASSETS.Rejoin, "obsidian")

    local _, keybindLabel, setKeybindHighlight
    _, keybindLabel, setKeybindHighlight = createButton("Set Keybind: " .. getKeyName(Config.Keybind), function()
        if State.WaitingKey then
            return
        end
        State.WaitingKey = true

        keybindLabel.Text = "Press any key... (ESC)"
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
    end, ASSETS.Keybind, "obsidian")

    createButton("Destroy UI", function()
        destroyHub()
    end, ASSETS.Destroy, "darkred")

    -- ============================================
    -- FREE UNRESTRICTED WINDOW DRAGGING (FULL SCREEN, TOP INCLUDED!)
    -- ============================================
    local windowDragInput = nil
    local windowDragStart = nil
    local windowStartX = initialX
    local windowStartY = initialY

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
            local bounds = getGuiBounds()
            windowStartX = mainFrame.Position.X.Scale * bounds.X + mainFrame.Position.X.Offset
            windowStartY = mainFrame.Position.Y.Scale * bounds.Y + mainFrame.Position.Y.Offset
        end
    end)

    trackConnection("DragMove", UserInputService.InputChanged:Connect(function(input)
        if not windowDragInput then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == windowDragInput then
            local delta = input.Position - windowDragStart
            local bounds = getGuiBounds()
            local curW = mainFrame.Size.X.Offset

            local rawX = windowStartX + delta.X
            local rawY = windowStartY + delta.Y

            -- Allow dragging freely to the very top edge and all screen corners while keeping TopBar reachable!
            local clampedX = math.clamp(rawX, -curW + 56, bounds.X - 56)
            local clampedY = math.clamp(rawY, 4, math.max(24, bounds.Y - 24))

            mainFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
        end
    end))

    trackConnection("DragEnd", UserInputService.InputEnded:Connect(function(input)
        if windowDragInput and (input == windowDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            windowDragInput = nil
        end
    end))

    -- ============================================
    -- UNIFIED GLASS SHINE SWEEP ANIMATION LOOP
    -- ============================================
    local glassClock = 0
    trackConnection("GlassShineLoop", RunService.RenderStepped:Connect(function(dt)
        if not screenGui.Parent then
            return
        end
        glassClock = glassClock + dt

        for _, group in ipairs(glassSweepGroups) do
            if group.owner and group.owner.Parent then
                if group.alwaysAnimate or mainFrame.Visible then
                    local t = ((glassClock * group.speed + group.phase) % group.cycle)
                    local center = -0.45 + (t / group.cycle) * 2.15
                    for _, b in ipairs(group.bars) do
                        b.frame.Position = UDim2.new(center + b.offset, 0, 0.5, 0)
                    end
                end
            end
        end
    end))

    -- ============================================
    -- PARENT GUI & ANIMATED OPEN / CLOSE CONTROLLER
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    local mobileBtnText = nil
    local mobileBtnIcon = nil
    local isUIOpen = false
    local toggleToken = 0
    local activeToggleTweens = {}

    local function syncMobileButton()
        if not mobileBtnText or not mobileBtnIcon then
            return
        end
        if isUIOpen then
            mobileBtnText.Text = "Close"
            mobileBtnIcon.Image = ASSETS.MobileHide
        else
            mobileBtnText.Text = "Open"
            mobileBtnIcon.Image = ASSETS.MobileShow
        end
    end

    local function cancelToggleTweens()
        for _, tw in ipairs(activeToggleTweens) do
            pcall(function() tw:Cancel() end)
        end
        table.clear(activeToggleTweens)
    end

    local function setUIVisibleAnimated(show, skipSound)
        if not mainFrame or not mainFrame.Parent then
            return
        end

        toggleToken = toggleToken + 1
        local myToken = toggleToken
        cancelToggleTweens()

        isUIOpen = show
        syncMobileButton()

        if show then
            -- Smooth Pop-In + Slide-Up Animation on Open!
            local targetPos = mainFrame.Position
            mainFrame.Visible = true
            mainScale.Scale = 0.72
            mainFrame.Position = UDim2.new(
                targetPos.X.Scale,
                targetPos.X.Offset,
                targetPos.Y.Scale,
                targetPos.Y.Offset + 16
            )

            local tScale = TweenService:Create(
                mainScale,
                TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                { Scale = 1 }
            )
            local tPos = TweenService:Create(
                mainFrame,
                TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Position = targetPos }
            )
            table.insert(activeToggleTweens, tScale)
            table.insert(activeToggleTweens, tPos)
            tScale:Play()
            tPos:Play()

            if not skipSound then
                playSound(SOUNDS.Click, 0.45)
            end
        else
            -- Smooth Pop-Out Animation on Close/Hide!
            local origPos = mainFrame.Position
            local tScale = TweenService:Create(
                mainScale,
                TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In),
                { Scale = 0.72 }
            )
            local tPos = TweenService:Create(
                mainFrame,
                TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {
                    Position = UDim2.new(
                        origPos.X.Scale,
                        origPos.X.Offset,
                        origPos.Y.Scale,
                        origPos.Y.Offset + 12
                    ),
                }
            )
            table.insert(activeToggleTweens, tScale)
            table.insert(activeToggleTweens, tPos)
            tScale:Play()
            tPos:Play()

            if not skipSound then
                playSound(SOUNDS.Click, 0.35)
            end

            task.delay(0.19, function()
                if myToken == toggleToken and mainFrame and mainFrame.Parent then
                    mainFrame.Visible = false
                    mainFrame.Position = origPos
                    mainScale.Scale = 1
                end
            end)
        end
    end

    State.ToggleUI = function(visible)
        if not mainFrame or not mainFrame.Parent then
            return
        end
        if type(visible) == "boolean" then
            if visible == isUIOpen then return end
            setUIVisibleAnimated(visible, false)
        else
            setUIVisibleAnimated(not isUIOpen, false)
        end
    end

    -- ============================================
    -- COMPACT GLASSY OPEN / CLOSE FLOATING BUTTON (82x30)
    -- ============================================
    if isMobile then
        local pillW, pillH = 82, 30

        local mobileBtn = Instance.new("Frame")
        mobileBtn.Name = "MobileToggle"
        mobileBtn.Size = UDim2.new(0, pillW, 0, pillH)
        mobileBtn.Position = UDim2.new(0, -100, 0, 56)
        mobileBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        mobileBtn.BackgroundTransparency = 1
        mobileBtn.BorderSizePixel = 0
        mobileBtn.ClipsDescendants = true
        mobileBtn.ZIndex = 50
        mobileBtn.Parent = screenGui

        local mCorner = Instance.new("UICorner")
        mCorner.CornerRadius = UDim.new(0, 7)
        mCorner.Parent = mobileBtn

        local mGrad = Instance.new("UIGradient")
        mGrad.Rotation = 0
        mGrad.Color = THEME.TopBarGrad
        mGrad.Parent = mobileBtn

        local mOuter, mInner = addDoubleStroke(mobileBtn, THEME.TopBarOuterStroke, 2.4, THEME.TopBarInnerStroke, 1.3, 0.3)
        mOuter.Transparency = 1
        if mInner then mInner.Transparency = 1 end

        local mStuds = addStudsOverlay(mobileBtn, 28, 1, 7, 51)

        -- Diagonal Glass Shine + Gloss on the Open/Close button!
        local _, mGloss = addGlassEffect(mobileBtn, 7, 52, {
            compact = true,
            glossTransparency = 1,
            barTransparency = 0.44,
            phase = 0.4,
            speed = 0.46,
            cycle = 2.0,
            alwaysAnimate = true,
        })

        local mScale = Instance.new("UIScale")
        mScale.Parent = mobileBtn

        local mIconBg = Instance.new("Frame")
        mIconBg.Size = UDim2.new(0, 20, 0, 20)
        mIconBg.Position = UDim2.new(0, 5, 0.5, -10)
        mIconBg.BackgroundColor3 = THEME.DamageInfoBg
        mIconBg.BackgroundTransparency = 1
        mIconBg.BorderSizePixel = 0
        mIconBg.ZIndex = 53
        mIconBg.Parent = mobileBtn

        local mIconBgCorner = Instance.new("UICorner")
        mIconBgCorner.CornerRadius = UDim.new(0, 5)
        mIconBgCorner.Parent = mIconBg

        local mIconBgStroke = Instance.new("UIStroke")
        mIconBgStroke.Color = THEME.DarkBorder
        mIconBgStroke.Thickness = 1.6
        mIconBgStroke.Transparency = 1
        mIconBgStroke.Parent = mIconBg

        mobileBtnIcon = Instance.new("ImageLabel")
        mobileBtnIcon.Size = UDim2.new(0, 12, 0, 12)
        mobileBtnIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
        mobileBtnIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        mobileBtnIcon.BackgroundTransparency = 1
        mobileBtnIcon.Image = ASSETS.MobileHide
        mobileBtnIcon.ImageColor3 = THEME.TextWhite
        mobileBtnIcon.ImageTransparency = 1
        mobileBtnIcon.ZIndex = 54
        mobileBtnIcon.Parent = mIconBg

        mobileBtnText = Instance.new("TextLabel")
        mobileBtnText.Size = UDim2.new(1, -30, 1, 0)
        mobileBtnText.Position = UDim2.new(0, 27, 0, 0)
        mobileBtnText.BackgroundTransparency = 1
        mobileBtnText.Text = "Close"
        mobileBtnText.TextColor3 = THEME.TextWhite
        mobileBtnText.TextTransparency = 1
        setDisplayFont(mobileBtnText)
        mobileBtnText.TextSize = 12
        mobileBtnText.TextXAlignment = Enum.TextXAlignment.Center
        mobileBtnText.TextYAlignment = Enum.TextYAlignment.Center
        mobileBtnText.ZIndex = 54
        mobileBtnText.Parent = mobileBtn

        local mTextStroke = addTextOutline(mobileBtnText, THEME.TextOutline, 2.0, 1)

        local touchArea = Instance.new("TextButton")
        touchArea.Size = UDim2.new(1, 0, 1, 0)
        touchArea.BackgroundTransparency = 1
        touchArea.Text = ""
        touchArea.AutoButtonColor = false
        touchArea.ZIndex = 55
        touchArea.Parent = mobileBtn

        local btnDragInput = nil
        local btnDragStart = nil
        local btnStartX = 12
        local btnStartY = 56
        local btnWasDragged = false

        touchArea.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                btnDragInput = input
                btnDragStart = input.Position
                local bounds = getGuiBounds()
                btnStartX = mobileBtn.Position.X.Scale * bounds.X + mobileBtn.Position.X.Offset
                btnStartY = mobileBtn.Position.Y.Scale * bounds.Y + mobileBtn.Position.Y.Offset
                btnWasDragged = false
                TweenService:Create(mScale, TweenInfo.new(0.08), { Scale = 0.91 }):Play()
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
                    local rawX = btnStartX + delta.X
                    local rawY = btnStartY + delta.Y
                    local clampedX = math.clamp(rawX, 2, math.max(2, bounds.X - pillW - 2))
                    local clampedY = math.clamp(rawY, 2, math.max(2, bounds.Y - pillH - 2))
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
                end
            end
        end))

        State.Mb = mobileBtn

        task.delay(0.18, function()
            if not mobileBtn.Parent then return end
            TweenService:Create(mobileBtn, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 12, 0, 56),
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(mStuds, TweenInfo.new(0.32), { ImageTransparency = 0.78 }):Play()
            TweenService:Create(mGloss, TweenInfo.new(0.32), { BackgroundTransparency = 0.78 }):Play()
            TweenService:Create(mOuter, TweenInfo.new(0.32), { Transparency = 0 }):Play()
            if mInner then TweenService:Create(mInner, TweenInfo.new(0.32), { Transparency = 0.3 }):Play() end
            TweenService:Create(mIconBg, TweenInfo.new(0.32), { BackgroundTransparency = 0.28 }):Play()
            TweenService:Create(mIconBgStroke, TweenInfo.new(0.32), { Transparency = 0 }):Play()
            TweenService:Create(mobileBtnText, TweenInfo.new(0.32), { TextTransparency = 0 }):Play()
            TweenService:Create(mTextStroke, TweenInfo.new(0.32), { Transparency = 0 }):Play()
            TweenService:Create(mobileBtnIcon, TweenInfo.new(0.32), { ImageTransparency = 0 }):Play()
        end)
    end

    -- ============================================
    -- ANIMATED STARTUP ENTRANCE
    -- ============================================
    task.wait(0.08)
    if not mainFrame.Parent then
        return
    end

    setUIVisibleAnimated(true, true)

    task.wait(0.32)
    if not mainFrame.Parent then
        return
    end
    playSound(SOUNDS.Success, 0.4)

    task.wait(0.16)
    if not mainFrame.Parent then
        return
    end
    Feature.showNotification("SynceHub ready!", true)
end

return TabContent
