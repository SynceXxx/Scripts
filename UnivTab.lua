-- xCoordinatesTab.lua
-- SynceHub Universal Hub — Glossy 3D Metallic Crimson / Obsidian / White Glass Edition
-- Matches exact Photos 1-3 visual quality (3-stripe diagonal glass beams, metallic gradients,
-- crisp double outer+inner bevel strokes, dark pill section headers, InnerShine slider cards,
-- upgraded glossy Close confirmation dialog) with ZERO RenderStepped loops & 100% UIverse icons/SFX!

local TabContent = {}

-- ============================================
-- SERVICES
-- ============================================
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

-- ============================================
-- 100% AUTHENTIC UIVERSE ADMIN & NAMETAG ASSETS + SFX
-- ============================================
local SOUNDS = {
    Hover   = "rbxassetid://88442833509532",
    Click   = "rbxassetid://106984966606682",
    Open    = "rbxassetid://80984744279155",
    Close   = "rbxassetid://138409154614452",
    Success = "rbxassetid://130378474223829",
    Error   = "rbxassetid://91501650514390",
}

local ASSETS = {
    -- UIverse Stud Tile + Glossy Metallic InnerShine + Shadow
    Studs      = "rbxassetid://6927295847",
    InnerShine = "rbxassetid://113798543900655",
    Shadow     = "rbxassetid://5554236805",
    -- 100% UIverse Admin & NameTag icons
    GetPosition = "rbxassetid://120097338544730",
    Teleport    = "rbxassetid://92557082405951",
    CopyCoords  = "rbxassetid://123334711588804",
    CopyScript  = "rbxassetid://136873082687123",
    Clear       = "rbxassetid://83209113873012",
    Fly         = "rbxassetid://91122938584674",
    NoClip      = "rbxassetid://103429202255592",
    Speed       = "rbxassetid://87672752659319",
    AdminCrown  = "rbxassetid://124446736009178",
    RemoveTag   = "rbxassetid://83209113873012",
    Rejoin      = "rbxassetid://112638250227177",
    Keybind     = "rbxassetid://100185106264434",
    Destroy     = "rbxassetid://137563828235691",
    Respawn     = "rbxassetid://112638250227177",
    MobileHide  = "rbxassetid://90585062575678",
    MobileShow  = "rbxassetid://124446736009178",
}

-- Photos 1-3 Exact Synchronized Glossy 3D Metallic Red / Obsidian / White Palette
local THEME = {
    WindowBg = Color3.fromRGB(24, 24, 28),
    WindowGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 16, 20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 34, 42)),
    }),
    CardBg = Color3.fromRGB(48, 48, 56),
    WellBg = Color3.fromRGB(10, 10, 14),
    Border = Color3.fromRGB(0, 0, 0),
    White = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(178, 178, 190),
    TextOutline = Color3.fromRGB(12, 12, 16),
    AccentRed = Color3.fromRGB(238, 38, 50),

    TopBarGrad = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(162, 12, 22)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(238, 38, 50)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(158, 12, 22)),
    }),

    -- 3 Synchronized Metallic Button Styles (matches Photos 1-3 exactly!)
    Variants = {
        red = {
            Bottom = Color3.fromRGB(164, 14, 24),
            Top = Color3.fromRGB(242, 42, 54),
            Outer = Color3.fromRGB(10, 10, 12),
            Inner = Color3.fromRGB(255, 255, 255),
            InnerTrans = 0.30,
            BadgeBg = Color3.fromRGB(14, 14, 18),
            BadgeTrans = 0.25,
        },
        dark = {
            Bottom = Color3.fromRGB(24, 24, 30),
            Top = Color3.fromRGB(62, 62, 74),
            Outer = Color3.fromRGB(0, 0, 0),
            Inner = Color3.fromRGB(255, 255, 255),
            InnerTrans = 0.48,
            BadgeBg = Color3.fromRGB(215, 24, 36),
            BadgeTrans = 0.08,
        },
        danger = {
            Bottom = Color3.fromRGB(122, 10, 18),
            Top = Color3.fromRGB(198, 24, 36),
            Outer = Color3.fromRGB(12, 4, 6),
            Inner = Color3.fromRGB(255, 255, 255),
            InnerTrans = 0.38,
            BadgeBg = Color3.fromRGB(14, 10, 12),
            BadgeTrans = 0.25,
        },
    },
}

-- ============================================
-- LIGHTWEIGHT UIVERSE SFX & GLASS HELPERS (0% RENDERSTEPPED!)
-- ============================================
local cachedSounds = {}
local function playSound(soundId, volume)
    pcall(function()
        local snd = cachedSounds[soundId]
        if not snd then
            snd = Instance.new("Sound")
            snd.SoundId = soundId
            snd.Parent = SoundService
            cachedSounds[soundId] = snd
        end
        snd.Volume = volume or 0.45
        local ok = pcall(function() SoundService:PlayLocalSound(snd) end)
        if not ok then snd:Play() end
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

local function addDoubleStroke(parent, outerColor, outerThick, innerColor, innerThick, innerTrans)
    local outer = Instance.new("UIStroke")
    outer.Name = "Outer"
    outer.Color = outerColor or THEME.Border
    outer.Thickness = outerThick or 2.4
    outer.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    outer.Parent = parent

    local inner = nil
    if innerColor then
        inner = Instance.new("UIStroke")
        inner.Name = "Inner"
        inner.Color = innerColor
        inner.Thickness = innerThick or 1.4
        inner.Transparency = innerTrans or 0.4
        inner.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        local ok = pcall(function() inner.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
        if ok then inner.Parent = parent else inner:Destroy() inner = nil end
    end
    return outer, inner
end

local function addTextOutline(label, thickness)
    local st = Instance.new("UIStroke")
    st.Color = THEME.TextOutline
    st.Thickness = thickness or 2.0
    st.Parent = label
    return st
end

local function addStuds(parent, tilePx, transparency, radius, zIndex)
    local studs = Instance.new("ImageLabel")
    studs.Name = "Studs"
    studs.Size = UDim2.new(1, 0, 1, 0)
    studs.BackgroundTransparency = 1
    studs.Image = ASSETS.Studs
    studs.ImageColor3 = THEME.White
    studs.ImageTransparency = transparency or 0.80
    studs.ScaleType = Enum.ScaleType.Tile
    studs.TileSize = UDim2.new(0, tilePx or 34, 0, tilePx or 34)
    studs.ZIndex = zIndex or 1
    studs.Parent = parent
    if radius and radius > 0 then
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, radius) c.Parent = studs
    end
    return studs
end

local function addInnerShine(parent, transparency, radius, zIndex)
    local shine = Instance.new("ImageLabel")
    shine.Name = "InnerShine"
    shine.Size = UDim2.new(1, 0, 1, 0)
    shine.BackgroundTransparency = 1
    shine.Image = ASSETS.InnerShine
    shine.ImageColor3 = THEME.White
    shine.ImageTransparency = transparency or 0.52
    shine.ScaleType = Enum.ScaleType.Stretch
    shine.ZIndex = zIndex or 1
    shine.Parent = parent
    if radius and radius > 0 then
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, radius) c.Parent = shine
    end
    return shine
end

