--!strict
-- VFXKit: build particle / beam / hologram effects from data presets, at edit time or at runtime.
-- Install: ReplicatedStorage.VFXKit (this ModuleScript) with children VFXPresets and VFXTextures.
--
--   local VFX = require(ReplicatedStorage.VFXKit)
--   VFX.play("GiftBurst", hitPosition, { color = Color3.fromRGB(255, 60, 60), scale = 1.5 })  -- one-shot
--   local aura = VFX.loop("RebirthAura", pad)                                                 -- persistent
--   VFX.beam(a0, a1, "Chevron", { Color = ColorSequence.new(Color3.new(1, 0.8, 0)) })
--   VFX.hologram(part, "HexGrid", Color3.fromRGB(0, 200, 255))
--   VFX.tex("RG012") --> "rbxassetid://12362801498"
--
-- Item extras (not real properties): EmitCount (burst size), delay (seconds before this item emits),
-- flat (true = lie flat on the ground: Orientation VelocityPerpendicular, emitted straight up, no speed).

local Debris = game:GetService("Debris")

local Presets = require(script:WaitForChild("VFXPresets")) :: any
local Textures = require(script:WaitForChild("VFXTextures")) :: { [string]: number }

local VFX = {}
VFX.Presets = Presets
VFX.Textures = Textures

local EXTRA = { class = true, name = true, EmitCount = true, delay = true, flat = true, tex = true }

-- "RG012" / 12345 / "rbxassetid://123" -> "rbxassetid://..."
function VFX.tex(key: string | number): string
	if typeof(key) == "number" then return "rbxassetid://" .. key end
	local s = key :: string
	if Textures[s] then return "rbxassetid://" .. Textures[s] end
	if s:match("^%d+$") then return "rbxassetid://" .. s end
	return s
end

local function resolve(preset: any): any
	if typeof(preset) == "string" then
		local p = Presets[preset]
		assert(p, "VFXKit: unknown preset " .. preset)
		return p
	end
	return preset
end

-- create one instance from an item table
function VFX.make(item: { [string]: any }, parent: Instance?): Instance
	local inst = Instance.new(item.class)
	inst.Name = item.name or item.class
	for k, v in item do
		if EXTRA[k] then continue end
		if k == "Texture" and typeof(v) == "string" and Textures[v] then v = VFX.tex(v) end
		local ok, err = pcall(function() (inst :: any)[k] = v end)
		if not ok then
			-- enums given as strings
			local okEnum = pcall(function() (inst :: any)[k] = (Enum :: any)[k][v] end)
			if not okEnum then
				local prop = (inst :: any)[k]
				if typeof(prop) == "EnumItem" then (inst :: any)[k] = (prop.EnumType :: any)[v] else warn("VFXKit", item.class, k, err) end
			end
		end
	end
	if item.flat and inst:IsA("ParticleEmitter") then
		inst.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		inst.EmissionDirection = Enum.NormalId.Top
		inst.Speed = NumberRange.new(0.001)
		inst.SpreadAngle = Vector2.zero
	end
	if item.EmitCount then inst:SetAttribute("EmitCount", item.EmitCount) end
	if item.delay then inst:SetAttribute("Delay", item.delay) end
	if parent then inst.Parent = parent end
	return inst
end

