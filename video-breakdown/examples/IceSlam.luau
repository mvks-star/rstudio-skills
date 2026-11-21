local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local IceSlam = {}

local TEX = {
	Glow = "rbxassetid://867619398",
	Flash = "rbxassetid://2512988643",
	Ring = "rbxassetid://12362800153",
	SoftRing = "rbxassetid://1266170131",
	Sparkle = "rbxassetid://8180428772",
	Twinkle = "rbxassetid://12363772445",
	Chip = "rbxassetid://8187306581",
	Mist = "rbxassetid://7216851605",
	Crack = "rbxassetid://7994629852",
}

local COLOR = {
	Deep = Color3.fromRGB(30, 95, 216),
	Mid = Color3.fromRGB(80, 160, 245),
	Light = Color3.fromRGB(181, 213, 228),
	White = Color3.fromRGB(232, 247, 252),
}

IceSlam.Settings = {
	Spikes = 10,
	Radius = 3.2,
	MinHeight = 2.6,
	MaxHeight = 5,
	WindUp = 0.45,
	Hold = 0.55,
	Shake = 0.3,
	Life = 2.4,
}

local PEAK = Vector3.new(1, 0, -1)

local function seq(points)
	local keys = {}
	for _, point in points do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2]))
	end
	return NumberSequence.new(keys)
end

local function emitter(parent: Instance, props)
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.LightInfluence = 0
	e.Rate = 0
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

