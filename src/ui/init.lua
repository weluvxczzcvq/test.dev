local function ls(url)
    return loadstring(game:HttpGet(url))()
end

local styleOk, Style = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/ui/style")
end)

if not styleOk then
    warn(`[Ophelia] Style failed to load: {Style}`)
    return
end

local themesOk, Themes = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/ui/Themes.lua")
end)

if not themesOk then
    warn(`[Ophelia] Themes failed to load: {Themes}`)
    return
end

local tabOk, Tab = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/ui/Tab.lua")
end)

if not tabOk then
    warn(`[Ophelia] Tab failed to load: {Tab}`)
    return
end

local dragOk, Drag = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/ui/Drag.lua")
end)

if not dragOk then
    warn(`[Ophelia] Drag failed to load: {Drag}`)
    return
end

local boxOk, Box = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/ui/Box.lua")
end)

if not boxOk then
    warn(`[Ophelia] Box failed to load: {Box}`)
    return
end


local configOk, Config = pcall(function()
    return ls("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/core/Config")
end)

if not configOk then
    warn(`[Ophelia] Config failed to load: {Config}`)
    return
end

const Players = game:GetService("Players")
const TweenService = game:GetService("TweenService")
const UserInputService = game:GetService("UserInputService")


local Client = {}
Client.__index = Client

Client.Themes = Themes

local WIDTH, HEIGHT = 700, 470
local OPEN_WIDTH, CLOSED_WIDTH = 150, 48
local GLOW_ROTATIONS = Themes.GlowRotations

