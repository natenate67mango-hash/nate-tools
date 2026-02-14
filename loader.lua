-- Nate's Tools V2 - Enhanced Edition
-- Modern Sidebar UI with ALL features, resizable, and customizable keybinds
-- Place this in StarterGui as a LocalScript

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local mouse = player:GetMouse()

-- State Variables
local infiniteJumpEnabled = false
local flyEnabled = false
local noclipEnabled = false
local espEnabled = false
local reachEnabled = false
local antiRagdollEnabled = false
local speedBoostEnabled = false
local jumpBoostEnabled = false
local aimbotEnabled = false
local xrayEnabled = false
local fullBrightEnabled = false
local itemESPEnabled = false
local antiAFKEnabled = false
local antiDetectionEnabled = false

local flySpeed = 50
local speedMultiplier = 2
local jumpMultiplier = 2
local aimbotFOV = 200
local aimbotSmoothing = 50
local flying = false
local bodyVelocity
local bodyGyro
local originalWalkSpeed = humanoid.WalkSpeed
local originalJumpPower = humanoid.JumpPower or 50
local originalFOV = 70
local espConnections = {}
local itemESPConnections = {}
local noclipConnection
local antiRagdollConnection
local antiAFKConnection
local aimbotConnection
local reachValue = 5
local originalReachConnections = {}
local afkTimer = 0
local originalLightingSettings = {}
local xrayParts = {}
local currentPage = "Info"
local awaitingKeybind = nil

-- Keybind State
local keybinds = {
    infiniteJump = nil,
    fly = nil,
    noclip = nil,
    esp = nil,
    reach = nil,
    antiRagdoll = nil,
    speedBoost = nil,
    jumpBoost = nil,
    aimbot = nil,
    xray = nil,
    fullBright = nil,
    itemESP = nil,
    antiAFK = nil,
    antiDetection = nil
}

-- Create Main GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NatesToolsV2Enhanced"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 650, 0, 520)
mainFrame.Position = UDim2.new(0.5, -325, 0.5, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

local titleBottom = Instance.new("Frame")
titleBottom.Size = UDim2.new(1, 0, 0, 8)
titleBottom.Position = UDim2.new(0, 0, 1, -8)
titleBottom.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
titleBottom.BorderSizePixel = 0
titleBottom.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -80, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "⚡ NATE'S TOOLS V2 ENHANCED ⚡ | Ultimate Suite"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- Minimize Button
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 26, 0, 26)
minimizeButton.Position = UDim2.new(1, -58, 0, 6)
minimizeButton.BackgroundColor3 = Color3.fromRGB(255, 193, 7)
minimizeButton.BorderSizePixel = 0
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.Text = "—"
minimizeButton.TextColor3 = Color3.fromRGB(30, 35, 45)
minimizeButton.TextSize = 18
minimizeButton.Parent = titleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 4)
minCorner.Parent = minimizeButton

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 26, 0, 26)
closeButton.Position = UDim2.new(1, -28, 0, 6)
closeButton.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
closeButton.BorderSizePixel = 0
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "×"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 20
closeButton.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeButton

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 110, 1, -38)
sidebar.Position = UDim2.new(0, 0, 0, 38)
sidebar.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 0)
sidebarCorner.Parent = sidebar

-- Content Frame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -110, 1, -38)
contentFrame.Position = UDim2.new(0, 110, 0, 38)
contentFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = mainFrame

-- Scrolling Frame for Content
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "ScrollFrame"
scrollFrame.Size = UDim2.new(1, -20, 1, -20)
scrollFrame.Position = UDim2.new(0, 10, 0, 10)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 6
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(120, 40, 200)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.Parent = contentFrame

local scrollLayout = Instance.new("UIListLayout")
scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
scrollLayout.Padding = UDim.new(0, 12)
scrollLayout.Parent = scrollFrame

-- Resize Handle (bottom-right corner)
local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"
resizeHandle.Size = UDim2.new(0, 20, 0, 20)
resizeHandle.Position = UDim2.new(1, -20, 1, -20)
resizeHandle.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
resizeHandle.BorderSizePixel = 0
resizeHandle.Text = "⋰"
resizeHandle.TextColor3 = Color3.fromRGB(255, 255, 255)
resizeHandle.TextSize = 14
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.Parent = mainFrame

local resizeCorner = Instance.new("UICorner")
resizeCorner.CornerRadius = UDim.new(0, 4)
resizeCorner.Parent = resizeHandle

-- Function to create sidebar button
local function createSidebarButton(icon, text, order)
    local button = Instance.new("TextButton")
    button.Name = text .. "Button"
    button.Size = UDim2.new(1, 0, 0, 50)
    button.Position = UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamMedium
    button.Text = ""
    button.TextColor3 = Color3.fromRGB(180, 190, 200)
    button.TextSize = 11
    button.LayoutOrder = order
    button.AutoButtonColor = false
    button.Parent = sidebar
    
    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.new(1, 0, 0, 20)
    iconLabel.Position = UDim2.new(0, 0, 0, 8)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.Text = icon
    iconLabel.TextColor3 = Color3.fromRGB(180, 190, 200)
    iconLabel.TextSize = 18
    iconLabel.Parent = button
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 0, 16)
    textLabel.Position = UDim2.new(0, 0, 1, -20)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Enum.Font.Gotham
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(180, 190, 200)
    textLabel.TextSize = 10
    textLabel.Parent = button
    
    -- Hover effect
    button.MouseEnter:Connect(function()
        if currentPage ~= text then
            button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        end
    end)
    
    button.MouseLeave:Connect(function()
        if currentPage ~= text then
            button.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        end
    end)
    
    return button, iconLabel, textLabel
end

-- Create Sidebar Buttons
local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Padding = UDim.new(0, 2)
sidebarLayout.Parent = sidebar

local infoBtn = createSidebarButton("ℹ️", "Info", 1)
local movementBtn = createSidebarButton("🚀", "Movement", 2)
local combatBtn = createSidebarButton("⚔️", "Combat", 3)
local visualBtn = createSidebarButton("👁️", "Visual", 4)
local utilityBtn = createSidebarButton("🛠️", "Utility", 5)
local settingsBtn = createSidebarButton("⚙️", "Settings", 6)

-- Function to create section header
local function createSectionHeader(text, parent)
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundTransparency = 1
    header.Parent = parent
    
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 5, 0, 8)
    icon.BackgroundTransparency = 1
    icon.Font = Enum.Font.GothamBold
    icon.Text = "🌊"
    icon.TextColor3 = Color3.fromRGB(120, 40, 200)
    icon.TextSize = 16
    icon.Parent = header
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -35, 0, 24)
    label.Position = UDim2.new(0, 35, 0, 8)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = Color3.fromRGB(120, 40, 200)
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = header
    
    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -10, 0, 2)
    divider.Position = UDim2.new(0, 5, 1, -6)
    divider.BackgroundColor3 = Color3.fromRGB(50, 60, 70)
    divider.BorderSizePixel = 0
    divider.Parent = header
    
    return header
