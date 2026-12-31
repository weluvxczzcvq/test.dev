const rgb = Color3.fromRGB

const Themes = {
	Rose = {
		C1 = rgb(34, 24, 30), C2 = rgb(26, 19, 24), Rotation = 90,
		Panel = rgb(44, 32, 39), Box = rgb(42, 30, 37), Border = rgb(84, 62, 73),
		Text = rgb(240, 232, 236), Muted = rgb(160, 138, 149), Accent = rgb(233, 130, 170),
		GlowColours = {},
	},
	Dark = {
		C1 = rgb(28, 30, 38), C2 = rgb(12, 13, 18), Rotation = 90,
		Panel = rgb(44, 47, 60), Box = rgb(36, 39, 50), Border = rgb(70, 74, 92),
		Text = rgb(232, 235, 245), Muted = rgb(140, 145, 165), Accent = rgb(110, 140, 255),
		GlowColours = {},
	},
	CleanLight = {
		C1 = rgb(250, 251, 255), C2 = rgb(226, 232, 246), Rotation = 60,
		Panel = rgb(255, 255, 255), Box = rgb(248, 249, 254), Border = rgb(208, 214, 232),
		Text = rgb(38, 44, 70), Muted = rgb(120, 127, 155), Accent = rgb(105, 135, 245),
		GlowColours = { rgb(130, 160, 255), rgb(255, 160, 190) },
	},
}

Themes.Keys = { "C1", "C2", "Panel", "Box", "Border", "Text", "Muted", "Accent" }
Themes.GlowRotations = { 135, -45, 45, -135 }

function Themes.copy(theme)
    local state = { Rotation = theme.Rotation or 90, Glows = {} }
    for _, key in Themes.Keys do state[key] = theme[key] end
    for i = 1, #Themes.GlowRotations do
        local colour = theme.GlowColours and theme.GlowColours[i]
        state.Glows[i] = { Colour = colour or Color3.new(1,1,1), Transparency = colour and 0.45 or 1 }
    end
    return state
end

function Themes.mix(a, b, t)
    local state = { Rotation = a.Rotation + (b.Rotation - a.Rotation) * t, Glows = {} }
    for _, key in Themes.Keys do state[key] = a[key]:Lerp(b[key], t) end
    for i, glow in a.Glows do
        local goal = b.Glows[i]
        local from = glow.Transparency == 1 and goal.Colour or glow.Colour
        local to   = goal.Transparency == 1 and from or goal.Colour
        state.Glows[i] = {
            Colour = from:Lerp(to, t),
            Transparency = glow.Transparency + (goal.Transparency - glow.Transparency) * t,
        }
    end
    return state
end

return Themes