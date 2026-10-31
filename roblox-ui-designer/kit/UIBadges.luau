--[[
	UIBadges — card badges (OP!, BEST VALUE, NEW, LIMITED, SPECIAL) for the roblox-ui-designer skill.
	Install as ReplicatedStorage.Modules.UIBadges next to UIKit.
	Built only from Roblox primitives (rotated squares, gradients, corners, CanvasGroup clip) — no images.
	All sizes are fractions of the card: local badge = B.Starburst(card, { Text = "OP!" }).
	Style matches UIKit (Gotham SSm Heavy, black outlines, ScaledSize strokes).

	Pick by meaning:
	  Starburst  — "deal/power" stamp (OP!, x2, -50%) on the card's top-right corner
	  Ribbon     — "BEST VALUE" / "MOST POPULAR" band across the top with folded ends
	  Sash       — "NEW" diagonal band clipped into the top-right corner
	  Sticker    — gradient text only, tilted (OP!, WOW!) — lightest, for busy cards
	  InfoPill   — dark capsule on the bottom edge, gold text (◷ LIMITED, 2 LEFT)
	  TopTab     — tab growing out of the top edge (SPECIAL, EXCLUSIVE)
	Use at most ONE badge per card, and only on the cards that matter (rarest, best deal).
]]
local B = {}

local FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
local function hex(h) return Color3.fromHex(h) end
local function seq(stops)
	local kp = {}
	for i, h in ipairs(stops) do table.insert(kp, ColorSequenceKeypoint.new((i - 1) / (#stops - 1), hex(h))) end
	return ColorSequence.new(kp)
end
B.Colors = {
	Red = { "#FF5A5A", "#E60023", "#A3001A" }, Gold = { "#FFF7A8", "#FFD23A", "#FF9F1A" },
	Pink = { "#FF5AC8", "#FF00A1", "#C4007A" }, TextPink = { "#FFB3E6", "#FF4DC4", "#D61F9A" },
	Mythic = { "#FF8A3D", "#FF2E2E", "#E00000" }, Violet = { "#C77DFF", "#932DFF", "#6A00FF" },
}

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function frame(props, parent)
	local f = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5) }, parent)
	for k, v in pairs(props) do f[k] = v end
	return f
end
local function gradient(obj, stops) return new("UIGradient", { Color = seq(stops), Rotation = 90 }, obj) end
local function stroke(obj, thickness, color, transparency)
	return new("UIStroke", { Thickness = thickness, Color = color or Color3.new(0, 0, 0), Transparency = transparency or 0,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, obj)
end
local function label(text, props, parent, opts)
	opts = opts or {}
	local t = new("TextLabel", { Name = "Text", Text = text, FontFace = FONT, TextColor3 = Color3.new(1, 1, 1), TextScaled = true,
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.7), ZIndex = (opts.ZIndex or 10) + 1 }, parent)
	for k, v in pairs(props) do t[k] = v end
	new("UITextSizeConstraint", { MaxTextSize = opts.Max or 22 }, t)
	new("UIStroke", { Thickness = opts.Stroke or 0.12, Color = opts.StrokeColor or Color3.new(0, 0, 0), StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize }, t)
	if opts.Gradient then gradient(t, opts.Gradient) end
	return t
end
local function holder(card, name, props)
	local h = frame({ Name = name, BackgroundTransparency = 1, ZIndex = 10 }, card)
	for k, v in pairs(props) do h[k] = v end
	return h
end

-- 1. Starburst: 12-point star from 3 squares (0/30/60°) over a dark silhouette (one clean outline).
--    Its real reach is ~1.37× its box — keep 4 px+ away from neighbouring cards (default sits inside the corner).
function B.Starburst(card, o)
	o = o or {}
	local h = holder(card, "Starburst", { Position = o.Position or UDim2.fromScale(0.83, 0.1), Size = UDim2.fromScale(o.Scale or 0.36, o.Scale or 0.36), SizeConstraint = Enum.SizeConstraint.RelativeXX, Rotation = o.Rotation or 0 })
	for _, a in ipairs({ 0, 30, 60 }) do
		frame({ Name = "Shadow" .. a, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), Rotation = a, BackgroundColor3 = hex(o.ShadowColor or "#3A0008"), ZIndex = 10 }, h)
	end
	for _, a in ipairs({ 0, 30, 60 }) do
		local s = frame({ Name = "Burst" .. a, Size = UDim2.fromScale(0.88, 0.88), Position = UDim2.fromScale(0.5, 0.5), Rotation = a, ZIndex = 10 }, h)
		gradient(s, o.Colors or B.Colors.Red)
	end
	label(o.Text or "OP!", { Size = UDim2.fromScale(0.72, 0.5), Rotation = o.TextRotation or -8 }, h, { Max = o.Max or 24 })
	return h