end

-- Function to create toggle button with keybind
local function createToggleButton(name, text, keybindName, parent, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, 0, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamMedium
    button.Text = ""
    button.TextColor3 = Color3.fromRGB(200, 200, 200)
    button.TextSize = 11
    button.AutoButtonColor = false
    button.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    
    local statusIndicator = Instance.new("Frame")
    statusIndicator.Name = "StatusIndicator"
    statusIndicator.Size = UDim2.new(0, 10, 0, 10)
    statusIndicator.Position = UDim2.new(0, 12, 0.5, -5)
    statusIndicator.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
    statusIndicator.BorderSizePixel = 0
    statusIndicator.Parent = button
    
    local indicatorCorner = Instance.new("UICorner")
    indicatorCorner.CornerRadius = UDim.new(1, 0)
    indicatorCorner.Parent = statusIndicator
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -80, 1, -14)
    label.Position = UDim2.new(0, 30, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = button
    
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(0, 50, 0, 20)
    statusLabel.Position = UDim2.new(1, -58, 0, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.Text = "OFF"
    statusLabel.TextColor3 = Color3.fromRGB(220, 53, 69)
    statusLabel.TextSize = 11
    statusLabel.TextXAlignment = Enum.TextXAlignment.Right
    statusLabel.Parent = button
    
    -- Keybind Button
    local keybindBtn = Instance.new("TextButton")
    keybindBtn.Name = "KeybindBtn"
    keybindBtn.Size = UDim2.new(0, 80, 0, 14)
    keybindBtn.Position = UDim2.new(0, 5, 1, -16)
    keybindBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 70)
    keybindBtn.BorderSizePixel = 0
    keybindBtn.Font = Enum.Font.Gotham
    keybindBtn.Text = "No Keybind"
    keybindBtn.TextColor3 = Color3.fromRGB(150, 160, 170)
    keybindBtn.TextSize = 8
    keybindBtn.Parent = button
    
    local keybindCorner = Instance.new("UICorner")
    keybindCorner.CornerRadius = UDim.new(0, 3)
    keybindCorner.Parent = keybindBtn
    
    keybindBtn.MouseButton1Click:Connect(function()
        awaitingKeybind = keybindName
        keybindBtn.Text = "Press Key..."
        keybindBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        keybindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
    
    button.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    
    return button, statusIndicator, statusLabel, keybindBtn
end

-- Function to create input box
local function createInputBox(name, placeholder, defaultValue, parent)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 56)
    container.BackgroundTransparency = 1
    container.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamMedium
    label.Text = placeholder
    label.TextColor3 = Color3.fromRGB(180, 190, 200)
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    
    local box = Instance.new("TextBox")
    box.Name = name
    box.Size = UDim2.new(1, 0, 0, 32)
    box.Position = UDim2.new(0, 0, 0, 24)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamMedium
    box.PlaceholderText = placeholder
    box.Text = defaultValue
    box.TextColor3 = Color3.fromRGB(200, 200, 200)
    box.TextSize = 11
    box.Parent = container
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = box
    
    return container, box
end

-- Info Page
local infoPage = Instance.new("Frame")
infoPage.Name = "InfoPage"
infoPage.Size = UDim2.new(1, 0, 0, 600)
infoPage.BackgroundTransparency = 1
infoPage.Visible = true
infoPage.Parent = scrollFrame

createSectionHeader("WELCOME TO NATE'S TOOLS V2", infoPage)

local welcomeText = Instance.new("TextLabel")
welcomeText.Size = UDim2.new(1, -20, 0, 80)
welcomeText.Position = UDim2.new(0, 10, 0, 50)
welcomeText.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
welcomeText.BorderSizePixel = 0
welcomeText.Font = Enum.Font.Gotham
welcomeText.Text = "Enhanced with modern sidebar design, all features restored, resizable window, and customizable keybinds for every feature!\n\nClick any keybind button to set a custom key."
welcomeText.TextColor3 = Color3.fromRGB(180, 190, 200)
welcomeText.TextSize = 11
welcomeText.TextWrapped = true
welcomeText.TextYAlignment = Enum.TextYAlignment.Top
welcomeText.Parent = infoPage

local welcomeCorner = Instance.new("UICorner")
welcomeCorner.CornerRadius = UDim.new(0, 6)
welcomeCorner.Parent = welcomeText

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 10)
padding.PaddingRight = UDim.new(0, 10)
padding.Parent = welcomeText

-- Feature Categories
local categories = {
    {name = "Movement Features", count = "6", color = Color3.fromRGB(52, 211, 153)},
    {name = "Combat Features", count = "3", color = Color3.fromRGB(239, 68, 68)},
    {name = "Visual Features", count = "4", color = Color3.fromRGB(251, 191, 36)},
    {name = "Utility Features", count = "3", color = Color3.fromRGB(59, 130, 246)},
}

local yPos = 145
for _, cat in ipairs(categories) do
    local catFrame = Instance.new("Frame")
    catFrame.Size = UDim2.new(1, -20, 0, 35)
    catFrame.Position = UDim2.new(0, 10, 0, yPos)
    catFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    catFrame.BorderSizePixel = 0
    catFrame.Parent = infoPage
    
    local catCorner = Instance.new("UICorner")
    catCorner.CornerRadius = UDim.new(0, 6)
    catCorner.Parent = catFrame
    
    local catLabel = Instance.new("TextLabel")
    catLabel.Size = UDim2.new(1, -50, 1, 0)
    catLabel.Position = UDim2.new(0, 12, 0, 0)
    catLabel.BackgroundTransparency = 1
    catLabel.Font = Enum.Font.GothamMedium
    catLabel.Text = cat.name
    catLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    catLabel.TextSize = 11
    catLabel.TextXAlignment = Enum.TextXAlignment.Left
    catLabel.Parent = catFrame
    
    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.new(0, 40, 1, 0)
    countLabel.Position = UDim2.new(1, -48, 0, 0)
    countLabel.BackgroundTransparency = 1
    countLabel.Font = Enum.Font.GothamBold
    countLabel.Text = cat.count
    countLabel.TextColor3 = cat.color
    countLabel.TextSize = 14
    countLabel.TextXAlignment = Enum.TextXAlignment.Right
    countLabel.Parent = catFrame
    
    yPos = yPos + 43
end

-- Movement Page
local movementPage = Instance.new("Frame")
movementPage.Name = "MovementPage"
movementPage.Size = UDim2.new(1, 0, 0, 1000)
movementPage.BackgroundTransparency = 1
movementPage.Visible = false
movementPage.Parent = scrollFrame

local movementLayout = Instance.new("UIListLayout")
movementLayout.SortOrder = Enum.SortOrder.LayoutOrder
movementLayout.Padding = UDim.new(0, 12)
movementLayout.Parent = movementPage

createSectionHeader("Movement Features", movementPage).LayoutOrder = 1

