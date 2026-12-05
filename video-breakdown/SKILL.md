---
name: video-breakdown
description: Read a reference video instead of watching it - turns any clip (VFX, UI animation, combat, model showcase, cutscene) into one breakdown sheet plus numbers before Claude looks at it - header (length, size, fps, unique frames, real fps, dominant hue), timeline graph (luma, brightness, saturation, frame difference) with cut / flash / hit / hold marks, a 1 fps overview with hold counts, and the most active windows at native fps, plus events.json with timings in ms and per-window colour palettes. Use whenever the owner sends a video reference (YouTube, TikTok, X, Discord, local file) to recreate in Roblox, or asks to analyse, time, or copy an effect, animation or UI from a video.
---

# Video Breakdown (v0)

> **Shared rules (every skill).**
> 1. Priority: the owner's reference → the owner's words → the game's theme → kit defaults.
> 2. No uploads to Roblox (`claude-setup/NO-UPLOADS.md`). Never use usage credits.
> 3. Never write API keys or tokens to files or chat.
> 4. Save every reference the owner sends into the vault first (studio-brain `00 Inbox/files/`), then break it down.

The video is processed by ffmpeg before Claude touches it. Claude reads one sheet image and a small
JSON instead of hundreds of screenshots: cheaper and far more precise. The sheet only says what the
clip looks like; HOW to build it in Roblox comes from the other skills and the vault (roblox-vfx,
roblox-ui-motion, roblox-cutscenes, lowpoly-style).

