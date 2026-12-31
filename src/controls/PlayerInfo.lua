const Players = game:GetService("Players")

return function(Box, helpers, player)
    player = player or Players.LocalPlayer
    local card = Box:_card(60)
    local new, corner = helpers.newI, helpers.corner
    local avatar = new("ImageLabel", { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(46, 46) }, card)
    corner(avatar, 23)
    Box.Window:_paint(avatar, "BackgroundColor3", "Box")
    local ring = new("UIStroke", { Thickness = 1.5 }, avatar)
    Box.Window:_paint(ring, "Color", "Accent")
    Box:_text(card, player.DisplayName, "Text", { Position = UDim2.fromOffset(62, 13), Size = UDim2.new(1, -68, 0, 18), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
    Box:_text(card, "@" .. player.Name, "Muted", { Position = UDim2.fromOffset(62, 32), Size = UDim2.new(1, -68, 0, 16), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
    task.spawn(function()
        local ok, image = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok then
            avatar.Image = image
        end
    end)
end