local jumpBtn, jumpInd, jumpStatus, jumpKeybind = createToggleButton("JumpToggle", "Infinite Jump", "infiniteJump", movementPage, function() toggleInfiniteJump() end)
jumpBtn.LayoutOrder = 2

local flyBtn, flyInd, flyStatus, flyKeybind = createToggleButton("FlyToggle", "Fly Mode", "fly", movementPage, function() toggleFly() end)
flyBtn.LayoutOrder = 3

local flySpeedContainer, flySpeedBox = createInputBox("FlySpeed", "Fly Speed (default: 50)", "50", movementPage)
flySpeedContainer.LayoutOrder = 4

local noclipBtn, noclipInd, noclipStatus, noclipKeybind = createToggleButton("NoclipToggle", "Noclip", "noclip", movementPage, function() toggleNoclip() end)
noclipBtn.LayoutOrder = 5

local speedBtn, speedInd, speedStatus, speedKeybind = createToggleButton("SpeedToggle", "Speed Boost", "speedBoost", movementPage, function() toggleSpeedBoost() end)
speedBtn.LayoutOrder = 6

local speedMultContainer, speedMultBox = createInputBox("SpeedMult", "Speed Multiplier (default: 2)", "2", movementPage)
speedMultContainer.LayoutOrder = 7

local jumpBoostBtn, jumpBoostInd, jumpBoostStatus, jumpBoostKeybind = createToggleButton("JumpBoostToggle", "Jump Boost", "jumpBoost", movementPage, function() toggleJumpBoost() end)
jumpBoostBtn.LayoutOrder = 8

local jumpMultContainer, jumpMultBox = createInputBox("JumpMult", "Jump Multiplier (default: 2)", "2", movementPage)
jumpMultContainer.LayoutOrder = 9

-- Combat Page
local combatPage = Instance.new("Frame")
combatPage.Name = "CombatPage"
combatPage.Size = UDim2.new(1, 0, 0, 800)
combatPage.BackgroundTransparency = 1
combatPage.Visible = false
combatPage.Parent = scrollFrame

local combatLayout = Instance.new("UIListLayout")
combatLayout.SortOrder = Enum.SortOrder.LayoutOrder
combatLayout.Padding = UDim.new(0, 12)
combatLayout.Parent = combatPage

createSectionHeader("Combat Features", combatPage).LayoutOrder = 1

local aimbotBtn, aimbotInd, aimbotStatus, aimbotKeybind = createToggleButton("AimbotToggle", "Aimbot", "aimbot", combatPage, function() toggleAimbot() end)
aimbotBtn.LayoutOrder = 2

local aimbotFOVContainer, aimbotFOVBox = createInputBox("AimbotFOV", "Aimbot FOV (default: 200)", "200", combatPage)
aimbotFOVContainer.LayoutOrder = 3

local aimbotSmoothContainer, aimbotSmoothBox = createInputBox("AimbotSmooth", "Smoothing 0-100% (default: 50)", "50", combatPage)
aimbotSmoothContainer.LayoutOrder = 4

local reachBtn, reachInd, reachStatus, reachKeybind = createToggleButton("ReachToggle", "Reach Extender", "reach", combatPage, function() toggleReach() end)
reachBtn.LayoutOrder = 5

local reachValueContainer, reachValueBox = createInputBox("ReachValue", "Reach Distance in Studs (default: 5)", "5", combatPage)
reachValueContainer.LayoutOrder = 6

local antiRagdollBtn, antiRagdollInd, antiRagdollStatus, antiRagdollKeybind = createToggleButton("AntiRagdollToggle", "Anti Ragdoll", "antiRagdoll", combatPage, function() toggleAntiRagdoll() end)
antiRagdollBtn.LayoutOrder = 7

-- Visual Page
local visualPage = Instance.new("Frame")
visualPage.Name = "VisualPage"
visualPage.Size = UDim2.new(1, 0, 0, 600)
visualPage.BackgroundTransparency = 1
visualPage.Visible = false
visualPage.Parent = scrollFrame

local visualLayout = Instance.new("UIListLayout")
visualLayout.SortOrder = Enum.SortOrder.LayoutOrder
visualLayout.Padding = UDim.new(0, 12)
visualLayout.Parent = visualPage

createSectionHeader("Visual Features", visualPage).LayoutOrder = 1

local espBtn, espInd, espStatus, espKeybind = createToggleButton("ESPToggle", "Player ESP", "esp", visualPage, function() toggleESP() end)
espBtn.LayoutOrder = 2

local itemESPBtn, itemESPInd, itemESPStatus, itemESPKeybind = createToggleButton("ItemESPToggle", "Item ESP", "itemESP", visualPage, function() toggleItemESP() end)
itemESPBtn.LayoutOrder = 3

local xrayBtn, xrayInd, xrayStatus, xrayKeybind = createToggleButton("XRayToggle", "X-Ray Vision", "xray", visualPage, function() toggleXRay() end)
xrayBtn.LayoutOrder = 4

local fullBrightBtn, fullBrightInd, fullBrightStatus, fullBrightKeybind = createToggleButton("FullBrightToggle", "Full Bright", "fullBright", visualPage, function() toggleFullBright() end)
fullBrightBtn.LayoutOrder = 5

-- Utility Page
local utilityPage = Instance.new("Frame")
utilityPage.Name = "UtilityPage"
utilityPage.Size = UDim2.new(1, 0, 0, 600)
utilityPage.BackgroundTransparency = 1
utilityPage.Visible = false
utilityPage.Parent = scrollFrame

local utilityLayout = Instance.new("UIListLayout")
utilityLayout.SortOrder = Enum.SortOrder.LayoutOrder
utilityLayout.Padding = UDim.new(0, 12)
utilityLayout.Parent = utilityPage

createSectionHeader("Utility Features", utilityPage).LayoutOrder = 1

local antiAFKBtn, antiAFKInd, antiAFKStatus, antiAFKKeybind = createToggleButton("AntiAFKToggle", "Anti-AFK", "antiAFK", utilityPage, function() toggleAntiAFK() end)
antiAFKBtn.LayoutOrder = 2

local afkTimerFrame = Instance.new("Frame")
afkTimerFrame.Size = UDim2.new(1, 0, 0, 56)
afkTimerFrame.BackgroundTransparency = 1
afkTimerFrame.LayoutOrder = 3
afkTimerFrame.Parent = utilityPage

local afkTimerLabel = Instance.new("TextLabel")
afkTimerLabel.Size = UDim2.new(1, 0, 0, 20)
afkTimerLabel.Position = UDim2.new(0, 5, 0, 0)
afkTimerLabel.BackgroundTransparency = 1
afkTimerLabel.Font = Enum.Font.GothamMedium
afkTimerLabel.Text = "Next Anti-AFK Action"
afkTimerLabel.TextColor3 = Color3.fromRGB(180, 190, 200)
afkTimerLabel.TextSize = 10
afkTimerLabel.TextXAlignment = Enum.TextXAlignment.Left
afkTimerLabel.Parent = afkTimerFrame

