# Gotchas

- **Color multiplies the texture.** The VX confetti flipbook is already green: tinting it red gave dark brown.
  Recolour only white textures; for coloured ones (FX fire, RS165, RS219 leaves) keep Color near white.
- **Opaque black backgrounds** (WS*, many RS marked `*` in the catalogue): only LightEmission = 1 hides the black.
- **Shaded textures** (OR bubbles, XO spheres) look washed out with LightEmission 1: use 0–0.2.
- **Additive stacking**: overlapping LightEmission 1 particles go white fast. Portal v1 (3 swirls, Rate 2–3) was a white
  ball; Rate ≤ 1 per layer + transparency 0.35–0.5 + saturated colours fixed it.
- **Flat on the ground**: `Orientation = VelocityPerpendicular` + EmissionDirection Top + Speed 0.001. Speed exactly 0
  has no velocity direction; keep 0.001. For a vertical (wall) disc emit `Front`.
- **Shape only works when the emitter's parent is a BasePart**, not an Attachment. VFXKit puts emitters on attachments,
  so use SpreadAngle for spread, or parent that one emitter to the part.
- **Edit-mode previews**: `:Emit()` runs in Studio edit, but a burst lasts < 1 s and `screen_capture` takes longer,
  so the frame is empty. Preview bursts as loops (`Rate = EmitCount * 1.5, Enabled = true`) and capture **twice**
  (the first capture after a change is often missing the newest particles).
- `require` caches per session: after updating a module, require a `:Clone()`.
- Texture strings: the Effects Kit had `"6422188442'"` (stray quote) → texture never loaded. Always `rbxassetid://<digits>`.
- Missing/moderated textures show a grey "image" placeholder: RS011, RS176, RS446.
- `SpreadAngle = (360, -360)` in the VFX folder means all directions; `(-360, 360)` too.
- Debris cleanup: VFX.play removes the holder after the longest Lifetime (÷ TimeScale) + Delay + 0.5 s.
- Keep test stages away from the map: the first stage at ground level (z = 110) was inside the lobby's forest.
- ParticleEmitter `Brightness` > 1 only matters with LightEmission > 0; the VFX folder uses Brightness 2–7 for punch.
