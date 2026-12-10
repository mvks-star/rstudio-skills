# Recipes

All numbers are for a ~5-stud character. Scale with `opts.scale`.

## Building blocks (one emitter each)

| Block | Texture | Key settings |
|---|---|---|
| Flash | RS281 / VX-flash | Lifetime 0.1–0.2, Size grows 2→7, Speed 0, LightEmission 1, EmitCount 1 |
| Flat shock ring | RG001 / RG017 / RG009 | `flat = true`, Size 1→9 (or 2→22 big), Lifetime 0.35–0.6, transparency 0→1 |
| Billboard ring pop | VX-ringFlip (Grid4x4 OneShot) | Size GROW5 curve, Lifetime 0.54 (from VFX/CashClaimed) |
| Sparks | VX-sparkStreak / SH016 | Speed 6–34, SpreadAngle 180–360, Drag 6–8, Size 0→peak→0 |
| Falling bits | RS433, RS268 (paper), XO001 (coins) | EmissionDirection Top, SpreadAngle 35–70, Speed 16–34, Acceleration (0,-55..-80,0) |
| Rising stars | ST022 | Speed 10–26, small negative gravity, RotSpeed ±120 |
| Spinning vortex | RG012 / RG039 | Speed 0, RotSpeed ±90..260, Lifetime 1–2. Billboard or VelocityPerpendicular emitted Front for a wall portal |
| Magic circle (ground) | RS209 / RS197 / RS273 | `flat = true`, constant Size, long Lifetime (4), RotSpeed 30, fade in/out ends |
| Light pillar | RS054 | Orientation FacingCameraWorldUp, Speed 0, transparency ~0.55 |
| Motes | RS140 | Rate 15–25, Speed 3–6, Size 0→0.5→0 |
| Light | PointLight | Burst: VFX.play fades its Brightness to 0 in 0.3 s |

## The 5 test effects (Unwrap the Present, stage in lobby `workspace.VFXTest`, y≈205)

1. **GiftBurst** (tear a piece of paper): Flash RS281 + flat ring RG001 + 14 red paper bits RS433 + 8 gold RS268 +
   6 glints SH016. Recolour the paper per layer.
2. **CoinSell** (Shredder sell): 18 gold XO001 coins thrown up with gravity + glints SH020 + gold flat ring RG009 +
   flipbook pop VX-burstFlip + warm PointLight.
3. **LayerClear** (a layer is done): rotating sunburst RS513 behind, white vortex RG012, double flat shockwave
   (RG017 white, RG009 gold delayed 0.15 s), 26 rising gold stars ST022, glints SH026, big light. Use scale 2–4.
4. **RebirthAura** (loop on a pad): flat magic circle RS209 + inner ring TG022 counter-rotating, rising motes RS140,
   light pillar RS054, light. Pad = `VFX.hologram(part, "HexGrid", cyan, Cylinder)`.
5. **PortalVortex** (loop on a portal door, faces -Z): back swirl RG039, core swirl RG012, spiky rim RG015, sparks
   RS140. First version blew out to white (3 layers × Rate 2–3); fixed with Rate ≤ 1, transparency ≥ 0.35, deeper blues.

## Beams

`VFX.beam(a0, a1, "<name>")`; names in `VFXPresets.Beams` (strip textures from Effects Kit). Good ones:
Chevron / ChevronReverse (conveyor, direction), LightningBolt, LightningHelix, LaserWide, LaserSoft, ThinGlow (laser core),
Heartbeat (ECG), HazardStripes, WaterRibbon, Shimmer, SpeedLines, SineWave. Set `TextureSpeed` to scroll,
`TextureLength` for repeat, `CurveSize0/1` to bend, `FaceCamera = true` for round looking beams.

## Water (WaterFall folder)

- `VFX.waterfall(topAttachment, bottomAttachment, width)`: two beams (blue body + shimmer, CurveSize 13/-3) + foam at the bottom.
- **Current**: Shimmer beam, width 15, lying flat between two invisible parts on the water.
- **WaveSpot**: ripple rings growing on a surface (VelocityPerpendicular, TimeScale 0.3).
- **WaterSurface**: Glass part (T 0.75) + Texture 6126332496 (28-stud tiles, T 0.95); scroll OffsetStudsU/V.