local afkTimerDisplay = Instance.new("TextLabel")
afkTimerDisplay.Name = "TimerDisplay"
afkTimerDisplay.Size = UDim2.new(1, 0, 0, 32)
afkTimerDisplay.Position = UDim2.new(0, 0, 0, 24)
afkTimerDisplay.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
afkTimerDisplay.BorderSizePixel = 0
afkTimerDisplay.Font = Enum.Font.GothamBold
afkTimerDisplay.Text = "Next: --:--"
afkTimerDisplay.TextColor3 = Color3.fromRGB(150, 100, 255)
afkTimerDisplay.TextSize = 12
afkTimerDisplay.Parent = afkTimerFrame

local timerCorner = Instance.new("UICorner")
timerCorner.CornerRadius = UDim.new(0, 6)
timerCorner.Parent = afkTimerDisplay

local antiDetectBtn, antiDetectInd, antiDetectStatus, antiDetectKeybind = createToggleButton("AntiDetectToggle", "Anti-Detection", "antiDetection", utilityPage, function() toggleAntiDetection() end)
antiDetectBtn.LayoutOrder = 4

local serverHopBtn = Instance.new("TextButton")
serverHopBtn.Size = UDim2.new(1, 0, 0, 42)
serverHopBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
serverHopBtn.BorderSizePixel = 0
serverHopBtn.Font = Enum.Font.GothamBold
serverHopBtn.Text = "🌐 Server Hop (Find Best Server)"
serverHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
serverHopBtn.TextSize = 12
serverHopBtn.LayoutOrder = 5
serverHopBtn.Parent = utilityPage

local hopCorner = Instance.new("UICorner")
hopCorner.CornerRadius = UDim.new(0, 6)
hopCorner.Parent = serverHopBtn

-- Settings Page
local settingsPage = Instance.new("Frame")
settingsPage.Name = "SettingsPage"
settingsPage.Size = UDim2.new(1, 0, 0, 500)
settingsPage.BackgroundTransparency = 1
settingsPage.Visible = false
settingsPage.Parent = scrollFrame

local settingsLayout = Instance.new("UIListLayout")
settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
settingsLayout.Padding = UDim.new(0, 12)
settingsLayout.Parent = settingsPage

createSectionHeader("General Settings", settingsPage).LayoutOrder = 1

local walkSpeedContainer, walkSpeedBox = createInputBox("WalkSpeed", "Walk Speed (default: 16)", tostring(originalWalkSpeed), settingsPage)
walkSpeedContainer.LayoutOrder = 2

local jumpPowerContainer, jumpPowerBox = createInputBox("JumpPower", "Jump Power (default: 50)", tostring(originalJumpPower), settingsPage)
jumpPowerContainer.LayoutOrder = 3

local fovContainer, fovBox = createInputBox("FOV", "Field of View (default: 70)", "70", settingsPage)
fovContainer.LayoutOrder = 4

local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(1, 0, 0, 42)
resetBtn.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
resetBtn.BorderSizePixel = 0
resetBtn.Font = Enum.Font.GothamBold
resetBtn.Text = "🔄 RESET ALL SETTINGS"
resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetBtn.TextSize = 12
resetBtn.LayoutOrder = 5
resetBtn.Parent = settingsPage

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 6)
resetCorner.Parent = resetBtn

-- Update canvas sizes for each page
local function updateCanvasSizes()
    -- Calculate proper heights based on content
    task.wait(0.1) -- Wait for layout to calculate
    
    if movementPage:FindFirstChild("UIListLayout") then
        movementPage.Size = UDim2.new(1, 0, 0, movementPage.UIListLayout.AbsoluteContentSize.Y + 20)
    end
    
    if combatPage:FindFirstChild("UIListLayout") then
        combatPage.Size = UDim2.new(1, 0, 0, combatPage.UIListLayout.AbsoluteContentSize.Y + 20)
    end
    
    if visualPage:FindFirstChild("UIListLayout") then
        visualPage.Size = UDim2.new(1, 0, 0, visualPage.UIListLayout.AbsoluteContentSize.Y + 20)
    end
    
    if utilityPage:FindFirstChild("UIListLayout") then
        utilityPage.Size = UDim2.new(1, 0, 0, utilityPage.UIListLayout.AbsoluteContentSize.Y + 20)
    end
    
    if settingsPage:FindFirstChild("UIListLayout") then
        settingsPage.Size = UDim2.new(1, 0, 0, settingsPage.UIListLayout.AbsoluteContentSize.Y + 20)
    end
    
    -- Update main scrollframe canvas
    local currentVisiblePage = nil
    if infoPage.Visible then currentVisiblePage = infoPage
    elseif movementPage.Visible then currentVisiblePage = movementPage
    elseif combatPage.Visible then currentVisiblePage = combatPage
    elseif visualPage.Visible then currentVisiblePage = visualPage
    elseif utilityPage.Visible then currentVisiblePage = utilityPage
    elseif settingsPage.Visible then currentVisiblePage = settingsPage
    end
    
    if currentVisiblePage then
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, currentVisiblePage.AbsoluteSize.Y)
    end
end

-- Connect layout updates
if movementPage:FindFirstChild("UIListLayout") then
    movementPage.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSizes)
end
if combatPage:FindFirstChild("UIListLayout") then
    combatPage.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSizes)
end
if visualPage:FindFirstChild("UIListLayout") then
    visualPage.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSizes)
end
if utilityPage:FindFirstChild("UIListLayout") then
    utilityPage.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSizes)
end
if settingsPage:FindFirstChild("UIListLayout") then
    settingsPage.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvasSizes)
end

updateCanvasSizes()

