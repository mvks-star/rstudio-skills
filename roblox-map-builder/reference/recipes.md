# Recipes (ShapeKit)

All snippets assume, at the top of the `execute_luau` call:

```lua
local K = require(game.ServerStorage.ShapeLibrary.ShapeKit)
local GY = K.groundY(0, 0)                      -- measured, never assumed
local UP = CFrame.Angles(math.rad(-90), 0, 0)   -- stands up flat arch profiles (rounded end -> top)
local SNOW = Color3.fromRGB(245, 249, 255)
```

Each one was built and screenshot-checked in the Unwrap THE Present lobby (2026-11-05).
Convention: `root = CFrame.lookAt(pos, target)`, and the viewer-facing side is root's **-Z**.

## Rounded portal (arch + glowing door + pad + zone + status)

```lua
local function portal(parent, id, pos, faceTo, color, title, attrs)
	local root = CFrame.lookAt(pos, faceTo)
	local m = Instance.new("Model"); m.Name = "Portal_" .. id; m.Parent = parent
	local H, W, IH, IW = 18, 12.5, 14.2, 9
	K.mesh("SQ221", {Name = "Plinth", Size = Vector3.new(15, 1.8, 6), CFrame = root * CFrame.new(0, 0.9, 0), Color = Color3.fromRGB(176, 184, 198), Parent = m})
	K.mesh("SQ349", {Name = "Arch", Size = Vector3.new(W, 2.6, H), CFrame = root * CFrame.new(0, 1.8 + H / 2, 0) * UP, Color = Color3.fromRGB(226, 232, 242), Parent = m})
	K.mesh("SQ349", {Name = "ArchSnow", Size = Vector3.new(W * 0.62, 3, 2.2), CFrame = root * CFrame.new(0, 1.8 + H - 0.6, 0) * UP, Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = m})
	local door = K.mesh("SQ348", {Name = "PortalSurface", Size = Vector3.new(IW, 2.9, IH), CFrame = root * CFrame.new(0, 1.8 + IH / 2, 0) * UP, Color = color, Material = Enum.Material.Neon, CastShadow = false, Parent = m})
	K.mesh("SQ348", {Name = "PortalShimmer", Size = Vector3.new(IW - 0.4, 3.1, IH - 0.4), CFrame = door.CFrame, Color = color:Lerp(Color3.new(1, 1, 1), 0.35), Material = Enum.Material.ForceField, CanCollide = false, CanQuery = false, CastShadow = false, Parent = m})
	local light = Instance.new("PointLight"); light.Color = color; light.Range = 18; light.Brightness = 1.6; light.Shadows = false; light.Parent = door
	local sign = K.mesh("SQ219", {Name = "Sign", Size = Vector3.new(9, 2.6, 0.7), CFrame = root * CFrame.new(0, 1.8 + H + 1.8, -0.2), Color = Color3.fromRGB(40, 32, 56), Parent = m})
	K.label(sign, Enum.NormalId.Front, {{Name = "Title", Text = title, Y = 0.08, H = 0.84, Stroke = color:Lerp(Color3.new(0, 0, 0), 0.55)}})
	local pad = root * CFrame.new(0, 0, -9.5)
	K.disc(11, 0.5, pad * CFrame.new(0, 0.3, 0), {Name = "Pad", Color = Color3.fromRGB(225, 238, 250), Material = Enum.Material.Ice, Parent = m})
	K.mesh("SQ102", {Name = "PadRing", Size = Vector3.new(12, 0.45, 12), CFrame = pad * CFrame.new(0, 0.45, 0), Color = color, Material = Enum.Material.Neon, Parent = m})
	m.PrimaryPart = K.zone(m, "Zone", Vector3.new(11, 10, 11), pad * CFrame.new(0, 5.5, 0), "PortalZone", attrs)
	K.part({Name = "LeavePoint", Size = Vector3.new(2, 1, 2), CFrame = root * CFrame.new(0, 3, -19), Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Parent = m})
	return m
end
```

Use **deep saturated colours** for Neon (`30,105,255`, `25,190,80`, `255,175,20`, `215,60,200`): with Bloom,
pastel neon turns white.

## Market stall (counter, gable roof with snow, sign, lanterns, floor pad + zone)

