
return function(Box, helpers, version, entries)
    local new, corner = helpers.newI, helpers.corner
    local card = Box:_card(0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)
    new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, card)
    Box:_text(card, version, "Accent", { Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold, LayoutOrder = 1 })
    local line = new("Frame", { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 2 }, card)
    Box.Window:_paint(line, "BackgroundColor3", "Border")
    for i, entry in entries do
        local row = new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = i + 2 }, card)
        local dot = new("Frame", { Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = entry[2] }, row)
        corner(dot, 3)
        Box:_text(row, entry[1], "Text", { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -14, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
    end
end