-- Page switching function
local function switchPage(pageName)
    currentPage = pageName
    
    -- Hide all pages
    infoPage.Visible = false
    movementPage.Visible = false
    combatPage.Visible = false
    visualPage.Visible = false
    utilityPage.Visible = false
    settingsPage.Visible = false
    
    -- Reset all button colors
    for _, button in pairs(sidebar:GetChildren()) do
        if button:IsA("TextButton") then
            button.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
            for _, child in pairs(button:GetChildren()) do
                if child:IsA("TextLabel") then
                    child.TextColor3 = Color3.fromRGB(180, 190, 200)
                end
            end
        end
    end
    
    -- Also check in sidebar scroll if it exists
    local sidebarScroll = sidebar:FindFirstChild("SidebarScroll")
    if sidebarScroll then
        for _, button in pairs(sidebarScroll:GetChildren()) do
            if button:IsA("TextButton") then
                button.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
                for _, child in pairs(button:GetChildren()) do
                    if child:IsA("TextLabel") then
                        child.TextColor3 = Color3.fromRGB(180, 190, 200)
                    end
                end
            end
        end
    end
    
    -- Show selected page and highlight button
    if pageName == "Info" then
        infoPage.Visible = true
        infoBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(infoBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    elseif pageName == "Movement" then
        movementPage.Visible = true
        movementBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(movementBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    elseif pageName == "Combat" then
        combatPage.Visible = true
        combatBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(combatBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    elseif pageName == "Visual" then
        visualPage.Visible = true
        visualBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(visualBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    elseif pageName == "Utility" then
        utilityPage.Visible = true
        utilityBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(utilityBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    elseif pageName == "Settings" then
        settingsPage.Visible = true
        settingsBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 200)
        for _, child in pairs(settingsBtn:GetChildren()) do
            if child:IsA("TextLabel") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end
    
    -- Update canvas size for new page
    updateCanvasSizes()
end

-- Connect sidebar buttons
infoBtn.MouseButton1Click:Connect(function() switchPage("Info") end)
movementBtn.MouseButton1Click:Connect(function() switchPage("Movement") end)
combatBtn.MouseButton1Click:Connect(function() switchPage("Combat") end)
visualBtn.MouseButton1Click:Connect(function() switchPage("Visual") end)
utilityBtn.MouseButton1Click:Connect(function() switchPage("Utility") end)
settingsBtn.MouseButton1Click:Connect(function() switchPage("Settings") end)

-- Initialize first page
switchPage("Info")

-- Dragging
local dragging = false
local dragInput, dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Resizing
local resizing = false
local resizeStart
local resizeStartSize
local minWidth = 400
local minHeight = 300
local maxWidth = 1000
local maxHeight = 800

resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = true
        resizeStart = input.Position
        resizeStartSize = mainFrame.Size
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                resizing = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - resizeStart
        local newWidth = math.clamp(resizeStartSize.X.Offset + delta.X, minWidth, maxWidth)
        local newHeight = math.clamp(resizeStartSize.Y.Offset + delta.Y, minHeight, maxHeight)
        mainFrame.Size = UDim2.new(0, newWidth, 0, newHeight)
        
        -- Update sidebar to be scrollable if too small
        if newHeight < 400 then
            if not sidebar:FindFirstChild("SidebarScroll") then
                -- Convert sidebar to scrolling frame
                local sidebarScroll = Instance.new("ScrollingFrame")
                sidebarScroll.Name = "SidebarScroll"
                sidebarScroll.Size = UDim2.new(1, 0, 1, 0)
                sidebarScroll.BackgroundTransparency = 1
                sidebarScroll.BorderSizePixel = 0
                sidebarScroll.ScrollBarThickness = 4
                sidebarScroll.ScrollBarImageColor3 = Color3.fromRGB(120, 40, 200)
                sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, sidebarLayout.AbsoluteContentSize.Y)
                sidebarScroll.Parent = sidebar
                
                -- Move all sidebar buttons to scroll frame
                for _, child in pairs(sidebar:GetChildren()) do
                    if child:IsA("TextButton") then
                        child.Parent = sidebarScroll
                    end
                end
                
                sidebarLayout.Parent = sidebarScroll
                
                -- Update canvas size when content changes
                sidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, sidebarLayout.AbsoluteContentSize.Y + 10)
                end)
            end
        else
            -- Remove scrolling if size is big enough
            local sidebarScroll = sidebar:FindFirstChild("SidebarScroll")
            if sidebarScroll then
                for _, child in pairs(sidebarScroll:GetChildren()) do
                    if child:IsA("TextButton") then
                        child.Parent = sidebar
                    end
                end
                sidebarLayout.Parent = sidebar
                sidebarScroll:Destroy()
            end
        end
    end
end)

-- Helper function to update toggle button state
local function updateToggleButton(button, enabled)
    local indicator = button:FindFirstChild("StatusIndicator")
    local statusLabel = button:FindFirstChild("StatusLabel")
    
    if enabled then
        indicator.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
        statusLabel.Text = "ON"
        statusLabel.TextColor3 = Color3.fromRGB(52, 211, 153)
        button.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    else
        indicator.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
        statusLabel.Text = "OFF"
        statusLabel.TextColor3 = Color3.fromRGB(220, 53, 69)
        button.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    end
end

-- TOGGLE FUNCTIONS

function toggleInfiniteJump()
    infiniteJumpEnabled = not infiniteJumpEnabled
    updateToggleButton(jumpBtn, infiniteJumpEnabled)
end

function toggleFly()
    flyEnabled = not flyEnabled
    updateToggleButton(flyBtn, flyEnabled)
    
    if flyEnabled then
        flying = true
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bodyVelocity.Parent = rootPart
        
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bodyGyro.P = 9e4
        bodyGyro.Parent = rootPart
        
        RunService.Heartbeat:Connect(function()
            if not flying or not flyEnabled then return end
            
            local camera = workspace.CurrentCamera
            local moveDirection = Vector3.new(0, 0, 0)
            
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDirection = moveDirection + camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDirection = moveDirection - camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDirection = moveDirection - camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDirection = moveDirection + camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDirection = moveDirection + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveDirection = moveDirection - Vector3.new(0, 1, 0)
            end
            
            if moveDirection.Magnitude > 0 then
                moveDirection = moveDirection.Unit
            end
            
            if bodyVelocity then
                bodyVelocity.Velocity = moveDirection * flySpeed
            end
            if bodyGyro then
                bodyGyro.CFrame = camera.CFrame
            end
        end)
    else
        flying = false
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end