```lua
local function stall(parent, id, pos, faceTo, color, title, sub, prompt)
	local W, D, roofY, h = 13, 8, 9.8, 4.2
	local root = CFrame.lookAt(pos, faceTo)
	local m = Instance.new("Model"); m.Name = "Stand_" .. id; m.Parent = parent
	local wood, dark = Color3.fromRGB(150, 102, 66), Color3.fromRGB(105, 70, 46)
	K.mesh("SQ219", {Name = "Floor", Size = Vector3.new(W, 0.8, D), CFrame = root * CFrame.new(0, 0.4, 0), Color = Color3.fromRGB(190, 140, 92), Material = Enum.Material.WoodPlanks, Parent = m})
	K.part({Name = "BackWall", Size = Vector3.new(W - 1, 8, 0.8), CFrame = root * CFrame.new(0, 4.8, D / 2 - 0.6), Color = wood, Material = Enum.Material.WoodPlanks, Parent = m})
	for _, sx in ipairs({-1, 1}) do for _, sz in ipairs({-1, 1}) do
		K.mesh("SQ137", {Name = "Post", Size = Vector3.new(1, 9, 1), CFrame = root * CFrame.new(sx * (W / 2 - 0.8), 5.3, sz * (D / 2 - 0.8)), Color = dark, Material = Enum.Material.WoodPlanks, Parent = m})
	end end
	K.mesh("SQ221", {Name = "Counter", Size = Vector3.new(W - 2.5, 3.4, 2.2), CFrame = root * CFrame.new(0, 2.5, -D / 2 + 1.6), Color = wood, Material = Enum.Material.WoodPlanks, Parent = m})
	K.mesh("SQ219", {Name = "CounterTop", Size = Vector3.new(W - 2, 0.5, 2.8), CFrame = root * CFrame.new(0, 4.4, -D / 2 + 1.6), Color = color, Parent = m})
	local dd = D / 2 + 1.2
	K.part({Name = "RoofBase", Size = Vector3.new(W + 1, 0.4, D + 1), CFrame = root * CFrame.new(0, roofY - 0.2, 0), Color = dark, Parent = m})
	K.mesh("SQ189", {Name = "RoofFront", Size = Vector3.new(W + 2, h, dd), CFrame = root * CFrame.new(0, roofY + h / 2, -dd / 2), Color = color, Parent = m})
	K.mesh("SQ189", {Name = "RoofBack", Size = Vector3.new(W + 2, h, dd), CFrame = root * CFrame.new(0, roofY + h / 2, dd / 2) * CFrame.Angles(0, math.pi, 0), Color = color, Parent = m})
	K.mesh("SQ189", {Name = "SnowFront", Size = Vector3.new(W + 2.4, h, dd + 0.2), CFrame = root * CFrame.new(0, roofY + h / 2 + 0.55, -dd / 2 - 0.1), Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = m})
	K.mesh("SQ189", {Name = "SnowBack", Size = Vector3.new(W + 2.4, h, dd + 0.2), CFrame = root * CFrame.new(0, roofY + h / 2 + 0.55, dd / 2 + 0.1) * CFrame.Angles(0, math.pi, 0), Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = m})
	local sign = K.mesh("SQ219", {Name = "Sign", Size = Vector3.new(W - 1, 3.4, 0.7), CFrame = root * CFrame.new(0, roofY + h + 2.3, -0.2), Color = Color3.fromRGB(40, 32, 56), Parent = m})
	K.label(sign, Enum.NormalId.Front, {{Name = "Title", Text = title, Y = 0.04, H = 0.62}, {Name = "Subtitle", Text = sub, Y = 0.68, H = 0.28, Color = Color3.fromRGB(255, 226, 140)}})
	local pad = root * CFrame.new(0, 0, -D / 2 - 5.5)
	K.mesh("SQ219", {Name = "FloorPad", Size = Vector3.new(7, 0.35, 7), CFrame = pad * CFrame.new(0, 0.18, 0), Color = Color3.fromRGB(170, 178, 192), Parent = m})
	K.mesh("SQ358", {Name = "FloorPadTrim", Size = Vector3.new(7.4, 0.3, 7.4), CFrame = pad * CFrame.new(0, 0.3, 0), Color = color, Material = Enum.Material.Neon, CanCollide = false, Parent = m})
	m.PrimaryPart = K.zone(m, "Zone", Vector3.new(7, 8, 7), pad * CFrame.new(0, 4, 0), "StandZone", {StandId = id, PromptText = prompt})
	K.part({Name = "PromptAnchor", Size = Vector3.new(2, 2, 2), CFrame = root * CFrame.new(0, 5.5, -D / 2 + 1.6), Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Parent = m})
	return m
end
```