## Needs
- ffmpeg + ffprobe 9.x (owner's PC: winget `Gyan.FFmpeg.Essentials`, official gyan.dev build).
  New shells have `ffmpeg` on PATH; in an old shell set `FFMPEG` / `FFPROBE` to the full paths.
- perl (Git for Windows ships it). Font: `C:/Windows/Fonts/consola.ttf` (override `BREAKDOWN_FONT`).

## Run
```bash
perl scripts/breakdown.pl <video> [outdir]
```
Env: `BREAKDOWN_WINDOWS` (default 6) = how many native-fps windows.
Output in `outdir` (default `breakdown-<name>`):
- `sheet.jpg` — header, timeline graph, 1 fps overview, one row of key frames per window.
- `window-N.jpg` — every unique frame of window N at native fps, each stamped in ms.
- `overview.jpg`, `events.json`, `summary.md`, `tmp/` (raw per-frame stats, palettes).

## Reading the sheet
- Header: `real fps` = unique frames / length. Low real fps in a 60 fps file = holds, stop-motion, or
  a low-fps recording.
- Graph: grey luma, yellow bright (90th percentile luma), blue saturation, red frame difference.
  Marks: **S** cut (scene change), **F** flash (luma jump over the last 0.5 s), **G** hit (sharp frame
  difference), **H** hold (same frame ≥ 0.25 s). Green bars = windows.
- Overview: `holds: 3 s x36` = the frame at 3 s is repeated 36 times.
- Windows: label lists the events inside; the row always includes the event frames.
- `events.json`: `ms` timings and `palette` hex colours per window — use them directly in Roblox
  (ParticleEmitter colour sequences, tween times, camera shake timing).

## Workflow (reference → Roblox)
1. Save the clip in the vault (`00 Inbox/files/<date>/`), note by `Templates/Reference Capture`.
2. `breakdown.pl` → read `sheet.jpg` + `events.json` (open `window-N.jpg` only for windows that matter).
3. Write the beat sheet: phase → time range → what happens → colours → which Roblox tools
   (ParticleEmitter, Beam, Trail, MeshPart flipbook, Highlight, TweenService, camera shake).
4. Build with the matching skill; compare side by side (below); note what worked as a rule in that skill.

## Whole-game breakdown (gameplay recording → game note, not VFX)
Used for Cast For Fish and Barber Empire (studio-brain `02 Games/`). `breakdown.pl` is for effects; for a game:
1. `ffmpeg -i v.mp4 -vf fps=1 -q:v 3 f1/%03d.jpg`, then 4×4 contact sheets with the second stamped
   (`scale=480:-1,drawtext=...text='%{eif\:n+1\:d}s'...,tile=4x4`). On Windows copy `consola.ttf` next to the
   frames and use `fontfile=consola.ttf`: the `C\:/Windows/...` path breaks the filter parser.
2. Read every sheet (12 sheets = 3 min) → list screens with their seconds.
3. Crop each window from the full 1080p frame (`crop=1220:780:350:120` for centred windows) and read it: all
   prices, numbers, tier names and texts come from these crops, never from the sheet.
4. Find the game: Roblox omni-search API (`apis.roblox.com/search-api/omni-search?searchQuery=...`), confirm by the
   group name in any join prompt; pull games API (CCU, visits, created, favourites, votes), group, game passes
   (`apis.roblox.com/game-passes/v1/universes/<id>/game-passes?passView=Full`).
5. In-game prices differ from API prices (80 % in Barber Empire, 96 % in Clean The Ballpit) → the recorder's
   discount (Roblox Plus / regional ❓); write both, never one as "the" price.
5a. The game's description often holds the update timeline (Clean The Ballpit: a new map every 2-4 days) - copy it.
5b. Menus shaped as one book/journal: crop `crop=1220:880:440:90` covers both pages at 1080p.
6. Save ~45 named key frames + a 720p crf 28 copy (`-an` if silent) into `03 References/files/<game>/`, then the
   note: links/numbers, core loop step by step, progression, retention, monetization table, UI/style, why it works,
   what we take, sources.

## Compare loop (video, not screenshots)
The effect must be driven by one clock: `fx:Render(t)` sets everything from `t` (see `examples/IceSlam.luau`).
1. Reference frames at the key moments: `refdir/<ms>.png` + `refdir/bg.png` (frame 0, no effect).
2. Studio: put `examples/IceRecorder.luau` in ReplicatedStorage, start Play, then in the Client:
   `require(ReplicatedStorage.__IceRecorder)("prepare")` → `video_capture` start →
   `require(...)()` → `video_capture` stop. It pins the camera every frame (`BindToRenderStep`, the player
   camera resets a plain Scriptable camera), shows black between segments: background, each moment held 0.4 s,
   then the effect once in real time.
3. `perl scripts/vcompare.pl <video> <outdir> <refdir> [ms,...]` (ffmpeg from `$FFMPEG` or PATH) finds the lit
   segments, crops to the reference aspect and prints per moment: added light, coverage, centre, spread,
   average colour and saturation for ref / ours / live, plus one `sheet.jpg` (ref | ours pairs).
4. Read the numbers first, the sheet only when a number is off. Fix the 3 biggest gaps, patch the module in Edit
   (`multi_edit`, only the diff), Play, record again. Stop when every moment is within ~30 %.
5. Only then the click test.

Pitfalls seen on IceSlam: the scene can render empty for a few seconds (brightness ~38) — `vcompare` treats it
as dark, re-record if segments are missing. `PreloadAsync` with string ids reports Failure from MCP code while
the images do load. A BillboardGui glow is cut by the ground: push it to the camera with `StudsOffset`
(Z = half its size); `AlwaysOnTop` hid it instead. Check each texture once (3 boards, 1 frame) before tuning.

## Known limits (v0)
- No camera-shake (K) or size-change (T) detection yet; motion is approximated by frame difference.
- Palette = 8 most common colours of the window (backgrounds included).
- Thresholds are tuned on a synthetic clip only — re-tune on real VFX clips.

## v1 ideas (from Discord sheets, 2026-11-21)
- **Phases** like WIND-UP / HIT / BURST / LINGER / FADE with 3–6 key frames each, instead of plain windows.
- **MOTION** and **SHAKE** tracks (global motion vs. local change).
- **Palette from bright / saturated pixels only**, plus a separate background colour.
- Fade-in / fade-out detection.

## UI showcase videos (owner rule 2026-11-25)
**Owner breaks the post down himself → send only the video, no frames** (he screenshots the moments he needs; dozens of images just clutter the chat).
Frames only when Claude analyses a video on its own, without the owner. Then — evenly spaced contact sheets miss the right moments, so:
1. `ffmpeg -i in.mp4 -vf fps=1 t%02d.png` (every second) + `fps=1,scale=480:-1,tile=3x3` sheets only for Claude to look through.
2. Scene/mpdecimate filters don't work here (animated game background = every frame "changes").
3. Claude looks at every sheet and keeps **one full-size frame per distinct screen/state** (each window, each tab, popups, toasts, prompts), named `NN-what.png`; deletes the rest.
4. Use the kept frames for your own analysis; send the owner only the few that back a conclusion.

## Частые ошибки (никогда)
- Building from the overview alone: always check the window frames around the hits.
- Trusting the palette blindly: it includes background colours.
- Sending hundreds of raw frames to the model instead of the sheet.