local function scaleNS(ns: NumberSequence, k: number): NumberSequence
	local t = {}
	for _, p in ns.Keypoints do t[#t + 1] = NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k) end
	return NumberSequence.new(t)
end

-- tint everything in a container (emitters, beams, trails, lights)
function VFX.recolor(container: Instance, color: Color3 | ColorSequence)
	local cs = if typeof(color) == "Color3" then ColorSequence.new(color) else color
	local c3 = if typeof(color) == "Color3" then color else (color :: ColorSequence).Keypoints[1].Value
	for _, d in container:GetDescendants() do
		if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
			if d:GetAttribute("KeepColor") then continue end
			(d :: any).Color = cs
		elseif d:IsA("Light") then
			d.Color = c3
		end
	end
end

-- uniform size multiplier (sizes, speeds, acceleration, beam widths, light range)
function VFX.scale(container: Instance, k: number)
	for _, d in container:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			d.Size = scaleNS(d.Size, k)
			d.Speed = NumberRange.new(d.Speed.Min * k, d.Speed.Max * k)
			d.Acceleration *= k
		elseif d:IsA("Beam") then
			d.Width0 *= k; d.Width1 *= k
		elseif d:IsA("Light") then
			(d :: any).Range *= k
		end
	end
end

-- where -> Attachment (creates an invisible anchored holder for positions/CFrames)
local function anchorFor(where: any, life: number?): (Attachment, Instance?)
	if typeof(where) == "Instance" then
		if where:IsA("Attachment") then
			local a = Instance.new("Attachment"); a.Name = "VFX"; a.Parent = where.Parent; a.WorldCFrame = where.WorldCFrame
			return a, nil
		elseif where:IsA("BasePart") then
			local a = Instance.new("Attachment"); a.Name = "VFX"; a.Parent = where
			return a, nil
		elseif where:IsA("Model") then
			local pp = where.PrimaryPart or where:FindFirstChildWhichIsA("BasePart", true)
			assert(pp, "VFXKit: model without parts")
			local a = Instance.new("Attachment"); a.Name = "VFX"; a.Parent = pp
			return a, nil
		end
	end
	local cf = if typeof(where) == "CFrame" then where else CFrame.new(where :: Vector3)
	local holder = Instance.new("Part")
	holder.Name = "VFXHolder"; holder.Anchored = true; holder.CanCollide = false; holder.CanQuery = false; holder.CanTouch = false
	holder.Transparency = 1; holder.Size = Vector3.one * 0.2; holder.CFrame = cf
	holder.Parent = workspace:FindFirstChild("VFX") or workspace
	local a = Instance.new("Attachment"); a.Name = "VFX"; a.Parent = holder
	return a, holder
end

export type Opts = { color: (Color3 | ColorSequence)?, scale: number?, count: number?, parent: Instance?, name: string? }

-- build a preset into an attachment (does not emit)
function VFX.build(preset: any, where: any, opts: Opts?): Attachment
	local p = resolve(preset)
	local a = anchorFor(where)
	a.Name = (opts and opts.name) or (typeof(preset) == "string" and preset) or "VFX"
	for _, item in p.items do VFX.make(item, a) end
	if opts and opts.color then VFX.recolor(a, opts.color) end
	if opts and opts.scale and opts.scale ~= 1 then VFX.scale(a, opts.scale) end
	return a
end

-- emit every emitter in a container once (respects EmitCount / Delay attributes)
function VFX.emit(container: Instance, mult: number?)
	for _, d in container:GetDescendants() do
		if d:IsA("ParticleEmitter") then
			local n = math.max(1, math.round(((d:GetAttribute("EmitCount") :: number?) or 10) * (mult or 1)))
			local delay = d:GetAttribute("Delay") :: number?
			if delay and delay > 0 then task.delay(delay, function() if d.Parent then d:Emit(n) end end) else d:Emit(n) end
		end
	end
end

local function lifeOf(container: Instance): number
	local m = 0
	for _, d in container:GetDescendants() do
		if d:IsA("ParticleEmitter") then m = math.max(m, d.Lifetime.Max / math.max(d.TimeScale, 0.01) + ((d:GetAttribute("Delay") :: number?) or 0)) end
	end
	return m
end

-- one-shot: build, emit, clean up. Returns the attachment.
function VFX.play(preset: any, where: any, opts: Opts?): Attachment
	local p = resolve(preset)
	local a = VFX.build(p, where, opts)
	for _, d in a:GetDescendants() do if d:IsA("ParticleEmitter") then d.Enabled = false end end
	local holder = if a.Parent and a.Parent.Name == "VFXHolder" then a.Parent else nil
	VFX.emit(a, opts and opts.count)
	-- flash lights for bursts
	for _, l in a:GetChildren() do
		if l:IsA("Light") then
			local b = l.Brightness
			task.spawn(function()
				for i = 1, 10 do task.wait(0.03); l.Brightness = b * (1 - i / 10) end
			end)
		end
	end
	Debris:AddItem(holder or a, lifeOf(a) + 0.5)
	return a
end

-- persistent effect: emitters enabled. Destroy the returned attachment to stop it.
function VFX.loop(preset: any, where: any, opts: Opts?): Attachment
	local a = VFX.build(preset, where, opts)
	for _, d in a:GetDescendants() do
		if d:IsA("ParticleEmitter") and d.Rate > 0 then d.Enabled = true end
	end
	return a
end

-- beam between two attachments. preset: name in Presets.Beams, a raw item table, or a texture key/id
function VFX.beam(a0: Attachment, a1: Attachment, preset: any, overrides: { [string]: any }?): Beam
	local item: { [string]: any } = { class = "Beam" }
	for k, v in Presets.BeamDefaults do item[k] = v end
	local src = if typeof(preset) == "string" and Presets.Beams[preset] then Presets.Beams[preset] else preset
	if typeof(src) == "table" then
		for k, v in src do if k == "tex" then item.Texture = VFX.tex(v) else item[k] = v end end
	else
		item.Texture = VFX.tex(src)
	end
	if overrides then for k, v in overrides do item[k] = v end end
	item.name = item.name or (typeof(preset) == "string" and preset) or "Beam"
	local b = VFX.make(item) :: Beam
	b.Attachment0 = a0; b.Attachment1 = a1
	b.Parent = a0.Parent
	return b
end

-- ForceField hologram skin: the part keeps its shape; the texture scrolls and glows with part.Color
function VFX.hologram(part: BasePart, name: string | number, color: Color3?, meshType: Enum.MeshType?): SpecialMesh
	local id = if typeof(name) == "string" and Presets.Holograms[name] then Presets.Holograms[name] else name
	part.Material = Enum.Material.ForceField
	if color then part.Color = color end
	local m = part:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh")
	m.MeshType = meshType or Enum.MeshType.Brick
	m.TextureId = VFX.tex(id :: any)
	m.Scale = Vector3.one
	m.Parent = part
	return m
end

-- waterfall from a top attachment/position to a bottom one (WaterFall folder recipe)
function VFX.waterfall(top: Attachment, bottom: Attachment, width: number?): Instance
	local w = (width or 10) / 10
	local folder = Instance.new("Folder"); folder.Name = "Waterfall"; folder.Parent = top.Parent
	for _, item in Presets.Waterfall.items do
		if item.class == "Beam" then
			local b = VFX.make(item) :: Beam
			b.Width0 *= w; b.Width1 *= w
			b.Attachment0 = top; b.Attachment1 = bottom; b.Parent = folder
		else
			local e = VFX.make(item, bottom) :: ParticleEmitter
			e.Enabled = true
		end
	end
	return folder
end

-- spin an attachment's emitters' parent part (flat magic circles etc.): returns a stop function
function VFX.spin(part: BasePart, degPerSec: number): () -> ()
	local RunService = game:GetService("RunService")
	local base = part.CFrame
	local t0 = os.clock()
	local conn = RunService.Heartbeat:Connect(function()
		part.CFrame = base * CFrame.Angles(0, math.rad((os.clock() - t0) * degPerSec), 0)
	end)
	return function() conn:Disconnect() end
end

return VFX