A column of stalls along a wall: `pos = (x, GY, z)`, `faceTo = (0, GY, z * 0.45)` turns each one slightly towards the middle.

## Low-poly pine (7 parts)

```lua
local function pine(parent, x, z, h, rng)
	local b = CFrame.new(x, K.groundY(x, z) - 0.4, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	local m = Instance.new("Model"); m.Name = "Pine"; m.Parent = parent
	K.mesh("SQ138", {Name = "Trunk", Size = Vector3.new(h * 0.09, h * 0.22, h * 0.09), CFrame = b * CFrame.new(0, h * 0.11, 0), Color = Color3.fromRGB(96, 64, 42), Material = Enum.Material.Wood, Parent = m})
	for i, t in ipairs({{0.64, 0.42, 0.14}, {0.5, 0.37, 0.38}, {0.34, 0.33, 0.6}}) do
		local w, th, y0 = h * t[1], h * t[2], h * t[3]
		local turn = CFrame.Angles(0, math.rad(i * 22), 0)
		K.mesh("SQ061", {Name = "Leaves" .. i, Size = Vector3.new(w, th, w), CFrame = b * CFrame.new(0, y0 + th / 2, 0) * turn, Color = Color3.fromRGB(34, 98, 66), Parent = m})
		K.mesh("SQ061", {Name = "Snow" .. i, Size = Vector3.new(w * 0.52, th * 0.44, w * 0.52), CFrame = b * CFrame.new(0, y0 + th * 0.78 + 0.05, 0) * turn, Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = m})
	end
end
```

Forest band around a rectangle: walk the perimeter at offsets 7, 16, 25, 34 studs outside the fence,
one tree every 8.5–13 studs, jitter ±3, height 16–32 (taller further out). ~240 trees ≈ 1,700 parts.

## Christmas tree (tiers, snow tips, neon garland spiral, ornaments, star, presents)

```lua
local base = Vector3.new(52, GY, -2)
K.mesh("SQ362", {Name = "SnowMound", Size = Vector3.new(24, 2.4, 24), CFrame = CFrame.new(base + Vector3.new(0, 0.2, 0)), Color = SNOW, Material = Enum.Material.Snow, Parent = T})
for i, t in ipairs({{19, 9, 3.5}, {15.5, 8.5, 8.5}, {11.5, 7.5, 13.5}, {7.5, 6.5, 18}}) do -- width, height, base y
	local cf = CFrame.new(base + Vector3.new(0, t[3] + t[2] / 2, 0)) * CFrame.Angles(0, math.rad(i * 17), 0)
	K.mesh("SQ062", {Name = "Tier" .. i, Size = Vector3.new(t[1], t[2], t[1]), CFrame = cf, Color = Color3.fromRGB(40, 122, 76), Parent = T})
end
for k = 0, 150 do -- garland: beads on a cone spiral, 4.5 turns
	local f = k / 150; local y = 4.5 + 19 * f; local r = 9.4 * (1 - f) + 1.2; local a = f * math.pi * 9
	K.mesh("SQ126", {Name = "Bead", Size = Vector3.new(0.55, 0.55, 0.55), CFrame = CFrame.new(base + Vector3.new(math.sin(a) * r, y, math.cos(a) * r)), Color = Color3.fromRGB(255, 220, 110), Material = Enum.Material.Neon, CanCollide = false, CastShadow = false, Parent = T})
end
K.mesh("SQ139", {Name = "Star", Size = Vector3.new(4.2, 1, 4.2), CFrame = CFrame.new(base + Vector3.new(0, 26.6, 0)) * CFrame.Angles(0, math.rad(-90), 0) * UP, Color = Color3.fromRGB(255, 200, 70), Material = Enum.Material.Neon, Parent = T})
```

## Mountains (outside the walls)

