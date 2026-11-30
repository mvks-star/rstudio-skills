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