## Holograms (Effects Kit ForceField parts)

Part `Material = ForceField` + a `SpecialMesh` with `TextureId` = pattern: the engine scrolls and glows the texture,
tinted by `part.Color`. No particles, no scripts. Patterns: TunnelSquares, PlasmaNoise, CheckerShift, HexTiles,
HexGrid, HexGradient. MeshType Brick / Cylinder / Sphere keeps the shape. Good for shields, upgrade pads,
locked doors, rebirth domes.

## Tycoon bursts (VFX folder)

`CashClaimed` (green) and `Upgrade` (orange): 6–8 one-shot emitters on one attachment, flipbook rings + flash + sparks
+ glow disc (+ 30 confetti). Recolour with `{ color = ... }` for gems, keys, etc.

## Map-wide party weather (Find the Meme, MythicParty / SecretParty, 2026-12-10)

A timed event that covers the main map only (not the teleport islands). Three invisible anchored Parts
(CanCollide/CanTouch/CanQuery off) sized to the main map footprint (here 652 x 752, the same box as the storm rain),
each holding Volume emitters (`Shape` only works when the emitter's parent is a BasePart):

| Zone | Height | Emitters |
|---|---|---|
| ConfettiZone | ~50 studs above the highest ground, 10 tall | 4 confetti colours, RS433 / RS268 / RS506 white blobs tinted, total Rate ~175, Lifetime 10-13, Speed 2-5 down, Acceleration -3, Drag 0.4, flutter Squash (+1.3 / -0.6), RotSpeed ±220, LightEmission 0 |
| SparkleZone | mid air, 50 tall | SH016 / SH015 twinkles, Rate 70, Lifetime 1.2-2.2, Speed 0, LightEmission 1 |
| MoteZone | around the ground, 36 tall | RS140 soft glow dots rising 2-4, Rate 90, Lifetime 4-6, transparency 0.35-0.45 |

Lighting is tweened in 4 s and restored from a snapshot at the end; emitters are disabled and the model removed 14 s later,
so the confetti finishes falling. Values that worked (checked in playtest screenshots):
- **Mythic (red, not dark):** ClockTime 17.75, Brightness 2.5, OutdoorAmbient (230,160,165); Atmosphere Density 0.3,
  Haze 2.2, Color (255,135,140), Decay (200,70,85); CC Saturation +0.15, Contrast 0.1, Tint (255,214,214).
  ClockTime 18.3 was too dark (near night), 17.2 had no red at all.
- **Secret (silver, not sad):** ClockTime 15.5, Brightness 2.4; Atmosphere Haze 2, Color (238,240,248);
  CC Saturation -0.68, Contrast 0.2, Tint (238,242,255). Confetti white / silver / grey + a few black for contrast.
  Saturation alone (-0.55, contrast 0.12) looked washed-out; extra contrast fixed it.

**Rebuild 2026-12-10 (owner: "take VFXMith, it fits much better"):** the owner's preferred VFX source is
VFXMith (github.com/Frxctured/roblox-vfxmith: `library/cards/*` layer tables, `kit/TEXTURES.md`). Read only its
text cards/ids; never insert its pack files (SECURITY.md lists backdoors in the raw pack). Party v2 textures:
ToonPetal 13802408466 (Grid4x4, tinted = rose petals), Diamond Burst 127905207342396 (Grid4x4, diamond dust),
Glitter 16511093402 (Grid8x8 Loop 9), Fireflies 2 87790026409442 (Grid8x8, additive), lens star 14590086212
(sky twinkles, size 0→7→0). Plus a per-event Sky swapped into Lighting (old Skies parented to nil, restored at the
end) with Haze ≤ 0.6 so the sky shows; keep the light nearly neutral and let the sky + particles carry the colour
(red tint + red sky + red atmosphere drowned the map). Creator Store "skybox" models often hide scripts (fake
"Troubleshoot" GUIs, config modules): copy only the Sky's texture properties into a fresh `Sky`.
