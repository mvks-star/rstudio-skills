local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local IceSlam = {}

local TEX = {
	Ring = "rbxassetid://126034245450101",
	FrostMist = "rbxassetid://125731804949428",
	CrystalMist = "rbxassetid://18451844545",
	Shard = "rbxassetid://73183723808058",
	Star = "rbxassetid://90431684950883",
	Frost = "rbxassetid://133177921955501",
}

local COLOR = {
	Deep = Color3.fromRGB(52, 112, 196),
	Body = Color3.fromRGB(128, 186, 228),
	Tip = Color3.fromRGB(236, 247, 255),
	Frost = Color3.fromRGB(205, 228, 240),
	Glow = Color3.fromRGB(210, 238, 255),
}

IceSlam.Settings = {
	Spikes = 10,
	Radius = 3.4,
	MinHeight = 2.6,
	MaxHeight = 5,
	WindUp = 0.45,
	Hold = 0.6,
	BreakSpread = 0.16,
	Linger = 1.1,
	FadeOut = 0.6,
	Shake = 0.2,
	ShardGravity = 62,
}

local PEAK = Vector3.new(1, 0, -1)

local function seq(points)
	local keys = {}
	for _, point in points do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2]))
	end
	return NumberSequence.new(keys)
end

local function noPhysics(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
end

local function emitter(parent: Instance, props)
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Rate = 0
	e.LightInfluence = 0
	for key, value in props do
		e[key] = value
	end
	e.Parent = parent
	return e
end

local function folder(): Folder
	local found = workspace:FindFirstChild("IceSlamFX")
	if found then
		return found
	end
	local f = Instance.new("Folder")
	f.Name = "IceSlamFX"
	f.Parent = workspace
	return f
end

local function pyramid(model: Model, base: CFrame, height: number, width: number, colorA: Color3, colorB: Color3)
	local half = width / 2
	for i = 0, 3 do
		local wedge = Instance.new("CornerWedgePart")
		noPhysics(wedge)
		wedge.Material = Enum.Material.SmoothPlastic
		wedge.Size = Vector3.new(half, height, half)
		wedge.Color = if i % 2 == 0 then colorA else colorB
		local offset = -Vector3.new(PEAK.X * half / 2, -height / 2, PEAK.Z * half / 2)
		wedge.CFrame = base * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(offset)
		wedge.Parent = model
	end
end

local function crystal(height: number, width: number, simple: boolean?): Model
	local model = Instance.new("Model")
	model.Name = "Crystal"
	pyramid(model, CFrame.new(), height, width, COLOR.Deep, COLOR.Body)
	if simple then
		model.WorldPivot = CFrame.new()
		return model
	end
	local tipHeight = height * 0.24
	pyramid(model, CFrame.new(0, height - tipHeight - 0.02, 0), tipHeight + 0.02, width * 0.24 + 0.02, COLOR.Tip, COLOR.Body)
	model.WorldPivot = CFrame.new()
	return model
end

local function shake(strength: number, duration: number)
	local camera = workspace.CurrentCamera
	if not camera or strength <= 0 then
		return
	end
	local started = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local alpha = (os.clock() - started) / duration
		if alpha >= 1 then
			connection:Disconnect()
			return
		end
		local power = strength * (1 - alpha)
		camera.CFrame *= CFrame.new((math.random() - 0.5) * power, (math.random() - 0.5) * power, 0)
	end)
end

