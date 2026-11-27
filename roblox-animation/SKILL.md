---
name: roblox-animation
description: Roblox character animation from references in Blender - R6 and R15 block rigs (our R6IK and MrXen0 R15 rigs), reference analysis (key poses, part-by-part pose tables, debug-coloured rig, same camera), three-sheet comparison (reference | ours | overlay) and slow-motion side-by-side, timing at 60 fps, baking to Roblox-named bones and FBX export, plus cutscene beat sheets. Use whenever the user asks for an animation, a run/walk/idle/attack/emote/cutscene animation, to copy or match an animation from a video or game, to analyse animation references, or to work with the R6/R15 Blender rigs.
---

# Roblox animation (references first)

> Shared rules: references beat taste; no uploads to Roblox (the owner imports and publishes animations);
> never write keys/tokens; save every reference, rig and result in the vault and push.

## 0. Reference is mandatory
No reference → no animation. Save every reference in `studio-brain/03 References/files/animations/refs/` with a note
(where from, what it shows). For a cutscene, every beat has its own reference.

## 1. Analyse the reference — `references/reference-analysis.md`
Numbers first (fps, frames, real fps, cameras), contact sheet, **key poses from motion minima**, a **pose table per
key pose** (each part's rotation, what showed it), timing at 60 fps.

## 2. Rig — `references/rigs.md`
- R6: `rigs/R6IK/R6IK.blend` (animate `Armature`, export skeleton `__Rig`).
- R15: `rigs/R15_MrXen0/R15_MrXen0.blend` (FK/IK limbs, foot roll, export the Roblox-named bones).
Open with auto-run scripts off. Scene at 60 fps.

## 3. Pose and key
Key poses first (extremes), then breakdowns, then timing/spacing (ease in/out on extremes, overlap on arms/head).
Loops: first and last key identical.

## 4. Compare — three sheets per key pose
`scripts/anim_debug.py`: `skin(PARTS_R6|PARTS_R15)` (direction colours: front red, back maroon, up blue, down orange,
right green, left purple) → `render_views(out, name, frame, views, target)` with the reference camera → `unskin()`.
Compose per key pose: **Reference | Ours (same camera) | Overlay + frame number** (ffmpeg `hstack`, overlay =
`blend=all_mode=average`), and a 12 fps slow-motion side-by-side of the whole clip. Fix one part per round.

## 5. Gates
Each key pose reads as the reference (no limb facing the wrong way by colour), parts within ~10°, keys within ±2 frames
at 60 fps, loop without a pop. Owner review of the slow-motion side-by-side is the final gate.

## 6. Deliver
Bake the action to the Roblox-named bones (R6 `__Rig`, R15 Roblox bones), export FBX (armature only, the action, 60 fps)
to the vault; the owner imports it in Studio and publishes. Note the animation priority (Core/Idle/Movement/Action)
and looping in the delivery note.

## Cutscenes
Beat sheet first (beat · reference · camera · duration · cue), then the animations per beat; camera/letterbox/subtitles
with the `roblox-cutscenes` skill.

## Lessons
Keep `references/lessons.md`: every run adds "problem → what worked".
