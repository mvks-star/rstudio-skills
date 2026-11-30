# Lessons (roblox-animation)

## 27.11 — setup
- R6IK meshes are Roblox imports with rotated objects: the debug skin must classify faces by REST-pose world normals
  (`matrix_world @ normal`), not raw mesh normals (first try painted the front blue/"up").
- Open rig files with script auto-run off and read embedded scripts before running them (R15 rig UI script: safe).
- Rig folders: one `<Rig>.blend` with textures packed (R6IK came as a zip with an external texture, now packed).

## 30.11 — tools + method review (Claude, tools tested on both rigs, no animation yet)
- **Both rigs face +Y, not −Y** (R6IK look target `seguir` and R15 knee poles at +Y, `Left*` at −X; R6IK texture shows
  FRONT from a +Y camera) → the first debug skin painted the back as "front" and the views were swapped; fixed
  (DIRS/VIEWS). Always confirm the facing with the rig's own texture before reading poses.
- Debug skin must classify faces in the REST pose → `skin()` now switches armatures to REST while painting.
- `__Rig` (R6) has `hide_select` on → a copy could not be selected and the FBX came out empty; `export` clears it.
- Blender's FBX importer shifts the action +1 frame → `verify_fbx` aligns by the first key (error then 0.0000).
- After `open_mainfile` there is no `context.object` → use `view_layer.objects.active`.
- Exec'd tools need the frame range from the scene (`Rig()` reads `frame_start/end` and the action name).
- References use TWO looks: the owner's comparison clips = per-face colours with letters; the multi-camera reference
  clips = colour by side (head purple, torso rose, arms green, legs green/purple) → `skin(parts, "faces"|"sides")`.
- The owner's slow-mo format has a third panel: ours on the plain grey rig in Blender (not only reference | ours).

## 30.11 — first animation: Idle R6 (from a prompt, no reference — owner asked)
- **R6IK leg chain is exactly at full reach at rest** (hip→target 1.905 = UpperLeg 0.707 + LowerLeg 1.198) → any hip
  drop (torso bob, hip roll) bends the hidden knee and tilts the leg block backward ("knees bend the wrong way").
  Straight-leg poses: key the leg IK targets 0.05 lower (over-reach) and never drop `Torso`; bent-knee poses (run,
  crouch, landing): lower `Torso` on purpose.
- R6IK: `MasterControl` carries the leg IK targets → moving it slides the feet; move the body with `Torso`.
  `Head` has Copy Rotation of MasterControl (mix AFTER) → rotating MasterControl double-rotates the head; rotate `Torso`.
- R6IK defaults: legs IK on, arm Damped Tracks influence 0 (arms FK), head FK; influences are driven by slider bones
  (`*_Slider_Point` LOC_Y) — switch IK/FK by keying the slider, not the influence.
- Foot slide must be measured at the sole (lowest rest-pose vertices of the foot mesh), not at a bone head — the R6
  leg bone head is the hip (`Rig.sole`). The lowest-vertex set must be picked once in REST, else it jumps between edges.
- ffmpeg `drawtext` crashes on this PC without fontconfig → always pass `fontfile='C\:/Windows/Fonts/arialbd.ttf'`.
- Idle that read well (owner review pending): 240 frames, 2 breaths (torso up 0.012 + lean back 0.8°), one weight
  shift (torso X ±0.05, roll 1.2°, yaw 1.5°), head counter-nod lagging 0.06 of the loop + a 10° look in 55-88 %,
  arms out 3-3.6° with different phases (no twinning). Built from periodic sines keyed every 6 frames → seamless loop.
