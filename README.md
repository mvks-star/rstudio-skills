# rstudio-skills

Claude Code skills for building, animating and growing Roblox Studio games.

| Skill | What it does |
|---|---|
| [`roblox-ui-designer`](roblox-ui-designer/SKILL.md) | Acts as a Roblox UI/UX designer. Builds windows, HUD pieces, shops, inventories, crates, rewards and more with the bundled **UIKit** library (themes "Studs" and "Bright", colour specs, rarity ladder, rotation-safe stud textures). Includes 18 analysed reference screens and an icon pack. |
| [`roblox-ui-motion`](roblox-ui-motion/SKILL.md) | UI animation with the bundled **UIMotion** library: window open/close, button hover/press styles, pop/punch/shake, number counters, floating text, confetti, rings, shine sweeps, spinning sunrays and turntable 3D previews that only run while visible. |
| [`roblox-cutscenes`](roblox-cutscenes/SKILL.md) | Cutscene director with the bundled **Cutscene** kit: scripted camera shots that follow moving targets, FOV punches, camera shake module, cinematic letterbox bars, shade/blackout, flashes, subtitles, spawned props, part-touch triggers, and full cleanup/restore of camera, controls and HUD. Modular and removable. |
| [`roblox-build-fx`](roblox-build-fx/SKILL.md) | Build/unlock reveal for 3D models with the bundled **Assembler** module: parts assemble Lego-style (burst & snap, drop with bounce, rise, pop, white flash-in, spiral, slide) plus finish effects (shake, squash pulse, flash, dust puff). One Heartbeat + BulkMoveTo, exact restore. |
| [`roblox-game-growth`](roblox-game-growth/SKILL.md) | Acts as a producer/data analyst. Reads Creator Hub analytics exports and public Roblox APIs, audits the place for bugs that kill retention or revenue, checks ideas against masterclass rules (20% rule, tension, first 90 seconds, consumables, weekly live ops) and writes a prioritized task plan. Uses RoTerminal, RoWatcher, CCUCheck, RoMonitor Stats and RoLearn to analyse trends, score new game ideas and predict whether a fresh game will take off. |
| [`roblox-map-builder`](roblox-map-builder/SKILL.md) | Level/map builder. Rebuilds a lobby, map or level from a reference photo or plan with the bundled **ShapeKit** and a **catalogue of 561 mesh shapes** (ProgramSquid Mesh Pack V2 + Effects Kit, identified by MeshId with names, families, measured geometry and contact sheets). Recipes for portals, round teleport circles (no-entry ring walls), shop interaction circles, stalls and leaderboards in 3 styles each, spawn areas, pines, Christmas tree, mountains, fences, invisible walls, round touch zones and snowfall; a raycast probe to catalogue new unnamed mesh packs. |
| [`roblox-vfx`](roblox-vfx/SKILL.md) | VFX artist. Particles, beams, flat rings, magic circles, portals, auras, cash/upgrade/sell bursts, waterfalls and ForceField holograms from a **catalogue of 1,082 textures** (EffectTemplates, VFX, WaterFall, Effects Kit) with contact sheets, the **VFXKit** runtime module (play / loop / beam / hologram / recolor / scale) and 58 data presets, incl. 5 tested effects (GiftBurst, CoinSell, LayerClear, RebirthAura, PortalVortex). |

## Contents

```
roblox-ui-designer/
  SKILL.md                     instructions Claude follows
  kit/UIKit.luau               the builder library (install as ReplicatedStorage.Modules.UIKit)
  reference/                   design system, components API, UX patterns, reference gallery
  assets/icons/                Gvesster free icon pack (PNGs) + README with uploaded Roblox asset IDs
roblox-ui-motion/
  SKILL.md
  kit/UIMotion/                init + Tween, Windows, Buttons, Numbers, Effects, Gradient, Layout (install as ReplicatedStorage.Modules.UIMotion)
  reference/motion-guide.md    API reference and animation recipes
roblox-cutscenes/
  SKILL.md
  kit/Cutscene/                init + Director, ScreenFX, Scenes/TestRat (install as ReplicatedStorage.Modules.Cutscene)
  kit/CameraShake.luau         standalone camera shake (ReplicatedStorage.Modules.CameraShake)
  kit/CutsceneTriggerHandler.luau  client module: touch a part -> play a scene
  reference/scene-recipes.md   shot language, effect timings, scene recipes
roblox-build-fx/
  SKILL.md
  kit/Assembler/                init + Styles, Finish (install as ReplicatedStorage.Assembler)
  kit/BuildTestClient.luau     test LocalScript: touch pads -> build with each style
roblox-game-growth/
  SKILL.md
  reference/masterclass.md         business & design rules (market research, 20% rule, onboarding, live ops, monetization)
  reference/analytics-playbook.md  CSVs to request, formulas, benchmarks, metric -> hypothesis map, public APIs
  reference/code-audit.md          checklist of bugs that silently kill retention/revenue
  reference/plan-template.md       output format for the task plan
  reference/case-study-cheese.md   worked example on a real game
  market-research/README.md        RoTerminal, RoWatcher, CCUCheck: what each tracks, APIs, accuracy
  market-research/roterminal.md    per-game deep dive + game types/themes/searches lists
  market-research/rowatcher.md     genres, trends, breakout lab, remake candidates, API
  market-research/ccucheck.md      search/history API, Roblox charts, name trends, found-early
  market-research/romonitor.md     big competitors: session, visits, last release; Roblox charts
  market-research/rolearn.md       trend reports: genres, seasonality, sub-genres (editorial)
  market-research/trends.md        trend analysis: which page answers which question
  market-research/idea-validation.md  idea scorecard + launch prediction for fresh games
roblox-map-builder/
  SKILL.md
  kit/ShapeKit.luau             builder library (install as ServerStorage.ShapeLibrary.ShapeKit, edit-time only)
  kit/install-library.luau      builds ServerStorage.ShapeLibrary from the packs in a place (matched by MeshId)
  kit/ShapeProbe.luau           raycast geometry probe + classifier for unnamed meshes
  catalog/shapes.tsv            561 shapes: key, name, family, shading, meshId, size, outlines, slope, taper
  catalog/README.md             families, best picks per job, orientation rules
  catalog/sheets/               18 contact sheets (32 shapes each, key order)
  reference/workflow.md         photo -> plan -> blockout -> hooks -> dress -> verify
  reference/recipes.md          portal, stall, pine, Christmas tree, mountains, fence, spawns, leaderboard, snowfall, lighting
  reference/identify-shapes.md  how the catalogue was made / cataloguing a new pack
  reference/gotchas.md          terrain height, -Z front, capture timeouts, decal vs image ids, capabilities
```

## Install

Copy the folders into your Claude Code skills directory:

- Windows: `%USERPROFILE%\.claude\skills\`
- macOS / Linux: `~/.claude/skills/`

Claude Code picks them up in the next session. The UI skills need the Roblox Studio MCP connection to build UI inside Studio; `roblox-game-growth` uses it to play-test and audit the place.

## Notes

- The icon asset IDs in `roblox-ui-designer/assets/icons/README.md` were uploaded to one Roblox account; in another game, upload the PNGs again and use your own IDs.
- The icon pack is the Gvesster free pack; check its original license before reusing it elsewhere.
