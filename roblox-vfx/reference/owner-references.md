# Owner's VFX references (etalons)

What the owner sends is **his taste**: every clip here is a target quality level, not a "nice to
have". Before designing any ability / combat / explosion / slash effect, open this file and the sheets.

Sheets: vault `studio-brain/03 References/files/vfx/<batch>/`. Full breakdown per clip (Russian):
the batch note in vault `03 References/`.

## Batch 2026-12-12: Pew (@TeapotPew), 9 YouTube clips

Captured from YouTube in the browser pane at 1080p (one clip at 1440p, one at 4K), no download.
Vault note: `03 References/Pew — VFX референсы (2026-12-12).md`.

### Clips
| # | Clip | What it is |
|---|---|---|
| 1 | **Time Rift** (wVv1idC-eK0, 23.6 s) | Space/time hit ×3 + finale. Glass sphere, black spike star, cyan lightning streaks, black debris with cyan trails, blue translucent dome. Made with QwinkleTee's **Part-Icle** MeshFX plugin |
| 2 | **Bunch of slash effects** (Xtbg3q0hdgo, 96 s) | 5 slashes: white X, green ring slash, blue ice ground burst, red flat diamond, orange fire ring |
| 3 | **Slash effect combo** (3BQfRJ-CScw, 82 s, 4K) | Orbit-ring slashes: 3–5 thin tilted elliptical trails + one fat bright blade + short dash lines; green / violet / pink / white |
| 4 | **Cyclone ability** (J69baxEzLDI, 33.7 s) | Green ground wind burst, white orbit swirl trails, then a top-down cyclone of grey translucent spiral bands. Author: "too much green" |
| 5 | **Black hole** (UFJ1HRhNyhk, 50.5 s) | Magenta ground veins and vortex → magenta rising trails → sky black hole: black core, orange accretion ring + flat disk, glass bubble, smoke |
| 6 | **Stone Spiral** (c16vTkXDQQc, 40.9 s) | Wind spiral lines → full-screen cyan flash + light pillar + white shock ring → stone slabs placed in a spiral → slabs fly up |
| 7 | **Wind Moveset** (-RYr9ZNJPGM, 62.4 s, **260K views**) | Restrained: desaturated sepia grade, ground cracks, green light pillars, green ground ring, huge white crescent wind slash, terrain wave |
| 8 | **Purple Explosion** (0Z17PinCdSE, 34 s) | Hollow-purple style: two-colour charge, swept arc mesh, red-black impact pillar (270 ms) → white-pink light pillars + flat shock rings + black debris |
| 9 | **Fire Moveset** (wauPbM7qSWE, 72.6 s, 63K views) | Orange flame bursts, ground fire ring, flamethrower, cyan contrast hit, ultimate = full-screen orange wash + fireball + white anime smoke wisps |

### Measured timings
- **X slash** (clip 2, 100 ms steps):
  - 0–200 ms: anticipation — long thin streak lines cross into an X;
  - 300 ms: bloom peak — two glowing blades plus curved crescents;
  - 400–700 ms: crescents curl, thin rings and sparks appear;
  - 800–1100 ms: fade, leaving the thin lines.
  - Total about 1.1 s.
- **Purple impact** (clip 8, 67 ms steps):
  - red-black pillar 16.45–16.72 s (~270 ms, 4 frames);
  - light pillars at +340 ms;
  - shock rings at +400 ms;
  - debris rains down for about 1.5 s.
- **Time Rift finale** (clip 1):
  - impact frame (black spikes on white) under 150 ms;
  - cyan streaks at +300 ms;
  - blue dome at +650–850 ms;
  - debris rain to +2.2 s;
  - brightness peaks at the dome.
- **Ring slash pop** (clip 3): a new ring appears full within about 100 ms (one step). ❓ The next
  0.7 s are identical frames: a hold in the edit, or the 4K stream didn't refresh on seek.

### Techniques (the rules to copy)
1. **Impact frame.** 1–4 frames of high-contrast or inverted colour at the hit (black spike
   silhouette on white, a red-black pillar), then the explosion. Roblox:
   - a ScreenGui full-screen frame or burst image for 0.03–0.1 s;
   - and/or `ColorCorrectionEffect` (Contrast up, Saturation −1, TintColor), restored on the next frame;
   - camera shake on the same frame (`roblox-cutscenes/kit/CameraShake`).
2. **Full-screen colour wash on ultimates.** Cyan for wind/stone, orange for fire, for 1–3 frames:
   `ColorCorrectionEffect.TintColor` + Brightness, tweened back over 0.2–0.3 s.
3. **Slash envelope: anticipation → peak → linger → fade.**
   - Anticipation lines 0.2 s;
   - peak at 0.3 s;
   - crescents linger to 0.7 s;
   - gone by about 1.1 s.

   Spammy M1 slashes compress this to ≤ 0.6 s (see Workflow).
4. **Ground line flash.** A very long, very thin horizontal bar of light along the slash direction:
   a Beam or a flat stretched emitter; GB thin streak textures, RS013 / RS064 flare lines.
5. **Orbit-ring slash.** 3–5 thin elliptical trails tilted around the target, one fat white blade
   across them, short dash lines along the path. Mesh rings or Beams with curve; RS016 / RS505 /
   RS514 arcs.
6. **Debris is real geometry.** Black cubes or stone slabs (Parts / MeshParts, or Part-Icle
   particles) flung out, then raining down with coloured Trails (cyan in clip 1). RS017 / RS304 /
   RS303 are only for small dust-level debris.
7. **Glass sphere / dome.** A translucent sphere (`ForceField` or Glass material,
   Transparency ~0.7) marks the area and expands. Use VFXKit Mesh Sphere (grow + fade).
8. **Flat shock rings.** 2–3 thin horizontal rings expanding at different heights: VFXKit Mesh Ring
   or RG001 / RG017, `flat = true`.
9. **Light pillars from the ground.** Many thin vertical beams in a circle (green in clip 7,
   white-pink in clip 8): RS054, RS177, GB streaks with FacingCameraWorldUp.
10. **Ground storytelling.**
    - Crack decals (RS089, RS494, RS230);
    - a spiral of tilted stone slabs placed by script in rings (clip 6);
    - terrain-coloured shards raised in a wave (clip 7).
11. **Colour discipline.**
    - One dominant hue per ability, plus one contrast hue on the hit: fire → cyan hit, purple → white
      light.
    - The scene is graded down (desaturated sepia/olive, fog) so the effect pops: the 260K-view
      Wind Moveset is restrained, not neon.
    - Too much of one colour reads cheap (the author says so about the green Cyclone).
12. **Anime smoke.** White stylised smoke wisps (flipbook) after big explosions (clip 9). Closest
    catalogue keys: RS450 cartoon smoke, RS235 / RS065 wisps (black bg → LightEmission 1),
    RS236 smoke column. ❓ No true anime-smoke flipbook in the catalogue yet: ask the owner for a
    pack before faking it.
13. **Black hole build.**
    - black sphere (Neon black does not glow: use a black SpecialMesh / Part with Transparency 0);
    - an orange Torus ring and a very thin flat disk (Cylinder scaled 0.02) both facing the camera
      axis;
    - lens glints RS481 / RS298, orange thin trails orbiting, a glass bubble around it.

### Tools the author used
- Roblox Studio;
- QwinkleTee's **Part-Icle** (MeshFX plugin):
  https://create.roblox.com/store/asset/73952667851581;
- Moon Animator / Eclipse animator;
- Blender.

Not licensed to us: these are references only ("not made for any game, not for sale or open source").