local function crystal(height: number, width: number, base: Color3, tip: Color3): Model
	local model = Instance.new("Model")
	model.Name = "Crystal"
	local half = width / 2
	for i = 0, 3 do
		local wedge = Instance.new("CornerWedgePart")
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.CanQuery = false
		wedge.CanTouch = false
		wedge.CastShadow = false
		wedge.Material = Enum.Material.Glass
		wedge.Transparency = 0.08
		wedge.Size = Vector3.new(half, height, half)
		wedge.Color = if i % 2 == 0 then base else tip
		local turn = CFrame.Angles(0, math.rad(90 * i), 0)
		local offset = -Vector3.new(PEAK.X * half / 2, -height / 2, PEAK.Z * half / 2)
		wedge.CFrame = turn * CFrame.new(offset)
		wedge.Parent = model
	end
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
	local function at(t: number, fn)
		task.delay(t / speed, fn)
	end
	local function tween(object: Instance, time: number, style, props)
		local t = TweenService:Create(object, TweenInfo.new(time / speed, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end

	local root = Instance.new("Part")
	root.Name = "IceSlam"
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = Vector3.one
	root.CFrame = CFrame.new(position)
	local ground = Instance.new("Attachment")
	ground.Position = Vector3.new(0, 0.05, 0)
	ground.Parent = root
	local center = Instance.new("Attachment")
	center.Position = Vector3.new(0, 0.6 * scale, 0)
	center.Parent = root
	local light = Instance.new("PointLight")
	light.Color = COLOR.Light
	light.Range = 16 * scale
	light.Brightness = 0
	light.Parent = center

	local flat = { Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.01), TimeScale = math.min(speed, 1) }
	local function flatEmitter(props)
		local merged = table.clone(flat)
		for k, v in props do
			merged[k] = v
		end
		return emitter(ground, merged)
	end

	local gather = flatEmitter({ Texture = TEX.SoftRing, Color = ColorSequence.new(COLOR.Mid), LightEmission = 1, Lifetime = NumberRange.new(0.3), Size = seq({ { 0, 3.2 * scale }, { 1, 0.6 * scale } }), Transparency = seq({ { 0, 1 }, { 0.3, 0.2 }, { 1, 0.6 } }) })
	local orb = emitter(center, { Texture = TEX.Glow, Color = ColorSequence.new(COLOR.White, COLOR.Mid), LightEmission = 1, Lifetime = NumberRange.new(s.WindUp), Speed = NumberRange.new(0.6 * scale), EmissionDirection = Enum.NormalId.Top, Size = seq({ { 0, 0.3 * scale }, { 0.8, 1.4 * scale }, { 1, 0.4 * scale } }), Transparency = seq({ { 0, 0.4 }, { 1, 0 } }), TimeScale = math.min(speed, 1) })
	local flash = emitter(center, { Texture = TEX.Flash, Color = ColorSequence.new(COLOR.White), LightEmission = 1, Lifetime = NumberRange.new(0.18), Speed = NumberRange.new(0), Size = seq({ { 0, 6 * scale }, { 1, 9 * scale } }), Transparency = seq({ { 0, 0 }, { 1, 1 } }), Rotation = NumberRange.new(0, 360), TimeScale = math.min(speed, 1) })
	local wave = flatEmitter({ Texture = TEX.Ring, Color = ColorSequence.new(COLOR.White), LightEmission = 1, Lifetime = NumberRange.new(0.4), Size = seq({ { 0, 2 * scale }, { 1, 15 * scale } }), Transparency = seq({ { 0, 0 }, { 0.6, 0.3 }, { 1, 1 } }) })
	local halo = flatEmitter({ Texture = TEX.SoftRing, Color = ColorSequence.new(COLOR.Light), LightEmission = 0.8, Lifetime = NumberRange.new(0.9), Size = seq({ { 0, 6 * scale }, { 1, 9.5 * scale } }), Transparency = seq({ { 0, 0.2 }, { 1, 1 } }) })
	local frost = flatEmitter({ Texture = TEX.Crack, Color = ColorSequence.new(COLOR.Light), LightEmission = 0.3, Lifetime = NumberRange.new(1.9), Size = seq({ { 0, 7 * scale }, { 0.1, 9 * scale }, { 1, 9 * scale } }), Transparency = seq({ { 0, 0.15 }, { 0.7, 0.4 }, { 1, 1 } }), Rotation = NumberRange.new(0, 360) })
	local mist = emitter(ground, { Texture = TEX.Mist, Color = ColorSequence.new(COLOR.White, COLOR.Light), LightEmission = 0.2, Lifetime = NumberRange.new(0.8, 1.2), Speed = NumberRange.new(6 * scale, 9 * scale), SpreadAngle = Vector2.new(85, 85), EmissionDirection = Enum.NormalId.Top, Drag = 5, Acceleration = Vector3.new(0, 1, 0), Size = seq({ { 0, 1.5 * scale }, { 1, 4 * scale } }), Transparency = seq({ { 0, 0.45 }, { 1, 1 } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), TimeScale = math.min(speed, 1) })
	local glint = emitter(center, { Texture = TEX.Twinkle, Color = ColorSequence.new(COLOR.White), LightEmission = 1, Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(3 * scale, 7 * scale), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Drag = 3, Size = seq({ { 0, 0.7 * scale }, { 1, 0 } }), Rotation = NumberRange.new(0, 360), TimeScale = math.min(speed, 1) })

	local spikes = {}
	local count = s.Spikes
	for i = 0, count do
		local isCenter = i == 0
		local angle = (i / count) * math.pi * 2 + (math.random() - 0.5) * 0.4
		local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local radius = if isCenter then 0 else s.Radius * (0.45 + math.random() * 0.55) * scale
		local height = (if isCenter then s.MaxHeight * 1.25 else s.MinHeight + math.random() * (s.MaxHeight - s.MinHeight)) * scale
		local width = height * (0.26 + math.random() * 0.08)
		local tilt = if isCenter then math.rad(4) else math.rad(18 + math.random() * 22)
		local base = position + dir * radius - Vector3.new(0, 0.3 * scale, 0)
		local pose = CFrame.lookAt(base, base + dir) * CFrame.Angles(-tilt, 0, 0) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
		local model = crystal(height, width, if math.random() < 0.5 then COLOR.Deep else COLOR.Mid, COLOR.Light)
		model:PivotTo(pose)
		model:ScaleTo(0.02)
		local tipAttachment = Instance.new("Attachment")
		tipAttachment.WorldPosition = pose.Position + pose.UpVector * height * 0.6
		tipAttachment.Parent = root
		table.insert(spikes, { Model = model, Pose = pose, Delay = (if isCenter then 0 else 0.015 * i), Tip = tipAttachment })
	end
	local chips = {}
	for _, spike in spikes do
		table.insert(chips, emitter(spike.Tip, { Texture = TEX.Chip, Color = ColorSequence.new(COLOR.Light, COLOR.Mid), LightEmission = 0.5, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(6 * scale, 12 * scale), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -35 * scale, 0), Drag = 1, Size = seq({ { 0, 0.45 * scale }, { 1, 0.15 * scale } }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-300, 300), TimeScale = math.min(speed, 1) }))
		table.insert(chips, emitter(spike.Tip, { Texture = TEX.Sparkle, Color = ColorSequence.new(COLOR.White), LightEmission = 1, Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(2 * scale, 5 * scale), SpreadAngle = Vector2.new(180, 180), Size = seq({ { 0, 0.8 * scale }, { 1, 0 } }), TimeScale = math.min(speed, 1) }))
	end

	local fxFolder = folder()
	root.Parent = fxFolder

	gather:Emit(3)
	at(0.15, function()
		gather:Emit(2)
	end)
	orb:Emit(1)
	tween(light, s.WindUp, Enum.EasingStyle.Quad, { Brightness = 1.5 })

	at(s.WindUp, function()
		flash:Emit(1)
		wave:Emit(1)
		halo:Emit(1)
		frost:Emit(1)
		mist:Emit(14)
		glint:Emit(10)
		light.Brightness = 7
		tween(light, 0.6, Enum.EasingStyle.Quad, { Brightness = 1 })
		shake(s.Shake * scale, 0.18 / speed)
		for _, spike in spikes do
			spike.Model.Parent = fxFolder
			local value = Instance.new("NumberValue")
			value.Value = 0
			local connection = value:GetPropertyChangedSignal("Value"):Connect(function()
				local sc = math.max(value.Value, 0.02)
				spike.Model:ScaleTo(sc)
				spike.Model:PivotTo(spike.Pose)
			end)
			task.delay(spike.Delay / speed, function()
				local t = TweenService:Create(value, TweenInfo.new(0.22 / speed, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Value = 1 })
				t:Play()
				t.Completed:Once(function()
					connection:Disconnect()
					value:Destroy()
				end)
			end)
		end
	end)

	at(s.WindUp + s.Hold, function()
		for _, e in chips do
			e:Emit(if e.Texture == TEX.Chip then 8 else 4)
		end
		glint:Emit(8)
		mist:Emit(6)
		for _, spike in spikes do
			local up = spike.Pose.UpVector
			for _, part in spike.Model:GetChildren() do
				if part:IsA("BasePart") then
					local fling = (part.Position - position) * Vector3.new(1, 0, 1)
					local target = part.CFrame + (fling.Unit * 1.5 + up * 0.8) * scale
					tween(part, 0.35, Enum.EasingStyle.Quad, { CFrame = target * CFrame.Angles(math.random() * 2, math.random() * 2, 0), Size = part.Size * 0.3, Transparency = 1 })
				end
			end
			task.delay(0.4 / speed, function()
				spike.Model:Destroy()
			end)
		end
		tween(light, 0.5, Enum.EasingStyle.Quad, { Brightness = 0 })
	end)

	Debris:AddItem(root, s.Life / speed)
	return root
end

return IceSlam
