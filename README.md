# rstudio-skills

Claude Code skills for building and animating Roblox Studio UI.

| Skill | What it does |
|---|---|
| [`roblox-ui-designer`](roblox-ui-designer/SKILL.md) | Acts as a Roblox UI/UX designer. Builds windows, HUD pieces, shops, inventories, crates, rewards and more with the bundled **UIKit** library (themes "Studs" and "Bright", colour specs, rarity ladder, rotation-safe stud textures). Includes 18 analysed reference screens and an icon pack. |
| [`roblox-ui-motion`](roblox-ui-motion/SKILL.md) | UI animation with the bundled **UIMotion** library: window open/close, button hover/press styles, pop/punch/shake, number counters, floating text, confetti, rings, shine sweeps, spinning sunrays and turntable 3D previews that only run while visible. |

## Contents

```
roblox-ui-designer/
  SKILL.md                     instructions Claude follows
  kit/UIKit.luau               the builder library (install as ReplicatedStorage.Modules.UIKit)
  reference/                   design system, components API, UX patterns, reference gallery
  assets/icons/                Gvesster free icon pack (PNGs) + README with uploaded Roblox asset IDs
roblox-ui-motion/
  SKILL.md
  kit/UIMotion/                init + Tween, Windows, Buttons, Numbers, Effects (install as ReplicatedStorage.Modules.UIMotion)
  reference/motion-guide.md    API reference and animation recipes
```

## Install

Copy both folders into your Claude Code skills directory:

- Windows: `%USERPROFILE%\.claude\skills\`
- macOS / Linux: `~/.claude/skills/`

Claude Code picks them up in the next session. They need the Roblox Studio MCP connection to build UI inside Studio.

## Notes

- The icon asset IDs in `roblox-ui-designer/assets/icons/README.md` were uploaded to one Roblox account; in another game, upload the PNGs again and use your own IDs.
- The icon pack is the Gvesster free pack; check its original license before reusing it elsewhere.
