const Players = game:GetService("Players")
const MarketplaceService = game:GetService("MarketplaceService")

return function(Box, helpers)
    local card = Box:_card(60)
    local new, corner = helpers.newI, helpers.corner
    local image = new("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(44, 44), Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150" }, card)
    corner(image, 6)
    Box.Window:_paint(image, "BackgroundColor3", "Box")
    local title = Box:_text(card, game.Name, "Text", { Position = UDim2.fromOffset(62, 13), Size = UDim2.new(1, -68, 0, 18), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
    local count = Box:_text(card, "", "Muted", { Position = UDim2.fromOffset(62, 32), Size = UDim2.new(1, -68, 0, 16), TextSize = 12 })
    local function refresh()
        count.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players"
    end
    refresh()
    table.insert(Box.Window._connections, Players.PlayerAdded:Connect(refresh))
    table.insert(Box.Window._connections, Players.PlayerRemoving:Connect(function()
        task.defer(refresh)
    end))
    if game.PlaceId > 0 then
        task.spawn(function()
            local ok, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, game.PlaceId)
            if ok then
                title.Text = info.Name
            end
        end)
    end
end