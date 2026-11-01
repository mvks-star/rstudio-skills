---
name: roblox-build-fx
description: Roblox "build it piece by piece" effects with the bundled Assembler module - when a player buys/unlocks something (tycoon buttons, plot upgrades, placed furniture, rebuilt structures) its parts assemble like Lego: burst-and-snap, drop from the sky with bounce, rise from the ground, pop/grow, white flash-in, spiral, slide-in, plus finish effects (shake, squash pulse, white flash, dust puff). Optimised (one Heartbeat, BulkMoveTo) and restores every part exactly. Use whenever the user asks for a build/assemble/unlock/purchase reveal animation for 3D models, tycoon build effects, or a replacement for a ButtonService-style scatter tween.
---

# Roblox Build FX (Assembler)

Files:
- `kit/Assembler/init.luau` — `Assembler.Build(target, options)`, `Assembler.Hide(target)`, handle `:Cancel()` / `.Done`.
- `kit/Assembler/Styles.luau` — build styles: Lego, Drop, Rise, Pop, Flash, Spiral, Slide.
- `kit/Assembler/Finish.luau` — finish effects: Shake, Pulse, Flash, Puff.
- `kit/BuildTestClient.luau` — test LocalScript: touch pads that each build a model with one style.

## Install
`ReplicatedStorage.Assembler` (ModuleScript = init) with children `Styles` and `Finish`. Install
sources with `ScriptEditorService:UpdateSourceAsync`. Removal = delete that one module.

## Use
```lua
local Assembler = require(ReplicatedStorage.Assembler)
Assembler.Hide(model)                 -- while not bought (keeps original transparency/collision)
Assembler.Build(model, {
	Style = "Drop",                   -- Lego | Drop | Rise | Pop | Flash | Spiral | Slide
	Order = "Bottom",                 -- Bottom | Top | Random | Center | Side (default per style)
	Speed = 1, Spread = 1.2,          -- speed multiplier, stagger window in seconds
	Finish = { "Puff", "Shake" },     -- Shake | Pulse | Flash | Puff
	OnDone = function(model) end,
})
```
- Target = Model, Folder or BasePart. Decals/Textures, Guis, Lights, particles, beams, trails are
  hidden during the build and restored after.
- Run on the CLIENT (server would replicate every frame). Typical tycoon: server marks the item bought
  (attribute / remote), each client plays `Build` on its own view; late joiners just see it built.
- Don't combine `Shake` and `Pulse` — both move the whole build.
- New style: add `Styles.Name = { Order, Spread, Setup = function(r, info, i, n) ... end }` setting
  `r.From`, `r.Time`, `r.Ease`, `r.Direction`, optional `r.FromScale`, `r.Mid` + `r.MidShare`, `r.Flash`.
  New finisher: `Finish.Name(records, info)` — move parts, then restore `r.CFrame`/`r.Size`.

## Performance
One Heartbeat connection for all running builds (disconnected when idle), one
`workspace:BulkMoveTo` per frame, Size written only for scaling styles, parts anchored and
non-colliding during flight, all original properties restored at the end.

## Test setup (what the kit's test expects)
- `ReplicatedStorage.BuildTestModel`: a Model with `WorldPivot` at its bottom centre.
- `Workspace.BuildTest`: pads (non-colliding neon Parts) with attributes `Style`, `Finish` ("Puff, Shake"),
  optional `Order`, and `Spot` (CFrame where the build appears).
- `BuildTestClient` in StarterPlayerScripts. It hooks `ChildAdded`, because with StreamingEnabled
  the pads stream in after the script starts.
- Verify numerically: after the build, compare every part with a fresh clone pivoted to the same
  spot (position, size, material, transparency, anchored). It should be exact (verified: 7 styles, 48 parts, error 0).