function toggleNoclip()
    noclipEnabled = not noclipEnabled
    updateToggleButton(noclipBtn, noclipEnabled)
    
    if noclipEnabled then
        noclipConnection = RunService.Stepped:Connect(function()
            if noclipEnabled and character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConnection then
            noclipConnection:Disconnect()
        end
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end

function toggleSpeedBoost()
    speedBoostEnabled = not speedBoostEnabled
    updateToggleButton(speedBtn, speedBoostEnabled)
    
    if speedBoostEnabled then
        humanoid.WalkSpeed = originalWalkSpeed * speedMultiplier
    else
        humanoid.WalkSpeed = originalWalkSpeed
    end
end

function toggleJumpBoost()
    jumpBoostEnabled = not jumpBoostEnabled
    updateToggleButton(jumpBoostBtn, jumpBoostEnabled)
    
    if jumpBoostEnabled then
        if humanoid.UseJumpPower then
            humanoid.JumpPower = originalJumpPower * jumpMultiplier
        else
            humanoid.JumpHeight = 7.2 * jumpMultiplier
        end
    else
        if humanoid.UseJumpPower then
            humanoid.JumpPower = originalJumpPower
        else
            humanoid.JumpHeight = 7.2
        end
    end
end

function toggleAimbot()
    aimbotEnabled = not aimbotEnabled
    updateToggleButton(aimbotBtn, aimbotEnabled)
    
    if aimbotEnabled then
        aimbotConnection = RunService.RenderStepped:Connect(function()
            if not aimbotEnabled then return end
            
            local closestPlayer = nil
            local shortestDistance = aimbotFOV
            local camera = workspace.CurrentCamera
            
            for _, targetPlayer in pairs(Players:GetPlayers()) do
                if targetPlayer ~= player and targetPlayer.Character then
                    local targetHead = targetPlayer.Character:FindFirstChild("Head")
                    if targetHead then
                        local targetHumanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
                        if targetHumanoid and targetHumanoid.Health > 0 then
                            local screenPos, onScreen = camera:WorldToScreenPoint(targetHead.Position)
                            if onScreen then
                                local mousePos = UserInputService:GetMouseLocation()
                                local distance = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                                if distance < shortestDistance then
                                    shortestDistance = distance
                                    closestPlayer = targetPlayer
                                end
                            end
                        end
                    end
                end
            end
            
            if closestPlayer and closestPlayer.Character then
                local targetHead = closestPlayer.Character:FindFirstChild("Head")
                if targetHead then
                    local smoothFactor = 1 - (aimbotSmoothing / 100)
                    smoothFactor = math.clamp(smoothFactor, 0.01, 1)
                    local currentCFrame = camera.CFrame
                    local targetCFrame = CFrame.new(camera.CFrame.Position, targetHead.Position)
                    camera.CFrame = currentCFrame:Lerp(targetCFrame, smoothFactor)
                end
            end
        end)
    else
        if aimbotConnection then
            aimbotConnection:Disconnect()
        end
    end
end

function toggleReach()
    reachEnabled = not reachEnabled
    updateToggleButton(reachBtn, reachEnabled)
    
    if reachEnabled then
        for _, tool in pairs(player.Backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local handle = tool:FindFirstChild("Handle")
                if handle then
                    local originalSize = handle.Size
                    table.insert(originalReachConnections, {tool = tool, size = originalSize})
                    handle.Size = Vector3.new(originalSize.X, originalSize.Y, reachValue)
                    handle.Transparency = 0.8
                end
            end
        end
        
        if character then
            for _, tool in pairs(character:GetChildren()) do
                if tool:IsA("Tool") then
                    local handle = tool:FindFirstChild("Handle")
                    if handle then
                        local originalSize = handle.Size
                        table.insert(originalReachConnections, {tool = tool, size = originalSize})
                        handle.Size = Vector3.new(originalSize.X, originalSize.Y, reachValue)
                        handle.Transparency = 0.8
                    end
                end
            end
        end
    else
        for _, data in pairs(originalReachConnections) do
            local tool = data.tool
            local handle = tool:FindFirstChild("Handle")
            if handle then
                handle.Size = data.size
                handle.Transparency = 0
            end
        end
        originalReachConnections = {}
    end
end

function toggleAntiRagdoll()
    antiRagdollEnabled = not antiRagdollEnabled
    updateToggleButton(antiRagdollBtn, antiRagdollEnabled)
    
    if antiRagdollEnabled then
        antiRagdollConnection = RunService.Heartbeat:Connect(function()
            if not antiRagdollEnabled or not character then return end
            
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            
            if humanoidRootPart and humanoid then
                if humanoid:GetState() == Enum.HumanoidStateType.Physics then
                    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if humanoid:GetState() == Enum.HumanoidStateType.Ragdoll then
                    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part ~= humanoidRootPart then
                        for _, child in pairs(part:GetChildren()) do
                            if child:IsA("BodyVelocity") or child:IsA("BodyPosition") or 
                               child:IsA("BodyGyro") or child:IsA("BodyAngularVelocity") then
                                child:Destroy()
                            end
                        end
                    end
                end
            end
        end)
    else
        if antiRagdollConnection then
            antiRagdollConnection:Disconnect()
        end
    end
end

local function createESP(targetPlayer)
    if targetPlayer == player then return end
    
    local function addESP(char)
        if not char then return end
        
        local humanoidRootPart = char:WaitForChild("HumanoidRootPart", 5)
        if not humanoidRootPart then return end
        
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESP_" .. targetPlayer.Name
        billboard.Adornee = humanoidRootPart
        billboard.Size = UDim2.new(0, 100, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = humanoidRootPart
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.Text = targetPlayer.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextSize = 14
        nameLabel.TextStrokeTransparency = 0
        nameLabel.Parent = billboard
        
        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Font = Enum.Font.Gotham
        distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
        distanceLabel.TextSize = 12
        distanceLabel.TextStrokeTransparency = 0
        distanceLabel.Parent = billboard
        
        local connection = RunService.RenderStepped:Connect(function()
            if not espEnabled or not humanoidRootPart or not rootPart then
                billboard:Destroy()
                connection:Disconnect()
                return
            end
            
            local distance = (humanoidRootPart.Position - rootPart.Position).Magnitude
            distanceLabel.Text = math.floor(distance) .. " studs"
        end)
        
        table.insert(espConnections, connection)
    end
    
    if targetPlayer.Character then
        addESP(targetPlayer.Character)
    end
    
    local charAddedConnection = targetPlayer.CharacterAdded:Connect(function(char)
        if espEnabled then
            addESP(char)
        end
    end)
    table.insert(espConnections, charAddedConnection)
end

local function removeAllESP()
    for _, connection in pairs(espConnections) do
        if typeof(connection) == "RBXScriptConnection" then
            connection:Disconnect()
        end
    end
    espConnections = {}
    
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        if targetPlayer.Character then
            local humanoidRootPart = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                local esp = humanoidRootPart:FindFirstChild("ESP_" .. targetPlayer.Name)
                if esp then
                    esp:Destroy()
                end
            end
        end
    end
end

function toggleESP()
    espEnabled = not espEnabled
    updateToggleButton(espBtn, espEnabled)
    
    if espEnabled then
        for _, targetPlayer in pairs(Players:GetPlayers()) do
            createESP(targetPlayer)
        end
        
        local playerAddedConnection = Players.PlayerAdded:Connect(function(targetPlayer)
            if espEnabled then
                createESP(targetPlayer)
            end
        end)
        table.insert(espConnections, playerAddedConnection)
    else
        removeAllESP()
    end
end

local function createItemESP()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") or (obj:IsA("Model") and obj:FindFirstChildOfClass("Tool")) then
            local espPart = obj:IsA("Tool") and obj:FindFirstChild("Handle") or obj.PrimaryPart
            
            if espPart then
                local billboard = Instance.new("BillboardGui")
                billboard.Name = "ItemESP"
                billboard.Adornee = espPart
                billboard.Size = UDim2.new(0, 100, 0, 30)
                billboard.StudsOffset = Vector3.new(0, 2, 0)
                billboard.AlwaysOnTop = true
                billboard.Parent = espPart
                
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundTransparency = 1
                label.Font = Enum.Font.GothamBold
                label.Text = obj.Name
                label.TextColor3 = Color3.fromRGB(255, 165, 0)
                label.TextSize = 12
                label.TextStrokeTransparency = 0
                label.Parent = billboard
            end
        end
    end
end

local function removeItemESP()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BillboardGui") and obj.Name == "ItemESP" then
            obj:Destroy()
        end
    end
end

function toggleItemESP()
    itemESPEnabled = not itemESPEnabled
    updateToggleButton(itemESPBtn, itemESPEnabled)
    
    if itemESPEnabled then
        createItemESP()
    else
        removeItemESP()
    end
end

function toggleXRay()
    xrayEnabled = not xrayEnabled
    updateToggleButton(xrayBtn, xrayEnabled)
    
    if xrayEnabled then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(character) then
                if obj.Transparency < 1 then
                    table.insert(xrayParts, {part = obj, originalTrans = obj.Transparency})
                    obj.Transparency = 0.7
                end
            end
        end
    else
        for _, data in pairs(xrayParts) do
            if data.part then
                data.part.Transparency = data.originalTrans
            end
        end
        xrayParts = {}
    end
end

function toggleFullBright()
    fullBrightEnabled = not fullBrightEnabled
    updateToggleButton(fullBrightBtn, fullBrightEnabled)
    
    if fullBrightEnabled then
        originalLightingSettings = {
            Ambient = Lighting.Ambient,
            Brightness = Lighting.Brightness,
        }
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
    else
        if originalLightingSettings.Ambient then
            Lighting.Ambient = originalLightingSettings.Ambient
            Lighting.Brightness = originalLightingSettings.Brightness
        end
    end
end

function toggleAntiAFK()
    antiAFKEnabled = not antiAFKEnabled
    updateToggleButton(antiAFKBtn, antiAFKEnabled)
    
    if antiAFKEnabled then
        afkTimer = 0
        
        antiAFKConnection = RunService.Heartbeat:Connect(function(delta)
            if not antiAFKEnabled then return end
            
            afkTimer = afkTimer + delta
            local nextAction = 900 -- 15 minutes
            local timeRemaining = nextAction - afkTimer
            
            if timeRemaining > 0 then
                local minutes = math.floor(timeRemaining / 60)
                local seconds = math.floor(timeRemaining % 60)
                afkTimerDisplay.Text = string.format("Next: %02d:%02d", minutes, seconds)
            else
                -- Perform random anti-AFK action
                local actions = {
                    function() humanoid.Jump = true end,
                    function()
                        local randomOffset = Vector3.new(math.random(-2, 2), 0, math.random(-2, 2))
                        humanoid:MoveTo(rootPart.Position + randomOffset)
                    end
                }
                
                local randomAction = actions[math.random(1, #actions)]
                randomAction()
                
                afkTimer = 0
            end
        end)
    else
        afkTimerDisplay.Text = "Next: --:--"
        
        if antiAFKConnection then
            antiAFKConnection:Disconnect()
            antiAFKConnection = nil
        end
    end
end

function toggleAntiDetection()
    antiDetectionEnabled = not antiDetectionEnabled
    updateToggleButton(antiDetectBtn, antiDetectionEnabled)
    
    if antiDetectionEnabled then
        screenGui.Name = "PlayerGui_" .. math.random(1000, 9999)
    else
        screenGui.Name = "NatesToolsV2Enhanced"
    end
end

-- Input box handlers
flySpeedBox.FocusLost:Connect(function()
    local speed = tonumber(flySpeedBox.Text)
    if speed and speed > 0 then
        flySpeed = speed
    else
        flySpeedBox.Text = tostring(flySpeed)
    end
end)

speedMultBox.FocusLost:Connect(function()
    local mult = tonumber(speedMultBox.Text)
    if mult and mult > 0 then
        speedMultiplier = mult
        if speedBoostEnabled then
            humanoid.WalkSpeed = originalWalkSpeed * speedMultiplier
        end
    else
        speedMultBox.Text = tostring(speedMultiplier)
    end
end)

jumpMultBox.FocusLost:Connect(function()
    local mult = tonumber(jumpMultBox.Text)
    if mult and mult > 0 then
        jumpMultiplier = mult
        if jumpBoostEnabled then
            if humanoid.UseJumpPower then
                humanoid.JumpPower = originalJumpPower * jumpMultiplier
            else
                humanoid.JumpHeight = 7.2 * jumpMultiplier
            end
        end
    else
        jumpMultBox.Text = tostring(jumpMultiplier)
    end
end)

aimbotFOVBox.FocusLost:Connect(function()
    local fov = tonumber(aimbotFOVBox.Text)
    if fov and fov > 0 then
        aimbotFOV = fov
    else
        aimbotFOVBox.Text = tostring(aimbotFOV)
    end
end)

aimbotSmoothBox.FocusLost:Connect(function()
    local smooth = tonumber(aimbotSmoothBox.Text)
    if smooth and smooth >= 0 and smooth <= 100 then
        aimbotSmoothing = smooth
    else
        aimbotSmoothBox.Text = tostring(aimbotSmoothing)
    end
end)

reachValueBox.FocusLost:Connect(function()
    local reach = tonumber(reachValueBox.Text)
    if reach and reach > 0 then
        reachValue = reach
        if reachEnabled then
            toggleReach()
            toggleReach()
        end
    else
        reachValueBox.Text = tostring(reachValue)
    end
end)

walkSpeedBox.FocusLost:Connect(function()
    local speed = tonumber(walkSpeedBox.Text)
    if speed and speed > 0 then
        originalWalkSpeed = speed
        if not speedBoostEnabled then
            humanoid.WalkSpeed = speed
        end
    else
        walkSpeedBox.Text = tostring(originalWalkSpeed)
    end
end)

jumpPowerBox.FocusLost:Connect(function()
    local power = tonumber(jumpPowerBox.Text)
    if power and power > 0 then
        originalJumpPower = power
        if not jumpBoostEnabled then
            humanoid.JumpPower = power
        end
    else
        jumpPowerBox.Text = tostring(originalJumpPower)
    end
end)

fovBox.FocusLost:Connect(function()
    local fov = tonumber(fovBox.Text)
    if fov and fov > 0 and fov <= 120 then
        workspace.CurrentCamera.FieldOfView = fov
    else
        fovBox.Text = tostring(workspace.CurrentCamera.FieldOfView)
    end
end)

resetBtn.MouseButton1Click:Connect(function()
    humanoid.WalkSpeed = 16
    humanoid.JumpPower = 50
    workspace.CurrentCamera.FieldOfView = 70
    flySpeed = 50
    reachValue = 5
    speedMultiplier = 2
    jumpMultiplier = 2
    
    walkSpeedBox.Text = "16"
    jumpPowerBox.Text = "50"
    fovBox.Text = "70"
    flySpeedBox.Text = "50"
    speedMultBox.Text = "2"
    jumpMultBox.Text = "2"
    reachValueBox.Text = "5"
    
    if infiniteJumpEnabled then toggleInfiniteJump() end
    if flyEnabled then toggleFly() end
    if noclipEnabled then toggleNoclip() end
    if espEnabled then toggleESP() end
    if reachEnabled then toggleReach() end
    if antiRagdollEnabled then toggleAntiRagdoll() end
    if speedBoostEnabled then toggleSpeedBoost() end
    if jumpBoostEnabled then toggleJumpBoost() end
    if aimbotEnabled then toggleAimbot() end
    if xrayEnabled then toggleXRay() end
    if fullBrightEnabled then toggleFullBright() end
    if itemESPEnabled then toggleItemESP() end
    if antiAFKEnabled then toggleAntiAFK() end
    if antiDetectionEnabled then toggleAntiDetection() end
end)

serverHopBtn.MouseButton1Click:Connect(function()
    local placeId = game.PlaceId
    local servers = {}
    
    local success, result = pcall(function()
        return game:GetService("HttpService"):JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100")
        )
    end)
    
    if success and result and result.data then
        for _, server in pairs(result.data) do
            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                table.insert(servers, server)
            end
        end
        
        if #servers > 0 then
            table.sort(servers, function(a, b) return a.playing < b.playing end)
            TeleportService:TeleportToPlaceInstance(placeId, servers[1].id, player)
        end
    end
end)

-- Minimize/Close
local isMinimized = false
minimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        -- Hide sidebar and content when minimized
        sidebar.Visible = false
        contentFrame.Visible = false
        resizeHandle.Visible = false
        mainFrame:TweenSize(UDim2.new(0, mainFrame.AbsoluteSize.X, 0, 38), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        minimizeButton.Text = "□"
    else
        -- Show sidebar and content when expanded
        mainFrame:TweenSize(UDim2.new(0, mainFrame.AbsoluteSize.X, 0, 520), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
        minimizeButton.Text = "—"
        task.wait(0.3)
        sidebar.Visible = true
        contentFrame.Visible = true
        resizeHandle.Visible = true
    end
end)

closeButton.MouseButton1Click:Connect(function()
    if infiniteJumpEnabled then toggleInfiniteJump() end
    if flyEnabled then toggleFly() end
    if noclipEnabled then toggleNoclip() end
    if espEnabled then toggleESP() end
    if reachEnabled then toggleReach() end
    if antiRagdollEnabled then toggleAntiRagdoll() end
    if speedBoostEnabled then toggleSpeedBoost() end
    if jumpBoostEnabled then toggleJumpBoost() end
    if aimbotEnabled then toggleAimbot() end
    if xrayEnabled then toggleXRay() end
    if fullBrightEnabled then toggleFullBright() end
    if itemESPEnabled then toggleItemESP() end
    if antiAFKEnabled then toggleAntiAFK() end
    if antiDetectionEnabled then toggleAntiDetection() end
    
    humanoid.WalkSpeed = originalWalkSpeed
    humanoid.JumpPower = originalJumpPower
    workspace.CurrentCamera.FieldOfView = originalFOV
    
    screenGui:Destroy()
end)

-- Keybind System
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if awaitingKeybind then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            keybinds[awaitingKeybind] = input.KeyCode
            
            -- Find the keybind button and update it
            local function updateKeybindButton(btn)
                if btn and btn:FindFirstChild("KeybindBtn") then
                    btn.KeybindBtn.Text = input.KeyCode.Name
                    btn.KeybindBtn.BackgroundColor3 = Color3.fromRGB(55, 60, 70)
                    btn.KeybindBtn.TextColor3 = Color3.fromRGB(150, 160, 170)
                end
            end
            
            if awaitingKeybind == "infiniteJump" then updateKeybindButton(jumpBtn)
            elseif awaitingKeybind == "fly" then updateKeybindButton(flyBtn)
            elseif awaitingKeybind == "noclip" then updateKeybindButton(noclipBtn)
            elseif awaitingKeybind == "esp" then updateKeybindButton(espBtn)
            elseif awaitingKeybind == "reach" then updateKeybindButton(reachBtn)
            elseif awaitingKeybind == "antiRagdoll" then updateKeybindButton(antiRagdollBtn)
            elseif awaitingKeybind == "speedBoost" then updateKeybindButton(speedBtn)
            elseif awaitingKeybind == "jumpBoost" then updateKeybindButton(jumpBoostBtn)
            elseif awaitingKeybind == "aimbot" then updateKeybindButton(aimbotBtn)
            elseif awaitingKeybind == "xray" then updateKeybindButton(xrayBtn)
            elseif awaitingKeybind == "fullBright" then updateKeybindButton(fullBrightBtn)
            elseif awaitingKeybind == "itemESP" then updateKeybindButton(itemESPBtn)
            elseif awaitingKeybind == "antiAFK" then updateKeybindButton(antiAFKBtn)
            elseif awaitingKeybind == "antiDetection" then updateKeybindButton(antiDetectBtn)
            end
            
            awaitingKeybind = nil
        end
        return
    end
    
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if keybinds.infiniteJump and input.KeyCode == keybinds.infiniteJump then toggleInfiniteJump()
        elseif keybinds.fly and input.KeyCode == keybinds.fly then toggleFly()
        elseif keybinds.noclip and input.KeyCode == keybinds.noclip then toggleNoclip()
        elseif keybinds.esp and input.KeyCode == keybinds.esp then toggleESP()
        elseif keybinds.reach and input.KeyCode == keybinds.reach then toggleReach()
        elseif keybinds.antiRagdoll and input.KeyCode == keybinds.antiRagdoll then toggleAntiRagdoll()
        elseif keybinds.speedBoost and input.KeyCode == keybinds.speedBoost then toggleSpeedBoost()
        elseif keybinds.jumpBoost and input.KeyCode == keybinds.jumpBoost then toggleJumpBoost()
        elseif keybinds.aimbot and input.KeyCode == keybinds.aimbot then toggleAimbot()
        elseif keybinds.xray and input.KeyCode == keybinds.xray then toggleXRay()
        elseif keybinds.fullBright and input.KeyCode == keybinds.fullBright then toggleFullBright()
        elseif keybinds.itemESP and input.KeyCode == keybinds.itemESP then toggleItemESP()
        elseif keybinds.antiAFK and input.KeyCode == keybinds.antiAFK then toggleAntiAFK()
        elseif keybinds.antiDetection and input.KeyCode == keybinds.antiDetection then toggleAntiDetection()
        end
    end
end)

-- Infinite Jump Logic
UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Handle Character Respawn
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    if flyEnabled then
        flying = false
        flyEnabled = false
        updateToggleButton(flyBtn, false)
    end
    
    if noclipEnabled then toggleNoclip() end
    if reachEnabled then toggleReach() end
    if antiRagdollEnabled then toggleAntiRagdoll() end
    if speedBoostEnabled then toggleSpeedBoost() end
    if jumpBoostEnabled then toggleJumpBoost() end
end)

print("✅ Nate's Tools V2 Enhanced - Loaded Successfully!")
print("🎨 Modern sidebar design with all features")
print("📐 Resizable window - drag bottom-right corner")
print("⌨️ Customizable keybinds - click any keybind button")
