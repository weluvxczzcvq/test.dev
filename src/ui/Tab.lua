const lsOk, loadstrings = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/weluvxczzcvq/test.dev/refs/heads/main/src/loadstrings"))()
end)

if not lsOk then
    warn(`[loadstrings] Failed to get loadstrings: {loadstrings}`)
    return
end

const Style = loadstrings.Load(loadstrings.urls.Style)

const TweenService = game:GetService("TweenService")

const Tab = {}
Tab.__index = Tab
Tab.SMOOTH = TweenInfo.new(0.25, Enum.EasingStyle.Quint)

const GAP = 8
const BOX_WIDTH = 252

function Tab.install(Client, BoxModule)
    local function new(...) return Style.new(...) end
    local function corner(o, r) return Style.corner(o, r) end
    local function label(...) return Style.label(...) end
    local SMOOTH = Tab.SMOOTH

    function Client:CreateTabSection(name)
        local holder = new("Frame", { Name = name, Position = UDim2.fromOffset(0, self._y), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, ZIndex = 2 }, self._list)
        local text = label({ Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -16, 1, -4), Font = Enum.Font.GothamBold, TextSize = 11, Text = string.upper(name), TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = self._open and 0.45 or 1 }, holder)
        local line = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromOffset(20, 2), BackgroundTransparency = self._open and 1 or 0.7 }, holder)
        self:_paint(text, "TextColor3", "Text")
        self:_paint(line, "BackgroundColor3", "Text")
        table.insert(self._sections, { Text = text, Line = line })
        self:_grow(28)
    end

    function Client:CreateTab(name, icon)
        icon = icon or string.sub(name, 1, 1)
        local button = new("TextButton", { Name = name, Position = UDim2.fromOffset(4, self._y), Size = UDim2.new(1, -8, 0, 34), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, self._list)

        if string.find(icon, "^rbxasset") then
            local image = new("ImageLabel", { Position = UDim2.fromOffset(11, 8), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Image = icon }, button)
            self:_paint(image, "ImageColor3", "Text")
        else
            local symbol = label({ Size = UDim2.fromOffset(40, 34), TextSize = 16, Text = icon }, button)
            self:_paint(symbol, "TextColor3", "Text")
        end

        local text = label({ Position = UDim2.fromOffset(42, 0), Size = UDim2.fromOffset(150 - 52, 34), Text = name, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = self._open and 0 or 1 }, button)
        self:_paint(text, "TextColor3", "Text")

        local page = new("ScrollingFrame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false }, self._pages)

        local tab = setmetatable({ Name = name, Button = button, Label = text, Page = page, Y = self._y, Window = self, Boxes = {} }, Tab)
        table.insert(self._tabs, tab)
        self:_grow(38)

        button.Activated:Connect(function()
            self:SelectTab(tab)
        end)
        if not self._selected then
            self:SelectTab(tab)
        end
        return tab
    end

    function Client:SelectTab(tab)
        if self._selected then
            self._selected.Page.Visible = false
            TweenService:Create(self._highlight, SMOOTH, { Position = UDim2.fromOffset(4, tab.Y) }):Play()
        else
            self._highlight.Position = UDim2.fromOffset(4, tab.Y)
            self._highlight.Visible = true
        end
        self._selected = tab
        tab.Page.Visible = true
        task.defer(tab.Reflow, tab)
    end

    function Client:SetTabsMinimized(minimized)
        self._open = not minimized
        local width = self._open and 150 or 48
        TweenService:Create(self._sidebar, SMOOTH, { Size = UDim2.new(0, width, 1, -54) }):Play()
        TweenService:Create(self._pages, SMOOTH, { Position = UDim2.fromOffset(width + 16, 46), Size = UDim2.new(1, -(width + 24), 1, -54) }):Play()
        for _, tab in self._tabs do
            TweenService:Create(tab.Label, SMOOTH, { TextTransparency = self._open and 0 or 1 }):Play()
        end
        for _, section in self._sections do
            TweenService:Create(section.Text, SMOOTH, { TextTransparency = self._open and 0.45 or 1 }):Play()
            TweenService:Create(section.Line, SMOOTH, { BackgroundTransparency = self._open and 1 or 0.7 }):Play()
        end
    end

    function Tab:Reflow()
        local scale = self.Window._scale.Scale
        local heights = { GAP, GAP }
        for _, box in self.Boxes do
            local height = box.Frame.AbsoluteSize.Y / scale
            local target = Vector2.new(GAP + (box.Column - 1) * (BOX_WIDTH + GAP), heights[box.Column])
            heights[box.Column] += height + GAP
            if box == self.Dragged then
                self.Ghost.Position = UDim2.fromOffset(target.X, target.Y)
                self.Ghost.Size = UDim2.fromOffset(BOX_WIDTH, height)
            elseif box.Target ~= target then
                local position = UDim2.fromOffset(target.X, target.Y)
                if box.Target then
                    TweenService:Create(box.Frame, SMOOTH, { Position = position }):Play()
                else
                    box.Frame.Position = position
                end
                box.Target = target
            end
        end
        self.Page.CanvasSize = UDim2.fromOffset(0, math.max(heights[1], heights[2]))
    end

    function Tab:_place(dragged)
        local scale = self.Window._scale.Scale
        local position = dragged.Frame.Position
        local column = position.X.Offset + BOX_WIDTH / 2 < GAP * 1.5 + BOX_WIDTH and 1 or 2
        table.remove(self.Boxes, table.find(self.Boxes, dragged))
        local y = GAP
        local index = #self.Boxes + 1
        for i, box in self.Boxes do
            if box.Column == column then
                local height = box.Frame.AbsoluteSize.Y / scale
                if position.Y.Offset < y + height / 2 then
                    index = i
                    break
                end
                y += height + GAP
            end
        end
        dragged.Column = column
        table.insert(self.Boxes, index, dragged)
        self:Reflow()
    end

    function Tab:_ghost()
        if not self.Ghost then
            local ghost = new("Frame", { Name = "Ghost", BackgroundTransparency = 0.85, ZIndex = 0, Visible = false }, self.Page)
            corner(ghost, 8)
            self.Window:_paint(ghost, "BackgroundColor3", "Accent")
            local stroke = new("UIStroke", { Thickness = 1.5 }, ghost)
            self.Window:_paint(stroke, "Color", "Accent")
            self.Ghost = ghost
        end
        return self.Ghost
    end

    function Tab:CreateBox(title, column, icon)
        local window = self.Window
        local Box = BoxModule
        local box = setmetatable({ Window = window, Column = column == 2 and 2 or 1, _order = 0, Tab = self }, Box)

        local frame = new("Frame", { Name = title, Size = UDim2.fromOffset(BOX_WIDTH, 0), AutomaticSize = Enum.AutomaticSize.Y, Active = true }, self.Page)
        corner(frame, 8)
        window:_paint(frame, "BackgroundColor3", "Box")
        window:_stroke(frame)
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, frame)
        box.Frame = frame

        local header = new("TextButton", { Name = "Header", Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", LayoutOrder = 1 }, frame)
        local heading = label({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -44, 1, 0), Font = Enum.Font.GothamBold, TextSize = 13, Text = (icon and icon .. "  " or "") .. title, TextXAlignment = Enum.TextXAlignment.Left }, header)
        window:_paint(heading, "TextColor3", "Text")
        local chevron = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, Text = "▼" }, header)
        window:_paint(chevron, "TextColor3", "Muted")

        local body = new("Frame", { Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, frame)
        new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, body)
        box.Body = body

        chevron.Activated:Connect(function()
            body.Visible = not body.Visible
            chevron.Text = body.Visible and "▼" or "▶"
        end)

        local start, limit
        window:_drag(header, function()
            start = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
            limit = math.max(0, self.Page.AbsoluteSize.X / window._scale.Scale - BOX_WIDTH)
            self.Page.ScrollingEnabled = false
        end, function(delta)
            if self.Dragged ~= box then
                if Vector2.new(delta.X, delta.Y).Magnitude < 4 then
                    return
                end
                self.Dragged = box
                self:_ghost().Visible = true
                window._z += 1
                frame.ZIndex = window._z
            end
            local scale = window._scale.Scale
            frame.Position = UDim2.fromOffset(math.clamp(start.X + delta.X / scale, 0, limit), math.max(0, start.Y + delta.Y / scale))
            self:_place(box)
        end, function()
            self.Page.ScrollingEnabled = true
            if self.Dragged == box then
                self.Dragged = nil
                self.Ghost.Visible = false
                box.Target = Vector2.zero
                self:Reflow()
            end
        end)

        table.insert(self.Boxes, box)
        frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            self:Reflow()
        end)
        self:Reflow()
        return box
    end
end

return Tab
