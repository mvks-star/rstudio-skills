# roblox-animation (DRAFT — not tested, not a skill yet)

Status: idea, 2026-11-23. Rename to SKILL.md only after the first real test with the owner.
Source: TikTok @momentumcash "The Animation Critic Method (10/10 method)", studio-brain
`05 Sources/TikTok — Batch 2026-11-23.md` (tt08).

## Goal
Custom character animations for Roblox (R6 or R15) made in Blender by Claude, checked by a critic agent
frame by frame until they are usable: no stiffness, readable poses, light enough for the game.

## Loop
1. Claude makes the animation in Blender (Blender MCP) on the Roblox rig (R6 or R15).
2. Render frames (or a short clip → ffmpeg contact sheet, like `video-breakdown` Compare loop).
3. **Critic agent** (separate context: Fable 5.2 in the video; for us Gemini for visual review per
   studio-brain CLAUDE.md, or a fresh Claude subagent) reviews frame by frame and returns numbered faults:
   stiff movement, awkward pose, bad timing, unnatural transition, no weight shift, snapping back to idle.
4. Claude fixes keyframes and curves from the list.
5. Repeat until the critic approves every frame (log the pass number).
6. Export → owner imports into Studio (no uploads by Claude).

Critic log format (from the video):
```
reviewing sword_slash · 24 frames
frame 6  — stiff legs, no crouch
frame 10 — arm moves, body doesn't
frame 14 — no weight on front foot
frame 24 — snaps back to idle
fixing keyframes + curves...
pass 3 · all frames approved
```

## Acceptance (to define on first test)
- Critic: all frames approved.
- Game: loops cleanly (first = last pose for loops), correct priority (Action/Movement/Idle), plays on R6 and R15
  if both are needed, keyframe count reasonable (no baked every-frame keys unless needed).
- Owner review in Studio: final gate.

## Open questions (owner, later)
- R6, R15 or both for the first test? Which animation (attack, idle, emote)?
- Critic: Gemini (visual) or Fable (as in the video)?
