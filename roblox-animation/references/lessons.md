# Lessons (roblox-animation)

## 27.11 — setup
- R6IK meshes are Roblox imports with rotated objects: the debug skin must classify faces by REST-pose world normals
  (`matrix_world @ normal`), not raw mesh normals (first try painted the front blue/"up").
- Open rig files with script auto-run off and read embedded scripts before running them (R15 rig UI script: safe).
- Rig folders: one `<Rig>.blend` with textures packed (R6IK came as a zip with an external texture, now packed).