function Client.new(windowName, isDraggable)
    local self = setmetatable({}, Client)
    self.IsDraggable = isDraggable == true
    self.ThemeName = Config.Get("Theme") or "Rose"
    self._state = Themes.copy(Themes[self.ThemeName] or Themes.Rose)
    self._painted = {}
    self._tabs = {}
    self._sections = {}
    self._glows = {}
    self._y = 4
    self._open = true
    self._connections = {}
    self._z = 1

    local function new(...) return Style.new(...) end
    local function corner(o, r) return Style.corner(o, r) end
    local function label(...) return Style.label(...) end

    local gui = new("ScreenGui", { Name = windowName, ResetOnSpawn = false, DisplayOrder = 10, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Players.LocalPlayer:WaitForChild("PlayerGui"))
    local main = new("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDTH, HEIGHT), BackgroundColor3 = Color3.new(1, 1, 1), Active = true }, gui)
    self._scale = new("UIScale", {}, main)
    local camera = workspace.CurrentCamera
    local function fit()
        local viewport = camera.ViewportSize
        if viewport.X < 100 or viewport.Y < 100 then
            return
        end
        self._scale.Scale = math.clamp(math.min((viewport.X - 20) / WIDTH, (viewport.Y - 70) / HEIGHT), 0.5, 1)
        main.Position = UDim2.new(0.5, 0, 0.5, -HEIGHT * self._scale.Scale / 2)
    end
    main.Position = UDim2.new(0.5, 0, 0.5, -HEIGHT / 2)
    fit()
    table.insert(self._connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
    corner(main, 14)
    self.Gui = gui
    self:_listen()
    self._gradient = new("UIGradient", {}, main)

    for i, rotation in GLOW_ROTATIONS do
        local glow = new("Frame", { Name = "Glow", Size = UDim2.fromScale(1, 1) }, main)
        corner(glow, 14)
        new("UIGradient", {
            Rotation = rotation,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.65, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, glow)
        self._glows[i] = glow
    end

    local topbar = new("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true, ZIndex = 2 }, main)
    local toggle = new("TextButton", { Name = "Toggle", Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(40, 30), BackgroundTransparency = 1, Text = "" }, topbar)
    for i = -1, 1 do
        local bar = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, i * 5), Size = UDim2.fromOffset(16, 2) }, toggle)
        self:_paint(bar, "BackgroundColor3", "Text")
    end
    local title = label({ Position = UDim2.fromOffset(60, 0), Size = UDim2.new(1, -72, 1, 0), Font = Enum.Font.GothamBold, TextSize = 16, Text = windowName, TextXAlignment = Enum.TextXAlignment.Left }, topbar)
    self:_paint(title, "TextColor3", "Text")

    local sidebar = new("Frame", { Name = "Sidebar", Position = UDim2.fromOffset(8, 46), Size = UDim2.new(0, OPEN_WIDTH, 1, -54), BackgroundTransparency = 0.4, ClipsDescendants = true, ZIndex = 2 }, main)
    corner(sidebar, 10)
    self:_paint(sidebar, "BackgroundColor3", "Panel")
    self._sidebar = sidebar

    self._list = new("ScrollingFrame", { Name = "Tabs", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new() }, sidebar)
    self._highlight = new("Frame", { Name = "Highlight", Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 34), BackgroundTransparency = 0.72, Visible = false }, self._list)
    corner(self._highlight, 8)
    self:_paint(self._highlight, "BackgroundColor3", "Accent")

    self._pages = new("Frame", { Name = "Pages", Position = UDim2.fromOffset(OPEN_WIDTH + 16, 46), Size = UDim2.new(1, -(OPEN_WIDTH + 24), 1, -54), BackgroundTransparency = 0.4, ZIndex = 2 }, main)
    corner(self._pages, 10)
    self:_paint(self._pages, "BackgroundColor3", "Panel")

    toggle.Activated:Connect(function()
        self:SetTabsMinimized(self._open)
    end)

    local startPosition
    self:_drag(topbar, function()
        startPosition = main.Position
    end, function(delta)
        if self.IsDraggable then
            main.Position = startPosition + UDim2.fromOffset(delta.X, delta.Y)
        end
    end)

    local bubble = new("TextButton", { Name = "Bubble", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(48, 48), Font = Enum.Font.GothamBold, TextSize = 24, Text = "◆", AutoButtonColor = false, Visible = false }, gui)
    corner(bubble, 24)
    self:_paint(bubble, "BackgroundColor3", "Panel")
    self:_paint(bubble, "TextColor3", "Accent")
    local ring = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2 }, bubble)
    self:_paint(ring, "Color", "Accent")
    self._main = main
    self._bubble = bubble
    bubble.Activated:Connect(function()
        self:SetVisible(true)
    end)

    local function windowButton(text, offset)
        local button = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, offset, 0, 8), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 18, Text = text }, topbar)
        self:_paint(button, "TextColor3", "Text")
        button.Activated:Connect(function()
            self:SetVisible(false)
        end)
    end
    windowButton("×", -10)
    windowButton("–", -42)

    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.RightShift then
            self:SetVisible(not main.Visible)
        end
    end))

    Style.install(Client)
    Drag.install(Client)
    self:_listen()
    self:_apply(self._state)
    return self
end

function Client:SetVisible(visible)
    self._main.Visible = visible
    self._bubble.Visible = not visible
end

function Client:_grow(height)
    self._y += height
    self._list.CanvasSize = UDim2.fromOffset(0, self._y)
end

function Client:SetTheme(name)
    local theme = Themes[name]
    if not theme then
        warn("Unknown theme: " .. tostring(name))
        return
    end
    self.ThemeName = name
    Config.Set("Theme", name)
    if self._themeTween then
        self._themeTween:Cancel()
        self._themeValue:Destroy()
    end
    local from, to = self._state, Themes.copy(theme)
    local value = Instance.new("NumberValue")
    value.Changed:Connect(function(t)
        self:_apply(Themes.mix(from, to, t))
    end)
    self._themeValue = value
    self._themeTween = TweenService:Create(value, TweenInfo.new(0.5, Enum.EasingStyle.Sine), { Value = 1 })
    self._themeTween:Play()
end

function Client:Destroy()
    for _, connection in self._connections do
        connection:Disconnect()
    end
    self.Gui:Destroy()
end

Style.install(Client)
Drag.install(Client)
Tab.install(Client, Box)
Box.install(Client, Tab)
Box.installControls({ newI = Style.new, corner = Style.corner, SMOOTH = Box.SMOOTH, new = Style.new, label = Style.label })

return Client