-- EXACT Photo 2 Iconic 3-Bar Angled White Diagonal Glass Streaks!
-- Animated smoothly via ONE native C++ TweenService tween (0% Lua RenderStepped CPU!)
local function addDiagonalGlass(parent, radius, zIndex, opts)
    opts = opts or {}
    local clip = Instance.new("Frame")
    clip.Name = "GlassLayer"
    clip.Size = UDim2.new(1, 0, 1, 0)
    clip.BackgroundTransparency = 1
    clip.ClipsDescendants = true
    clip.ZIndex = zIndex or 10
    clip.Parent = parent
    if radius and radius > 0 then
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, radius) c.Parent = clip
    end

    -- Crisp Upper Glass Reflection
    local topGloss = Instance.new("Frame")
    topGloss.Name = "TopGlass"
    topGloss.Size = UDim2.new(1, -4, 0.46, 0)
    topGloss.Position = UDim2.new(0, 2, 0, 2)
    topGloss.BackgroundColor3 = THEME.White
    topGloss.BackgroundTransparency = opts.glossTrans or 0.82
    topGloss.BorderSizePixel = 0
    topGloss.ZIndex = zIndex or 10
    topGloss.Parent = clip
    local gc = Instance.new("UICorner")
    gc.CornerRadius = UDim.new(0, math.max(2, (radius or 8) - 2))
    gc.Parent = topGloss
    local gg = Instance.new("UIGradient")
    gg.Rotation = 90
    gg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(1, 0.90),
    })
    gg.Parent = topGloss

    -- 3-Stripe Diagonal Glass Beam Rig (identical visual to Photo 2 header!)
    local rig = nil
    local loopTween = nil
    if opts.noSweep ~= true then
        local barTrans = opts.barTrans or 0.56
        rig = Instance.new("Frame")
        rig.Name = "BeamRig"
        rig.Size = UDim2.new(opts.rigWidth or 0.34, 0, 2.6, 0)
        rig.Position = UDim2.new(-0.55, 0, 0.5, 0)
        rig.AnchorPoint = Vector2.new(0.5, 0.5)
        rig.Rotation = 26
        rig.BackgroundTransparency = 1
        rig.ZIndex = zIndex or 10
        rig.Parent = clip

        local stripes = opts.compact and {
            { 0.30, 0.34 },
            { 0.72, 0.18 },
        } or {
            { 0.16, 0.22 },
            { 0.50, 0.36 },
            { 0.84, 0.16 },
        }
        for i, sp in ipairs(stripes) do
            local bar = Instance.new("Frame")
            bar.Name = "Beam" .. i
            bar.Size = UDim2.new(sp[2], 0, 1, 0)
            bar.Position = UDim2.new(sp[1], 0, 0, 0)
            bar.AnchorPoint = Vector2.new(0.5, 0)
            bar.BackgroundColor3 = THEME.White
            bar.BackgroundTransparency = barTrans
            bar.BorderSizePixel = 0
            bar.ZIndex = zIndex or 10
            bar.Parent = rig

            local bg = Instance.new("UIGradient")
            bg.Rotation = -90
            bg.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.0, 1.0),
                NumberSequenceKeypoint.new(0.5, 0.12),
                NumberSequenceKeypoint.new(1.0, 1.0),
            })
            bg.Parent = bar
        end

        local dur = opts.duration or 1.55
        local delayT = opts.delayTime or 2.2
        local startDelay = opts.startDelay or 0
        local function startLoop()
            if not (rig and rig.Parent) then return end
            rig.Position = UDim2.new(-0.55, 0, 0.5, 0)
            loopTween = TweenService:Create(
                rig,
                TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, delayT),
                { Position = UDim2.new(1.55, 0, 0.5, 0) }
            )
            loopTween:Play()
        end
        if startDelay > 0 then
            task.delay(startDelay, startLoop)
        else
            startLoop()
        end
    end

    local function triggerFlash()
        if not (rig and rig.Parent) then return end
        if loopTween then pcall(function() loopTween:Cancel() end) end
        rig.Position = UDim2.new(-0.55, 0, 0.5, 0)
        local tw = TweenService:Create(rig, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(1.55, 0, 0.5, 0),
        })
        tw:Play()
        tw.Completed:Once(function()
            if rig and rig.Parent and loopTween then
                rig.Position = UDim2.new(-0.55, 0, 0.5, 0)
                pcall(function() loopTween:Play() end)
            end
        end)
    end

    return clip, triggerFlash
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

    local function destroyHub()
        if type(State.Cleanup) == "function" then
            State.Cleanup(true)
            return
        end
        State.U = true
        _G.SynceHubCoordinateLoaded = nil
        if Feature and type(Feature.cleanup) == "function" then pcall(Feature.cleanup) end
        for _, conn in pairs(State.Co) do
            if conn and conn.Disconnect then pcall(function() conn:Disconnect() end) end
        end
        State.Co = {}
        if State.Mb then pcall(function() State.Mb:Destroy() end) State.Mb = nil end
        if State.G then pcall(function() State.G:Destroy() end) State.G = nil end
    end

    -- Exact compact Photos 1-3 proportions
    local viewport = getViewportSize()
    local windowWidth = isMobile and math.clamp(viewport.X - 40, 256, 294) or 308
    local windowHeight = isMobile and math.clamp(viewport.Y - 84, 254, 348) or 404
    local topBarHeight = isMobile and 43 or 45
    local tabBarHeight = 30
    local pad = 9

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHub"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999

    -- ============================================
    -- MAIN WINDOW (PHOTOS 1-3 GLOSSY OBSIDIAN + STUDS + GLASS)
    -- ============================================
    local halfTop = math.ceil(topBarHeight * 0.5)
    local initialX = math.floor((viewport.X - windowWidth) * 0.5)
    local initialY = math.max(halfTop + 12, math.floor((viewport.Y - windowHeight) * 0.5 + 8))

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
    mainFrame.Position = UDim2.new(0, initialX, 0, initialY)
    mainFrame.BackgroundColor3 = THEME.White
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = false
    mainFrame.Active = true
    mainFrame.Visible = false
    mainFrame.ZIndex = 2
    mainFrame.Parent = screenGui

    local mainGrad = Instance.new("UIGradient")
    mainGrad.Rotation = -90
    mainGrad.Color = THEME.WindowGrad
    mainGrad.Parent = mainFrame

    local mainScale = Instance.new("UIScale")
    mainScale.Name = "PopScale"
    mainScale.Scale = 0.80
    mainScale.Parent = mainFrame

    local mainOuterStroke, mainInnerStroke = addDoubleStroke(
        mainFrame,
        THEME.Border,
        2.8,
        THEME.White,
        1.4,
        0.78
    )

    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Size = UDim2.new(1, 30, 1, 30)
    mainShadow.Position = UDim2.new(0, -15, 0, -11)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Image = ASSETS.Shadow
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.25
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(23, 23, 277, 277)
    mainShadow.ZIndex = 0
    mainShadow.Parent = mainFrame

    -- Window Background with matching Header Studs + Diagonal 3-Beam Glass Sweep!
    local bodyClip = Instance.new("Frame")
    bodyClip.Name = "BodyBackground"
    bodyClip.Size = UDim2.new(1, 0, 1, 0)
    bodyClip.BackgroundTransparency = 1
    bodyClip.ClipsDescendants = true
    bodyClip.ZIndex = 2
    bodyClip.Parent = mainFrame
    addStuds(bodyClip, 38, 0.82, 0, 2)
    addDiagonalGlass(bodyClip, 0, 3, {
        glossTrans = 0.90,
        barTrans = 0.82,
        rigWidth = 0.38,
        duration = 2.1,
        delayTime = 2.4,
        startDelay = 0.35,
    })

    -- ============================================
    -- OVERHANGING GLOSSY CRIMSON TOPBAR (PHOTO 2 EXACT!)
    -- ============================================
    local header = Instance.new("Frame")
    header.Name = "TopBar"
    header.Size = UDim2.new(1, 6, 0, topBarHeight)
    header.Position = UDim2.new(0.5, 0, 0, 0)
    header.AnchorPoint = Vector2.new(0.5, 0.5)
    header.BackgroundColor3 = THEME.White
    header.BorderSizePixel = 0
    header.ClipsDescendants = false
    header.Active = true
    header.ZIndex = 20
    header.Parent = mainFrame

    local hCorner = Instance.new("UICorner") hCorner.CornerRadius = UDim.new(0, 8) hCorner.Parent = header
    local hGrad = Instance.new("UIGradient") hGrad.Color = THEME.TopBarGrad hGrad.Parent = header
    addDoubleStroke(header, Color3.fromRGB(12, 12, 15), 2.8, Color3.fromRGB(255, 226, 228), 1.5, 0.32)
    addStuds(header, 34, 0.78, 8, 21)
    addDiagonalGlass(header, 8, 22, {
        glossTrans = 0.80,
        barTrans = 0.44,
        rigWidth = 0.34,
        duration = 1.45,
        delayTime = 2.0,
    })

    -- Double-layered Embossed Title (exact Photos 1-3!)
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
    addTextOutline(titleBack, 2.4)

    local titleFront = Instance.new("TextLabel")
    titleFront.Size = UDim2.new(1, 0, 1, 0)
    titleFront.Position = UDim2.new(0.5, 0, 0.42, 0)
    titleFront.AnchorPoint = Vector2.new(0.5, 0.5)
    titleFront.BackgroundTransparency = 1
    titleFront.Text = "SynceHub"
    titleFront.TextColor3 = THEME.White
    setGothamFont(titleFront, Enum.FontWeight.Heavy)
    titleFront.TextSize = 17
    titleFront.TextXAlignment = Enum.TextXAlignment.Left
    titleFront.ZIndex = 24
    titleFront.Parent = titleBack
    addTextOutline(titleFront, 2.0)

    -- Recessed Dark Subtitle Pill (exact Photos 1-3!)
    local subPill = Instance.new("Frame")
    subPill.Size = UDim2.new(0, 142, 0, 14)
    subPill.Position = UDim2.new(0, 11, 1, -17)
    subPill.BackgroundColor3 = THEME.WellBg
    subPill.BackgroundTransparency = 0.28
    subPill.BorderSizePixel = 0
    subPill.ZIndex = 23
    subPill.Parent = header
    local spc = Instance.new("UICorner") spc.CornerRadius = UDim.new(0, 5) spc.Parent = subPill
    local sps = Instance.new("UIStroke") sps.Color = THEME.Border sps.Thickness = 1.6 sps.Parent = subPill

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -6, 1, 0)
    subLbl.Position = UDim2.new(0, 3, 0, 0)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = (gameName or "Universal Hub") .. " " .. tostring(version or "")
    subLbl.TextColor3 = THEME.White
    setGothamFont(subLbl, Enum.FontWeight.ExtraBold)
    subLbl.TextSize = 9
    subLbl.TextXAlignment = Enum.TextXAlignment.Center
    subLbl.ZIndex = 24
    subLbl.Parent = subPill

    -- Glossy 26x26 Square Header Buttons (exact Photos 1-3!)
    local function createHeaderBtn(name, symbol, offsetX, varKey)
        local st = THEME.Variants[varKey]
        local btn = Instance.new("TextButton")
        btn.Name = name
        btn.Size = UDim2.new(0, 26, 0, 26)
        btn.Position = UDim2.new(1, offsetX, 0.5, 0)
        btn.AnchorPoint = Vector2.new(0.5, 0.5)
        btn.BackgroundColor3 = THEME.White
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 25
        btn.Parent = header

        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = btn
        local g = Instance.new("UIGradient")
        g.Rotation = -90
        g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, st.Bottom), ColorSequenceKeypoint.new(1, st.Top) })
        g.Parent = btn
        addDoubleStroke(btn, st.Outer, 2.2, st.Inner, 1.3, st.InnerTrans)
        addStuds(btn, 24, 0.78, 6, 26)
        addDiagonalGlass(btn, 6, 26, { compact = true, glossTrans = 0.78, barTrans = 0.56, duration = 1.5, delayTime = 2.8 })

        local sc = Instance.new("UIScale") sc.Parent = btn
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = symbol
        lbl.TextColor3 = THEME.White
        setGothamFont(lbl, Enum.FontWeight.ExtraBold)
        lbl.TextSize = 15
        lbl.ZIndex = 28
        lbl.Parent = btn
        addTextOutline(lbl, 2.2)

        btn.InputBegan:Connect(function(inp)
            if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.07), { Scale = 0.88 }):Play() end
        end)
        btn.InputEnded:Connect(function(inp)
            if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
        end)
        return btn, lbl
    end

    local closeBtn = createHeaderBtn("Close", "X", -20, "danger")
    local minimizeBtn, minimizeLbl = createHeaderBtn("Minimize", "−", -52, "dark")

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- 4 EVENLY ALIGNED GLOSSY 3D PILL TABS (PHOTOS 1-3!)
    -- ============================================
    local tabBarTop = math.floor(topBarHeight * 0.5) + 7
    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, -(pad * 2), 0, tabBarHeight)
    tabBar.Position = UDim2.new(0, pad, 0, tabBarTop)
    tabBar.BackgroundTransparency = 1
    tabBar.ZIndex = 12
    tabBar.Parent = mainFrame

    local tabGrid = Instance.new("UIGridLayout")
    tabGrid.CellSize = UDim2.new(0.25, -4, 1, 0)
    tabGrid.CellPadding = UDim2.new(0, 5, 0, 0)
    tabGrid.SortOrder = Enum.SortOrder.LayoutOrder
    tabGrid.Parent = tabBar

    local contentTop = tabBarTop + tabBarHeight + 7
    local pageHost = Instance.new("Frame")
    pageHost.Name = "PageHost"
    pageHost.Size = UDim2.new(1, -2, 1, -(contentTop + 5))
    pageHost.Position = UDim2.new(0, 1, 0, contentTop)
    pageHost.BackgroundTransparency = 1
    pageHost.ZIndex = 6
    pageHost.Parent = mainFrame

    -- ============================================
    -- UPGRADED GLOSSY 3D CLOSE DIALOG (FIXING PHOTO 4!)
    -- ============================================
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
            if mainInnerStroke then mainInnerStroke.Transparency = 0.78 end
            mainFrame.Size = fullSize
            minimizeLbl.Text = "−"
        end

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

        local dialogW = math.min(242, windowWidth - 18)
        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, dialogW, 0, 146)
        dialog.Position = UDim2.new(0.5, 0, 0.5, 6)
        dialog.AnchorPoint = Vector2.new(0.5, 0.5)
        dialog.BackgroundColor3 = THEME.White
        dialog.BorderSizePixel = 0
        dialog.ClipsDescendants = false
        dialog.ZIndex = 2002
        dialog.Parent = overlay

        local dCorner = Instance.new("UICorner") dCorner.CornerRadius = UDim.new(0, 9) dCorner.Parent = dialog
        local dGrad = Instance.new("UIGradient") dGrad.Rotation = -90 dGrad.Color = THEME.WindowGrad dGrad.Parent = dialog
        local dScale = Instance.new("UIScale") dScale.Scale = 0.80 dScale.Parent = dialog
        addDoubleStroke(dialog, THEME.Border, 2.8, THEME.White, 1.4, 0.72)

        local dBodyClip = Instance.new("Frame")
        dBodyClip.Size = UDim2.new(1, 0, 1, 0)
        dBodyClip.BackgroundTransparency = 1
        dBodyClip.ClipsDescendants = true
        dBodyClip.ZIndex = 2002
        dBodyClip.Parent = dialog
        addStuds(dBodyClip, 34, 0.82, 9, 2002)
        addDiagonalGlass(dBodyClip, 9, 2003, { glossTrans = 0.90, barTrans = 0.82, duration = 2.0, delayTime = 2.4 })

        -- Floating Glossy Crimson Header on Dialog (matching Main TopBar!)
        local dBar = Instance.new("Frame")
        dBar.Size = UDim2.new(1, 6, 0, 32)
        dBar.Position = UDim2.new(0.5, 0, 0, 0)
        dBar.AnchorPoint = Vector2.new(0.5, 0.5)
        dBar.BackgroundColor3 = THEME.White
        dBar.BorderSizePixel = 0
        dBar.ZIndex = 2005
        dBar.Parent = dialog
        local dbc = Instance.new("UICorner") dbc.CornerRadius = UDim.new(0, 7) dbc.Parent = dBar
        local dbg = Instance.new("UIGradient") dbg.Color = THEME.TopBarGrad dbg.Parent = dBar
        addDoubleStroke(dBar, THEME.Border, 2.4, Color3.fromRGB(255, 226, 228), 1.4, 0.32)
        addStuds(dBar, 30, 0.78, 7, 2006)
        addDiagonalGlass(dBar, 7, 2006, { glossTrans = 0.80, barTrans = 0.48, duration = 1.4, delayTime = 2.0 })

        local dTitle = Instance.new("TextLabel")
        dTitle.Size = UDim2.new(1, -16, 1, 0)
        dTitle.Position = UDim2.new(0, 10, 0, 0)
        dTitle.BackgroundTransparency = 1
        dTitle.Text = "CLOSE SYNCEHUB?"
        dTitle.TextColor3 = THEME.White
        setGothamFont(dTitle, Enum.FontWeight.Heavy)
        dTitle.TextSize = 13
        dTitle.TextXAlignment = Enum.TextXAlignment.Left
        dTitle.ZIndex = 2008
        dTitle.Parent = dBar
        addTextOutline(dTitle, 2.2)

        -- Glossy Crimson Emblem Badge + UIverse Close/Warning Icon
        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.new(0, 44, 0, 44)
        iconBox.Position = UDim2.new(0, 12, 0, 26)
        iconBox.BackgroundColor3 = THEME.White
        iconBox.BorderSizePixel = 0
        iconBox.ClipsDescendants = true
        iconBox.ZIndex = 2004
        iconBox.Parent = dialog
        local ibc = Instance.new("UICorner") ibc.CornerRadius = UDim.new(0, 8) ibc.Parent = iconBox
        local ibg = Instance.new("UIGradient")
        ibg.Rotation = -90
        ibg.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Variants.red.Bottom),
            ColorSequenceKeypoint.new(1, THEME.Variants.red.Top),
        })
        ibg.Parent = iconBox
        addDoubleStroke(iconBox, THEME.Border, 2.4, THEME.White, 1.3, 0.35)
        addStuds(iconBox, 24, 0.80, 8, 2005)
        addDiagonalGlass(iconBox, 8, 2005, { compact = true, glossTrans = 0.80, barTrans = 0.55, duration = 1.6, delayTime = 2.4 })

        local dIcon = Instance.new("ImageLabel")
        dIcon.Size = UDim2.new(0, 26, 0, 26)
        dIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
        dIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        dIcon.BackgroundTransparency = 1
        dIcon.Image = ASSETS.Destroy
        dIcon.ScaleType = Enum.ScaleType.Fit
        dIcon.ZIndex = 2007
        dIcon.Parent = iconBox

        -- Recessed Dark Description Well (matching Photos 1-3!)
        local descWell = Instance.new("Frame")
        descWell.Size = UDim2.new(1, -74, 0, 44)
        descWell.Position = UDim2.new(0, 62, 0, 26)
        descWell.BackgroundColor3 = THEME.WellBg
        descWell.BackgroundTransparency = 0.2
        descWell.BorderSizePixel = 0
        descWell.ZIndex = 2004
        descWell.Parent = dialog
        local dwc = Instance.new("UICorner") dwc.CornerRadius = UDim.new(0, 7) dwc.Parent = descWell
        addDoubleStroke(descWell, THEME.Border, 2.0, THEME.AccentRed, 1.1, 0.65)

        local dDesc = Instance.new("TextLabel")
        dDesc.Size = UDim2.new(1, -12, 1, -4)
        dDesc.Position = UDim2.new(0, 6, 0, 2)
        dDesc.BackgroundTransparency = 1
        dDesc.Text = "Unload Universal Hub & reset all active features?"
        dDesc.TextColor3 = THEME.White
        setGothamFont(dDesc, Enum.FontWeight.Bold)
        dDesc.TextSize = 11
        dDesc.TextWrapped = true
        dDesc.TextXAlignment = Enum.TextXAlignment.Left
        dDesc.ZIndex = 2006
        dDesc.Parent = descWell

        -- Glossy 3D Beveled Cancel & Close Buttons
        local btnRow = Instance.new("Frame")
        btnRow.Size = UDim2.new(1, -24, 0, 34)
        btnRow.Position = UDim2.new(0, 12, 1, -46)
        btnRow.BackgroundTransparency = 1
        btnRow.ZIndex = 2004
        btnRow.Parent = dialog

        local isClosing = false
        local function dismiss(shouldDestroy)
            if isClosing then return end
            isClosing = true
            playSound(shouldDestroy and SOUNDS.Close or SOUNDS.Click, 0.45)
            TweenService:Create(overlay, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.78 }):Play()
            task.wait(0.17)
            if overlay.Parent then overlay:Destroy() end
            confirmOpen = false
            if shouldDestroy then destroyHub() end
        end

        local function makeDlgBtn(txt, xScale, varKey, cb)
            local st = THEME.Variants[varKey]
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.47, 0, 1, 0)
            b.Position = UDim2.new(xScale, 0, 0, 0)
            b.BackgroundColor3 = THEME.White
            b.Text = ""
            b.AutoButtonColor = false
            b.ClipsDescendants = true
            b.ZIndex = 2005
            b.Parent = btnRow
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 7) bc.Parent = b
            local bg = Instance.new("UIGradient")
            bg.Rotation = -90
            bg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, st.Bottom), ColorSequenceKeypoint.new(1, st.Top) })
            bg.Parent = b
            addDoubleStroke(b, st.Outer, 2.4, st.Inner, 1.3, st.InnerTrans)
            addStuds(b, 28, 0.80, 7, 2006)
            addDiagonalGlass(b, 7, 2006, { compact = true, glossTrans = 0.82, barTrans = 0.56, duration = 1.4, delayTime = 2.4 })
            local sc = Instance.new("UIScale") sc.Parent = b

            local bl = Instance.new("TextLabel")
            bl.Size = UDim2.new(1, 0, 1, 0)
            bl.BackgroundTransparency = 1
            bl.Text = txt
            bl.TextColor3 = THEME.White
            setDisplayFont(bl)
            bl.TextSize = 13
            bl.ZIndex = 2008
            bl.Parent = b
            addTextOutline(bl, 2.0)

            b.InputBegan:Connect(function(inp)
                if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.07), { Scale = 0.94 }):Play() end
            end)
            b.InputEnded:Connect(function(inp)
                if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
            end)
            b.MouseButton1Click:Connect(cb)
        end

        makeDlgBtn("Cancel", 0, "dark", function() dismiss(false) end)
        makeDlgBtn("Close", 0.53, "red", function() dismiss(true) end)

        playSound(SOUNDS.Open, 0.4)
        TweenService:Create(overlay, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.48 }):Play()
        TweenService:Create(dScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    end

    closeBtn.MouseButton1Click:Connect(function()
        playSound(SOUNDS.Click, 0.45)
        showConfirmDialog()
    end)

    minimizeBtn.MouseButton1Click:Connect(function()
        if confirmOpen then return end
        isMinimized = not isMinimized
        playSound(isMinimized and SOUNDS.Close or SOUNDS.Open, 0.4)
        if isMinimized then
            tabBar.Visible = false
            pageHost.Visible = false
            bodyClip.Visible = false
            mainShadow.Visible = false
            mainFrame.BackgroundTransparency = 1
            mainOuterStroke.Transparency = 1
            if mainInnerStroke then mainInnerStroke.Transparency = 1 end
            TweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
                Size = UDim2.new(0, windowWidth, 0, 2),
            }):Play()
            minimizeLbl.Text = "+"
        else
            mainFrame.BackgroundTransparency = 0
            mainOuterStroke.Transparency = 0
            if mainInnerStroke then mainInnerStroke.Transparency = 0.78 end
            bodyClip.Visible = true
            mainShadow.Visible = true
            TweenService:Create(mainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = fullSize }):Play()
            minimizeLbl.Text = "−"
            task.delay(0.08, function()
                if not isMinimized and mainFrame.Parent then
                    tabBar.Visible = true
                    pageHost.Visible = true
                end
            end)
        end
    end)

    -- ============================================
    -- PHOTOS 1-3 GLOSSY 3D COMPONENT BUILDERS
    -- ============================================
    local pages = {}
    local tabButtons = {}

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
        pPad.PaddingTop = UDim.new(0, 3)
        pPad.PaddingBottom = UDim.new(0, pad + 6)
        pPad.Parent = sf

        local pLayout = Instance.new("UIListLayout")
        pLayout.Padding = UDim.new(0, 7)
        pLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pLayout.Parent = sf

        -- Glossy 3D Pill Tab Button (exact Photos 1-3!)
        local tBtn = Instance.new("TextButton")
        tBtn.Name = "Tab_" .. key
        tBtn.BackgroundColor3 = THEME.White
        tBtn.Text = ""
        tBtn.AutoButtonColor = false
        tBtn.LayoutOrder = order
        tBtn.ClipsDescendants = true
        tBtn.ZIndex = 13
        tBtn.Parent = tabBar

        local tc = Instance.new("UICorner") tc.CornerRadius = UDim.new(0, 6) tc.Parent = tBtn
        local tg = Instance.new("UIGradient") tg.Rotation = -90 tg.Parent = tBtn
        local tOuter, tInner = addDoubleStroke(tBtn, THEME.Border, 2.2, THEME.White, 1.3, 0.48)
        addStuds(tBtn, 26, 0.80, 6, 14)
        addDiagonalGlass(tBtn, 6, 14, {
            compact = true,
            glossTrans = 0.82,
            barTrans = 0.62,
            duration = 1.45,
            delayTime = 2.6,
            startDelay = order * 0.22,
        })

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -4, 1, 0)
        tLbl.Position = UDim2.new(0, 2, 0, 0)
        tLbl.BackgroundTransparency = 1
        tLbl.Text = labelText
        tLbl.TextColor3 = THEME.White
        setDisplayFont(tLbl)
        tLbl.TextSize = 11
        tLbl.ZIndex = 16
        tLbl.Parent = tBtn
        addTextOutline(tLbl, 1.8)

        local function setActive(active)
            local st = active and THEME.Variants.red or THEME.Variants.dark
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

        pages[key] = { Frame = sf, Order = 0 }
        tabButtons[key] = { Button = tBtn, SetActive = setActive }

        tBtn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.45)
            for k, p in pairs(pages) do p.Frame.Visible = (k == key) end
            for k, tb in pairs(tabButtons) do tb.SetActive(k == key) end
        end)

        setActive(false)
        return sf
    end

    local function selectTab(key)
        for k, p in pairs(pages) do p.Frame.Visible = (k == key) end
        for k, tb in pairs(tabButtons) do tb.SetActive(k == key) end
    end

    local function nextOrder(pageKey)
        local p = pages[pageKey]
        p.Order += 1
        return p.Order
    end

    -- Exact Photos 1-3 Black Rounded Pill Section Header over Crimson Divider Line!
    local function createSection(parent, text, order)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 19)
        wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = order or 0
        wrap.ZIndex = 7
        wrap.Parent = parent

        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 2)
        line.Position = UDim2.new(0, 0, 0.5, 0)
        line.BackgroundColor3 = THEME.AccentRed
        line.BackgroundTransparency = 0.35
        line.BorderSizePixel = 0
        line.ZIndex = 7
        line.Parent = wrap

        local pillW = math.clamp(#text * 7 + 18, 86, 220)
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, pillW, 0, 17)
        pill.Position = UDim2.new(0, 0, 0.5, -8)
        pill.BackgroundColor3 = THEME.WellBg
        pill.BorderSizePixel = 0
        pill.ZIndex = 8
        pill.Parent = wrap
        local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0, 5) pc.Parent = pill
        local ps = Instance.new("UIStroke") ps.Color = THEME.Border ps.Thickness = 1.6 ps.Parent = pill

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -8, 1, 0)
        lbl.Position = UDim2.new(0, 4, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = string.upper(text)
        lbl.TextColor3 = THEME.White
        setGothamFont(lbl, Enum.FontWeight.Heavy)
        lbl.TextSize = 10
        lbl.ZIndex = 9
        lbl.Parent = pill
        return wrap
    end

    -- Exact Photos 1-3 Glossy 3D Metallic Feature Button + Studs + 3-Beam Diagonal Glass Sweep!
    local btnStagger = 0
    local function createButton(parent, text, onClick, iconId, variantKey, order, height)
        local style = THEME.Variants[variantKey or "dark"]
        local btnH = height or 34
        btnStagger = (btnStagger + 1) % 8

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, btnH)
        btn.BackgroundColor3 = THEME.White
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ClipsDescendants = true
        btn.LayoutOrder = order or 0
        btn.ZIndex = 8
        btn.Parent = parent

        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 7) c.Parent = btn
        local grad = Instance.new("UIGradient")
        grad.Rotation = -90
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, style.Bottom),
            ColorSequenceKeypoint.new(1, style.Top),
        })
        grad.Parent = btn

        local outerSt, innerSt = addDoubleStroke(btn, style.Outer, 2.4, style.Inner, 1.35, style.InnerTrans)
        addStuds(btn, 30, 0.80, 7, 9)
        addInnerShine(btn, 0.72, 7, 9)
        local _, triggerFlash = addDiagonalGlass(btn, 7, 10, {
            compact = true,
            glossTrans = 0.82,
            barTrans = 0.60,
            rigWidth = 0.36,
            duration = 1.45,
            delayTime = 2.4,
            startDelay = btnStagger * 0.2,
        })
        local sc = Instance.new("UIScale") sc.Parent = btn

        local leftPad = 10
        local badge = nil
        if iconId and iconId ~= "" then
            badge = Instance.new("Frame")
            badge.Size = UDim2.new(0, btnH - 10, 0, btnH - 10)
            badge.Position = UDim2.new(0, 6, 0.5, -(btnH - 10) * 0.5)
            badge.BackgroundColor3 = style.BadgeBg
            badge.BackgroundTransparency = style.BadgeTrans
            badge.BorderSizePixel = 0
            badge.ZIndex = 11
            badge.Parent = btn
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = badge
            local bs = Instance.new("UIStroke") bs.Color = THEME.Border bs.Thickness = 1.6 bs.Parent = badge

            local ic = Instance.new("ImageLabel")
            ic.Size = UDim2.new(0.72, 0, 0.72, 0)
            ic.Position = UDim2.new(0.5, 0, 0.5, 0)
            ic.AnchorPoint = Vector2.new(0.5, 0.5)
            ic.BackgroundTransparency = 1
            ic.Image = iconId
            ic.ImageColor3 = THEME.White
            ic.ScaleType = Enum.ScaleType.Fit
            ic.ZIndex = 12
            ic.Parent = badge
            leftPad = btnH + 2
        end

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -(leftPad + 8), 1, 0)
        lbl.Position = UDim2.new(0, leftPad, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = THEME.White
        setDisplayFont(lbl)
        lbl.TextSize = 12
        lbl.TextXAlignment = (iconId and iconId ~= "") and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 12
        lbl.Parent = btn
        addTextOutline(lbl, 2.0)

        local function setVariant(newKey)
            style = THEME.Variants[newKey] or THEME.Variants.dark
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, style.Bottom),
                ColorSequenceKeypoint.new(1, style.Top),
            })
            outerSt.Color = style.Outer
            if innerSt then
                innerSt.Color = style.Inner
                innerSt.Transparency = style.InnerTrans
            end
            if badge then
                badge.BackgroundColor3 = style.BadgeBg
                badge.BackgroundTransparency = style.BadgeTrans
            end
        end

        btn.MouseEnter:Connect(function()
            if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then return end
            playSound(SOUNDS.Hover, 0.35)
        end)
        btn.InputBegan:Connect(function(inp)
            if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.07), { Scale = 0.95 }):Play() end
        end)
        btn.InputEnded:Connect(function(inp)
            if isPointerInput(inp) then TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play() end
        end)
        btn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.5)
            triggerFlash()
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
        local gap = 6
        local gl = Instance.new("UIGridLayout")
        gl.CellSize = UDim2.new(1 / cols, -math.ceil(gap * (cols - 1) / cols), 0, cellH or 34)
        gl.CellPadding = UDim2.new(0, gap, 0, gap)
        gl.SortOrder = Enum.SortOrder.LayoutOrder
        gl.Parent = grid
        return grid
    end

    local function createToggle(parent, text, initialVal, onToggle, order, height, iconId)
        local val = initialVal == true
        local btn, lbl, setVar
        btn, lbl, setVar = createButton(
            parent,
            text .. ": " .. (val and "ON" or "OFF"),
            function()
                val = not val
                lbl.Text = text .. ": " .. (val and "ON" or "OFF")
                setVar(val and "red" or "dark")
                if onToggle then onToggle(val) end
            end,
            iconId,
            val and "red" or "dark",
            order,
            height or 34
        )
        return btn, function(newVal)
            val = newVal == true
            lbl.Text = text .. ": " .. (val and "ON" or "OFF")
            setVar(val and "red" or "dark")
        end
    end

    local function createInputRow(parent, placeholder, initialText, buttonText, onAction, order)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 34)
        row.BackgroundTransparency = 1
        row.LayoutOrder = order or 0
        row.ZIndex = 7
        row.Parent = parent

        local hasBtn = (buttonText and buttonText ~= "")
        local btnW = hasBtn and 62 or 0

        local well = Instance.new("Frame")
        well.Size = UDim2.new(1, hasBtn and -(btnW + 6) or 0, 1, 0)
        well.BackgroundColor3 = THEME.WellBg
        well.BorderSizePixel = 0
        well.ZIndex = 8
        well.Parent = row
        local wc = Instance.new("UICorner") wc.CornerRadius = UDim.new(0, 7) wc.Parent = well
        local ws = Instance.new("UIStroke") ws.Color = THEME.Border ws.Thickness = 2.2 ws.Parent = well

        local tb = Instance.new("TextBox")
        tb.Size = UDim2.new(1, -14, 1, 0)
        tb.Position = UDim2.new(0, 7, 0, 0)
        tb.BackgroundTransparency = 1
        tb.Text = initialText or ""
        tb.PlaceholderText = placeholder or ""
        tb.PlaceholderColor3 = Color3.fromRGB(145, 145, 158)
        tb.TextColor3 = THEME.White
        setGothamFont(tb, Enum.FontWeight.Bold)
        tb.TextSize = 11
        tb.ClearTextOnFocus = false
        tb.ClipsDescendants = true
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.ZIndex = 9
        tb.Parent = well

        tb.Focused:Connect(function() TweenService:Create(ws, TweenInfo.new(0.14), { Color = THEME.AccentRed }):Play() end)
        tb.FocusLost:Connect(function(enter)
            TweenService:Create(ws, TweenInfo.new(0.14), { Color = THEME.Border }):Play()
            if enter and onAction then onAction(tb.Text) end
        end)

        if hasBtn then
            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(0, btnW, 1, 0)
            holder.Position = UDim2.new(1, -btnW, 0, 0)
            holder.BackgroundTransparency = 1
            holder.ZIndex = 8
            holder.Parent = row
            createButton(holder, buttonText, function()
                if onAction then onAction(tb.Text) end
            end, nil, "red", 1, 34)
        end

        return tb
    end

    -- EXACT Photo 2 Metallic InnerShine Slider Card!
    local function createSlider(parent, labelText, minVal, maxVal, initVal, step, onChange, onCommit, order, hostScroll)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 60)
        card.BackgroundColor3 = THEME.CardBg
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.LayoutOrder = order or 0
        card.ZIndex = 8
        card.Parent = parent

        local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 8) cc.Parent = card
        addDoubleStroke(card, THEME.Border, 2.4, THEME.White, 1.35, 0.55)
        addStuds(card, 32, 0.80, 8, 9)
        addInnerShine(card, 0.50, 8, 9)
        addDiagonalGlass(card, 8, 9, { glossTrans = 0.86, barTrans = 0.72, duration = 1.8, delayTime = 2.8, startDelay = 0.4 })

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.65, 0, 0, 18)
        lbl.Position = UDim2.new(0, 10, 0, 6)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = THEME.White
        setDisplayFont(lbl)
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 11
        lbl.Parent = card
        addTextOutline(lbl, 2.0)

        local curVal = math.clamp(tonumber(initVal) or minVal, minVal, maxVal)

        local valBox = Instance.new("TextBox")
        valBox.Size = UDim2.new(0, 48, 0, 19)
        valBox.Position = UDim2.new(1, -58, 0, 6)
        valBox.BackgroundColor3 = THEME.WellBg
        valBox.BackgroundTransparency = 0.2
        valBox.Text = tostring(curVal)
        valBox.TextColor3 = THEME.White
        setGothamFont(valBox, Enum.FontWeight.ExtraBold)
        valBox.TextSize = 11
        valBox.ClearTextOnFocus = false
        valBox.ZIndex = 11
        valBox.Parent = card
        local vc = Instance.new("UICorner") vc.CornerRadius = UDim.new(0, 5) vc.Parent = valBox
        local vs = Instance.new("UIStroke") vs.Color = THEME.Border vs.Thickness = 1.8 vs.Parent = valBox

        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1, -20, 0, 22)
        hit.Position = UDim2.new(0, 10, 1, -26)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 11
        hit.Parent = card

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 8)
        bar.Position = UDim2.new(0, 0, 0.5, -4)
        bar.BackgroundColor3 = THEME.WellBg
        bar.BorderSizePixel = 0
        bar.ZIndex = 11
        bar.Parent = hit
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(1, 0) bc.Parent = bar
        local bs = Instance.new("UIStroke") bs.Color = THEME.Border bs.Thickness = 1.8 bs.Parent = bar

        local pct0 = (curVal - minVal) / math.max(0.0001, maxVal - minVal)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(pct0, 0, 1, 0)
        fill.BackgroundColor3 = THEME.White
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

        -- Photo 2 Exact Crisp White Knob with Red Inner Rim & Black Border!
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 15, 0, 15)
        knob.Position = UDim2.new(pct0, -7, 0.5, -7)
        knob.BackgroundColor3 = THEME.White
        knob.BorderSizePixel = 0
        knob.ZIndex = 13
        knob.Parent = bar
        local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(0, 5) kc.Parent = knob
        addDoubleStroke(knob, THEME.Border, 2.0, THEME.AccentRed, 1.3, 0)

        local stepSize = step or 1
        local function applyVal(v, live)
            v = math.clamp(v, minVal, maxVal)
            v = math.floor(v / stepSize + 0.5) * stepSize
            if stepSize < 1 then v = math.floor(v * 100 + 0.5) / 100 end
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

        local dragInp, startVal = nil, curVal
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

        return card, applyVal
    end

    -- ============================================
    -- CREATE 4 CLEAN TABS
    -- ============================================
    local coordsPage  = createPage("COORDS",  "COORDS",  1)
    local playerPage  = createPage("PLAYER",  "PLAYER",  2)
    local nametagPage = createPage("NAMETAG", "NAMETAG", 3)
    local hubPage     = createPage("HUB",     "HUB",     4)

    local setFlyToggleUI, setNoClipToggleUI, setInfJumpToggleUI
    local setSpeedSliderUI, setJumpSliderUI, setFlySpeedSliderUI
    local coordTextBox

    -- ============================================
    -- TAB 1: COORDS
    -- ============================================
    do
        createSection(coordsPage, "COORDINATE TRACKER", nextOrder("COORDS"))

        coordTextBox = createInputRow(coordsPage, "X: 0.00 | Y: 0.00 | Z: 0.00", Config.CoordinateText or "", "TP", function(txt)
            Config.CoordinateText = txt
            Feature.teleportToCoordinates()
        end, nextOrder("COORDS"))
        coordTextBox:GetPropertyChangedSignal("Text"):Connect(function()
            Config.CoordinateText = coordTextBox.Text
        end)

        local cGrid = createGrid(coordsPage, 2, 34, nextOrder("COORDS"))
        createButton(cGrid, "Get Pos", function()
            local pos = Feature.getPosition()
            if pos then coordTextBox.Text = pos end
        end, ASSETS.GetPosition, "red", 1, 34)

        createButton(cGrid, "Teleport", function()
            Feature.teleportToCoordinates()
        end, ASSETS.Teleport, "red", 2, 34)

        createButton(cGrid, "Copy Pos", function()
            Feature.copyCoordinates()
        end, ASSETS.CopyCoords, "dark", 3, 34)

        createButton(cGrid, "TP Script", function()
            Feature.copyTeleportScript()
        end, ASSETS.CopyScript, "dark", 4, 34)

        createButton(coordsPage, "Clear Coordinates", function()
            Feature.clearCoordinates()
            coordTextBox.Text = ""
        end, ASSETS.Clear, "danger", nextOrder("COORDS"), 34)
    end

    -- ============================================
    -- TAB 2: PLAYER (SPEED, JUMP, INF JUMP, FLY, NOCLIP)
    -- ============================================
    do
        createSection(playerPage, "FLIGHT & PHYSICS", nextOrder("PLAYER"))
        local mGrid = createGrid(playerPage, 2, 34, nextOrder("PLAYER"))
        _, setFlyToggleUI = createToggle(mGrid, "Fly", Config.FlyEnabled, function(v)
            Feature.setFly(v, Config.FlySpeed, false)
        end, 1, 34, ASSETS.Fly)
        _, setNoClipToggleUI = createToggle(mGrid, "NoClip", Config.NoClip, function(v)
            Feature.setNoClip(v, false)
        end, 2, 34, ASSETS.NoClip)
        _, setInfJumpToggleUI = createToggle(mGrid, "Inf Jump", Config.InfiniteJump, function(v)
            Feature.setInfiniteJump(v, false)
        end, 3, 34, ASSETS.Speed)
        createButton(mGrid, "Reset Move", function()
            Feature.setFly(false, nil, true)
            Feature.setNoClip(false, true)
            Feature.setInfiniteJump(false, true)
            Feature.setWalkSpeed(16, true)
            Feature.setJumpPower(50, true)
            Feature.setFlySpeed(60, true)
            if setFlyToggleUI then setFlyToggleUI(false) end
            if setNoClipToggleUI then setNoClipToggleUI(false) end
            if setInfJumpToggleUI then setInfJumpToggleUI(false) end
            if setSpeedSliderUI then setSpeedSliderUI(16, false) end
            if setJumpSliderUI then setJumpSliderUI(50, false) end
            if setFlySpeedSliderUI then setFlySpeedSliderUI(60, false) end
            Feature.showNotification("Movement reset to default!", true)
        end, ASSETS.Respawn, "danger", 4, 34)

        createSection(playerPage, "MOVEMENT SLIDERS", nextOrder("PLAYER"))
        _, setSpeedSliderUI = createSlider(playerPage, "WalkSpeed", 16, 250, Config.WalkSpeed, 1, function(v)
            Feature.setWalkSpeed(v, true)
        end, function(v) Feature.setWalkSpeed(v, false) end, nextOrder("PLAYER"), playerPage)

        local spdPresets = createGrid(playerPage, 4, 26, nextOrder("PLAYER"))
        for i, v in ipairs({ 16, 50, 100, 180 }) do
            createButton(spdPresets, tostring(v), function()
                setSpeedSliderUI(v, false)
                Feature.setWalkSpeed(v, false)
            end, nil, "dark", i, 26)
        end

        _, setJumpSliderUI = createSlider(playerPage, "JumpPower", 50, 250, Config.JumpPower, 1, function(v)
            Feature.setJumpPower(v, true)
        end, function(v) Feature.setJumpPower(v, false) end, nextOrder("PLAYER"), playerPage)

        _, setFlySpeedSliderUI = createSlider(playerPage, "Fly Speed", 20, 250, Config.FlySpeed, 1, function(v)
            Feature.setFlySpeed(v, true)
        end, function(v) Feature.setFlySpeed(v, false) end, nextOrder("PLAYER"), playerPage)
    end

    -- ============================================
    -- TAB 3: NAMETAG (OVERHEAD ROLES + CUSTOM TAG)
    -- ============================================
    do
        createSection(nametagPage, "OVERHEAD NAMETAG", nextOrder("NAMETAG"))
        local ntTop = createGrid(nametagPage, 2, 32, nextOrder("NAMETAG"))
        createToggle(ntTop, "Tags", Config.TagsEnabled, function(v)
            Feature.setTagsEnabled(v, false)
        end, 1, 32)
        createToggle(ntTop, "Own Tag", Config.ShowOwnTag, function(v)
            Config.ShowOwnTag = v
            Feature.refreshAllTags()
        end, 2, 32)

        createInputRow(nametagPage, "Target (me / all / username)", Config.SelectedTarget or "me", "SET", function(txt)
            Config.SelectedTarget = (txt ~= "" and txt) or "me"
            Feature.showNotification("Target set to: " .. Config.SelectedTarget, true)
        end, nextOrder("NAMETAG"))

        createSection(nametagPage, "ROLE PRESETS", nextOrder("NAMETAG"))
        local roleGrid = createGrid(nametagPage, 2, 34, nextOrder("NAMETAG"))
        for i, r in ipairs(Feature.BuiltInRoles) do
            createButton(roleGrid, r.Key:upper(), function()
                Feature.setPlayerTag(Config.SelectedTarget, r.Key, false)
            end, r.Icon, r.Key == "Owner" and "red" or "dark", i, 34)
        end

        createButton(nametagPage, "Remove / Hide Tag", function()
            Feature.setPlayerTag(Config.SelectedTarget, "None", false)
        end, ASSETS.RemoveTag, "danger", nextOrder("NAMETAG"), 32)

        createSection(nametagPage, "CREATE CUSTOM TAG", nextOrder("NAMETAG"))
        local ctNameBox = createInputRow(nametagPage, "Tag Name (max 14 chars)", "", nil, nil, nextOrder("NAMETAG"))
        local ctIconBox = createInputRow(nametagPage, "Icon Image ID (optional)", "", nil, nil, nextOrder("NAMETAG"))

        local selectedColorIdx = 3
        local colorGrid = createGrid(nametagPage, 4, 26, nextOrder("NAMETAG"))
        local swatches = {}
        for i, col in ipairs(Feature.CustomTagColors) do
            local sw = Instance.new("TextButton")
            sw.BackgroundColor3 = col.Color
            sw.Text = col.Name
            sw.TextColor3 = THEME.White
            setGothamFont(sw, Enum.FontWeight.Heavy)
            sw.TextSize = 9
            sw.AutoButtonColor = false
            sw.LayoutOrder = i
            sw.ZIndex = 9
            sw.Parent = colorGrid
            local sc = Instance.new("UICorner") sc.CornerRadius = UDim.new(0, 5) sc.Parent = sw
            local st = Instance.new("UIStroke")
            st.Color = (i == selectedColorIdx) and THEME.White or THEME.Border
            st.Thickness = (i == selectedColorIdx) and 2.4 or 1.6
            st.Parent = sw
            addTextOutline(sw, 1.5)
            swatches[i] = st
            sw.MouseButton1Click:Connect(function()
                playSound(SOUNDS.Click, 0.35)
                selectedColorIdx = i
                for j, sObj in ipairs(swatches) do
                    sObj.Color = (j == i) and THEME.White or THEME.Border
                    sObj.Thickness = (j == i) and 2.4 or 1.6
                end
            end)
        end

        local customHolder = Instance.new("Frame")
        customHolder.Size = UDim2.new(1, 0, 0, 0)
        customHolder.AutomaticSize = Enum.AutomaticSize.Y
        customHolder.BackgroundTransparency = 1
        customHolder.ZIndex = 7
        local chLayout = Instance.new("UIListLayout")
        chLayout.Padding = UDim.new(0, 5)
        chLayout.SortOrder = Enum.SortOrder.LayoutOrder
        chLayout.Parent = customHolder

        local function rebuildCustomList()
            for _, ch in ipairs(customHolder:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            for i, c in ipairs(Feature.getCustomTags()) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundTransparency = 1
                row.LayoutOrder = i
                row.Parent = customHolder

                local wH = Instance.new("Frame")
                wH.Size = UDim2.new(1, -54, 1, 0)
                wH.BackgroundTransparency = 1
                wH.Parent = row
                createButton(wH, "WEAR: " .. c.Name, function()
                    Feature.setPlayerTag(Config.SelectedTarget, c.Key, false)
                end, c.Icon, "dark", 1, 30)

                local dH = Instance.new("Frame")
                dH.Size = UDim2.new(0, 48, 1, 0)
                dH.Position = UDim2.new(1, -48, 0, 0)
                dH.BackgroundTransparency = 1
                dH.Parent = row
                createButton(dH, "DEL", function()
                    Feature.deleteCustomTag(c.Key, false)
                    rebuildCustomList()
                end, nil, "danger", 2, 30)
            end
        end

        createButton(nametagPage, "Create & Apply Tag", function()
            local ok, key = Feature.createCustomTag(ctNameBox.Text, ctIconBox.Text, selectedColorIdx, false)
            if ok and key then
                Feature.setPlayerTag(Config.SelectedTarget, key, true)
                ctNameBox.Text = ""
                ctIconBox.Text = ""
                rebuildCustomList()
            end
        end, ASSETS.AdminCrown, "red", nextOrder("NAMETAG"), 34)

        customHolder.LayoutOrder = nextOrder("NAMETAG")
        customHolder.Parent = nametagPage

        createSection(nametagPage, "DISPLAY SETTINGS", nextOrder("NAMETAG"))
        createInputRow(nametagPage, "Flag Code (ID, US, JP...)", Config.CountryCode or "ID", "FLAG", function(txt)
            Feature.setCountryCode(txt, Config.SelectedTarget, false)
        end, nextOrder("NAMETAG"))

        local micGrid = createGrid(nametagPage, 3, 28, nextOrder("NAMETAG"))
        for i, m in ipairs({ { "Mic OFF", "off" }, { "Mic ON", "on" }, { "Mic TALK", "talk" } }) do
            createButton(micGrid, m[1], function()
                Feature.setMicMode(m[2], false)
            end, nil, m[2] == "talk" and "red" or "dark", i, 28)
        end

        createToggle(nametagPage, "Stud Pill Style", not Config.BadgePlain, function(v)
            Config.BadgePlain = not v
            Feature.refreshAllTags()
        end, nextOrder("NAMETAG"), 30)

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
    -- TAB 4: HUB
    -- ============================================
    do
        createSection(hubPage, "HUB CONTROLS", nextOrder("HUB"))

        createButton(hubPage, "Rejoin Server", function()
            Feature.rejoinServer()
        end, ASSETS.Rejoin, "dark", nextOrder("HUB"), 34)

        local _, kbLbl, setKbVar
        _, kbLbl, setKbVar = createButton(hubPage, "Keybind: " .. getKeyName(Config.Keybind), function()
            if State.WaitingKey then return end
            State.WaitingKey = true
            kbLbl.Text = "Press any key... (ESC)"
            setKbVar("red")

            local function finish()
                State.WaitingKey = false
                setKbVar("dark")
                kbLbl.Text = "Keybind: " .. getKeyName(Config.Keybind)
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
        end, ASSETS.Keybind, "dark", nextOrder("HUB"), 34)

        createButton(hubPage, "Reset All Features", function()
            Feature.resetAllFeatures(false)
            if coordTextBox then coordTextBox.Text = "" end
            if setFlyToggleUI then setFlyToggleUI(false) end
            if setNoClipToggleUI then setNoClipToggleUI(false) end
            if setInfJumpToggleUI then setInfJumpToggleUI(false) end
            if setSpeedSliderUI then setSpeedSliderUI(16, false) end
            if setJumpSliderUI then setJumpSliderUI(50, false) end
            if setFlySpeedSliderUI then setFlySpeedSliderUI(60, false) end
        end, ASSETS.Respawn, "dark", nextOrder("HUB"), 34)

        createButton(hubPage, "Destroy UI", function()
            showConfirmDialog()
        end, ASSETS.Destroy, "danger", nextOrder("HUB"), 34)
    end

    selectTab("COORDS")

    -- ============================================
    -- FREE UNRESTRICTED FULL-SCREEN DRAGGING
    -- ============================================
    local windowDragInput, windowDragStart = nil, nil
    local windowStartX, windowStartY = initialX, initialY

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
            local cx = math.clamp(windowStartX + delta.X, -curW + 52, bounds.X - 52)
            local cy = math.clamp(windowStartY + delta.Y, 4, math.max(24, bounds.Y - 24))
            mainFrame.Position = UDim2.new(0, cx, 0, cy)
        end
    end))

    trackConnection("DragEnd", UserInputService.InputEnded:Connect(function(input)
        if windowDragInput and (input == windowDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            windowDragInput = nil
        end
    end))

    -- ============================================
    -- PARENT GUI & SNAPPY POP-IN / POP-OUT ANIMATION
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    local mobileBtnText, mobileBtnIcon = nil, nil
    local isUIOpen = false
    local toggleToken = 0
    local activeTweens = {}

    local function syncTogglePill()
        if not (mobileBtnText and mobileBtnIcon) then return end
        mobileBtnText.Text = isUIOpen and "Close" or "Open"
        mobileBtnIcon.Image = isUIOpen and ASSETS.MobileHide or ASSETS.MobileShow
    end

    local function setUIVisibleAnimated(show, skipSound)
        if not (mainFrame and mainFrame.Parent) then return end
        toggleToken += 1
        local myToken = toggleToken
        for _, tw in ipairs(activeTweens) do pcall(function() tw:Cancel() end) end
        table.clear(activeTweens)

        isUIOpen = show
        syncTogglePill()

        if show then
            local targetPos = mainFrame.Position
            mainFrame.Visible = true
            mainScale.Scale = 0.80
            mainFrame.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 12)

            local t1 = TweenService:Create(mainScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
            local t2 = TweenService:Create(mainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = targetPos })
            table.insert(activeTweens, t1)
            table.insert(activeTweens, t2)
            t1:Play()
            t2:Play()
            if not skipSound then playSound(SOUNDS.Open, 0.5) end
        else
            local origPos = mainFrame.Position
            local t1 = TweenService:Create(mainScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.80 })
            local t2 = TweenService:Create(mainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(origPos.X.Scale, origPos.X.Offset, origPos.Y.Scale, origPos.Y.Offset + 10),
            })
            table.insert(activeTweens, t1)
            table.insert(activeTweens, t2)
            t1:Play()
            t2:Play()
            if not skipSound then playSound(SOUNDS.Close, 0.5) end
            task.delay(0.17, function()
                if myToken == toggleToken and mainFrame and mainFrame.Parent then
                    mainFrame.Visible = false
                    mainFrame.Position = origPos
                    mainScale.Scale = 1
                end
            end)
        end
    end

    State.ToggleUI = function(visible)
        if not (mainFrame and mainFrame.Parent) then return end
        if type(visible) == "boolean" then
            if visible == isUIOpen then return end
            setUIVisibleAnimated(visible, false)
        else
            setUIVisibleAnimated(not isUIOpen, false)
        end
    end

    -- ============================================
    -- GLOSSY 3D OPEN / CLOSE PILL (EXACT PHOTOS 1-3!)
    -- ============================================
    do
        local pillW, pillH = 82, 30

        local mobileBtn = Instance.new("Frame")
        mobileBtn.Name = "MobileToggle"
        mobileBtn.Size = UDim2.new(0, pillW, 0, pillH)
        mobileBtn.Position = UDim2.new(0, 12, 0, 56)
        mobileBtn.BackgroundColor3 = THEME.White
        mobileBtn.BorderSizePixel = 0
        mobileBtn.ClipsDescendants = true
        mobileBtn.ZIndex = 50
        mobileBtn.Parent = screenGui

        local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 7) mc.Parent = mobileBtn
        local mg = Instance.new("UIGradient") mg.Color = THEME.TopBarGrad mg.Parent = mobileBtn
        addDoubleStroke(mobileBtn, THEME.Border, 2.4, Color3.fromRGB(255, 226, 228), 1.4, 0.30)
        addStuds(mobileBtn, 26, 0.78, 7, 51)
        addDiagonalGlass(mobileBtn, 7, 52, {
            compact = true,
            glossTrans = 0.78,
            barTrans = 0.48,
            duration = 1.45,
            delayTime = 2.1,
        })

        local mScale = Instance.new("UIScale") mScale.Parent = mobileBtn

        local mIconBg = Instance.new("Frame")
        mIconBg.Size = UDim2.new(0, 20, 0, 20)
        mIconBg.Position = UDim2.new(0, 5, 0.5, -10)
        mIconBg.BackgroundColor3 = THEME.WellBg
        mIconBg.BackgroundTransparency = 0.22
        mIconBg.BorderSizePixel = 0
        mIconBg.ZIndex = 53
        mIconBg.Parent = mobileBtn
        local micC = Instance.new("UICorner") micC.CornerRadius = UDim.new(0, 5) micC.Parent = mIconBg
        local micS = Instance.new("UIStroke") micS.Color = THEME.Border micS.Thickness = 1.6 micS.Parent = mIconBg

        mobileBtnIcon = Instance.new("ImageLabel")
        mobileBtnIcon.Size = UDim2.new(0, 14, 0, 14)
        mobileBtnIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
        mobileBtnIcon.AnchorPoint = Vector2.new(0.5, 0.5)
        mobileBtnIcon.BackgroundTransparency = 1
        mobileBtnIcon.Image = ASSETS.MobileHide
        mobileBtnIcon.ScaleType = Enum.ScaleType.Fit
        mobileBtnIcon.ZIndex = 54
        mobileBtnIcon.Parent = mIconBg

        mobileBtnText = Instance.new("TextLabel")
        mobileBtnText.Size = UDim2.new(1, -30, 1, 0)
        mobileBtnText.Position = UDim2.new(0, 27, 0, 0)
        mobileBtnText.BackgroundTransparency = 1
        mobileBtnText.Text = "Close"
        mobileBtnText.TextColor3 = THEME.White
        setDisplayFont(mobileBtnText)
        mobileBtnText.TextSize = 12
        mobileBtnText.ZIndex = 54
        mobileBtnText.Parent = mobileBtn
        addTextOutline(mobileBtnText, 2.0)

        local touchArea = Instance.new("TextButton")
        touchArea.Size = UDim2.new(1, 0, 1, 0)
        touchArea.BackgroundTransparency = 1
        touchArea.Text = ""
        touchArea.AutoButtonColor = false
        touchArea.ZIndex = 55
        touchArea.Parent = mobileBtn

        local btnDragInput, btnDragStart, btnWasDragged = nil, nil, false
        local btnStartX, btnStartY = 12, 56

        touchArea.InputBegan:Connect(function(inp)
            if isPointerInput(inp) then
                btnDragInput = inp
                btnDragStart = inp.Position
                local bounds = getGuiBounds()
                btnStartX = mobileBtn.Position.X.Scale * bounds.X + mobileBtn.Position.X.Offset
                btnStartY = mobileBtn.Position.Y.Scale * bounds.Y + mobileBtn.Position.Y.Offset
                btnWasDragged = false
                TweenService:Create(mScale, TweenInfo.new(0.07), { Scale = 0.91 }):Play()
            end
        end)

        trackConnection("MobileBtnMove", UserInputService.InputChanged:Connect(function(inp)
            if not btnDragInput then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp == btnDragInput then
                local delta = inp.Position - btnDragStart
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then btnWasDragged = true end
                if btnWasDragged then
                    local bounds = getGuiBounds()
                    local cx = math.clamp(btnStartX + delta.X, 2, math.max(2, bounds.X - pillW - 2))
                    local cy = math.clamp(btnStartY + delta.Y, 2, math.max(2, bounds.Y - pillH - 2))
                    mobileBtn.Position = UDim2.new(0, cx, 0, cy)
                end
            end
        end))

        trackConnection("MobileBtnEnd", UserInputService.InputEnded:Connect(function(inp)
            if not btnDragInput then return end
            if inp == btnDragInput or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local didDrag = btnWasDragged
                btnDragInput = nil
                btnWasDragged = false
                TweenService:Create(mScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                if not didDrag then State.ToggleUI() end
            end
        end))

        State.Mb = mobileBtn
    end

    -- ============================================
    -- INSTANT STARTUP (ZERO ARTIFICIAL DELAYS!)
    -- ============================================
    setUIVisibleAnimated(true, true)
    playSound(SOUNDS.Open, 0.48)
    Feature.showNotification("SynceHub Universal Hub ready!", true)
end

return TabContent