end

-- 2. Ribbon: band wider than the card + folded darker ends behind it
function B.Ribbon(card, o)
	o = o or {}
	local h = holder(card, "Ribbon", { Position = UDim2.fromScale(0.5, o.Y or 0.167), Size = UDim2.fromScale(1.143, 0.2) })
	for _, x in ipairs({ 0.03, 0.97 }) do
		local tail = frame({ Name = "Tail", Position = UDim2.fromScale(x, 0.95), Size = UDim2.fromScale(0.16, 0.16), SizeConstraint = Enum.SizeConstraint.RelativeXX, Rotation = 45, BackgroundColor3 = hex(o.TailColor or "#8A5200"), ZIndex = 9 }, h)
		stroke(tail, 0.08)
	end
	local band = frame({ Name = "Band", Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 10 }, h)
	gradient(band, o.Colors or B.Colors.Gold)
	stroke(band, 0.06)
	stroke(band, 0.04, Color3.new(1, 1, 1), 0.55).BorderStrokePosition = Enum.BorderStrokePosition.Inner
	label(o.Text or "BEST VALUE", {}, band, { Max = o.Max or 18, Stroke = 0.12, StrokeColor = hex(o.TextStroke or "#4A2A00") })
	return h
end

-- 3. Sash: diagonal band in the top-right corner, clipped by a CanvasGroup
--    (ClipsDescendants does NOT clip rotated children — CanvasGroup does)
function B.Sash(card, o)
	o = o or {}
	local clip = new("CanvasGroup", { Name = "SashClip", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 10 }, card)
	local band = frame({ Name = "Sash", Position = UDim2.fromScale(0.8, 0.2), Size = UDim2.fromScale(0.95, 0.17), Rotation = 45, ZIndex = 10 }, clip)
	gradient(band, o.Colors or B.Colors.Pink)
	stroke(band, 0.04)
	label(o.Text or "NEW", { Size = UDim2.fromScale(0.5, 0.72) }, band, { Max = o.Max or 18 })
	return clip
end

-- 4. Sticker: gradient text only, thick tinted outline, tilted
function B.Sticker(card, o)
	o = o or {}
	local h = holder(card, "Sticker", { Position = o.Position or UDim2.fromScale(0.82, 0.04), Size = UDim2.fromScale(0.68, 0.32), Rotation = o.Rotation or 12 })
	label(o.Text or "OP!", { Size = UDim2.fromScale(1, 1) }, h, { Max = o.Max or 40, Stroke = 0.16, StrokeColor = hex(o.StrokeColor or "#5A0A40"), Gradient = o.Colors or B.Colors.TextPink })
	return h
end

-- 5. Info pill: dark capsule on the bottom edge, gold text + gold outline
function B.InfoPill(card, o)
	o = o or {}
	local pill = frame({ Name = "InfoPill", Position = UDim2.fromScale(0.5, o.Y or 0.98), Size = UDim2.fromScale(0.86, 0.2), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25, ZIndex = 10 }, card)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, pill)
	stroke(pill, 0.05, hex(o.Accent or "#FFD23A"))
	local t = label(o.Text or "◷ LIMITED", {}, pill, { Max = o.Max or 16, Stroke = 0.08 })
	t.TextColor3 = hex(o.Accent or "#FFD23A")
	return pill
end

-- 6. Top tab: tab growing out of the top edge of the card
function B.TopTab(card, o)
	o = o or {}
	local tab = frame({ Name = "TopTab", Position = UDim2.fromScale(0.5, o.Y or -0.073), Size = UDim2.fromScale(o.Width or 0.714, 0.2), ZIndex = 10 }, card)
	gradient(tab, o.Colors or B.Colors.Mythic)
	stroke(tab, 0.06)
	stroke(tab, 0.04, Color3.new(1, 1, 1), 0.55).BorderStrokePosition = Enum.BorderStrokePosition.Inner
	label(o.Text or "SPECIAL", {}, tab, { Max = o.Max or 18, Gradient = o.TextColors or B.Colors.Gold, StrokeColor = hex(o.TextStroke or "#4A1000") })
	return tab
end

return B