```lua
for a = 0, 359, 20 do
	local r = rng:NextNumber(150, 195)
	local x, z = math.sin(math.rad(a)) * r * 1.15, -math.cos(math.rad(a)) * r
	local w, h = rng:NextNumber(70, 110), rng:NextNumber(60, 95)
	local key = ({"SQ416", "SQ415", "SQ414", "SQ413", "SQ441", "SQ440"})[a // 20 % 6 + 1]
	local cf = CFrame.new(x, K.groundY(x, z) + h * 0.42, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
	K.mesh(key, {Name = "Rock", Size = Vector3.new(w, h, w), CFrame = cf, Color = Color3.fromRGB(122, 128, 142), Material = Enum.Material.Slate, CanCollide = false, Parent = M})
	K.mesh(key, {Name = "SnowCap", Size = Vector3.new(w * 0.7, h * 0.62, w * 0.72), CFrame = cf * CFrame.new(0, h * 0.24, 0), Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = M})
end
```

## Fence line with snow caps

```lua
local function fenceLine(parent, a, b) -- a, b at ground height
	local len = (b - a).Magnitude
	local n = math.max(1, math.round(len / 6))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		K.mesh("SQ219", {Name = "Post", Size = Vector3.new(1.2, 5, 1.2), CFrame = CFrame.new(p + Vector3.new(0, 2.5, 0)), Color = Color3.fromRGB(112, 74, 48), Material = Enum.Material.WoodPlanks, Parent = parent})
		K.mesh("SQ362", {Name = "PostSnow", Size = Vector3.new(1.5, 0.6, 1.5), CFrame = CFrame.new(p + Vector3.new(0, 5.15, 0)), Color = SNOW, Material = Enum.Material.Snow, CanCollide = false, Parent = parent})
	end
	for _, y in ipairs({1.8, 3.8}) do
		K.part({Name = "Rail", Size = Vector3.new(0.5, 0.7, len), CFrame = CFrame.lookAt((a + b) / 2 + Vector3.new(0, y, 0), b + Vector3.new(0, y, 0)), Color = Color3.fromRGB(150, 102, 66), Material = Enum.Material.WoodPlanks, Parent = parent})
	end
end
-- then: K.wallBox(Boundaries, Vector3.new(0, GY, 0), HX + 2, HZ + 2, 80, true)
```

## Spawn pads, leaderboard, snowfall

```lua
-- spawn pad: SpawnLocation as a flat cylinder (no forcefield) + neon ring
local sp = K.disc(8.5, 0.6, CFrame.new(x, GY + 0.3, z), {Class = "SpawnLocation", Name = "Spawn1", Color = Color3.fromRGB(214, 226, 240), Duration = 0, Neutral = true, AllowTeamChangeOnTouch = false, Parent = Spawns})
for _, c in ipairs(sp:GetChildren()) do c:Destroy() end -- template decals, if any

-- leaderboard panel: tag + Stat attribute, SurfaceGui with Title / Header / List (UIListLayout) / Empty
local panel = K.part({Name = "Panel", Size = Vector3.new(22, 9, 0.3), CFrame = root * CFrame.new(0, 7, -0.3), Color = Color3.fromRGB(34, 28, 48), Parent = m, Tags = {"Leaderboard"}, Attributes = {Stat = "TopPlayers"}})

-- snowfall without scripts: one invisible volume over the play area
local vol = K.part({Name = "SnowfallVolume", Size = Vector3.new(180, 1, 144), CFrame = CFrame.new(0, GY + 60, 0), Transparency = 1, CanCollide = false, CanTouch = false, CanQuery = false, Parent = FX})
local pe = Instance.new("ParticleEmitter"); pe.Texture = "rbxassetid://242109931" -- soft round flake (IMAGE id)
pe.Shape = Enum.ParticleEmitterShape.Box; pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume; pe.EmissionDirection = Enum.NormalId.Bottom
pe.Rate = 130; pe.Lifetime = NumberRange.new(9, 12); pe.Speed = NumberRange.new(5, 8); pe.Size = NumberSequence.new(0.35, 0.6); pe.Parent = vol
```

## Winter lighting preset

ClockTime 15.3, GeographicLatitude 48, Brightness 2.6, OutdoorAmbient (150,165,195) for cool shadows,
ColorShift_Top (255,232,205), EnvironmentDiffuse 0.6 / Specular 0.7; Atmosphere Density 0.32 Haze 1.6
Color (214,228,245) Decay (145,170,205); Bloom 0.6/24/threshold 1.5; SunRays 0.06; ColorCorrection
+0.08 contrast, +0.12 saturation, tint (246,250,255); DepthOfField off. `Lighting.Technology` must be
set by hand (Future).
