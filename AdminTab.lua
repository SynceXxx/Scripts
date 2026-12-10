-- xAdminTab.lua
-- SynceHub Admin & NameTag Hub — Break & Eggs Pickaxe GUI Edition (Crimson Red / Black / White Glass Theme)
-- Full 9-Tab Interface: HOME, CMDS (153), PLAYERS, OUTFIT, NAMETAG, EMOTES, WORLD, MOD, SET
-- Compact PC & Mobile layout, unrestricted screen-wide dragging (IgnoreGuiInset),
-- smooth Pop-In/Pop-Out open/close animations, diagonal glass-shine sweeps on TopBar,
-- Open/Close toggle, tabs, and feature buttons.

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
    Shadow = "rbxassetid://5554236805",
    -- Hub & UIverse icons
    AdminCrown = "rbxassetid://90585062575678",
    Fly = "rbxassetid://91122938584674",
    NoClip = "rbxassetid://103429202255592",
    Speed = "rbxassetid://87672752659319",
    God = "rbxassetid://113382075625158",
    Sword = "rbxassetid://90918398192880",
    Respawn = "rbxassetid://112638250227177",
    Emote = "rbxassetid://127793150014144",
    World = "rbxassetid://121611490946414",
    Music = "rbxassetid://121579414075141",
    Mod = "rbxassetid://137563828235691",
    RemoveTag = "rbxassetid://83209113873012",
    GetPosition = "rbxassetid://131354680051916",
    Teleport = "rbxassetid://97702274768362",
    CopyCoords = "rbxassetid://122433689534467",
    Rejoin = "rbxassetid://106554243135514",
    Keybind = "rbxassetid://105330233440321",
    Destroy = "rbxassetid://137032142339509",
    MobileHide = "rbxassetid://114167695335193",
    MobileShow = "rbxassetid://99334701468696",
}

local THEME = {
    WindowBg = Color3.fromRGB(26, 26, 30),
    WindowOuterStroke = Color3.fromRGB(0, 0, 0),
    WindowInnerStroke = Color3.fromRGB(255, 255, 255),

    CardBg = Color3.fromRGB(42, 42, 48),
    DamageInfoBg = Color3.fromRGB(10, 10, 14),
    TextWhite = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(185, 185, 195),
    TextOutline = Color3.fromRGB(14, 14, 18),
    DarkBorder = Color3.fromRGB(0, 0, 0),
    AccentRed = Color3.fromRGB(235, 36, 48),

    TopBarGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(162, 12, 22)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(238, 38, 50)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(158, 12, 22)),
    }),
    TopBarOuterStroke = Color3.fromRGB(12, 12, 15),
    TopBarInnerStroke = Color3.fromRGB(255, 220, 222),

    SectionGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 118, 126)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    }),

    Variants = {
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
        },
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
        },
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
        },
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
        },
    },
}

-- ============================================
-- SHARED STYLE HELPERS
-- ============================================
local function playSound(soundId, volume)
    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Volume = volume or 0.45
        sound.Parent = SoundService
        sound:Play()
        Debris:AddItem(sound, 2)
    end)
end

local function getViewportSize()
    local camera = workspace.CurrentCamera or workspace:WaitForChild("CurrentCamera", 5)
    return camera and camera.ViewportSize or Vector2.new(800, 600)
end

local function parentGui(gui, localPlayer)
    if type(gethui) == "function" then
        local ok = pcall(function()
            local hui = gethui()
            if hui then gui.Parent = hui end
        end)
        if ok and gui.Parent then return end
    end
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent and localPlayer then
        gui.Parent = localPlayer:WaitForChild("PlayerGui")
    end
end

