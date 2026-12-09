-- CoordinateTabs.lua
-- SynceHub - UI Creation and Coordinate Tracker Content
-- Optimized for PC & Mobile (Delta Executor compatible)

local TabContent = {}

-- ============================================
-- SERVICES
-- ============================================
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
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

local THEME = {
    Bg = Color3.fromRGB(20, 20, 25),
    Card = Color3.fromRGB(30, 30, 35),
    CardHover = Color3.fromRGB(40, 40, 45),
    InputBg = Color3.fromRGB(50, 50, 55),
    Accent = Color3.fromRGB(0, 122, 255),
    AccentHover = Color3.fromRGB(30, 144, 255),
    Text = Color3.fromRGB(240, 240, 245),
    TextSub = Color3.fromRGB(150, 150, 160),
    Border = Color3.fromRGB(50, 50, 55),
    Section = Color3.fromRGB(120, 120, 130),
    Warn = Color3.fromRGB(88, 101, 242),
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
    local windowWidth = isMobile and math.max(250, math.min(310, viewport.X - 24)) or 320
    local windowHeight = isMobile and math.max(220, math.min(480, viewport.Y - 80)) or 460
    local buttonHeight = isMobile and 46 or 44
    local pad = 12
    local fontSize = isMobile and 14 or 13

    -- ScreenGui root
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SynceHub"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.DisplayOrder = 999

    -- Main window frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Main"
    mainFrame.Size = UDim2.new(0, windowWidth, 0, windowHeight)
    mainFrame.Position = UDim2.new(1, 20, 0.5, -windowHeight / 2)
    mainFrame.BackgroundColor3 = THEME.Bg
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Active = true
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 16)
    mainCorner.Parent = mainFrame

    local mainShadow = Instance.new("ImageLabel")
    mainShadow.Name = "Shadow"
    mainShadow.Size = UDim2.new(1, 30, 1, 30)
    mainShadow.Position = UDim2.new(0, -15, 0, -15)
    mainShadow.BackgroundTransparency = 1
    mainShadow.Image = ICONS.Shadow
    mainShadow.ImageColor3 = Color3.new(0, 0, 0)
    mainShadow.ImageTransparency = 0.3
    mainShadow.ScaleType = Enum.ScaleType.Slice
    mainShadow.SliceCenter = Rect.new(23, 23, 277, 277)
    mainShadow.ZIndex = 0
    mainShadow.Parent = mainFrame

    -- ============================================
    -- HEADER
    -- ============================================
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 52)
    header.BackgroundTransparency = 1
    header.Active = true
    header.Parent = mainFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -96, 0, 20)
    titleLabel.Position = UDim2.new(0, pad, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "SynceHub"
    titleLabel.TextColor3 = THEME.Text
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = header

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(1, -96, 0, 14)
    subtitleLabel.Position = UDim2.new(0, pad, 0, 32)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = (gameName or "Coordinate Tracker") .. " | " .. tostring(version or "")
    subtitleLabel.TextColor3 = THEME.TextSub
    subtitleLabel.Font = Enum.Font.Gotham
    subtitleLabel.TextSize = 11
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.Size = UDim2.new(0, 32, 0, 32)
    closeBtn.Position = UDim2.new(1, -pad - 32, 0, 10)
    closeBtn.BackgroundColor3 = THEME.CardHover
    closeBtn.Text = "×"
    closeBtn.TextColor3 = THEME.TextSub
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = header

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 10)
    closeCorner.Parent = closeBtn

    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Name = "MinimizeButton"
    minimizeBtn.Size = UDim2.new(0, 32, 0, 32)
    minimizeBtn.Position = UDim2.new(1, -pad - 70, 0, 10)
    minimizeBtn.BackgroundColor3 = THEME.CardHover
    minimizeBtn.Text = "−"
    minimizeBtn.TextColor3 = THEME.TextSub
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.TextSize = 16
    minimizeBtn.AutoButtonColor = false
    minimizeBtn.Parent = header

    local minimizeCorner = Instance.new("UICorner")
    minimizeCorner.CornerRadius = UDim.new(0, 10)
    minimizeCorner.Parent = minimizeBtn

    local isMinimized = false
    local fullSize = mainFrame.Size

    -- ============================================
    -- CLOSE CONFIRMATION DIALOG
    -- ============================================
    local confirmOpen = false

    local function showConfirmDialog()
        if confirmOpen or mainFrame:FindFirstChild("ConfirmBlur") then
            return
        end
        confirmOpen = true

        -- Expand window if minimized so confirmation dialog is visible
        if isMinimized then
            isMinimized = false
            TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
                Size = fullSize,
            }):Play()
            minimizeBtn.Text = "−"
            task.wait(0.28)
        end

        if not mainFrame.Parent then
            confirmOpen = false
            return
        end

        local overlay = Instance.new("Frame")
        overlay.Name = "ConfirmBlur"
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 1
        overlay.BorderSizePixel = 0
        overlay.ZIndex = 2000
        overlay.Parent = mainFrame

        local overlayCorner = Instance.new("UICorner")
        overlayCorner.CornerRadius = UDim.new(0, 16)
        overlayCorner.Parent = overlay

        local blocker = Instance.new("TextButton")
        blocker.Size = UDim2.new(1, 0, 1, 0)
        blocker.BackgroundTransparency = 1
        blocker.Text = ""
        blocker.Active = true
        blocker.AutoButtonColor = false
        blocker.ZIndex = 2000
        blocker.Parent = overlay

        local dialogWidth = math.min(280, windowWidth - 24)
        local dialog = Instance.new("Frame")
        dialog.Size = UDim2.new(0, dialogWidth, 0, 140)
        dialog.Position = UDim2.new(0.5, -dialogWidth / 2, 0.5, -70)
        dialog.BackgroundColor3 = THEME.Card
        dialog.BackgroundTransparency = 1
        dialog.BorderSizePixel = 0
        dialog.ZIndex = 2001
        dialog.Parent = overlay

        local dialogCorner = Instance.new("UICorner")
        dialogCorner.CornerRadius = UDim.new(0, 14)
        dialogCorner.Parent = dialog

        local dialogStroke = Instance.new("UIStroke")
        dialogStroke.Color = THEME.Border
        dialogStroke.Thickness = 1
        dialogStroke.Transparency = 1
        dialogStroke.Parent = dialog

        local dialogShadow = Instance.new("ImageLabel")
        dialogShadow.Size = UDim2.new(1, 20, 1, 20)
        dialogShadow.Position = UDim2.new(0, -10, 0, -10)
        dialogShadow.BackgroundTransparency = 1
        dialogShadow.Image = ICONS.Shadow
        dialogShadow.ImageColor3 = Color3.new(0, 0, 0)
        dialogShadow.ImageTransparency = 1
        dialogShadow.ScaleType = Enum.ScaleType.Slice
        dialogShadow.SliceCenter = Rect.new(23, 23, 277, 277)
        dialogShadow.ZIndex = 2000
        dialogShadow.Parent = dialog

        local dialogIcon = Instance.new("ImageLabel")
        dialogIcon.Size = UDim2.new(0, 18, 0, 18)
        dialogIcon.Position = UDim2.new(1, -26, 0, 12)
        dialogIcon.BackgroundTransparency = 1
        dialogIcon.Image = ICONS.DialogClose
        dialogIcon.ImageColor3 = THEME.TextSub
        dialogIcon.ImageTransparency = 1
        dialogIcon.ZIndex = 2002
        dialogIcon.Parent = dialog

        local dialogTitle = Instance.new("TextLabel")
        dialogTitle.Size = UDim2.new(1, -45, 0, 24)
        dialogTitle.Position = UDim2.new(0, 16, 0, 12)
        dialogTitle.BackgroundTransparency = 1
        dialogTitle.Text = "Close Window"
        dialogTitle.TextColor3 = THEME.Text
        dialogTitle.TextTransparency = 1
        dialogTitle.Font = Enum.Font.GothamBold
        dialogTitle.TextSize = 16
        dialogTitle.TextXAlignment = Enum.TextXAlignment.Left
        dialogTitle.ZIndex = 2002
        dialogTitle.Parent = dialog

        local dialogDesc = Instance.new("TextLabel")
        dialogDesc.Size = UDim2.new(1, -32, 0, 38)
        dialogDesc.Position = UDim2.new(0, 16, 0, 40)
        dialogDesc.BackgroundTransparency = 1
        dialogDesc.Text = "Do you want to close this window?\nYou will not be able to open it again."
        dialogDesc.TextColor3 = THEME.Text
        dialogDesc.TextTransparency = 1
        dialogDesc.Font = Enum.Font.Gotham
        dialogDesc.TextSize = 13
        dialogDesc.TextWrapped = true
        dialogDesc.TextXAlignment = Enum.TextXAlignment.Left
        dialogDesc.TextYAlignment = Enum.TextYAlignment.Top
        dialogDesc.ZIndex = 2002
        dialogDesc.Parent = dialog

        local btnContainer = Instance.new("Frame")
        btnContainer.Size = UDim2.new(1, -32, 0, 36)
        btnContainer.Position = UDim2.new(0, 16, 1, -44)
        btnContainer.BackgroundTransparency = 1
        btnContainer.ZIndex = 2002
        btnContainer.Parent = dialog

        local cancelBtn = Instance.new("TextButton")
        cancelBtn.Size = UDim2.new(0.48, 0, 1, 0)
        cancelBtn.BackgroundColor3 = THEME.CardHover
        cancelBtn.BackgroundTransparency = 1
        cancelBtn.Text = "Cancel"
        cancelBtn.TextColor3 = THEME.Text
        cancelBtn.TextTransparency = 1
        cancelBtn.Font = Enum.Font.GothamBold
        cancelBtn.TextSize = 13
        cancelBtn.AutoButtonColor = false
        cancelBtn.ZIndex = 2003
        cancelBtn.Parent = btnContainer

        local cancelCorner = Instance.new("UICorner")
        cancelCorner.CornerRadius = UDim.new(0, 8)
        cancelCorner.Parent = cancelBtn

        local confirmBtn = Instance.new("TextButton")
        confirmBtn.Size = UDim2.new(0.48, 0, 1, 0)
        confirmBtn.Position = UDim2.new(0.52, 0, 0, 0)
        confirmBtn.BackgroundColor3 = THEME.Accent
        confirmBtn.BackgroundTransparency = 1
        confirmBtn.Text = "Close Window"
        confirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        confirmBtn.TextTransparency = 1
        confirmBtn.Font = Enum.Font.GothamBold
        confirmBtn.TextSize = 13
        confirmBtn.AutoButtonColor = false
        confirmBtn.ZIndex = 2003
        confirmBtn.Parent = btnContainer

        local confirmCorner = Instance.new("UICorner")
        confirmCorner.CornerRadius = UDim.new(0, 8)
        confirmCorner.Parent = confirmBtn

        -- Fade in
        TweenService:Create(overlay, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.5,
        }):Play()
        TweenService:Create(dialog, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.1,
        }):Play()
        TweenService:Create(dialogStroke, TweenInfo.new(0.25), { Transparency = 0.3 }):Play()
        TweenService:Create(dialogShadow, TweenInfo.new(0.25), { ImageTransparency = 0.6 }):Play()
        TweenService:Create(dialogIcon, TweenInfo.new(0.3), { ImageTransparency = 0 }):Play()
        TweenService:Create(dialogTitle, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
        TweenService:Create(dialogDesc, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
        TweenService:Create(cancelBtn, TweenInfo.new(0.3), { BackgroundTransparency = 0, TextTransparency = 0 }):Play()
        TweenService:Create(confirmBtn, TweenInfo.new(0.3), { BackgroundTransparency = 0, TextTransparency = 0 }):Play()

        playSound(SOUNDS.Click, 0.3)

        cancelBtn.MouseEnter:Connect(function()
            TweenService:Create(cancelBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Card }):Play()
        end)
        cancelBtn.MouseLeave:Connect(function()
            TweenService:Create(cancelBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.CardHover }):Play()
        end)
        confirmBtn.MouseEnter:Connect(function()
            TweenService:Create(confirmBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.AccentHover }):Play()
        end)
        confirmBtn.MouseLeave:Connect(function()
            TweenService:Create(confirmBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Accent }):Play()
        end)

        local isClosing = false
        local function dismissDialog(shouldDestroy)
            if isClosing then
                return
            end
            isClosing = true

            playSound(SOUNDS.Click, shouldDestroy and 0.4 or 0.3)

            local fadeOut = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            TweenService:Create(overlay, fadeOut, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialog, fadeOut, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(dialogStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
            TweenService:Create(dialogShadow, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
            TweenService:Create(dialogIcon, TweenInfo.new(0.2), { ImageTransparency = 1 }):Play()
            TweenService:Create(dialogTitle, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
            TweenService:Create(dialogDesc, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
            TweenService:Create(cancelBtn, TweenInfo.new(0.2), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
            TweenService:Create(confirmBtn, TweenInfo.new(0.2), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()

            task.wait(0.2)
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
    closeBtn.MouseEnter:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Card }):Play()
    end)
    closeBtn.MouseLeave:Connect(function()
        TweenService:Create(closeBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.CardHover }):Play()
    end)

    minimizeBtn.MouseButton1Click:Connect(function()
        if confirmOpen then
            return
        end
        playSound(SOUNDS.Minimize, 0.3)
        isMinimized = not isMinimized
        local targetSize = isMinimized and UDim2.new(0, windowWidth, 0, 52) or fullSize
        TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
            Size = targetSize,
        }):Play()
        minimizeBtn.Text = isMinimized and "+" or "−"
    end)
    minimizeBtn.MouseEnter:Connect(function()
        TweenService:Create(minimizeBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Card }):Play()
    end)
    minimizeBtn.MouseLeave:Connect(function()
        TweenService:Create(minimizeBtn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.CardHover }):Play()
    end)

    -- Divider
    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -pad * 2, 0, 1)
    divider.Position = UDim2.new(0, pad, 0, 51)
    divider.BackgroundColor3 = THEME.Border
    divider.BorderSizePixel = 0
    divider.Parent = mainFrame

    -- ============================================
    -- SCROLL CONTAINER
    -- ============================================
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "Content"
    scrollFrame.Size = UDim2.new(1, -4, 1, -60)
    scrollFrame.Position = UDim2.new(0, 2, 0, 56)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 2
    scrollFrame.ScrollBarImageColor3 = THEME.Border
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ClipsDescendants = true
    scrollFrame.Parent = mainFrame

    local scrollPadding = Instance.new("UIPadding")
    scrollPadding.PaddingLeft = UDim.new(0, pad - 2)
    scrollPadding.PaddingRight = UDim.new(0, pad + 2)
    scrollPadding.PaddingTop = UDim.new(0, 2)
    scrollPadding.PaddingBottom = UDim.new(0, pad)
    scrollPadding.Parent = scrollFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 6)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = scrollFrame

    local layoutOrder = 0
    local function nextOrder()
        layoutOrder = layoutOrder + 1
        return layoutOrder
    end

    -- ============================================
    -- UI COMPONENT BUILDERS
    -- ============================================
    local function createSection(name)
        local section = Instance.new("TextLabel")
        section.Size = UDim2.new(1, 0, 0, 24)
        section.BackgroundTransparency = 1
        section.Text = string.upper(name)
        section.TextColor3 = THEME.Section
        section.Font = Enum.Font.GothamBold
        section.TextSize = 10
        section.TextXAlignment = Enum.TextXAlignment.Left
        section.LayoutOrder = nextOrder()
        section.Parent = scrollFrame
        return section
    end

    local function createButton(labelText, onClick, iconId)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, buttonHeight)
        btn.BackgroundColor3 = THEME.Card
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.LayoutOrder = nextOrder()
        btn.Parent = scrollFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = THEME.Border
        stroke.Parent = btn

        if iconId then
            local icon = Instance.new("ImageLabel")
            icon.Size = UDim2.new(0, 20, 0, 20)
            icon.Position = UDim2.new(1, -34, 0.5, -10)
            icon.BackgroundTransparency = 1
            icon.Image = iconId
            icon.ImageColor3 = THEME.TextSub
            icon.Parent = btn
        end

        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.Size = UDim2.new(1, -50, 1, 0)
        label.Position = UDim2.new(0, 14, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.Text
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = btn

        btn.MouseEnter:Connect(function()
            if btn:GetAttribute("LockColor") then
                return
            end
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.CardHover }):Play()
        end)

        btn.MouseLeave:Connect(function()
            if btn:GetAttribute("LockColor") then
                return
            end
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = THEME.Card }):Play()
        end)

        btn.MouseButton1Click:Connect(function()
            playSound(SOUNDS.Click, 0.4)
            if onClick then
                onClick()
            end
        end)

        return btn, label
    end

    local coordTextBox = nil
    local function createCoordinateBox(labelText)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, buttonHeight + 40)
        card.BackgroundColor3 = THEME.Card
        card.LayoutOrder = nextOrder()
        card.Parent = scrollFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = THEME.Border
        stroke.Parent = card

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -28, 0, 20)
        label.Position = UDim2.new(0, 14, 0, 10)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.Text
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = card

        local textBox = Instance.new("TextBox")
        textBox.Size = UDim2.new(1, -28, 0, 36)
        textBox.Position = UDim2.new(0, 14, 0, 38)
        textBox.BackgroundColor3 = THEME.CardHover
        textBox.Text = Config.CoordinateText or ""
        textBox.TextColor3 = THEME.Text
        textBox.Font = Enum.Font.GothamMedium
        textBox.TextSize = fontSize - 1
        textBox.PlaceholderText = "X: 0.00 | Y: 0.00 | Z: 0.00"
        textBox.PlaceholderColor3 = THEME.TextSub
        textBox.ClearTextOnFocus = false
        textBox.ClipsDescendants = true
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.Parent = card

        local boxCorner = Instance.new("UICorner")
        boxCorner.CornerRadius = UDim.new(0, 8)
        boxCorner.Parent = textBox

        local boxPad = Instance.new("UIPadding")
        boxPad.PaddingLeft = UDim.new(0, 10)
        boxPad.PaddingRight = UDim.new(0, 10)
        boxPad.Parent = textBox

        textBox:GetPropertyChangedSignal("Text"):Connect(function()
            Config.CoordinateText = textBox.Text
        end)

        coordTextBox = textBox
        return textBox
    end

    -- Slider with wide touch target, scroll-lock during drag, and no notification spam
    local function createSlider(labelText, minVal, maxVal, configKey, onChange, onCommit)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, buttonHeight + 14)
        card.BackgroundColor3 = THEME.Card
        card.LayoutOrder = nextOrder()
        card.Parent = scrollFrame

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 12)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = THEME.Border
        stroke.Parent = card

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 20)
        label.Position = UDim2.new(0, 14, 0, 8)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = THEME.Text
        label.Font = Enum.Font.GothamBold
        label.TextSize = fontSize
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = card

        local initialVal = math.clamp(tonumber(Config[configKey]) or minVal, minVal, maxVal)
        Config[configKey] = initialVal

        local valueBox = Instance.new("TextBox")
        valueBox.Size = UDim2.new(0, 60, 0, 24)
        valueBox.Position = UDim2.new(1, -74, 0, 6)
        valueBox.BackgroundColor3 = THEME.InputBg
        valueBox.Text = tostring(initialVal)
        valueBox.TextColor3 = THEME.Text
        valueBox.Font = Enum.Font.GothamBold
        valueBox.TextSize = fontSize
        valueBox.TextXAlignment = Enum.TextXAlignment.Center
        valueBox.ClearTextOnFocus = false
        valueBox.Parent = card

        local valueCorner = Instance.new("UICorner")
        valueCorner.CornerRadius = UDim.new(0, 8)
        valueCorner.Parent = valueBox

        -- Wider touch hit-area (TextButton prevents ScrollingFrame from stealing touch drag)
        local hitArea = Instance.new("TextButton")
        hitArea.Size = UDim2.new(1, -28, 0, 24)
        hitArea.Position = UDim2.new(0, 14, 1, -28)
        hitArea.BackgroundTransparency = 1
        hitArea.Text = ""
        hitArea.AutoButtonColor = false
        hitArea.Parent = card

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, 0, 0, 6)
        bar.Position = UDim2.new(0, 0, 0.5, -3)
        bar.BackgroundColor3 = THEME.CardHover
        bar.BorderSizePixel = 0
        bar.Parent = hitArea

        local barCorner = Instance.new("UICorner")
        barCorner.CornerRadius = UDim.new(1, 0)
        barCorner.Parent = bar

        local initialPct = (initialVal - minVal) / (maxVal - minVal)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(initialPct, 0, 1, 0)
        fill.BackgroundColor3 = THEME.Accent
        fill.BorderSizePixel = 0
        fill.Parent = bar

        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fill

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = UDim2.new(initialPct, -8, 0.5, -8)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = bar

        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(1, 0)
        knobCorner.Parent = knob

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

        return card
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
    end, ICONS.GetPosition)

    createButton("Teleport to Coordinates", function()
        Feature.teleportToCoordinates()
    end, ICONS.Teleport)

    createButton("Copy Coordinates", function()
        Feature.copyCoordinates()
    end, ICONS.CopyCoords)

    createButton("Copy Teleport Script", function()
        Feature.copyTeleportScript()
    end, ICONS.CopyScript)

    createButton("Clear", function()
        Feature.clearCoordinates()
        if coordTextBox then
            coordTextBox.Text = ""
        end
    end, ICONS.Clear)

    createSection("PLAYER")

    createSlider(
        "Walk Speed",
        16,
        200,
        "WalkSpeed",
        function(val)
            -- Update silently while dragging so notifications don't spam
            Feature.setWalkSpeed(val, true)
        end,
        function(val)
            -- Show single notification when drag finishes or value is typed
            Feature.setWalkSpeed(val, false)
        end
    )

    createSection("ACTIONS")

    createButton("Rejoin Server", function()
        Feature.rejoinServer()
    end, ICONS.Rejoin)

    local keybindBtn, keybindLabel
    keybindBtn, keybindLabel = createButton("Set Keybind: " .. getKeyName(Config.Keybind), function()
        if State.WaitingKey then
            return
        end
        State.WaitingKey = true

        keybindLabel.Text = "Press any key... (ESC cancel)"
        keybindBtn:SetAttribute("LockColor", true)
        keybindBtn.BackgroundColor3 = THEME.Warn

        local function finishKeybindCapture()
            State.WaitingKey = false
            keybindBtn:SetAttribute("LockColor", false)
            keybindBtn.BackgroundColor3 = THEME.Card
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
    end, ICONS.Keybind)

    createButton("Destroy UI", function()
        destroyHub()
    end, ICONS.Destroy)

    -- ============================================
    -- WINDOW DRAGGING (MULTI-TOUCH & VIEWPORT CLAMPED)
    -- ============================================
    local windowDragInput = nil
    local windowDragStart = nil
    local windowStartPos = nil

    header.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            windowDragInput = input
            windowDragStart = input.Position
            windowStartPos = mainFrame.Position
        end
    end)

    local function getGuiBounds()
        local abs = screenGui.AbsoluteSize
        if abs.X > 0 and abs.Y > 0 then
            return abs
        end
        return getViewportSize()
    end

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

            -- Keep header reachable on screen
            local clampedX = math.clamp(rawX, -absSize.X + 80, bounds.X - 80)
            local clampedY = math.clamp(rawY, 0, math.max(0, bounds.Y - 52))

            mainFrame.Position = UDim2.new(0, clampedX, 0, clampedY)
        end
    end))

    trackConnection("DragEnd", UserInputService.InputEnded:Connect(function(input)
        if windowDragInput and (input == windowDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            windowDragInput = nil
        end
    end))

    -- ============================================
    -- PARENT GUI
    -- ============================================
    parentGui(screenGui, LocalPlayer)
    State.G = screenGui

    -- ============================================
    -- MOBILE FLOATING SHOW/HIDE BUTTON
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
        local BUTTON_TRANSPARENCY = 0.10

        local mobileBtn = Instance.new("Frame")
        mobileBtn.Name = "MobileToggle"
        mobileBtn.Size = UDim2.new(0, 100, 0, 34)
        mobileBtn.Position = UDim2.new(0, -110, 0, 12)
        mobileBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        mobileBtn.BackgroundTransparency = 1
        mobileBtn.BorderSizePixel = 0
        mobileBtn.ZIndex = 50
        mobileBtn.Parent = screenGui

        local mobileCorner = Instance.new("UICorner")
        mobileCorner.CornerRadius = UDim.new(0, 16)
        mobileCorner.Parent = mobileBtn

        local mobileStroke = Instance.new("UIStroke")
        mobileStroke.Color = Color3.fromRGB(60, 60, 70)
        mobileStroke.Thickness = 1.5
        mobileStroke.Transparency = 1
        mobileStroke.Parent = mobileBtn

        mobileBtnIcon = Instance.new("ImageLabel")
        mobileBtnIcon.Size = UDim2.new(0, 20, 0, 20)
        mobileBtnIcon.Position = UDim2.new(0, 8, 0.5, -10)
        mobileBtnIcon.BackgroundTransparency = 1
        mobileBtnIcon.Image = ICONS.MobileHide
        mobileBtnIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
        mobileBtnIcon.ImageTransparency = 1
        mobileBtnIcon.ZIndex = 51
        mobileBtnIcon.Parent = mobileBtn

        mobileBtnText = Instance.new("TextLabel")
        mobileBtnText.Size = UDim2.new(1, -36, 1, 0)
        mobileBtnText.Position = UDim2.new(0, 32, 0, 0)
        mobileBtnText.BackgroundTransparency = 1
        mobileBtnText.Text = "Hide"
        mobileBtnText.TextColor3 = Color3.fromRGB(255, 255, 255)
        mobileBtnText.TextTransparency = 1
        mobileBtnText.Font = Enum.Font.GothamBold
        mobileBtnText.TextSize = 15
        mobileBtnText.TextXAlignment = Enum.TextXAlignment.Center
        mobileBtnText.TextYAlignment = Enum.TextYAlignment.Center
        mobileBtnText.ZIndex = 51
        mobileBtnText.Parent = mobileBtn

        local touchArea = Instance.new("TextButton")
        touchArea.Size = UDim2.new(1, 0, 1, 0)
        touchArea.BackgroundTransparency = 1
        touchArea.Text = ""
        touchArea.AutoButtonColor = false
        touchArea.ZIndex = 52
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
                    local clampedX = math.clamp(rawX, 6, math.max(6, bounds.X - 106))
                    local clampedY = math.clamp(rawY, 6, math.max(6, bounds.Y - 40))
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

                if not didDrag then
                    State.ToggleUI()
                    playSound(SOUNDS.Click, mainFrame.Visible and 0.5 or 0.4)

                    task.spawn(function()
                        if not mobileBtn.Parent then return end
                        TweenService:Create(mobileBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
                            Size = UDim2.new(0, 95, 0, 31),
                        }):Play()
                        task.wait(0.1)
                        if not mobileBtn.Parent then return end
                        TweenService:Create(mobileBtn, TweenInfo.new(0.15, Enum.EasingStyle.Back), {
                            Size = UDim2.new(0, 100, 0, 34),
                        }):Play()
                    end)
                end
            end
        end))

        State.Mb = mobileBtn

        task.delay(0.25, function()
            if not mobileBtn.Parent then return end
            TweenService:Create(mobileBtn, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 12, 0, 12),
                BackgroundTransparency = BUTTON_TRANSPARENCY,
            }):Play()
            TweenService:Create(mobileBtnText, TweenInfo.new(0.4), { TextTransparency = 0 }):Play()
            TweenService:Create(mobileBtnIcon, TweenInfo.new(0.4), { ImageTransparency = 0 }):Play()
            TweenService:Create(mobileStroke, TweenInfo.new(0.4), { Transparency = 0.3 }):Play()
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
    Feature.showNotification("SynceHub initialized successfully!", true)
end

return TabContent