function IceSlam.Play(position: Vector3, opts)
	opts = opts or {}
	local s = IceSlam.Settings
	local speed = math.clamp(opts.speed or 1, 0.05, 4)
	local scale = opts.scale or 1
	local timeScale = math.min(speed, 1)
	local hitTime = s.WindUp
	local breakTime = s.WindUp + s.Hold
	local endTime = breakTime + s.BreakSpread + s.Linger
	local fxFolder = folder()

	local function at(t: number, fn)
		task.delay(t / speed, fn)
	end
	local function tween(object: Instance, time: number, style, direction, props)
		local t = TweenService:Create(object, TweenInfo.new(time / speed, style, direction), props)
		t:Play()
		return t
	end

	local root = Instance.new("Part")
	root.Name = "IceSlam"
	noPhysics(root)
	root.Transparency = 1
	root.Size = Vector3.one
	root.CFrame = CFrame.new(position)
	local ground = Instance.new("Attachment")
	ground.Position = Vector3.new(0, 0.05, 0)
	ground.Parent = root
	local center = Instance.new("Attachment")
	center.Position = Vector3.new(0, 0.8 * scale, 0)
	center.Parent = root
	local light = Instance.new("PointLight")
	light.Color = COLOR.Glow
	light.Range = 12 * scale
	light.Brightness = 0
	light.Shadows = false
	light.Parent = center

	local function flatEmitter(props)
		props.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		props.EmissionDirection = Enum.NormalId.Top
		props.Speed = NumberRange.new(0.01)
		props.TimeScale = timeScale
		return emitter(ground, props)
	end

	local closing = flatEmitter({ Texture = TEX.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Body), LightEmission = 1, Lifetime = NumberRange.new(s.WindUp), Size = seq({ { 0, 9 * scale }, { 1, 1.5 * scale } }), Transparency = seq({ { 0, 1 }, { 0.25, 0.35 }, { 1, 0.1 } }) })
	local ring = flatEmitter({ Texture = TEX.Ring, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Tip), LightEmission = 1, Lifetime = NumberRange.new(0.55), Size = seq({ { 0, 3 * scale }, { 1, 16 * scale } }), Transparency = seq({ { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } }) })
	local frost = flatEmitter({ Texture = TEX.Frost, Color = ColorSequence.new(COLOR.Frost), LightEmission = 0.2, Lifetime = NumberRange.new(endTime - hitTime + s.FadeOut), Size = seq({ { 0, 6 * scale }, { 0.04, 10 * scale }, { 1, 10 * scale } }), Transparency = seq({ { 0, 0.05 }, { 0.75, 0.05 }, { 1, 1 } }), Rotation = NumberRange.new(0, 360) })
	local star = emitter(center, { Texture = TEX.Star, Color = ColorSequence.new(COLOR.Tip), LightEmission = 1, Lifetime = NumberRange.new(0.15), Speed = NumberRange.new(0), Size = seq({ { 0, 14 * scale }, { 1, 4 * scale } }), Transparency = seq({ { 0, 0 }, { 1, 1 } }), Rotation = NumberRange.new(0, 90), TimeScale = timeScale })
	local mist = emitter(ground, { Texture = TEX.FrostMist, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Tip), LightEmission = 0.15, Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(4 * scale, 7 * scale), SpreadAngle = Vector2.new(80, 80), EmissionDirection = Enum.NormalId.Top, Drag = 4, Size = seq({ { 0, 2 * scale }, { 1, 4.5 * scale } }), Transparency = seq({ { 0, 0.35 }, { 1, 1 } }), Rotation = NumberRange.new(0, 360), TimeScale = timeScale })
	local dust = emitter(center, { Texture = TEX.CrystalMist, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Glow), LightEmission = 0.6, Lifetime = NumberRange.new(0.8), Speed = NumberRange.new(1 * scale, 3 * scale), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 3 * scale }, { 1, 5 * scale } }), Transparency = seq({ { 0, 0.3 }, { 1, 1 } }), TimeScale = timeScale })

	local function burstAt(worldPos: Vector3)
		local a = Instance.new("Attachment")
		a.WorldPosition = worldPos
		a.Parent = root
		local shards = emitter(a, { Texture = TEX.Shard, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Tip, COLOR.Body), LightEmission = 0.4, Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(5 * scale, 10 * scale), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -s.ShardGravity * scale, 0), Size = seq({ { 0, 0.9 * scale }, { 1, 0.3 * scale } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-200, 200), TimeScale = timeScale })
		local glint = emitter(a, { Texture = TEX.Star, Color = ColorSequence.new(COLOR.Tip), LightEmission = 1, Lifetime = NumberRange.new(0.12), Speed = NumberRange.new(0), Size = seq({ { 0, 2.6 * scale }, { 1, 0 } }), Rotation = NumberRange.new(0, 90), TimeScale = timeScale })
		local puff = emitter(a, { Texture = TEX.FrostMist, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Color = ColorSequence.new(COLOR.Tip), LightEmission = 0.1, Lifetime = NumberRange.new(0.6), Speed = NumberRange.new(1 * scale, 2 * scale), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 1.2 * scale }, { 1, 2.4 * scale } }), Transparency = seq({ { 0, 0.45 }, { 1, 1 } }), TimeScale = timeScale })
		shards:Emit(6)
		glint:Emit(1)
		puff:Emit(1)
	end

	local leftovers = {}
	local function keep(part: BasePart)
		table.insert(leftovers, part)
	end

	local spikes = {}
	for i = 0, s.Spikes do
		local isCenter = i == 0
		local angle = (i / s.Spikes) * math.pi * 2 + (math.random() - 0.5) * 0.4
		local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local radius = if isCenter then 0 else s.Radius * (0.45 + math.random() * 0.55) * scale
		local height = (if isCenter then s.MaxHeight * 1.25 else s.MinHeight + math.random() * (s.MaxHeight - s.MinHeight)) * scale
		local width = height * (0.28 + math.random() * 0.08)
		local tilt = if isCenter then math.rad(4) else math.rad(18 + math.random() * 22)
		local base = position + dir * radius - Vector3.new(0, 0.25 * scale, 0)
		local pose = CFrame.lookAt(base, base + dir) * CFrame.Angles(-tilt, 0, 0) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		table.insert(spikes, { Pose = pose, Height = height, Width = width, Radius = radius, Grow = if isCenter then 0 else 0.012 * i })
	end

	root.Parent = fxFolder

	local orb = Instance.new("Part")
	orb.Name = "Comet"
	noPhysics(orb)
	orb.Shape = Enum.PartType.Ball
	orb.Material = Enum.Material.Neon
	orb.Color = COLOR.Glow
	orb.Size = Vector3.one * 1.1 * scale
	orb.CFrame = CFrame.new(position + Vector3.new(0, 9 * scale, 0))
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.4, 0)
	a0.Parent = orb
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.4, 0)
	a1.Parent = orb
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(COLOR.Glow)
	trail.LightEmission = 1
	trail.Lifetime = 0.15 / speed
	trail.Transparency = seq({ { 0, 0.2 }, { 1, 1 } })
	trail.Parent = orb
	orb.Parent = fxFolder

	closing:Emit(1)
	tween(light, s.WindUp, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Brightness = 0.8 })
	tween(orb, s.WindUp, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { CFrame = CFrame.new(position + Vector3.new(0, 0.4 * scale, 0)) })

	at(hitTime, function()
		orb:Destroy()
		light.Brightness = 3
		tween(light, 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Brightness = 0 })
		ring:Emit(1)
		at(0.06, function()
			ring:Emit(1)
		end)
		frost:Emit(1)
		star:Emit(1)
		mist:Emit(7)
		dust:Emit(3)
		shake(s.Shake * scale, 0.15 / speed)

		local dome = Instance.new("Part")
		noPhysics(dome)
		dome.Shape = Enum.PartType.Ball
		dome.Material = Enum.Material.Neon
		dome.Color = COLOR.Tip
		dome.Size = Vector3.one * 2 * scale
		dome.CFrame = CFrame.new(position)
		dome.Parent = fxFolder
		tween(dome, 0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Size = Vector3.one * 8 * scale, Transparency = 1 })
		Debris:AddItem(dome, 0.15 / speed)

		for i = 1, 16 do
			local angle = (i / 16) * math.pi * 2 + math.random() * 0.2
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local line = Instance.new("Part")
			noPhysics(line)
			line.Material = Enum.Material.Neon
			line.Color = COLOR.Tip
			local length = (2.5 + math.random() * 2) * scale
			line.Size = Vector3.new(0.12, 0.12, length) * Vector3.new(scale, scale, 1)
			local start = position + dir * 1.5 * scale + Vector3.new(0, 0.3 + math.random() * 1.2, 0) * scale
			line.CFrame = CFrame.lookAt(start, start + dir)
			line.Parent = fxFolder
			tween(line, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { CFrame = line.CFrame + dir * 6 * scale, Size = Vector3.new(0.02, 0.02, length * 0.3), Transparency = 1 })
			Debris:AddItem(line, 0.3 / speed)
		end

		for _, spike in spikes do
			local model = crystal(spike.Height, spike.Width)
			model:PivotTo(spike.Pose)
			model:ScaleTo(0.02)
			model.Parent = fxFolder
			spike.Model = model
			local value = Instance.new("NumberValue")
			local connection = value:GetPropertyChangedSignal("Value"):Connect(function()
				if model.Parent then
					model:ScaleTo(math.max(value.Value, 0.02))
					model:PivotTo(spike.Pose)
				end
			end)
			task.delay(spike.Grow / speed, function()
				local t = tween(value, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Value = 1 })
				t.Completed:Once(function()
					connection:Disconnect()
					value:Destroy()
				end)
			end)
		end

		for _ = 1, 12 do
			local angle = math.random() * math.pi * 2
			local spot = position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (2 + math.random() * 3.5) * scale
			local h = (0.35 + math.random() * 0.5) * scale
			local small = crystal(h, h * 0.45, true)
			small:PivotTo(CFrame.new(spot - Vector3.new(0, 0.05, 0)) * CFrame.Angles(math.rad(math.random(-25, 25)), math.random() * 6.28, math.rad(math.random(-25, 25))))
			small.Parent = fxFolder
			for _, p in small:GetChildren() do
				keep(p)
			end
		end
	end)

	local maxRadius = s.Radius * scale
	for _, spike in spikes do
		local delay = breakTime + s.BreakSpread * (spike.Radius / maxRadius)
		at(delay, function()
			local model = spike.Model
			if not model or not model.Parent then
				return
			end
			for _, p in model:GetChildren() do
				p.Material = Enum.Material.Neon
				p.Color = COLOR.Tip
			end
			at(0.045, function()
				model:Destroy()
				local stump = crystal(spike.Height * (0.24 + math.random() * 0.08), spike.Width)
				stump:PivotTo(spike.Pose)
				stump.Parent = fxFolder
				for _, p in stump:GetChildren() do
					keep(p)
				end
				local up = spike.Pose.UpVector
				burstAt(spike.Pose.Position + up * spike.Height * 0.55)
				for k = 1, math.random(3, 7) do
					local shard = Instance.new("CornerWedgePart")
					shard.Material = Enum.Material.SmoothPlastic
					shard.Color = if k % 2 == 0 then COLOR.Body else COLOR.Tip
					shard.CastShadow = false
					shard.CanQuery = false
					shard.CanTouch = false
					local size = spike.Width * (0.25 + math.random() * 0.2)
					shard.Size = Vector3.new(size, size * 1.6, size)
					shard.CFrame = CFrame.new(spike.Pose.Position + up * spike.Height * (0.3 + math.random() * 0.6)) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
					shard.Parent = fxFolder
					local out = (shard.Position - position) * Vector3.new(1, 0, 1)
					out = if out.Magnitude > 0.01 then out.Unit else Vector3.xAxis
					shard.AssemblyLinearVelocity = out * (3 + math.random() * 4) * scale + Vector3.new(0, 8 + math.random() * 5, 0) * scale
					shard.AssemblyAngularVelocity = Vector3.new(math.random(-12, 12), math.random(-12, 12), math.random(-12, 12))
					local attachment = Instance.new("Attachment")
					attachment.Parent = shard
					local lift = Instance.new("VectorForce")
					lift.Attachment0 = attachment
					lift.RelativeTo = Enum.ActuatorRelativeTo.World
					lift.ApplyAtCenterOfMass = true
					lift.Force = Vector3.new(0, shard.AssemblyMass * (workspace.Gravity - s.ShardGravity), 0)
					lift.Parent = shard
					keep(shard)
				end
			end)
		end)
	end

	at(endTime, function()
		for _, p in leftovers do
			if p.Parent then
				tween(p, s.FadeOut, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Transparency = 1 })
			end
		end
		at(s.FadeOut + 0.05, function()
			for _, p in leftovers do
				if p.Parent then
					local model = p.Parent
					p:Destroy()
					if model:IsA("Model") and #model:GetChildren() == 0 then
						model:Destroy()
					end
				end
			end
			root:Destroy()
		end)
	end)

	return root
end

return IceSlam