local function isPointerInput(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function setDisplayFont(guiText)
    local ok = pcall(function()
        guiText.FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
    end)
    if not ok then guiText.Font = Enum.Font.FredokaOne end
end

local function setGothamFont(guiText, weight)
    local w = weight or Enum.FontWeight.ExtraBold
    local ok = pcall(function()
        guiText.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", w, Enum.FontStyle.Normal)
    end)
    if not ok then
        guiText.Font = (w == Enum.FontWeight.Heavy) and Enum.Font.GothamBlack or Enum.Font.GothamBold
    end
end

local function addDoubleStroke(parent, outerColor, outerThickness, innerColor, innerThickness, innerTransparency)
    local outer = Instance.new("UIStroke")
    outer.Name = "Outer"
    outer.Color = outerColor or THEME.DarkBorder
    outer.Thickness = outerThickness or 2.4
    outer.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outer.Parent = parent

    local inner = nil
    if innerColor then
        inner = Instance.new("UIStroke")
        inner.Name = "Inner"
        inner.Color = innerColor
        inner.Thickness = innerThickness or 1.4
        inner.Transparency = innerTransparency or 0
        inner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        local ok = pcall(function() inner.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
        if ok then inner.Parent = parent else inner:Destroy() inner = nil end
    end
    return outer, inner
end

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

local function addInnerShine(parent, transparency, cornerRadius, zIndex)
    local shine = Instance.new("ImageLabel")
    shine.Name = "InnerShine"
    shine.Size = UDim2.new(1, 0, 1, 0)
    shine.Position = UDim2.new(0.5, 0, 0.5, 0)
    shine.AnchorPoint = Vector2.new(0.5, 0.5)
    shine.BackgroundTransparency = 1
    shine.Image = ASSETS.InnerShine
    shine.ImageColor3 = Color3.fromRGB(255, 255, 255)
    shine.ImageTransparency = transparency or 0.58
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

local function addTextOutline(label, color, thickness, transparency)
    local st = Instance.new("UIStroke")
    st.Name = "Outer"
    st.Color = color or THEME.TextOutline
    st.Thickness = thickness or 2.0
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
        pcall(function() State.G:Destroy() end)
        State.G = nil
    end

    local connIndex = 0
    local function trackConnection(keyOrConn, maybeConn)
        local key, conn
        if maybeConn ~= nil then key, conn = keyOrConn, maybeConn
        else connIndex += 1 key, conn = "UI_" .. tostring(connIndex), keyOrConn end
        if State.Co[key] and State.Co[key].Disconnect then
            pcall(function() State.Co[key]:Disconnect() end)
        end
        State.Co[key] = conn
        return conn
    end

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

        local bars = {}
        if opts.noSweep ~= true then
            local barOpacity = opts.barTransparency or 0.62
            local specs = opts.compact and {
                { offset = -0.10, w = 0.14 },
                { offset = 0.08, w = 0.08 },
            } or {
                { offset = -0.09, w = 0.048 },
                { offset = 0.00, w = 0.078 },
                { offset = 0.09, w = 0.045 },
            }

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
                phase = opts.phase or (#glassSweepGroups * 0.19),
                speed = opts.speed or 0.36,
                cycle = opts.cycle or 2.5,
                alwaysAnimate = opts.alwaysAnimate == true,
            })
        end

        return clip, topGloss
    end

    local function destroyHub()
        if type(State.Cleanup) == "function" then
            State.Cleanup(true)
            return
        end
        State.U = true
        _G.SynceHubAdminLoaded = nil
        if Feature and type(Feature.cleanup) == "function" then pcall(Feature.cleanup) end
        for _, conn in pairs(State.Co) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
        State.Co = {}
        if State.Mb then pcall(function() State.Mb:Destroy() end) State.Mb = nil end
        if State.G then pcall(function() State.G:Destroy() end) State.G = nil end
    end

    -- Compact responsive sizing (sleek on both Mobile & PC!)
    local viewport = getViewportSize()
    local windowWidth = isMobile and math.clamp(viewport.X - 38, 258, 312) or 334
    local windowHeight = isMobile and math.clamp(viewport.Y - 84, 254, 362) or 428
    local topBarHeight = isMobile and 42 or 45
    local tabBarHeight = 32
    local pad = 9

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHubAdmin"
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

    local bodyClip = Instance.new("Frame")
    bodyClip.Name = "BodyBackground"
    bodyClip.Size = UDim2.new(1, 0, 1, 0)
    bodyClip.BackgroundTransparency = 1
    bodyClip.ClipsDescendants = true
    bodyClip.ZIndex = 2
    bodyClip.Parent = mainFrame
    addStudsOverlay(bodyClip, 44, 0.78, 0, 2)

    -- ============================================
    -- FLOATING CRIMSON RED TOPBAR + GLASS SHINE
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

    local titleBack = Instance.new("TextLabel")
    titleBack.Size = UDim2.new(1, -78, 0, 21)
    titleBack.Position = UDim2.new(0, 11, 0, 3)
    titleBack.BackgroundTransparency = 1
    titleBack.Text = "SynceHub"
    titleBack.TextColor3 = THEME.TextOutline
    setGothamFont(titleBack, Enum.FontWeight.Heavy)
    titleBack.TextSize = 17
    titleBack.TextXAlignment = Enum.TextXAlignment.Left
    titleBack.ZIndex = 23
    titleBack.Parent = header
    addTextOutline(titleBack, THEME.DarkBorder, 2.4, 0)

    local titleFront = Instance.new("TextLabel")
    titleFront.Size = UDim2.new(1, 0, 1, 0)
    titleFront.Position = UDim2.new(0.5, 0, 0.42, 0)
    titleFront.AnchorPoint = Vector2.new(0.5, 0.5)
    titleFront.BackgroundTransparency = 1
    titleFront.Text = "SynceHub"
    titleFront.TextColor3 = THEME.TextWhite
    setGothamFont(titleFront, Enum.FontWeight.Heavy)
    titleFront.TextSize = 17
    titleFront.TextXAlignment = Enum.TextXAlignment.Left
    titleFront.ZIndex = 24
    titleFront.Parent = titleBack
    addTextOutline(titleFront, THEME.DarkBorder, 2.0, 0)

    local subPill = Instance.new("Frame")
    subPill.Size = UDim2.new(0, 152, 0, 14)
    subPill.Position = UDim2.new(0, 11, 1, -16)
    subPill.BackgroundColor3 = THEME.DamageInfoBg
    subPill.BackgroundTransparency = 0.35
    subPill.BorderSizePixel = 0
    subPill.ZIndex = 23
    subPill.Parent = header
    local spc = Instance.new("UICorner") spc.CornerRadius = UDim.new(0, 5) spc.Parent = subPill
    local sps = Instance.new("UIStroke") sps.Color = THEME.DarkBorder sps.Thickness = 1.6 sps.Parent = subPill

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -6, 1, 0)
    subtitleLabel.Position = UDim2.new(0, 3, 0, 0)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = (gameName or "Admin & NameTag") .. " " .. tostring(version or "")
    subtitleLabel.TextColor3 = THEME.TextWhite
    setGothamFont(subtitleLabel, Enum.FontWeight.ExtraBold)
    subtitleLabel.TextSize = 9
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
    subtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    subtitleLabel.ZIndex = 24
    subtitleLabel.Parent = subPill

    -- Header 26x26 Square Buttons
    local function createHeaderSquareBtn(name, symbolText, offsetX, variantKey)
        local style = THEME.Variants[variantKey]
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, 26, 0, 26)
        btn.Position = UDim2.new(1, offsetX, 0.5, 0)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 25
        btn.Parent = header

        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = btn
        local g = Instance.new("UIGradient")
        g.Rotation = -90
        g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, style.Bottom), ColorSequenceKeypoint.new(1, style.Top) })
        g.Parent = btn

        addDoubleStroke(btn, style.Outer, 2.2, style.Inner, 1.2, style.InnerTrans or 0.25)
        addStudsOverlay(btn, 28, 0.78, 6, 26)
        addGlassEffect(btn, 6, 26, { compact = true, glossTransparency = 0.78, barTransparency = 0.52, speed = 0.45, cycle = 2.6 })

        local btnScale = Instance.new("UIScale") btnScale.Parent = btn
        local lbl = Instance.new("TextLabel")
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
            if isPointerInput(input) then TweenService:Create(btnScale, TweenInfo.new(0.08), { Scale = 0.88 }):Play() end
        end)
        btn.InputEnded:Connect(function(input)
            if isPointerInput(input) then TweenService:Create(btnScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
        end)
        return btn, lbl
    end

    local closeBtn = createHeaderSquareBtn("Close", "X", -20, "darkred")
    local minimizeBtn, minimizeLbl = createHeaderSquareBtn("Minimize", "−", -52, "obsidian")

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- HORIZONTAL SCROLLABLE TAB BAR (RED/BLACK/WHITE)
    -- ============================================
    local tabBarTop = math.floor(topBarHeight * 0.5) + 6
    local tabBar = Instance.new("ScrollingFrame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, -(pad * 2), 0, tabBarHeight)
    tabBar.Position = UDim2.new(0, pad, 0, tabBarTop)
    tabBar.BackgroundTransparency = 1
    tabBar.BorderSizePixel = 0
    tabBar.ScrollBarThickness = 0
    tabBar.ScrollingDirection = Enum.ScrollingDirection.X
    tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabBar.ZIndex = 12
    tabBar.Parent = mainFrame

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    tabLayout.Padding = UDim.new(0, 5)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabBar

    local tabPad = Instance.new("UIPadding")
    tabPad.PaddingLeft = UDim.new(0, 2)
    tabPad.PaddingRight = UDim.new(0, 2)
    tabPad.Parent = tabBar

    -- ============================================
    -- PAGE CONTENT HOST
    -- ============================================
    local contentTopOffset = tabBarTop + tabBarHeight + 5
    local pageHost = Instance.new("Frame")
    pageHost.Name = "PageHost"
    pageHost.Size = UDim2.new(1, -4, 1, -(contentTopOffset + 5))
    pageHost.Position = UDim2.new(0, 2, 0, contentTopOffset)
    pageHost.BackgroundTransparency = 1
    pageHost.ZIndex = 6
    pageHost.Parent = mainFrame

    -- Confirmation Dialog on Close
    local confirmOpen = false
    local function showConfirmDialog()
        if confirmOpen or mainFrame:FindFirstChild("ConfirmOverlay") then return end
        confirmOpen = true

        if isMinimized then
            isMinimized = false
            tabBar.Visible = true
            pageHost.Visible = true
            bodyClip.Visible = true
            mainShadow.Visible = true
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.84 end
            TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint), { Size = fullSize }):Play()
            minimizeLbl.Text = "−"
            task.wait(0.24)
        end
        if not mainFrame.Parent then confirmOpen = false return end

        local overlay = Instance.new("Frame")
        overlay.Name = "ConfirmOverlay"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.new(0, 0, 0)
        overlay.BackgroundTransparency = 1
        overlay.ZIndex = 2000
        overlay.Parent = mainFrame

        local blocker = Instance.new("TextButton")
        blocker.Size = UDim2.new(1, 0, 1, 0)
        blocker.BackgroundTransparency = 1
        blocker.Text = ""
        blocker.AutoButtonColor = false
        blocker.ZIndex = 2001
        blocker.Parent = overlay

        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, 232, 0, 134)
        dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
        dialog.AnchorPoint = Vector2.new(0.5, 0.5)
        dialog.BackgroundColor3 = THEME.WindowBg
        dialog.BorderSizePixel = 0
        dialog.ClipsDescendants = true
        dialog.ZIndex = 2002
        dialog.Parent = overlay

        local dc = Instance.new("UICorner") dc.CornerRadius = UDim.new(0, 10) dc.Parent = dialog
        addDoubleStroke(dialog, THEME.DarkBorder, 3, THEME.AccentRed, 1.5, 0.15)
        addStudsOverlay(dialog, 36, 0.80, 10, 2003)

        local dTop = Instance.new("Frame")
        dTop.Size = UDim2.new(1, 0, 0, 32)
        dTop.BackgroundColor3 = Color3.new(1, 1, 1)
        dTop.BorderSizePixel = 0
        dTop.ZIndex = 2004
        dTop.Parent = dialog
        local dTopGrad = Instance.new("UIGradient") dTopGrad.Color = THEME.TopBarGrad dTopGrad.Parent = dTop

        local dTitle = Instance.new("TextLabel")
        dTitle.Size = UDim2.new(1, -16, 1, 0)
        dTitle.Position = UDim2.new(0, 8, 0, 0)
        dTitle.BackgroundTransparency = 1
        dTitle.Text = "CLOSE SYNCEHUB?"
        dTitle.TextColor3 = THEME.TextWhite
        setGothamFont(dTitle, Enum.FontWeight.Heavy)
        dTitle.TextSize = 13
        dTitle.ZIndex = 2005
        dTitle.Parent = dTop
        addTextOutline(dTitle, THEME.DarkBorder, 2, 0)

        local dMsg = Instance.new("TextLabel")
        dMsg.Size = UDim2.new(1, -20, 0, 40)
        dMsg.Position = UDim2.new(0, 10, 0, 38)
        dMsg.BackgroundTransparency = 1
        dMsg.Text = "Unload Admin & NameTag Hub and reset effects?"
        dMsg.TextColor3 = Color3.fromRGB(235, 235, 242)
        setGothamFont(dMsg, Enum.FontWeight.Bold)
        dMsg.TextSize = 11
        dMsg.TextWrapped = true
        dMsg.ZIndex = 2005
        dMsg.Parent = dialog

        local function makeDlgBtn(txt, xPos, varKey, onClick)
            local st = THEME.Variants[varKey]
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, 98, 0, 32)
            b.Position = UDim2.new(0, xPos, 1, -42)
            b.BackgroundColor3 = Color3.new(1, 1, 1)
            b.Text = ""
            b.AutoButtonColor = false
            b.ZIndex = 2006
            b.Parent = dialog
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 7) bc.Parent = b
            local bg = Instance.new("UIGradient")
            bg.Rotation = -90
            bg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, st.Bottom), ColorSequenceKeypoint.new(1, st.Top) })
            bg.Parent = b
            addDoubleStroke(b, st.Outer, 2.2, st.Inner, 1.2, st.InnerTrans)
            local tl = Instance.new("TextLabel")
            tl.Size = UDim2.new(1, 0, 1, 0)
            tl.BackgroundTransparency = 1
            tl.Text = txt
            tl.TextColor3 = THEME.TextWhite
            setDisplayFont(tl)
            tl.TextSize = 13
            tl.ZIndex = 2007
            tl.Parent = b
            addTextOutline(tl, THEME.DarkBorder, 2, 0)
            b.MouseButton1Click:Connect(onClick)
        end

        local function dismiss()
            confirmOpen = false
            if overlay.Parent then overlay:Destroy() end
        end

        makeDlgBtn("Cancel", 12, "obsidian", function() playSound(SOUNDS.Click, 0.35) dismiss() end)
        makeDlgBtn("Destroy", 122, "crimson", function() playSound(SOUNDS.Click, 0.4) dismiss() destroyHub() end)

        TweenService:Create(overlay, TweenInfo.new(0.18), { BackgroundTransparency = 0.45 }):Play()
    end

    closeBtn.MouseButton1Click:Connect(function()
        playSound(SOUNDS.Click, 0.35)
        showConfirmDialog()
    end)

    minimizeBtn.MouseButton1Click:Connect(function()
        playSound(SOUNDS.Minimize, 0.35)
        isMinimized = not isMinimized
        if isMinimized then
            tabBar.Visible = false
            pageHost.Visible = false
            bodyClip.Visible = false
            mainShadow.Visible = false
            mainFrame.BackgroundTransparency = 1
            mainOuterStroke.Transparency = 1
            if mainInnerStroke then mainInnerStroke.Transparency = 1 end
            TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, windowWidth, 0, 2),
            }):Play()
            minimizeLbl.Text = "+"
        else
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.84 end
            bodyClip.Visible = true
            mainShadow.Visible = true
            TweenService:Create(mainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint), { Size = fullSize }):Play()
            minimizeLbl.Text = "−"
            task.delay(0.1, function()
                if not isMinimized and mainFrame.Parent then
                    tabBar.Visible = true
                    pageHost.Visible = true
                end
            end)
        end
    end)

    -- ============================================
    -- REUSABLE GLASS/STUDS COMPONENT BUILDERS
    -- ============================================
    local pages = {}
    local tabButtons = {}
    local activeTabKey = nil
    local onTabSelectedCallbacks = {}

    local function createPage(key, labelText, order)
        local sf = Instance.new("ScrollingFrame")
        sf.Name = "Page_" .. key
        sf.Size = UDim2.new(1, 0, 1, 0)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 4
        sf.ScrollBarImageColor3 = THEME.AccentRed
        sf.ScrollBarImageTransparency = 0.25
        sf.CanvasSize = UDim2.new(0, 0, 0, 0)
        sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sf.ClipsDescendants = true
        sf.Visible = false
        sf.ZIndex = 6
        sf.Parent = pageHost

        local pPad = Instance.new("UIPadding")
        pPad.PaddingLeft = UDim.new(0, pad)
        pPad.PaddingRight = UDim.new(0, pad + 3)
        pPad.PaddingTop = UDim.new(0, 4)
        pPad.PaddingBottom = UDim.new(0, pad + 6)
        pPad.Parent = sf

        local pLayout = Instance.new("UIListLayout")
        pLayout.Padding = UDim.new(0, 6)
        pLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pLayout.Parent = sf

        -- Tab Pill Button
        local tBtn = Instance.new("TextButton")
        tBtn.Name = "Tab_" .. key
        tBtn.Size = UDim2.new(0, math.max(54, #labelText * 8 + 18), 0, 26)
        tBtn.BackgroundColor3 = Color3.new(1, 1, 1)
        tBtn.Text = ""
        tBtn.AutoButtonColor = false
        tBtn.LayoutOrder = order
        tBtn.ZIndex = 13
        tBtn.Parent = tabBar

        local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(0, 6) tc.Parent = tBtn
        local tg = Instance.new("UIGradient") tg.Rotation = -90 tg.Parent = tBtn
        local tOuter, tInner = addDoubleStroke(tBtn, THEME.DarkBorder, 2.0, Color3.new(1, 1, 1), 1.2, 0.55)
        addStudsOverlay(tBtn, 26, 0.80, 6, 14)
        addGlassEffect(tBtn, 6, 14, { compact = true, noSweep = true, glossTransparency = 0.82 })

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -6, 1, 0)
        tLbl.Position = UDim2.new(0, 3, 0, 0)
        tLbl.BackgroundTransparency = 1
        tLbl.Text = labelText
        tLbl.TextColor3 = THEME.TextWhite
        setDisplayFont(tLbl)
        tLbl.TextSize = 11
        tLbl.ZIndex = 16
        tLbl.Parent = tBtn
        addTextOutline(tLbl, THEME.TextOutline, 1.8, 0)

        local function applyTabStyle(isSelected)
            local st = isSelected and THEME.Variants.crimson or THEME.Variants.obsidian
            tg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, st.Bottom),
                ColorSequenceKeypoint.new(1, st.Top),
            })
            tOuter.Color = st.Outer
            if tInner then
                tInner.Color = st.Inner
                tInner.Transparency = st.InnerTrans
            end
        end

        pages[key] = { Frame = sf, OrderCounter = 0 }
        tabButtons[key] = { Button = tBtn, ApplyStyle = applyTabStyle }

        tBtn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.35)
            for k, p in pairs(pages) do
                p.Frame.Visible = (k == key)
            end
            for k, tb in pairs(tabButtons) do
                tb.ApplyStyle(k == key)
            end
            activeTabKey = key
            if onTabSelectedCallbacks[key] then
                pcall(onTabSelectedCallbacks[key])
            end
        end)

        applyTabStyle(false)
        return sf
    end

    local function selectTab(key)
        for k, p in pairs(pages) do p.Frame.Visible = (k == key) end
        for k, tb in pairs(tabButtons) do tb.ApplyStyle(k == key) end
        activeTabKey = key
        if onTabSelectedCallbacks[key] then pcall(onTabSelectedCallbacks[key]) end
    end

    local function nextOrder(pageKey)
        local p = pages[pageKey]
        p.OrderCounter += 1
        return p.OrderCounter
    end

    local function createSection(parent, text, order)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 18)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = order or 0
        wrap.ZIndex = 7
        wrap.Parent = parent

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 2)
        line.Position = UDim2.new(0, 0, 0.5, 0)
        line.BackgroundColor3 = THEME.AccentRed
        line.BackgroundTransparency = 0.45
        line.BorderSizePixel = 0
        line.ZIndex = 7
        line.Parent = wrap

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, math.min(220, #text * 7 + 16), 0, 16)
        pill.Position = UDim2.new(0, 0, 0.5, -8)
        pill.BackgroundColor3 = THEME.DamageInfoBg
        pill.BorderSizePixel = 0
        pill.ZIndex = 8
        pill.Parent = wrap
        local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0, 5) pc.Parent = pill
        local ps = Instance.new("UIStroke") ps.Color = THEME.DarkBorder ps.Thickness = 1.6 ps.Parent = pill

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -6, 1, 0)
        lbl.Position = UDim2.new(0, 3, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = THEME.TextWhite
        setGothamFont(lbl, Enum.FontWeight.Heavy)
        lbl.TextSize = 10
        lbl.ZIndex = 9
        lbl.Parent = pill
        local lg = Instance.new("UIGradient") lg.Color = THEME.SectionGrad lg.Parent = lbl
        return wrap
    end

    local function createButton(parent, text, onClick, iconId, variantKey, order, height, noSweep)
        local style = THEME.Variants[variantKey or "crimson"]
        local btnH = height or 34

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, btnH)
        btn.BackgroundColor3 = Color3.new(1, 1, 1)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.LayoutOrder = order or 0
        btn.ZIndex = 8
        btn.Parent = parent

        local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 7) corner.Parent = btn
        local grad = Instance.new("UIGradient")
        grad.Rotation = -90
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Bottom),
            ColorSequenceKeypoint.new(1, style.Top),
        })
        grad.Parent = btn

        local outerSt, innerSt = addDoubleStroke(btn, style.Outer, 2.3, style.Inner, 1.3, style.InnerTrans)
        addStudsOverlay(btn, 32, 0.78, 7, 9)
        addGlassEffect(btn, 7, 10, {
            compact = true,
            noSweep = noSweep == true,
            glossTransparency = 0.82,
            barTransparency = 0.62,
            speed = 0.34,
            cycle = 2.8,
        })

        local scale = Instance.new("UIScale") scale.Parent = btn

        local textOffsetX = 10
        if iconId and iconId ~= "" then
            local badge = Instance.new("Frame")
            badge.Size = UDim2.new(0, btnH - 10, 0, btnH - 10)
            badge.Position = UDim2.new(0, 6, 0.5, -(btnH - 10) * 0.5)
            badge.BackgroundColor3 = style.BadgeBg
            badge.BackgroundTransparency = style.BadgeTrans
            badge.BorderSizePixel = 0
            badge.ZIndex = 11
            badge.Parent = btn
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = badge
            local bs = Instance.new("UIStroke") bs.Color = THEME.DarkBorder bs.Thickness = 1.6 bs.Parent = badge

            local ic = Instance.new("ImageLabel")
            ic.Size = UDim2.new(0.7, 0, 0.7, 0)
            ic.Position = UDim2.new(0.5, 0, 0.5, 0)
            ic.AnchorPoint = Vector2.new(0.5, 0.5)
            ic.BackgroundTransparency = 1
            ic.Image = iconId
            ic.ScaleType = Enum.ScaleType.Fit
            ic.ZIndex = 12
            ic.Parent = badge

            textOffsetX = btnH + 2
        end

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -(textOffsetX + 8), 1, 0)
        lbl.Position = UDim2.new(0, textOffsetX, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = THEME.TextWhite
        setDisplayFont(lbl)
        lbl.TextSize = 12
        lbl.TextXAlignment = (iconId and iconId ~= "") and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 12
        lbl.Parent = btn
        addTextOutline(lbl, THEME.TextOutline, 2.0, 0)

        local function setVariant(newKey)
            style = THEME.Variants[newKey] or THEME.Variants.crimson
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Bottom),
                ColorSequenceKeypoint.new(1, style.Top),
            })
            outerSt.Color = style.Outer
            if innerSt then
                innerSt.Color = style.Inner
                innerSt.Transparency = style.InnerTrans
            end
        end

        btn.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 0.95 }):Play()
            end
        end)
        btn.InputEnded:Connect(function(input)
            if isPointerInput(input) then
                TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
            end
        end)
        btn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.35)
            if onClick then onClick() end
        end)

        return btn, lbl, setVariant
    end

    local function createGrid(parent, cols, cellH, order)
        local grid = Instance.new("Frame")
        grid.Size = UDim2.new(1, 0, 0, 0)
        grid.AutomaticSize = Enum.AutomaticSize.Y
        grid.BackgroundTransparency = 1
        grid.LayoutOrder = order or 0
        grid.ZIndex = 7
        grid.Parent = parent

        local gl = Instance.new("UIGridLayout")
        local gap = 6
        local wScale = 1 / cols
        local wOff = -math.ceil(gap * (cols - 1) / cols)
        gl.CellSize = UDim2.new(wScale, wOff, 0, cellH or 32)
        gl.CellPadding = UDim2.new(0, gap, 0, gap)
        gl.SortOrder = Enum.SortOrder.LayoutOrder
        gl.Parent = grid
        return grid
    end

    local function createInputRow(parent, placeholder, initialText, buttonText, onAction, order)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 34)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 0
        row.ZIndex = 7
        row.Parent = parent

        local hasBtn = (buttonText and buttonText ~= "")
        local btnW = hasBtn and 64 or 0

        local well = Instance.new("Frame")
        well.Size = UDim2.new(1, hasBtn and -(btnW + 6) or 0, 1, 0)
        well.BackgroundColor3 = THEME.DamageInfoBg
        well.BorderSizePixel = 0
        well.ZIndex = 8
        well.Parent = row
        local wc = Instance.new("UICorner") wc.CornerRadius = UDim.new(0, 7) wc.Parent = well
        local ws = Instance.new("UIStroke") ws.Color = THEME.DarkBorder ws.Thickness = 2.2 ws.Parent = well

        local tb = Instance.new("TextBox")
        tb.Size = UDim2.new(1, -14, 1, 0)
        tb.Position = UDim2.new(0, 7, 0, 0)
        tb.BackgroundTransparency = 1
        tb.Text = initialText or ""
        tb.PlaceholderText = placeholder or ""
        tb.PlaceholderColor3 = Color3.fromRGB(145, 145, 155)
        tb.TextColor3 = THEME.TextWhite
        setGothamFont(tb, Enum.FontWeight.Bold)
        tb.TextSize = 11
        tb.ClearTextOnFocus = false
        tb.ClipsDescendants = true
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.ZIndex = 9
        tb.Parent = well

        tb.Focused:Connect(function() TweenService:Create(ws, TweenInfo.new(0.15), { Color = THEME.AccentRed }):Play() end)
        tb.FocusLost:Connect(function(enterPressed)
            TweenService:Create(ws, TweenInfo.new(0.15), { Color = THEME.DarkBorder }):Play()
            if enterPressed and onAction then onAction(tb.Text) end
        end)

        if hasBtn then
            local bHolder = Instance.new("Frame")
            bHolder.Size = UDim2.new(0, btnW, 1, 0)
            bHolder.Position = UDim2.new(1, -btnW, 0, 0)
            bHolder.BackgroundTransparency = 1
            bHolder.ZIndex = 8
            bHolder.Parent = row
            createButton(bHolder, buttonText, function()
                if onAction then onAction(tb.Text) end
            end, nil, "crimson", 1, 34, true)
        end

        return tb, row
    end

    local function createSlider(parent, labelText, minVal, maxVal, initVal, step, onChange, onCommit, order, hostScroll)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 58)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = order or 0
        wrap.ZIndex = 7
        wrap.Parent = parent

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -2, 1, -2)
        card.Position = UDim2.new(0.5, 0, 0.5, 0)
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.BackgroundColor3 = THEME.CardBg
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.ZIndex = 8
        card.Parent = wrap
        local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 8) cc.Parent = card
        addDoubleStroke(card, THEME.DarkBorder, 2.2, Color3.new(1, 1, 1), 1.2, 0.78)
        addStudsOverlay(card, 34, 0.80, 8, 9)
        addInnerShine(card, 0.60, 8, 9)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.65, 0, 0, 18)
        lbl.Position = UDim2.new(0, 9, 0, 5)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = THEME.TextWhite
        setDisplayFont(lbl)
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 11
        lbl.Parent = card
        addTextOutline(lbl, THEME.TextOutline, 2.0, 0)

        local curVal = math.clamp(tonumber(initVal) or minVal, minVal, maxVal)

        local valBox = Instance.new("TextBox")
        valBox.Size = UDim2.new(0, 48, 0, 18)
        valBox.Position = UDim2.new(1, -56, 0, 5)
        valBox.BackgroundColor3 = THEME.DamageInfoBg
        valBox.BackgroundTransparency = 0.25
        valBox.Text = tostring(curVal)
        valBox.TextColor3 = THEME.TextWhite
        setGothamFont(valBox, Enum.FontWeight.ExtraBold)
        valBox.TextSize = 11
        valBox.ClearTextOnFocus = false
        valBox.ZIndex = 11
        valBox.Parent = card
        local vc = Instance.new("UICorner") vc.CornerRadius = UDim.new(0, 5) vc.Parent = valBox
        local vs = Instance.new("UIStroke") vs.Color = THEME.DarkBorder vs.Thickness = 1.8 vs.Parent = valBox

        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1, -18, 0, 22)
        hit.Position = UDim2.new(0, 9, 1, -25)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 11
        hit.Parent = card

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 7)
        bar.Position = UDim2.new(0, 0, 0.5, -3)
        bar.BackgroundColor3 = THEME.DamageInfoBg
        bar.BorderSizePixel = 0
        bar.ZIndex = 11
        bar.Parent = hit
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(1, 0) bc.Parent = bar
        local bs = Instance.new("UIStroke") bs.Color = THEME.DarkBorder bs.Thickness = 1.8 bs.Parent = bar

        local pct0 = (curVal - minVal) / math.max(0.0001, maxVal - minVal)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(pct0, 0, 1, 0)
        fill.BackgroundColor3 = Color3.new(1, 1, 1)
        fill.BorderSizePixel = 0
        fill.ZIndex = 12
        fill.Parent = bar
        local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(1, 0) fc.Parent = fill
        local fg = Instance.new("UIGradient")
        fg.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 14, 24)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(250, 56, 68)),
        })
        fg.Parent = fill

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = UDim2.new(pct0, -7, 0.5, -7)
        knob.BackgroundColor3 = Color3.new(1, 1, 1)
        knob.BorderSizePixel = 0
        knob.ZIndex = 13
        knob.Parent = bar
        local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(0, 4) kc.Parent = knob
        addDoubleStroke(knob, THEME.DarkBorder, 2.0, THEME.AccentRed, 1.2, 0)

        local stepSize = step or 1
        local function applyVal(v, live)
            v = math.clamp(v, minVal, maxVal)
            v = math.floor(v / stepSize + 0.5) * stepSize
            if stepSize < 1 then
                v = math.floor(v * 100 + 0.5) / 100
            end
            local changed = (v ~= curVal)
            curVal = v
            valBox.Text = tostring(v)
            local p = (v - minVal) / math.max(0.0001, maxVal - minVal)
            fill.Size = UDim2.new(p, 0, 1, 0)
            knob.Position = UDim2.new(p, -7, 0.5, -7)
            if changed and onChange then onChange(v, live) end
        end

        valBox.FocusLost:Connect(function()
            local n = tonumber(valBox.Text)
            if n then
                applyVal(n, false)
                if onCommit then onCommit(curVal) end
            else
                valBox.Text = tostring(curVal)
            end
        end)

        local dragInp = nil
        local startVal = curVal
        hit.InputBegan:Connect(function(inp)
            if isPointerInput(inp) then
                dragInp = inp
                startVal = curVal
                if hostScroll then hostScroll.ScrollingEnabled = false end
                local bw = bar.AbsoluteSize.X
                if bw > 0 then
                    local p = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / bw, 0, 1)
                    applyVal(minVal + (maxVal - minVal) * p, true)
                end
            end
        end)
        trackConnection(UserInputService.InputChanged:Connect(function(inp)
            if not dragInp then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp == dragInp then
                local bw = bar.AbsoluteSize.X
                if bw > 0 then
                    local p = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / bw, 0, 1)
                    applyVal(minVal + (maxVal - minVal) * p, true)
                end
            end
        end))
        trackConnection(UserInputService.InputEnded:Connect(function(inp)
            if dragInp and (inp == dragInp or inp.UserInputType == Enum.UserInputType.MouseButton1) then
                dragInp = nil
                if hostScroll then hostScroll.ScrollingEnabled = true end
                if onCommit and curVal ~= startVal then onCommit(curVal) end
            end
        end))
        return wrap
    end

    local function createToggle(parent, text, initialState, onToggle, order)
        local stateVal = initialState == true
        local btn, lbl, setVar
        btn, lbl, setVar = createButton(
            parent,
            text .. ": " .. (stateVal and "ON" or "OFF"),
            function()
                stateVal = not stateVal
                lbl.Text = text .. ": " .. (stateVal and "ON" or "OFF")
                setVar(stateVal and "crimson" or "obsidian")
                if onToggle then onToggle(stateVal) end
            end,
            nil,
            stateVal and "crimson" or "obsidian",
            order,
            32,
            true
        )
        return btn, function(newVal)
            stateVal = newVal == true
            lbl.Text = text .. ": " .. (stateVal and "ON" or "OFF")
            setVar(stateVal and "crimson" or "obsidian")
        end
    end

    -- ============================================
    -- CREATE ALL 9 TABS
    -- ============================================
    local homePage    = createPage("HOME", "HOME", 1)
    local cmdsPage    = createPage("CMDS", "CMDS", 2)
    local playersPage = createPage("PLAYERS", "PLAYERS", 3)
    local outfitPage  = createPage("OUTFIT", "OUTFIT", 4)
    local nametagPage = createPage("NAMETAG", "NAMETAG", 5)
    local emotesPage  = createPage("EMOTES", "EMOTES", 6)
    local worldPage   = createPage("WORLD", "WORLD", 7)
    local modPage     = createPage("MOD", "MOD", 8)
    local setPage     = createPage("SET", "SET", 9)

    local sharedCmdBox = nil
    local selectedTargetLabel = nil
    local nametagTargetLabel = nil

    local function setSelectedTarget(name)
        Config.SelectedTarget = name or "me"
        local display = (Config.SelectedTarget == "me") and ("Target: ME (" .. LocalPlayer.Name .. ")") or ("Target: " .. Config.SelectedTarget)
        if selectedTargetLabel then selectedTargetLabel.Text = display end
        if nametagTargetLabel then nametagTargetLabel.Text = display end
    end

    -- ============================================
    -- TAB 1: HOME (COMMAND BAR + QUICK ACTIONS)
    -- ============================================
    do -- TAB_1
    createSection(homePage, "ENGINE STATUS", nextOrder("HOME"))

    local statusCard = Instance.new("Frame")
    statusCard.Size = UDim2.new(1, 0, 0, 44)
    statusCard.BackgroundColor3 = THEME.CardBg
    statusCard.BorderSizePixel = 0
    statusCard.LayoutOrder = nextOrder("HOME")
    statusCard.ZIndex = 8
    statusCard.Parent = homePage
    local stc = Instance.new("UICorner") stc.CornerRadius = UDim.new(0, 8) stc.Parent = statusCard
    addDoubleStroke(statusCard, THEME.DarkBorder, 2.2, THEME.AccentRed, 1.2, 0.35)
    addStudsOverlay(statusCard, 34, 0.80, 8, 9)

    local modeText = Instance.new("TextLabel")
    modeText.Size = UDim2.new(1, -16, 0, 18)
    modeText.Position = UDim2.new(0, 8, 0, 4)
    modeText.BackgroundTransparency = 1
    local hasSrv = Feature.hasServerAdmin()
    modeText.Text = hasSrv and "MODE: LIVE SERVER + CLIENT ENGINE" or "MODE: CLIENT VISUAL ENGINE (UNIVERSAL)"
    modeText.TextColor3 = THEME.TextWhite
    setGothamFont(modeText, Enum.FontWeight.Heavy)
    modeText.TextSize = 10
    modeText.TextXAlignment = Enum.TextXAlignment.Left
    modeText.ZIndex = 11
    modeText.Parent = statusCard

    local statSub = Instance.new("TextLabel")
    statSub.Size = UDim2.new(1, -16, 0, 16)
    statSub.Position = UDim2.new(0, 8, 0, 23)
    statSub.BackgroundTransparency = 1
    statSub.Text = string.format("153 Commands Ready  |  User: %s", LocalPlayer.DisplayName)
    statSub.TextColor3 = THEME.TextMuted
    setGothamFont(statSub, Enum.FontWeight.Bold)
    statSub.TextSize = 10
    statSub.TextXAlignment = Enum.TextXAlignment.Left
    statSub.ZIndex = 11
    statSub.Parent = statusCard

    createSection(homePage, "COMMAND BAR", nextOrder("HOME"))
    local homeCmdBox = createInputRow(homePage, "Type command... ex: ;fly me", "", "RUN", function(txt)
        Feature.runCommand(txt)
    end, nextOrder("HOME"))

    createSection(homePage, "QUICK ACTIONS", nextOrder("HOME"))
    local qGrid = createGrid(homePage, 2, 34, nextOrder("HOME"))
    local quickActions = {
        { "Fly", ";fly me", ASSETS.Fly, "crimson" },
        { "Unfly", ";unfly me", ASSETS.Fly, "obsidian" },
        { "NoClip", ";noclip me", ASSETS.NoClip, "crimson" },
        { "Clip", ";unnoclip me", ASSETS.NoClip, "obsidian" },
        { "God Mode", ";god me", ASSETS.God, "crimson" },
        { "Speed 50", ";speed me 50", ASSETS.Speed, "obsidian" },
        { "Heal 100", ";heal me", ASSETS.God, "obsidian" },
        { "Sword", ";sword me", ASSETS.Sword, "obsidian" },
        { "Disco", ";disco", ASSETS.World, "obsidian" },
        { "Respawn", ";respawn me", ASSETS.Respawn, "darkred" },
    }
    for i, qa in ipairs(quickActions) do
        createButton(qGrid, qa[1], function()
            Feature.runCommand(qa[2])
        end, qa[3], qa[4], i, 34, true)
    end

    createSection(homePage, "SHORTCUTS", nextOrder("HOME"))
    createButton(homePage, "Open NameTag & Roles", function() selectTab("NAMETAG") end, ASSETS.AdminCrown, "crimson", nextOrder("HOME"), 34)
    createButton(homePage, "Stop All Active Effects", function() Feature.endAllEffects(false) end, ASSETS.Destroy, "darkred", nextOrder("HOME"), 32, true)

    end

    -- ============================================
    -- TAB 2: CMDS (ALL 153 UIVERSE COMMANDS!)
    -- ============================================
    do -- TAB_2
    createSection(cmdsPage, "RUN / SEARCH 153 COMMANDS", nextOrder("CMDS"))
    sharedCmdBox = createInputRow(cmdsPage, ";command target args...", "", "RUN", function(txt)
        Feature.runCommand(txt)
    end, nextOrder("CMDS"))

    local searchBox
    local categories = { "All", "Movement", "Fun", "Troll", "World", "Tools", "Moderation", "Chat", "Server" }
    local activeCat = "All"
    local catBtns = {}
    local cmdCards = {}

    local function filterCommands()
        local q = (searchBox and searchBox.Text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        for _, item in ipairs(cmdCards) do
            local matchCat = (activeCat == "All") or (item.Category == activeCat)
            local matchQuery = (q == "") or (item.NameLower:find(q, 1, true) ~= nil) or (item.CatLower:find(q, 1, true) ~= nil)
            item.Btn.Visible = matchCat and matchQuery
        end
    end

    searchBox = createInputRow(cmdsPage, "Search commands (fly, jail, bighead...)", "", "CLR", function()
        if searchBox then
            searchBox.Text = ""
            filterCommands()
        end
    end, nextOrder("CMDS"))

    -- Category filter strip
    local catBar = Instance.new("ScrollingFrame")
    catBar.Size = UDim2.new(1, 0, 0, 26)
    catBar.BackgroundTransparency = 1
    catBar.BorderSizePixel = 0
    catBar.ScrollBarThickness = 0
    catBar.ScrollingDirection = Enum.ScrollingDirection.X
    catBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    catBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    catBar.LayoutOrder = nextOrder("CMDS")
    catBar.ZIndex = 8
    catBar.Parent = cmdsPage
    local catLayout = Instance.new("UIListLayout")
    catLayout.FillDirection = Enum.FillDirection.Horizontal
    catLayout.Padding = UDim.new(0, 4)
    catLayout.SortOrder = Enum.SortOrder.LayoutOrder
    catLayout.Parent = catBar

    local cmdListGrid = createGrid(cmdsPage, 2, 34, nextOrder("CMDS"))

    for idx, cat in ipairs(categories) do
        local cb = Instance.new("TextButton")
        cb.Size = UDim2.new(0, math.max(44, #cat * 7 + 14), 0, 24)
        cb.BackgroundColor3 = (cat == "All") and THEME.AccentRed or Color3.fromRGB(36, 36, 42)
        cb.Text = cat
        cb.TextColor3 = THEME.TextWhite
        setGothamFont(cb, Enum.FontWeight.ExtraBold)
        cb.TextSize = 10
        cb.AutoButtonColor = false
        cb.LayoutOrder = idx
        cb.ZIndex = 9
        cb.Parent = catBar
        local cbc = Instance.new("UICorner") cbc.CornerRadius = UDim.new(0, 5) cbc.Parent = cb
        local cbs = Instance.new("UIStroke") cbs.Color = THEME.DarkBorder cbs.Thickness = 1.6 cbs.Parent = cb
        catBtns[cat] = cb
        cb.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.3)
            activeCat = cat
            for k, b in pairs(catBtns) do
                b.BackgroundColor3 = (k == activeCat) and THEME.AccentRed or Color3.fromRGB(36, 36, 42)
            end
            filterCommands()
        end)
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(filterCommands)

    -- Populate ALL 153 Command Cards!
    for i, c in ipairs(Feature.Commands) do
        local b = createButton(cmdListGrid, c.Name, function()
            local usage = c.Usage
            if Config.SelectedTarget and Config.SelectedTarget ~= "me" then
                usage = usage:gsub(" me", " " .. Config.SelectedTarget)
            end
            if usage:sub(-1) == " " then
                sharedCmdBox.Text = usage .. (Config.SelectedTarget ~= "me" and Config.SelectedTarget or "")
                sharedCmdBox:CaptureFocus()
                Feature.showNotification("Filled: " .. usage .. " (edit & press RUN)", true)
            else
                sharedCmdBox.Text = usage
                Feature.runCommand(usage)
            end
        end, c.Icon, (c.Tag == "Owner" or c.Tag == "Admin") and "darkred" or "obsidian", i, 34, true)
        table.insert(cmdCards, {
            Btn = b,
            Category = c.Category,
            NameLower = c.Name:lower(),
            CatLower = c.Category:lower(),
        })
    end

    end

    -- ============================================
    -- TAB 3: PLAYERS
    -- ============================================
    do -- TAB_3
    createSection(playersPage, "SELECTED TARGET", nextOrder("PLAYERS"))
    local targetBanner = Instance.new("Frame")
    targetBanner.Size = UDim2.new(1, 0, 0, 28)
    targetBanner.BackgroundColor3 = THEME.DamageInfoBg
    targetBanner.LayoutOrder = nextOrder("PLAYERS")
    targetBanner.ZIndex = 8
    targetBanner.Parent = playersPage
    local tbc = Instance.new("UICorner") tbc.CornerRadius = UDim.new(0, 6) tbc.Parent = targetBanner
    local tbs = Instance.new("UIStroke") tbs.Color = THEME.AccentRed tbs.Thickness = 1.8 tbs.Parent = targetBanner

    selectedTargetLabel = Instance.new("TextLabel")
    selectedTargetLabel.Size = UDim2.new(1, -12, 1, 0)
    selectedTargetLabel.Position = UDim2.new(0, 6, 0, 0)
    selectedTargetLabel.BackgroundTransparency = 1
    selectedTargetLabel.Text = "Target: ME (" .. LocalPlayer.Name .. ")"
    selectedTargetLabel.TextColor3 = THEME.TextWhite
    setGothamFont(selectedTargetLabel, Enum.FontWeight.ExtraBold)
    selectedTargetLabel.TextSize = 11
    selectedTargetLabel.ZIndex = 9
    selectedTargetLabel.Parent = targetBanner

    local playerListHolder = Instance.new("Frame")
    playerListHolder.Size = UDim2.new(1, 0, 0, 0)
    playerListHolder.AutomaticSize = Enum.AutomaticSize.Y
    playerListHolder.BackgroundTransparency = 1
    playerListHolder.LayoutOrder = nextOrder("PLAYERS")
    playerListHolder.ZIndex = 7
    playerListHolder.Parent = playersPage
    local plLayout = Instance.new("UIListLayout")
    plLayout.Padding = UDim.new(0, 4)
    plLayout.SortOrder = Enum.SortOrder.LayoutOrder
    plLayout.Parent = playerListHolder

    local function rebuildPlayerList()
        for _, ch in ipairs(playerListHolder:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local function addEntry(label, targetVal, orderIdx)
            local isSel = (Config.SelectedTarget == targetVal)
            createButton(playerListHolder, label, function()
                setSelectedTarget(targetVal)
                rebuildPlayerList()
            end, nil, isSel and "crimson" or "obsidian", orderIdx, 28, true)
        end
        addEntry("ME (" .. LocalPlayer.DisplayName .. ")", "me", 1)
        addEntry("ALL PLAYERS (" .. tostring(#Players:GetPlayers()) .. ")", "all", 2)
        local idx = 3
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                addEntry(p.DisplayName .. " (@" .. p.Name .. ")", p.Name, idx)
                idx += 1
            end
        end
    end
    onTabSelectedCallbacks.PLAYERS = rebuildPlayerList
    rebuildPlayerList()

    createSection(playersPage, "TARGET ACTIONS", nextOrder("PLAYERS"))
    local pActGrid = createGrid(playersPage, 2, 32, nextOrder("PLAYERS"))
    local pActions = {
        { "Goto / TP", function() Feature.runCommand(";goto " .. Config.SelectedTarget) end, "crimson" },
        { "Bring (Vis)", function() Feature.runCommand(";bring " .. Config.SelectedTarget) end, "crimson" },
        { "Spectate", function() Feature.runCommand(";view " .. Config.SelectedTarget) end, "obsidian" },
        { "Unview", function() Feature.runCommand(";unview") end, "obsidian" },
        { "Follow", function() Feature.runCommand(";follow " .. Config.SelectedTarget) end, "obsidian" },
        { "Unfollow", function() Feature.runCommand(";unfollow") end, "obsidian" },
        { "Jail (Vis)", function() Feature.runCommand(";jail " .. Config.SelectedTarget) end, "darkred" },
        { "Unjail", function() Feature.runCommand(";unjail " .. Config.SelectedTarget) end, "obsidian" },
        { "Ice (Vis)", function() Feature.runCommand(";ice " .. Config.SelectedTarget) end, "obsidian" },
        { "Unice", function() Feature.runCommand(";unice " .. Config.SelectedTarget) end, "obsidian" },
        { "Explode", function() Feature.runCommand(";explode " .. Config.SelectedTarget) end, "darkred" },
        { "Fling", function() Feature.runCommand(";fling " .. Config.SelectedTarget) end, "darkred" },
        { "Paint Red", function() Feature.runCommand(";paint " .. Config.SelectedTarget .. " red") end, "obsidian" },
        { "Clone", function() Feature.runCommand(";clone " .. Config.SelectedTarget) end, "obsidian" },
    }
    for i, act in ipairs(pActions) do
        createButton(pActGrid, act[1], act[2], nil, act[3], i, 32, true)
    end

    end

    -- ============================================
    -- TAB 4: OUTFIT (100% UIVERSE OUTFITS PORT)
    -- ============================================
    do -- TAB_4
    createSection(outfitPage, "BODY MODIFIERS", nextOrder("OUTFIT"))
    local bodyGrid = createGrid(outfitPage, 3, 30, nextOrder("OUTFIT"))
    local bodyMods = {
        { "BigHead", ";bighead me" }, { "SmallHead", ";smallhead me" }, { "Potato", ";potatohead me" },
        { "Dwarf", ";dwarf me" }, { "Fat", ";fat me" }, { "Thin", ";thin me" },
        { "Squash", ";squash me" }, { "Invis", ";invisible me" }, { "Visible", ";visible me" },
        { "ClearHats", ";clearhats me" }, { "Reflect", ";reflect me 60" }, { "Reset", ";respawn me" },
    }
    for i, bm in ipairs(bodyMods) do
        createButton(bodyGrid, bm[1], function()
            Feature.runCommand(bm[2]:gsub(" me", " " .. Config.SelectedTarget))
        end, nil, bm[1] == "Reset" and "darkred" or "obsidian", i, 30, true)
    end

    createSection(outfitPage, "SIZE PRESETS", nextOrder("OUTFIT"))
    local sizeGrid = createGrid(outfitPage, 3, 28, nextOrder("OUTFIT"))
    for i, sz in ipairs({ "0.5", "1", "1.5", "2", "3", "5" }) do
        createButton(sizeGrid, sz .. "x", function()
            Feature.runCommand(";size " .. Config.SelectedTarget .. " " .. sz)
        end, nil, sz == "1" and "crimson" or "obsidian", i, 28, true)
    end

    createSection(outfitPage, "PAINT COLOR", nextOrder("OUTFIT"))
    createToggle(outfitPage, "Paint Clothes Too", Config.PaintClothes, function(v)
        Config.PaintClothes = v
    end, nextOrder("OUTFIT"))

    local paintGrid = createGrid(outfitPage, 5, 28, nextOrder("OUTFIT"))
    local paints = {
        { "Red", Color3.fromRGB(235, 36, 48) }, { "Orange", Color3.fromRGB(255, 130, 25) },
        { "Yellow", Color3.fromRGB(255, 220, 40) }, { "Green", Color3.fromRGB(40, 205, 85) },
        { "Blue", Color3.fromRGB(40, 125, 255) }, { "DarkBlue", Color3.fromRGB(20, 50, 145) },
        { "Purple", Color3.fromRGB(165, 65, 255) }, { "Pink", Color3.fromRGB(255, 80, 190) },
        { "Black", Color3.fromRGB(22, 22, 26) }, { "White", Color3.fromRGB(245, 245, 250) },
    }
    for i, pt in ipairs(paints) do
        local sw = Instance.new("TextButton")
        sw.BackgroundColor3 = pt[2]
        sw.Text = ""
        sw.AutoButtonColor = false
        sw.LayoutOrder = i
        sw.ZIndex = 9
        sw.Parent = paintGrid
        local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 6) sc.Parent = sw
        addDoubleStroke(sw, THEME.DarkBorder, 2.0, Color3.new(1, 1, 1), 1.0, 0.4)
        sw.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.35)
            Feature.runCommand(";paint " .. Config.SelectedTarget .. " " .. pt[1])
        end)
    end

    createSection(outfitPage, "MATERIALS & TRANSPARENCY", nextOrder("OUTFIT"))
    local matGrid = createGrid(outfitPage, 3, 28, nextOrder("OUTFIT"))
    for i, mat in ipairs({ "Plastic", "Neon", "ForceField", "Glass", "Metal", "Ice" }) do
        createButton(matGrid, mat, function()
            Feature.runCommand(";material " .. Config.SelectedTarget .. " " .. mat)
        end, nil, mat == "Neon" and "crimson" or "obsidian", i, 28, true)
    end

    createSlider(outfitPage, "Transparency", 0, 1, Config.Transparency, 0.05, function(v)
        Feature.applyBodyMod("transparency", nil, v)
    end, nil, nextOrder("OUTFIT"), outfitPage)

    end

    -- ============================================
    -- TAB 5: NAMETAG (100% UIVERSE OVERHEAD TAGS & ROLES PORT!)
    -- ============================================
    do -- TAB_5
    createSection(nametagPage, "OVERHEAD NAMETAG CONTROL", nextOrder("NAMETAG"))

    createToggle(nametagPage, "Overhead NameTags", Config.TagsEnabled, function(v)
        Feature.setTagsEnabled(v, false)
    end, nextOrder("NAMETAG"))

    local ntBanner = Instance.new("Frame")
    ntBanner.Size = UDim2.new(1, 0, 0, 26)
    ntBanner.BackgroundColor3 = THEME.DamageInfoBg
    ntBanner.LayoutOrder = nextOrder("NAMETAG")
    ntBanner.ZIndex = 8
    ntBanner.Parent = nametagPage
    local ntbc = Instance.new("UICorner") ntbc.CornerRadius = UDim.new(0, 6) ntbc.Parent = ntBanner
    local ntbs = Instance.new("UIStroke") ntbs.Color = THEME.AccentRed ntbs.Thickness = 1.6 ntbs.Parent = ntBanner
    nametagTargetLabel = Instance.new("TextLabel")
    nametagTargetLabel.Size = UDim2.new(1, -10, 1, 0)
    nametagTargetLabel.Position = UDim2.new(0, 5, 0, 0)
    nametagTargetLabel.BackgroundTransparency = 1
    nametagTargetLabel.Text = "Target: ME (" .. LocalPlayer.Name .. ")"
    nametagTargetLabel.TextColor3 = THEME.TextWhite
    setGothamFont(nametagTargetLabel, Enum.FontWeight.ExtraBold)
    nametagTargetLabel.TextSize = 10
    nametagTargetLabel.ZIndex = 9
    nametagTargetLabel.Parent = ntBanner

    local ntTargetInput = createInputRow(nametagPage, "Target (me / all / username)", "me", "SET", function(txt)
        setSelectedTarget(txt ~= "" and txt or "me")
        Feature.showNotification("NameTag target: " .. Config.SelectedTarget, true)
    end, nextOrder("NAMETAG"))

    createSection(nametagPage, "GIVE ROLE TAG", nextOrder("NAMETAG"))
    local roleGrid = createGrid(nametagPage, 2, 34, nextOrder("NAMETAG"))
    for i, r in ipairs(Feature.BuiltInRoles) do
        createButton(roleGrid, r.Key:upper(), function()
            Feature.setPlayerTag(Config.SelectedTarget, r.Key, false)
        end, r.Icon, r.Key == "Owner" and "crimson" or "obsidian", i, 34, true)
    end

    createButton(nametagPage, "REMOVE / HIDE TAG", function()
        Feature.setPlayerTag(Config.SelectedTarget, "None", false)
    end, ASSETS.RemoveTag, "darkred", nextOrder("NAMETAG"), 32, true)

    -- Custom Tags Section
    createSection(nametagPage, "CREATE CUSTOM TAG", nextOrder("NAMETAG"))
    local ctNameBox = createInputRow(nametagPage, "Tag Name (max 14 chars, ex: VIP)", "", nil, nil, nextOrder("NAMETAG"))
    local ctIconBox = createInputRow(nametagPage, "Icon Image ID (optional)", "", nil, nil, nextOrder("NAMETAG"))

    local selectedColorIdx = 3 -- Red default
    local colorGrid = createGrid(nametagPage, 4, 26, nextOrder("NAMETAG"))
    local colorSwatches = {}
    for i, col in ipairs(Feature.CustomTagColors) do
        local sw = Instance.new("TextButton")
        sw.BackgroundColor3 = col.Color
        sw.Text = col.Name
        sw.TextColor3 = THEME.TextWhite
        setGothamFont(sw, Enum.FontWeight.Heavy)
        sw.TextSize = 9
        sw.AutoButtonColor = false
        sw.LayoutOrder = i
        sw.ZIndex = 9
        sw.Parent = colorGrid
        local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 5) sc.Parent = sw
        local st = Instance.new("UIStroke")
        st.Color = (i == selectedColorIdx) and THEME.TextWhite or THEME.DarkBorder
        st.Thickness = (i == selectedColorIdx) and 2.5 or 1.6
        st.Parent = sw
        addTextOutline(sw, THEME.DarkBorder, 1.6, 0)
        colorSwatches[i] = st
        sw.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.3)
            selectedColorIdx = i
            for j, strokeObj in ipairs(colorSwatches) do
                strokeObj.Color = (j == i) and THEME.TextWhite or THEME.DarkBorder
                strokeObj.Thickness = (j == i) and 2.5 or 1.6
            end
        end)
    end

    local customListHolder = Instance.new("Frame")
    customListHolder.Size = UDim2.new(1, 0, 0, 0)
    customListHolder.AutomaticSize = Enum.AutomaticSize.Y
    customListHolder.BackgroundTransparency = 1
    customListHolder.ZIndex = 7
    local customListLayout = Instance.new("UIListLayout")
    customListLayout.Padding = UDim.new(0, 5)
    customListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    customListLayout.Parent = customListHolder

    local function rebuildCustomTagList()
        for _, ch in ipairs(customListHolder:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local list = Feature.getCustomTags()
        for i, c in ipairs(list) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 30)
            row.BackgroundTransparency = 1
            row.LayoutOrder = i
            row.ZIndex = 8
            row.Parent = customListHolder

            local wearHolder = Instance.new("Frame")
            wearHolder.Size = UDim2.new(1, -56, 1, 0)
            wearHolder.BackgroundTransparency = 1
            wearHolder.Parent = row
            createButton(wearHolder, "WEAR: " .. c.Name, function()
                Feature.setPlayerTag(Config.SelectedTarget, c.Key, false)
            end, c.Icon, "obsidian", 1, 30, true)

            local delHolder = Instance.new("Frame")
            delHolder.Size = UDim2.new(0, 50, 1, 0)
            delHolder.Position = UDim2.new(1, -50, 0, 0)
            delHolder.BackgroundTransparency = 1
            delHolder.Parent = row
            createButton(delHolder, "DEL", function()
                Feature.deleteCustomTag(c.Key, false)
                rebuildCustomTagList()
            end, nil, "darkred", 2, 30, true)
        end
    end

    createButton(nametagPage, "CREATE & APPLY TAG", function()
        local ok, key = Feature.createCustomTag(ctNameBox.Text, ctIconBox.Text, selectedColorIdx, false)
        if ok and key then
            Feature.setPlayerTag(Config.SelectedTarget, key, true)
            ctNameBox.Text = ""
            ctIconBox.Text = ""
            rebuildCustomTagList()
        end
    end, ASSETS.AdminCrown, "crimson", nextOrder("NAMETAG"), 34)

    customListHolder.LayoutOrder = nextOrder("NAMETAG")
    customListHolder.Parent = nametagPage

    -- NameTag Display Settings
    createSection(nametagPage, "TAG DISPLAY SETTINGS", nextOrder("NAMETAG"))
    createToggle(nametagPage, "Show Own Tag", Config.ShowOwnTag, function(v)
        Config.ShowOwnTag = v
        Feature.refreshAllTags()
    end, nextOrder("NAMETAG"))

    createToggle(nametagPage, "Stud Pill Badge Style", not Config.BadgePlain, function(v)
        Config.BadgePlain = not v
        Feature.refreshAllTags()
    end, nextOrder("NAMETAG"))

    createToggle(nametagPage, "Show Country Flag", Config.ShowCountry, function(v)
        Config.ShowCountry = v
        Feature.refreshAllTags()
    end, nextOrder("NAMETAG"))

    createInputRow(nametagPage, "Country Code (ID, US, JP, KR...)", Config.CountryCode or "ID", "FLAG", function(txt)
        Feature.setCountryCode(txt, Config.SelectedTarget, false)
    end, nextOrder("NAMETAG"))

    createToggle(nametagPage, "Show Mic Bubble", Config.ShowMic, function(v)
        Config.ShowMic = v
        Feature.refreshAllTags()
    end, nextOrder("NAMETAG"))

    local micGrid = createGrid(nametagPage, 3, 28, nextOrder("NAMETAG"))
    for i, m in ipairs({ { "Mic OFF", "off" }, { "Mic ON", "on" }, { "Mic TALK", "talk" } }) do
        createButton(micGrid, m[1], function()
            Feature.setMicMode(m[2], false)
        end, nil, m[2] == "talk" and "crimson" or "obsidian", i, 28, true)
    end

    createSlider(nametagPage, "Tag Size", 0.4, 1.8, Config.TagSize, 0.05, function(v)
        Config.TagSize = v
        Feature.refreshAllTags()
    end, nil, nextOrder("NAMETAG"), nametagPage)

    createSlider(nametagPage, "Height Offset", 0.5, 4.0, Config.HeightOffset, 0.1, function(v)
        Config.HeightOffset = v
        Feature.refreshAllTags()
    end, nil, nextOrder("NAMETAG"), nametagPage)

    end

    -- ============================================
    -- TAB 6: EMOTES (ALL 8 UIVERSE EMOTES + CUSTOM)
    -- ============================================
    do -- TAB_6
    createSection(emotesPage, "DEFAULT EMOTES", nextOrder("EMOTES"))
    local emGrid = createGrid(emotesPage, 2, 34, nextOrder("EMOTES"))
    for i, em in ipairs(Feature.DefaultEmotes) do
        createButton(emGrid, em.Name, function()
            Feature.playEmote(em.Id, em.Name)
        end, ASSETS.Emote, "obsidian", i, 34, true)
    end

    createSection(emotesPage, "CUSTOM ANIMATION", nextOrder("EMOTES"))
    createInputRow(emotesPage, "Animation Asset ID...", "", "PLAY", function(txt)
        Feature.playEmote(txt, "Custom")
    end, nextOrder("EMOTES"))

    createButton(emotesPage, "STOP EMOTE", function()
        Feature.stopEmote(false)
    end, ASSETS.Destroy, "darkred", nextOrder("EMOTES"), 34)

    end

    -- ============================================
    -- TAB 7: WORLD & VISUALS
    -- ============================================
    do -- TAB_7
    createSection(worldPage, "LIGHTING & FUN FX", nextOrder("WORLD"))
    createToggle(worldPage, "Disco Mode", false, function(v) Feature.setDisco(v, false) end, nextOrder("WORLD"))
    createToggle(worldPage, "NightVision / Fullbright", false, function(v) Feature.setNightVision(v, false) end, nextOrder("WORLD"))
    createToggle(worldPage, "LaserEyes (Red)", false, function(v) Feature.setLaserEyes(v, "red", false) end, nextOrder("WORLD"))

    createSlider(worldPage, "Time of Day", 0, 24, Config.TimeOfDay, 0.5, function(v)
        Feature.setTime(v, true)
    end, function(v) Feature.setTime(v, false) end, nextOrder("WORLD"), worldPage)

    createSlider(worldPage, "Field of View (FOV)", 40, 120, Config.FOV, 1, function(v)
        Feature.setFOV(v, true)
    end, function(v) Feature.setFOV(v, false) end, nextOrder("WORLD"), worldPage)

    createSlider(worldPage, "Screen Blur", 0, 56, Config.BlurSize, 1, function(v)
        Feature.setBlur(v, true)
    end, function(v) Feature.setBlur(v, false) end, nextOrder("WORLD"), worldPage)

    createSection(worldPage, "CLIENT MUSIC PLAYER", nextOrder("WORLD"))
    createInputRow(worldPage, "Audio / Sound ID...", "", "PLAY", function(txt)
        Feature.playMusic(txt, 0.6, 1)
    end, nextOrder("WORLD"))
    createButton(worldPage, "Stop Music", function() Feature.stopMusic(false) end, ASSETS.Music, "darkred", nextOrder("WORLD"), 32, true)

    createSection(worldPage, "WORLD TOOLS", nextOrder("WORLD"))
    local wGrid = createGrid(worldPage, 2, 32, nextOrder("WORLD"))
    createButton(wGrid, "Clone Me", function() Feature.runCommand(";clone me") end, nil, "obsidian", 1, 32, true)
    createButton(wGrid, "BTools", function() Feature.runCommand(";buildingtools me") end, nil, "obsidian", 2, 32, true)
    createButton(wGrid, "Sword", function() Feature.runCommand(";sword me") end, nil, "obsidian", 3, 32, true)
    createButton(wGrid, "Clear FX", function() Feature.runCommand(";clear") end, nil, "darkred", 4, 32, true)

    end

    -- ============================================
    -- TAB 8: MOD (BAN / KICK / BANNERS / EFFECTS / LOGS)
    -- ============================================
    do -- TAB_8
    createSection(modPage, "MODERATION ACTIONS", nextOrder("MOD"))
    local modUserBox = createInputRow(modPage, "Player username / UserId...", "", nil, nil, nextOrder("MOD"))
    local modReasonBox = createInputRow(modPage, "Reason (optional)...", "", nil, nil, nextOrder("MOD"))

    local durations = { "This Server", "1 Hour", "1 Day", "7 Days", "Forever" }
    local durIndex = 1
    local durBtn, durLbl
    durBtn, durLbl = createButton(modPage, "Duration: " .. durations[durIndex], function()
        durIndex = (durIndex % #durations) + 1
        durLbl.Text = "Duration: " .. durations[durIndex]
    end, nil, "obsidian", nextOrder("MOD"), 30, true)

    local modGrid = createGrid(modPage, 2, 32, nextOrder("MOD"))
    createButton(modGrid, "Ban", function()
        local u = modUserBox.Text ~= "" and modUserBox.Text or Config.SelectedTarget
        Feature.banPlayer(u, durations[durIndex], modReasonBox.Text)
    end, nil, "darkred", 1, 32, true)
    createButton(modGrid, "Unban", function()
        local u = modUserBox.Text ~= "" and modUserBox.Text or Config.SelectedTarget
        Feature.unbanPlayer(u)
    end, nil, "obsidian", 2, 32, true)
    createButton(modGrid, "Check Ban", function()
        local u = modUserBox.Text ~= "" and modUserBox.Text or Config.SelectedTarget
        Feature.checkBan(u)
    end, nil, "obsidian", 3, 32, true)
    createButton(modGrid, "Kick (Vis)", function()
        local u = modUserBox.Text ~= "" and modUserBox.Text or Config.SelectedTarget
        Feature.runCommand(";kick " .. u)
    end, nil, "darkred", 4, 32, true)

    createSection(modPage, "VISUAL BANNERS", nextOrder("MOD"))
    local bannerBox = createInputRow(modPage, "Announcement text...", "", "SEND", function(txt)
        Feature.runCommand(";alert " .. (txt ~= "" and txt or "SynceHub Admin Alert!"))
    end, nextOrder("MOD"))

    createSection(modPage, "ACTIVE EFFECTS & LOGS", nextOrder("MOD"))
    local fxHolder = Instance.new("Frame")
    fxHolder.Size = UDim2.new(1, 0, 0, 0)
    fxHolder.AutomaticSize = Enum.AutomaticSize.Y
    fxHolder.BackgroundTransparency = 1
    fxHolder.LayoutOrder = nextOrder("MOD")
    fxHolder.ZIndex = 7
    fxHolder.Parent = modPage
    local fxLayout = Instance.new("UIListLayout")
    fxLayout.Padding = UDim.new(0, 4)
    fxLayout.SortOrder = Enum.SortOrder.LayoutOrder
    fxLayout.Parent = fxHolder

    local function rebuildModLists()
        for _, ch in ipairs(fxHolder:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local effs = Feature.getActiveEffects()
        local idx = 1
        if #effs == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 20)
            empty.BackgroundTransparency = 1
            empty.Text = "No active effects."
            empty.TextColor3 = THEME.TextMuted
            setGothamFont(empty, Enum.FontWeight.Bold)
            empty.TextSize = 10
            empty.LayoutOrder = idx
            empty.Parent = fxHolder
            idx += 1
        else
            for _, eff in ipairs(effs) do
                createButton(fxHolder, "END: " .. eff.Command .. " (" .. eff.Target .. ")", function()
                    Feature.endEffect(eff.UID)
                    rebuildModLists()
                end, nil, "darkred", idx, 28, true)
                idx += 1
            end
        end

        local logs = Feature.getLogs()
        for i = 1, math.min(8, #logs) do
            local lg = logs[i]
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(1, 0, 0, 18)
            l.BackgroundColor3 = THEME.DamageInfoBg
            l.BackgroundTransparency = 0.25
            l.Text = string.format(" [%s] %s (%s)", lg.Time, lg.What, lg.Mode)
            l.TextColor3 = Color3.fromRGB(220, 220, 230)
            setGothamFont(l, Enum.FontWeight.Bold)
            l.TextSize = 9
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.TextTruncate = Enum.TextTruncate.AtEnd
            l.LayoutOrder = idx
            l.Parent = fxHolder
            local lc = Instance.new("UICorner") lc.CornerRadius = UDim.new(0, 4) lc.Parent = l
            idx += 1
        end
    end
    onTabSelectedCallbacks.MOD = rebuildModLists

    local modUtilGrid = createGrid(modPage, 2, 30, nextOrder("MOD"))
    createButton(modUtilGrid, "Refresh Logs", rebuildModLists, nil, "obsidian", 1, 30, true)
    createButton(modUtilGrid, "End All FX", function()
        Feature.endAllEffects(false)
        rebuildModLists()
    end, nil, "darkred", 2, 30, true)

    end

    -- ============================================
    -- TAB 9: SET (MOVEMENT SLIDERS + COORDS + HUB SETTINGS)
    -- ============================================
    do -- TAB_9
    createSection(setPage, "MOVEMENT SLIDERS", nextOrder("SET"))
    createSlider(setPage, "WalkSpeed", 16, 250, Config.WalkSpeed, 1, function(v)
        Feature.setWalkSpeed(v, true)
    end, function(v) Feature.setWalkSpeed(v, false) end, nextOrder("SET"), setPage)

    createSlider(setPage, "JumpPower", 50, 250, Config.JumpPower, 1, function(v)
        Feature.setJumpPower(v, true)
    end, function(v) Feature.setJumpPower(v, false) end, nextOrder("SET"), setPage)

    createSlider(setPage, "Fly Speed", 20, 250, Config.FlySpeed, 1, function(v)
        Config.FlySpeed = v
    end, nil, nextOrder("SET"), setPage)

    createSection(setPage, "COORDINATES QUICK-TOOL", nextOrder("SET"))
    local coordBox = createInputRow(setPage, "X: 0.00 | Y: 0.00 | Z: 0.00", Config.CoordinateText, "TP", function(txt)
        Config.CoordinateText = txt
        Feature.teleportToCoordinates()
    end, nextOrder("SET"))
    coordBox:GetPropertyChangedSignal("Text"):Connect(function() Config.CoordinateText = coordBox.Text end)

    local coordGrid = createGrid(setPage, 2, 32, nextOrder("SET"))
    createButton(coordGrid, "Get Pos", function()
        local pos = Feature.getPosition()
        if pos then coordBox.Text = pos end
    end, ASSETS.GetPosition, "crimson", 1, 32, true)
    createButton(coordGrid, "Copy Pos", function()
        Feature.copyCoordinates()
    end, ASSETS.CopyCoords, "obsidian", 2, 32, true)

    createSection(setPage, "HUB SETTINGS", nextOrder("SET"))
    createToggle(setPage, "Use Server Remote (If Present)", Config.UseServerRemote, function(v)
        Config.UseServerRemote = v
        Feature.showNotification(v and "Hybrid Server+Client Mode" or "Client Visual Only Mode", true)
    end, nextOrder("SET"))

    local _, keybindLbl, setKbVar
    _, keybindLbl, setKbVar = createButton(setPage, "Keybind: " .. getKeyName(Config.Keybind), function()
        if State.WaitingKey then return end
        State.WaitingKey = true
        keybindLbl.Text = "Press any key... (ESC)"
        setKbVar("crimson")
        local function finish()
            State.WaitingKey = false
            setKbVar("obsidian")
            keybindLbl.Text = "Keybind: " .. getKeyName(Config.Keybind)
            if State.Co.KeybindListen then pcall(function() State.Co.KeybindListen:Disconnect() end) State.Co.KeybindListen = nil end
            if State.KeybindTimeout then pcall(task.cancel, State.KeybindTimeout) State.KeybindTimeout = nil end
        end
        State.KeybindTimeout = task.delay(8, function()
            if State.WaitingKey then State.KeybindTimeout = nil finish() Feature.showNotification("Keybind timeout!", false) end
        end)
        trackConnection("KeybindListen", UserInputService.InputBegan:Connect(function(inp, gp)
            if gp or inp.UserInputType ~= Enum.UserInputType.Keyboard or inp.KeyCode == Enum.KeyCode.Unknown then return end
            if inp.KeyCode == Enum.KeyCode.Escape then finish() return end
            Config.Keybind = inp.KeyCode
            finish()
            Feature.showNotification("Keybind -> " .. getKeyName(Config.Keybind), true)
        end))
    end, ASSETS.Keybind, "obsidian", nextOrder("SET"), 32, true)

    createButton(setPage, "Rejoin Server", function() Feature.rejoinServer() end, ASSETS.Rejoin, "obsidian", nextOrder("SET"), 32, true)
    createButton(setPage, "Reset All Features", function() Feature.resetAllFeatures(false) end, ASSETS.Respawn, "obsidian", nextOrder("SET"), 32, true)
    createButton(setPage, "Destroy UI", function() destroyHub() end, ASSETS.Destroy, "darkred", nextOrder("SET"), 34)

    end

    -- Default tab = HOME
    selectTab("HOME")

    -- ============================================
    -- FREE UNRESTRICTED WINDOW DRAGGING (FULL SCREEN, TOP INCLUDED!)
    -- ============================================
    local windowDragInput = nil
    local windowDragStart = nil
    local windowStartX = initialX
    local windowStartY = initialY

    local function getGuiBounds()
        local abs = screenGui.AbsoluteSize
        if abs.X > 0 and abs.Y > 0 then return abs end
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
        if not windowDragInput then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == windowDragInput then
            local delta = input.Position - windowDragStart
            local bounds = getGuiBounds()
            local curW = mainFrame.Size.X.Offset
            local clampedX = math.clamp(windowStartX + delta.X, -curW + 56, bounds.X - 56)
            local clampedY = math.clamp(windowStartY + delta.Y, 4, math.max(24, bounds.Y - 24))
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
        if not screenGui.Parent then return end
        glassClock += dt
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
    -- PARENT GUI & POP-IN / POP-OUT ANIMATIONS
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    local mobileBtnText = nil
    local mobileBtnIcon = nil
    local isUIOpen = false
    local toggleToken = 0
    local activeToggleTweens = {}

    local function syncMobileButton()
        if not mobileBtnText or not mobileBtnIcon then return end
        if isUIOpen then
            mobileBtnText.Text = "Close"
            mobileBtnIcon.Image = ASSETS.MobileHide
        else
            mobileBtnText.Text = "Open"
            mobileBtnIcon.Image = ASSETS.MobileShow
        end
    end

    local function cancelToggleTweens()
        for _, tw in ipairs(activeToggleTweens) do pcall(function() tw:Cancel() end) end
        table.clear(activeToggleTweens)
    end

    local function setUIVisibleAnimated(show, skipSound)
        if not mainFrame or not mainFrame.Parent then return end
        toggleToken += 1
        local myToken = toggleToken
        cancelToggleTweens()

        isUIOpen = show
        syncMobileButton()

        if show then
            local targetPos = mainFrame.Position
            mainFrame.Visible = true
            mainScale.Scale = 0.72
            mainFrame.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 16)

            local tScale = TweenService:Create(mainScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
            local tPos = TweenService:Create(mainFrame, TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = targetPos })
            table.insert(activeToggleTweens, tScale)
            table.insert(activeToggleTweens, tPos)
            tScale:Play()
            tPos:Play()
            if not skipSound then playSound(SOUNDS.Click, 0.45) end
        else
            local origPos = mainFrame.Position
            local tScale = TweenService:Create(mainScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.72 })
            local tPos = TweenService:Create(mainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(origPos.X.Scale, origPos.X.Offset, origPos.Y.Scale, origPos.Y.Offset + 12),
            })
            table.insert(activeToggleTweens, tScale)
            table.insert(activeToggleTweens, tPos)
            tScale:Play()
            tPos:Play()
            if not skipSound then playSound(SOUNDS.Click, 0.35) end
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
        if not mainFrame or not mainFrame.Parent then return end
        if type(visible) == "boolean" then
            if visible == isUIOpen then return end
            setUIVisibleAnimated(visible, false)
        else
            setUIVisibleAnimated(not isUIOpen, false)
        end
    end

    -- ============================================
    -- COMPACT GLASSY OPEN / CLOSE FLOATING PILL (82x30, ALWAYS AVAILABLE!)
    -- ============================================
    do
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

        local mCorner = Instance.new("UICorner") mCorner.CornerRadius = UDim.new(0, 7) mCorner.Parent = mobileBtn
        local mGrad = Instance.new("UIGradient") mGrad.Rotation = 0 mGrad.Color = THEME.TopBarGrad mGrad.Parent = mobileBtn
        local mOuter, mInner = addDoubleStroke(mobileBtn, THEME.TopBarOuterStroke, 2.4, THEME.TopBarInnerStroke, 1.3, 0.3)
        mOuter.Transparency = 1
        if mInner then mInner.Transparency = 1 end

        local mStuds = addStudsOverlay(mobileBtn, 28, 1, 7, 51)
        local _, mGloss = addGlassEffect(mobileBtn, 7, 52, {
            compact = true,
            glossTransparency = 1,
            barTransparency = 0.44,
            phase = 0.4,
            speed = 0.46,
            cycle = 2.0,
            alwaysAnimate = true,
        })

        local mScale = Instance.new("UIScale") mScale.Parent = mobileBtn

        local mIconBg = Instance.new("Frame")
        mIconBg.Size = UDim2.new(0, 20, 0, 20)
        mIconBg.Position = UDim2.new(0, 5, 0.5, -10)
        mIconBg.BackgroundColor3 = THEME.DamageInfoBg
        mIconBg.BackgroundTransparency = 1
        mIconBg.BorderSizePixel = 0
        mIconBg.ZIndex = 53
        mIconBg.Parent = mobileBtn
        local micC = Instance.new("UICorner") micC.CornerRadius = UDim.new(0, 5) micC.Parent = mIconBg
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

        local btnDragInput, btnDragStart, btnWasDragged = nil, nil, false
        local btnStartX, btnStartY = 12, 56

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
            if not btnDragInput then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input == btnDragInput then
                local delta = input.Position - btnDragStart
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then btnWasDragged = true end
                if btnWasDragged then
                    local bounds = getGuiBounds()
                    local cx = math.clamp(btnStartX + delta.X, 2, math.max(2, bounds.X - pillW - 2))
                    local cy = math.clamp(btnStartY + delta.Y, 2, math.max(2, bounds.Y - pillH - 2))
                    mobileBtn.Position = UDim2.new(0, cx, 0, cy)
                end
            end
        end))

        trackConnection("MobileBtnEnd", UserInputService.InputEnded:Connect(function(input)
            if not btnDragInput then return end
            if input == btnDragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
                local didDrag = btnWasDragged
                btnDragInput = nil
                btnWasDragged = false
                TweenService:Create(mScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                if not didDrag then State.ToggleUI() end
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
    if not mainFrame.Parent then return end
    setUIVisibleAnimated(true, true)

    task.wait(0.32)
    if not mainFrame.Parent then return end
    playSound(SOUNDS.Success, 0.4)

    task.wait(0.15)
    if not mainFrame.Parent then return end
    Feature.showNotification("SynceHub Admin & NameTag ready!", true)
end

return TabContent
