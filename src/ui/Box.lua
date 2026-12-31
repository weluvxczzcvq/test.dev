
const lsOk, loadstrings = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/loadstrings"))()
end)

if not lsOk then
    warn(`[loadstrings] Failed to get loadstrings: {loadstrings}`)
    return
end

const Style = loadstrings.load(loadstrings.urls.Style)

const Widgets = loadstrings.load(loadstrings.urls.Widgets)
const PlayerInfo = loadstrings.load(loadstrings.urls.PlayerInfo)
const GameInfo = loadstrings.load(loadstrings.urls.GameInfo)
const Changelog = loadstrings.load(loadstrings.urls.Changelog)

const Box = {}
Box.__index = Box
Box.SMOOTH = TweenInfo.new(0.25, Enum.EasingStyle.Quint)

local installers = {
    Widgets = Widgets,
    PlayerInfo = PlayerInfo,
    GameInfo = GameInfo,
    Changelog = Changelog,
}

function Box.installControls(helpers)
    Box.Helpers = helpers
    for _, installer in installers do
        installer(Box, helpers)
    end
end

function Box.new(window, tab, column)
    local self = setmetatable({ Window = window, Column = column == 2 and 2 or 1, _order = 0, Tab = tab }, Box)
    for _, installer in installers do
        installer(self, Box.Helpers)
    end
    return self
end

function Box.install(Client, TabModule)
    local function new(...) return Style.new(...) end
    local function corner(o, r) return Style.corner(o, r) end
    local function label(...) return Style.label(...) end

    function Box:_row(height, class, props)
        self._order += 1
        props = props or {}
        props.Size = UDim2.new(1, 0, 0, height)
        props.LayoutOrder = self._order
        if props.BackgroundTransparency == nil then
            props.BackgroundTransparency = 1
        end
        return new(class or "Frame", props, self.Body)
    end

    function Box:_text(parent, text, key, props)
        props = props or {}
        props.Text = text
        props.Size = props.Size or UDim2.fromScale(1, 1)
        props.TextSize = props.TextSize or 13
        props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
        local object = label(props, parent)
        self.Window:_paint(object, "TextColor3", key or "Text")
        return object
    end

    function Box:_button(height, text)
        local button = self:_row(height, "TextButton", { BackgroundTransparency = 0, Font = Enum.Font.GothamMedium, TextSize = 13, Text = text })
        corner(button, 6)
        self.Window:_paint(button, "BackgroundColor3", "Panel")
        self.Window:_paint(button, "TextColor3", "Text")
        self.Window:_stroke(button)
        return button
    end

    function Box:_card(height)
        local card = self:_row(height, "Frame", { BackgroundTransparency = 0 })
        corner(card, 6)
        self.Window:_paint(card, "BackgroundColor3", "Panel")
        self.Window:_stroke(card)
        return card
    end
end

return Box
