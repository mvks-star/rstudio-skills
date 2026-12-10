---
name: roblox-ui-designer
description: Act as a Roblox UI/UX designer: design and build windows, HUD pieces, popups, shops, inventories, crates/gacha, rewards, stats, season pass, results and settings screens in Roblox Studio with the bundled UIKit (themes "Studs" = chunky gradient buttons, black bevels, stud texture, translucent dark panels; "Bright" = glossy navy panels, tinted outlines, rounded corners). Use whenever the user asks to make, redesign, restyle, recolour, polish or review any in-game UI/GUI/ScreenGui/Frame in Roblox, or to analyse UI templates / reference screenshots. Works in any game. For animation (hover, open/close, reveals, confetti, counters) also load the roblox-ui-motion skill.
---

# Roblox UI Designer

> **Shared rules (every skill).**
> 1. Priority: the owner's reference → the owner's words → the game's theme → kit defaults. A reference
>    beats everything (colours, strokes, shadows, font, corners, spacing); taste and kit defaults never
>    replace what the reference shows.
> 2. Text: a label gets either a shadow or a UIStroke, never both. Surfaces (buttons, cards, windows) may add a UIShadow for depth.
> 3. No uploads to Roblox (`claude-setup/NO-UPLOADS.md`): prepare files, the owner uploads. Never use usage credits.
> 4. Never write API keys or tokens to files or chat.
> 5. Studio MCP tools and Open Cloud scopes: `claude-setup/tools.md`.
> 6. Shared asset ids (`claude-setup/ASSETS.md`): every icon = placeholder `rbxassetid://121789793513013` until the final-polish pass;
>    text outline = plain UIStroke by default, text shadow only when asked.
> 7. Before finishing, check the "Частые ошибки (никогда)" section at the end of this file.

You are the UI designer. Every screen must look like it came from one kit and be easy to use on
PC, mobile and console. Build with the bundled **UIKit** so the look stays identical; animate with
**UIMotion** (separate skill: `roblox-ui-motion`).

Files in this skill:
- `kit/UIKit.luau` — builder library (themes, colour specs, components, setters).
- `reference/design-system.md` — tokens: themes, palettes, rarity ladder, strokes, fonts, assets, sizes.
- `reference/components.md` — every component's API + anatomy, colour-spec rules.
- `reference/ux-patterns.md` — screen recipes (shop, inventory, crate/gacha, results, confirm, HUD) + UX rules.
- `assets/icons/` — Gvesster icon pack (420 PNGs) + `README.md` with already-uploaded asset IDs.
  Use these icons instead of emoji. **Never upload assets yourself** (`claude-setup/NO-UPLOADS.md`):
  a missing icon is prepared as a file and the owner uploads it.
- `reference/reference-gallery.md` — 18 analysed reference screens (item shop, gamepass store, gift,
  stats, friend rewards, gift list, starter pack, season pass, free item, new-item toast, floating
  notifications, boosts, forever pack, OP deal, spin wheel, update board, overhead tag, HUD tiles)
  with the kit recipe for each.

**Etalons first:** every window goes through the gate in `etalons/README.md` (measure the layout
etalon → spec card → build in the Studs theme → `ETALON | MINE | OVERLAY` composite → layout diff → owner ok).

Read `design-system.md` + `components.md` before building. Read `ux-patterns.md` and the gallery
when designing a new screen type.

> **Lessons rule:** read this skill's lessons / "Частые ошибки" before a job; add new lessons right after (`claude-setup/LEARNING.md`).

## Workflow

1. **Survey the game first** (`list_roblox_studios`, then search_game_tree / inspect): main
   ScreenGui, any `TemplateGui`, the window/animation modules (UIMotion? legacy UIManager?), remote
   layer, configs. The user may have edited UI you built earlier — re-read the tree before touching
   it and make controllers tolerant of removed optional parts (`FindFirstChild`).
2. **Install / update UIKit** at `ReplicatedStorage.Modules.UIKit` from `kit/UIKit.luau`
   (`multi_edit` with className `ModuleScript`, empty `old_string`; diff first if it exists). In
   edit-mode scripts always `require(UIKit:Clone())` — Studio caches required modules.
3. **Ask before you build** when anything is ambiguous (missing data, entry point, replace vs add,
   theme). **Never delete UI without asking**; back replaced frames up to `ServerStorage.UIBackups`.
3b. **References before building (mandatory).** No reference from the user → first look on
   **https://ui-resources.com/** (the owner's go-to library of Roblox UI resources; its Tips/Docs are
   condensed in `reference/ui-resources-tips.md` — read it before choosing colours) for a matching
   screen/kit/style, then YouTube UI showcases / X posts of similar top games (grab frames), then the local `reference/` gallery, then `roblox-image-gen` for a theme board.
   Don't hunt random sites. Show the user the 1-3 picks and build from the chosen one.
4. **Pick the theme and colours**: `K.SetTheme("Studs" | "Bright" | customTable)` BEFORE building.
   Every colour slot takes a colour spec — role (`"Primary"`), palette name, ONE base colour
   (`"#3BA7FF"` → auto 3-stop ramp), explicit / positioned stops, `{Base=..., Light=, Dark=}`,
   `{Flat=...}`. Never fight the defaults — pass the exact colour the user wants.
5. **Build static UI with `execute_luau`** using the kit. One window per call, windows start
   `Visible = false`, repeatable rows/cards are an invisible child named `Template`.
6. **Finalise studs**: `K.WithVisible(window, function() K.FinalizeStuds(window) end)` (make an
   invisible `Template` visible inside the callback).
7. **Screenshot and iterate** — show only the window you check, restore every Visible/Enabled you
   touched. Edit-mode captures do NOT render ViewportFrames, and a ViewportFrame's `CurrentCamera`
   reference built in Studio can be lost after a reload: frame 3D previews at RUNTIME (create the
   Camera in code) and verify them numerically in a playtest.
8. **Wire a client controller**: fill text from configs, open/close through `UIMotion.Windows`,
   animate through UIMotion. When changing an existing script's source from a plugin script, use
   `ScriptEditorService:UpdateSourceAsync` (plain `.Source =` is ignored for scripts open in an
   editor tab) — `multi_edit` is safe.
9. **Playtest** (`start_stop_play`), drive with `user_mouse_input` on instance paths, read
   `get_console_output`. Note: `execute_luau` on the Client runs in its own module cache — calling
   the game's modules from it does not touch the game's state; drive real buttons instead.
   Don't grant currency / wipe data to test (Studio may write real DataStores); simulate maths
   on the server instead.
10. **Restore the scene**, sync any kit changes back into this skill's `kit/` folder, report what
    was verified and what wasn't.

## Lessons from the user (art-director reviews, Nov 2026)

- **Identify the font before building text** (owner, 2026-12-05, TDS level bar copy). I guessed FredokaOne; the owner saw Montserrat. Run
  `replicate-mode/scripts/study_tools.py font --box ... --text ... --light` (`--light` for white text on dark). It
  ranks Roblox's own fonts from Studio's `content/fonts`. Pick the best **Roblox** face; Segoe and Arial don't exist in
  Roblox. For heavy white HUD numbers with a black stroke, Montserrat Heavy/Black is the usual match, one size smaller
  than FredokaOne at the same height.

- **Always the game's own theme.** Never invent a new theme or font; the existing kit theme and
  header style are the brand. "Think differently" means better layout and spacing, not new looks.
- **References = layout only; look = the one default theme** (owner, confirmed again 2026-12-02).
  References come from many authors with different styles; take structure (grid, lanes, where buttons
  sit, which states exist) and build it in the **Studs** theme (from the Bespoke Stud UI Kit). Never copy
  an author's colours, frame shapes or title treatment. The CTA quests frame is Bespoke too, so its
  1:1 copy already was this theme. New themes only through an element sheet (`etalons/README.md`).
- **Etalon gate, first run (Playtime vs X-24, 2026-12-02):** a `UIGridLayout` placed straight in a
  padded `Body` sizes cells from the unpadded box → wraps to 3 columns; put the grid in an inner
  `Grid` frame (Size 1,1). Cells + gaps must sum ≤ 1 (4×0.24 + 3×0.0125). A button with
  `SizeConstraint = RelativeYY` needs X scale = Y scale. A UIStroke `Border` draws outside the frame —
  for an inner rim shrink the rim frame by the thickness. X-24 headers are smooth (no studs, no
  slash) — but that was the author's look; we rebuild in Studs. Composite: `kit/etalon-compare.ps1`.
- **Mock in Figma first when the layout is new.** You cannot see Studio; Figma screenshots let you
  judge composition. Workflow: `create_new_file` → `create_session` → upload the needed icons from
  `assets/icons/` with `upload_assets` (POST each PNG; retry timeouts — check every returned hash is
  unique) → build with `use_figma` (Montserrat Black/ExtraBold stands in for Gotham SSm, kit
  gradients as linear fills, black OUTSIDE strokes + white inner-shadow highlight) → screenshot →
  fix → screenshot. Then convert Figma pixels to scale fractions and build in Studio with UIKit.
- **Verify numerically in Studio** after building: sibling overlaps, out-of-parent, gaps in px, and
  `TextFits`. Note `TextScaled` forces wrapping — setting `TextWrapped = false` silently turns
  `TextScaled` off. Keep scaling on and cap `UITextSizeConstraint.MaxTextSize` so labels stay on one
  line; give paired buttons the same cap. `TextSize` reads 8 when scaled — don't use it to count lines.
- **Use the header**: put one secondary/monetisation button (Skip, Buy Robux, Info) next to the close X.
- **Locked rewards stay readable**: small lock badge, reward dimmed, never hidden.
- **Generic placeholder content in templates and mocks.** Never use the current game's items,
  currencies or names (no "Rat Ticket", "Cheese"…) in skill templates or training mocks — it
  confuses later work in other games. Use basic stand-ins: coins, gems, potions, levels, spins,
  "Collect 100 coins", "Win 3 rounds", and the generic icons in `assets/icons/README.md` (coin,
  clock, target, dice, potion, upgrade, wheel, lock, check). Real game content only when wiring
  the screen into that game.
- **Theme each window instead of fixed colours.** Headers are not always Violet and Robux buttons
  are not always Pink: pick a header hue for the window (Ocean for quests, Violet for passes,
  Amber for crates…), one accent for its selected/secondary states, and a Robux button colour that
  sits well with that header (e.g. gold on blue). Keep the semantic roles that never move:
  Green = confirm/claim/buy, Red = close, Grey = disabled/claimed.
- **Studs only on big coloured surfaces** (header, large lane/feature tiles, the main CTA). Small
  buttons, tabs, pills, row buttons, icon tiles and progress fills stay clean gradients — remove
  the `Studs` image from their `BG` (`for d in btn:GetDescendants() if d.Name == "Studs" then d:Destroy()`).
- **Don't box a list of boxes.** When rows/cards are already insets, their scroll container stays
  fully transparent (no dark well, no stroke) — a second background behind them is noise.
- **Small things that break-out sell** — an icon overflowing a button corner, a round timer badge
  on the opposite corner, a tinted glow behind the icon. Check clearances numerically after.
- **Card badges ("OP!", "BEST VALUE") are not solved yet**: flat pink boxes look cheap, and the
  shaped badge kit (starburst, ribbon, sash, tab) was rejected too. Leave them off until a new design
  is approved.
- **Money text (approved, optional)**: free-standing Robux / cash amounts use
  `Gradient = "TextMoney"` (green), ExtraBold, black outline 0.10; inside a coloured button keep
  white. Recipe: `ux-patterns.md` → Money text.
- **Rainbow (approved, optional)**: when something should be marked as rainbow — one special /
  limited / OP thing per screen. Palettes `Rainbow` (backgrounds) / `TextRainbow` (text), animated
  with `UIMotion.Gradient.Scroll`, text and background in opposite directions. Recipe:
  `ux-patterns.md` → Rainbow.
- **Halftone / pattern overlays** for surfaces: `reference/halftones.md` (not tested in a screen yet).
- **Center icons in their tiles** (y 0.5) unless a label sits under them inside the tile.
- **Round surfaces with studs**: a UICorner on the BG does not clip the stud image (rectangular
  clip) — make that BG a `CanvasGroup` with `UICorner 0.5`, or a square of studs shows around
  the circle.
- **Screenshot without Figma**: show only the window you check (disable other ScreenGuis, restore
  after), then capture the Studio window from PowerShell (`System.Drawing` `CopyFromScreen` on the
  `RobloxStudioBeta` main window) and Read the PNG; crop + upscale for small HUD pieces.
- **The game's own UIKit may be older than this skill's kit** (no `Surface` / `FancyText`, colour
  names `Green`/`Grey` instead of roles). List its exports first and build with what it has.
- **Figma Starter plan has a daily MCP call limit** — batch Figma work into few calls (build +
  screenshot in one), and when the limit hits, continue in Studio with the settled design.
- **Revive = quick decision**: a compact card or one big button that auto-dismisses; no header,
  no close, no "no thanks".
- Approved screens are master templates — see `reference/ux-patterns.md` (Season / Battle pass,
  Quests, Offer popup / Revive).

### From the X posts review (6.12, vault hub `03 References/X Posts 2026-12-06.md`)
- **Creative custom frames (owner rule):** a frame is themed from the game's world, not a generic box
  that pops in (thief's computer = CRT/console/glitch; comic = halftone + slam title; seasonal = decor
  layer). Choreography and timings: `roblox-ui-motion` → "Creative custom frames".
- **Screen checklist for a simulator** = the 33 frames of AkieDev's Cartoon UI Pack (vault note
  `AkieDev — Ultimate Cartoon UI Pack`). Built 6.12 in Studs with `kit/examples/build_akiedev_six.luau`
  (Ragdoll Sledding `StarterGui.AkieDevSix`, **approved by the owner 6.12** — "вот так и хотел"): Don't Leave gift,
  Welcome Back offline earnings (Claim x10 for R$), Summon Weather, Fuse Machine, Friend Rewards, Community Rewards.
  Batch 2 (`build_akiedev_batch2.luau`, `StarterGui.AkieDevBatch2`, waiting): Codes, Settings, Admin Panel, Server
  Message, Stats, Rarity bar. These are master templates: build new windows of these types from these scripts.
- **`K.Button` with `Icon` shrinks its Title** → long labels (20-char player names) become unreadable; set the Title
  height to ~0.6 after building and give the column room (Admin Panel players column 0.34 of the body).
- **"Take X's frames in our theme" = layout + UIKit, nothing else** (owner 6.12, angry): a session read
  "AkieDev in Bespoke" as "generate and slice images" and was stopped. Theme = `K.SetTheme("Studs")` + kit
  builders; image slicing / generation only when the owner asks for a NEW theme by a sheet.
- **Rows of cards sized by height (`SizeConstraint = RelativeYY`) overflow narrow columns**: check
  n × row height + gaps ≤ the column width (Summon Weather, 4 cards in a 0.68 column → row height 0.19, not 0.27).
- **A ProgressBar with a round `Icon` badge sticks out left of the bar** → the list is narrower and
  shifted right (Friend Rewards: width 0.84 at x 0.53). A sunray behind a tile at the window edge needs
  `ClipsDescendants` on the Body.
- **Seasonal event = decor layer over the existing window** (garland frame, snow caps on tabs and icons,
  seasonal icons), layout untouched (KarmaIsABad Christmas pack).
- **Offer cards:** each pass card in its own colour (gradient + sunray + halftone), icon left, title with
  "!", 2 lines, green R$ button; wide banners with gold corner brackets for the main offers on top
  (maryam_uiux). Battle pass: final-tier column always visible + Premium / Elite bundle offers under the
  grid, leaderboard with a pinned "YOU" row (R9Builds).
- **Proposal ❓ (not tested here): build a new frame in passes**, each checked with a screenshot (imkenz's
  AI tool): 0 three layout concepts from a numbered layout library → 1 grey wireframe on a 20 px grid →
  2-3 palette (header colour + ONE focal colour) → 4 studs overlay 0.3 → 5 effects (stripes, rays,
  exactly ONE shine, selection ring) → 5 text, every label centred → final.

### Upload UI redo, Catch the Artist (2026-12-09, after a revert)
- **Before rebuilding a lost frame, search the OTHER open places and the game's repos** (`CatchTheArtist/etalons`,
  `r-projects/*`): the v3 moderation frames + spec still lived in the lobby place. A rebuild from memory (Sonnet) lost them.
- **No UIKit in the place and no way to copy it** (Studio HTTP allowlist blocks localhost, no clipboard between two
  Studios) → build by **cloning the game's own Bespoke parts** (`GUI.WarningFrame` = window, header, green/red buttons)
  and re-skin with the kit ramps. Keep studs density when the aspect changes: `Studs.Size = (sy * 1.61 / aspect, sy)`.
- **Phones landscape: windows are boxes + aspect** (`Size = S(0.55, 0.55)` + `UIAspectRatioConstraint`, FitWithin):
  a phone gets the height-limited size, PC the width-limited one; no px caps needed. A status card with a mini-game is
  **landscape** (game square left, text + buttons right), not the portrait etalon card (buttons 25 px on a phone).
- **Check every screen by numbers without Play**: a preview ScreenGui with a device Frame of 844×390 / 667×375 /
  1024×768 / 1920×1080 px (UIScale 0.42 for the PC screenshot), clones of the HUD frames inside, then list size, position,
  off-screen, overlaps with the HUD and `TextFits` per element. Delete the preview + harness after.
- **Owner 9.12: an approved design beats a "fits better" redesign.** My landscape Bespoke card was replaced by the
  owner with "верни" the v3 etalon frames. Fix phone fit INSIDE the approved layout (move/shrink, fit pieces by px),
  never swap the layout. Extras go into the approved frame: the mini-game sits in the upload guide under Roblox's
  dialog and in the status card's preview square after a "Play game" button; Try again under the dialog.
- **Copying a module between two open Studios** = read its Source in chunks with `execute_luau` and write it with
  `multi_edit` (create with chunk 1 + a marker, then replace the marker). Copy only what the builder/view call.
- **Paired buttons: labels of the same length** ("Paint Pop" / "Try again"), else TextScaled gives them different sizes.
- `capture-studio.ps1 -Title "<place>"` when two Studios are open (it took the wrong window); run it with
  `-ExecutionPolicy Bypass`.

### Moderation frames, Catch the Artist (owner, 2026-12-08, very angry)
- **"Делай по скилу" = the whole gate, not memory**: owner screenshot = etalon → measure with `measure.ps1`
  → spec card → install UIKit → build with K.* → `ETALON | MINE | OVERLAY` composite → fix → show. The
  earlier frames were built by hand from my head and rejected as ugly.
- **Copy the etalon's TEXT too**, word for word (only swap the game's noun: painting → drawing). The
  owner checks "does the text match the reference?".
- **A guide around a Roblox CoreGui dialog** (Submit Image prompt) is in px offsets from the screen
  centre, because the dialog is fixed px (400 × 360): arrows on the Name row (y −74) and Submit row
  (y +136), the instruction next to each arrow. Side pieces get a `UIScale` "Fit" so they shrink
  toward the dialog on narrow screens; the title is clamped below the top edge.
- **Every state of a status frame must be visible**: build one modular card + a data table of states,
  and show the owner a grid of all states. Failures before the upload (cancelled, failed, bad name) →
  the etalon's "Couldn't upload" mode with Try again while time is left.
- **A preview ScreenGui made with `Instance.new` defaults to `ZIndexBehavior.Global`** → UIKit button
  titles (ZIndex 2 under a ZIndex 3 button) vanish. Set `Sibling` on every gui you create for previews.
- **No arrow icon in the pack** → frame-built arrows were rejected ("немного плохо"): give the owner an image prompt in
  Gvesster style, they generate it; key the black background out by the outline colour (navy B ≈ 38 vs 0), crop, upload
  under the group (`Icon_ArrowLeft` 99147350525095).
- **Phones**: the guide fits to the free px beside the 400 px dialog minus a 48 px notch margin on touch; text wraps to
  2 lines before it shrinks; the title hides when the top bar + dialog leave < 30 px. ScreenGui `ScreenInsets = None` so
  our centre = the dialog centre. Emulate a phone by resizing the frame to 844×390 / 667×375 with a fake 400×360 box.

## Non-negotiable style rules

- Scale-only sizing (`UDim2.fromScale`) + `UIAspectRatioConstraint` on every window and on rows sized by width in a UIListLayout — nowhere else (no ARC on grid cells or nested plain frames; see `reference/ui-resources-tips.md` §5).
- Colour: contrast first, one accent for the primary action, dark themes on near-black (never `#000` surfaces), text colours from the contrast grid — `reference/ui-resources-tips.md` §1–4.
- Geometry: AnchorPoint = the corner/centre the element is placed at; nested corners `inner radius = outer − gap`; equal padding on all sides; px→Scale formulas, AutomaticSize SizeConstraint rule, ScrollingFrame `CanvasSize 0 + AutomaticCanvasSize` — `reference/ui-resources-tips.md` §6–13.
  Every `UIStroke` uses `StrokeSizingMode.ScaledSize`.
- Coloured surfaces = white background + vertical `UIGradient` (light → saturated → dark) + bevel
  (outer outline + inner 65%-transparent white highlight); stud overlay only on big surfaces (see
  lessons above).
- Text = Gotham SSm, white, outlined (`UIStroke` 0.08–0.14), `TextScaled` + `UITextSizeConstraint`.
  Heavy for titles/buttons/names, ExtraBold for secondary/rarity, Bold for paragraphs.
  Big headlines/prices/stickers use `FancyText` (gradient fill + dark tinted outline).
- Header colour identifies the window; action colours are semantic ROLES and never change meaning:
  **Primary = confirm/buy/equip, Danger = close/decline, Disabled = disabled/equipped/unselected,
  Secondary/Tertiary = alternative actions, Premium = Robux, Upgrade = levels, Info = neutral**.
- Rarity always uses the rarity ladder (Common grey → Uncommon green → Rare blue → Epic purple →
  Legendary gold → Mythic red, Exclusive pink).
- Close button: Danger-coloured square "X" at the header's right edge on every dismissible window.

## UX rules (short — details in ux-patterns.md)

- One primary action per view, biggest and Primary-coloured.
- Cost on the button (`Subtext = "$750"`); unaffordable = Disabled colour + shake on press, never hidden.
- **Robux prices always show a crossed-out "was" price (real × 1.05–1.15, ending in 9) before the
  real price**, one RichText line with `<s>` — recipe + `PriceText` helper in ux-patterns.md.
  Turn `RichText` on for the button's Title/Subtext after building.
- Feedback within 100 ms (UIMotion handles hover/press/click automatically for every button).
- Gacha: show the exact server odds before purchase (same config module), duplicates spelled out,
  skippable animation, multi-open on one screen.
- Locked items stay visible (veil + "?") with a path to their source.
- Close windows when gameplay starts. Mobile tap targets ≥ ~8% of window height.
- **Mobile first** (80% of daily players, 46% of spend are on mobile): size with Scale, not Offset;
  ~4 buttons on the HUD, ONE big main action bottom-right, secondary buttons inside a menu; keep clear
  of the notch and Roblox's own buttons; giant readable fonts; check in the device emulator.
- **Juice every action**: sound, `+1` floating numbers, small camera shake, fast-fading debris; rising
  pitch on repeated pickups; delay reward reveals (shake ×3 → crack → reveal) instead of instant pop.
- **Player names (owner rule 2026-11-26, very important):**
  - In every mock/template, any label that will show a player name gets the placeholder
    **`OnlyTwentyCharacters`** (exactly 20 chars = Roblox maximum for both username and display name).
    Check it fits. If it doesn't, fix the layout until the 20-char name fits perfectly: widen the box,
    or `TextScaled = true` + `UITextSizeConstraint` (MaxTextSize = the normal size, MinTextSize ≥ ~12)
    so long names shrink and short ones stay normal. Never let it overflow, wrap onto two lines or get
    cut with "…".
  - **Username** (`Player.Name`) is always shown with **`@`**: `@Bacon`. **Display name**
    (`Player.DisplayName`) is shown as is, **without `@`**: `Bacon`. When both are shown (profile,
    trade, gift list): display name big on top, `@username` smaller and greyer under it.

## Code conventions when wiring

Follow the target game's conventions (module layout, comment language, remote wrapper). Server is
authoritative for anything that costs or grants value. Tuning numbers live in config modules shared
by server and UI.

### SurfaceGui board, Find the Meme EventsStand (owner, 2026-12-10)
Reference = in-world "Next Event in" board. Owner's fixes after my build:
- **"Use the reference style" ≠ the kit's window**: on a part the board itself is the background — **no root
  background, no frame/border** on the SurfaceGui. Only the content: title, lines, timer strip, insets.
- **Every font = Montserrat** (Heavy) when the reference looks like it; don't default to FredokaOne / Gotham.
- **Icon boxes are SQUARE and of DIFFERENT sizes** (one big "Event Chosen", two small stacked "Block"/"Luck"):
  `UIAspectRatioConstraint 1` on every box, size from one px side → scale (side/W, side/H).
- **Status strip** ("NO EVENT"/timer) = near-black bar `BackgroundTransparency 0.5`, spanning the **full board width**
  (owner set Size X 1.1 of a 0.92 panel = edge to edge); the dividing lines span the full width too; the timer text
  stays narrower (~0.7) inside the strip.
- Inset boxes: `BackgroundTransparency 0.5` (board shows through), icons fully opaque (no dimmed placeholders).
- Labels sit right on top of their box (label bottom touches the box top), not floating above.
- **No autoscale on a SurfaceGui** (`PixelsPerStud`) → `FixedSize` strokes are in px. Compute each stroke from the
  element's real px size (canvas = part size × PixelsPerStud): text ≈ 9% of the line height, box border ≈ 2.5% of the
  side. Bigger element → thicker stroke; never one thickness for all.
- **Stud tiles by SCALE, never Offset**, and remember **the Studs texture (`82443028083298`) is a SHEET of ~35 studs
  across (aspect 1.61), not one stud**. `fromScale(1/6,1/6)` made studs microscopic (≈200 per box). Pick the stud
  size you want in px (reference board ≈ 40 px per stud, 4–7 studs across a box), then
  `sheetW = 35 × studPx`, `sheetH = sheetW / 1.61`, `TileSize = fromScale(sheetW / boxW, sheetH / boxH)` (values > 1 are
  normal). Offset tiles change density with the element size and PixelsPerStud. Screenshot up close to check the count.

## Частые ошибки (никогда)
- Stud texture `TileSize` in Offset, or 1/n of the box → **Scale from the sheet**: the texture is ~35 studs wide, `TileSize = fromScale(35×studPx / boxW, 35×studPx/1.61 / boxH)` (owner 10.12: "микроскопические").
- SurfaceGui board with a root background + frame "like a window" → no background, no frame; the part is the board (owner 10.12).

Rules from the owner's reviews, format "wrong → right". Add one line per correction.

- Highlights as extra strip frames, helper "Bevel" frames or stroke layers with transparency cuts → ONE bevel UIStroke DIRECTLY on the element (next to its black border stroke; Roblox draws both): `BorderStrokePosition` Inner, `BorderOffset` 0, `Transparency` 0.5, `ScaledSize`, vertical UIGradient tuned to the surface colour. No extra frames.
- Close X: gradient `#F2403F` → `#A80A0E`, inner bevel stroke `#D00D0D` → `#C66062` (dark top, light bottom), thickness 0.05, glyph 55% of the button.
- Price corner as a hard-edged gradient trapezoid → a rotated (55°) green frame with a thin black stroke, clipped by the row (`ClipsDescendants`), `B.PriceWedge`.
- Stud texture large or clearly visible, on every surface → tiny (~1.2% of screen height), barely visible (ImageTransparency ~0.93), only on headers and buttons.
- Text outline that reads as a 3D drop (thin on top, thick below) → nearly even dark outline, only 1–2px heavier at the bottom (small drop on the shadow copy).
- Close X in a "nice" softer red → the reference red exactly (`#D61216` body, `B.C.Close`), same in every frame.
- Adding things the reference does not have (HUD buttons, tabs, currency counter, progress bar, "next reward" timer) or renaming the screen (Daily instead of Playtime) → copy the reference screen: same title, same content, same layout. Practice frames are single frames, not a whole game UI.
- Timer text plus a lock icon on locked cards → timer text only ("Unlock In 15m:12s").
- A "secret ?" card added by habit → no secret card unless the reference or owner asks for one.
- Claimed state as a green veil over the card → (open: try a faded card + check; owner reviews).
- Text UIStroke with the default join → `LineJoinMode = Bevel` on EVERY text stroke (gold standard for game text).
- Border stroke `Miter` on a ROUNDED frame / button / pill / tile (owner 10.12, angry) → any surface with a UICorner gets `LineJoinMode = Round` on its border strokes; Miter only on square surfaces. Check before showing: every non-text UIStroke whose parent has a UICorner must be Round.
- ScrollingFrame where the last items sit below the scroll limit (owner 10.12, "сколько раз повторять") → ALWAYS check that everything can be scrolled to: after building, compare `AbsoluteCanvasSize.Y` with the bottom of the last child, then scroll to the end in Play and screenshot. `AutomaticCanvasSize` ignores children sized by `UIAspectRatioConstraint` (grids/rows with ARC) → set `CanvasSize` from `UIListLayout.AbsoluteContentSize` in the controller (+ a few px) and update on its change.
- Default thick dark scrollbar → scrollbar thin (`ScrollBarThickness` 3–4) and almost invisible (`ScrollBarImageTransparency` ~0.6, light colour), or hidden.
- Tiles / cards glued together in a grid → always a visible gap (CellPadding ≈ 3% of the row, plus a gap above each section header).
- Same colour on every item card when items have their own identity (events, biomes, worlds) → give each item its own colour (gradient ramp from one base colour, light top → dark bottom) and tint the details panel with the selected item's colour.
- Details / preview panel next to a list taking ~40% of the window → keep it ~1/3 of the body; the list is the main thing.
- Section labels with invented tags ("TIER 1 · VIBES") → plain names ("TIER 1") unless the owner asks for tags.
- Naming a child frame/stroke like a GuiObject property (`Selected`, `Active`, `Visible`, `Size`…) → `tile.Selected` returns the property, not the child (bug twice, 10.12). Use unique names (`SelectRing`, `LiveBadge`).
- TextLabel wrapped in a holder Frame of the same size → the TextLabel goes DIRECTLY into its parent (button, card, header, row). No extra hierarchy.
- Hand-placed groups (buttons side by side, tiles, hotbar, tabs, stat rows) → ONE container Frame (or ScrollingFrame if it can overflow) with `UIListLayout` / `UIGridLayout`, `SortOrder = LayoutOrder`, Padding / CellPadding in **scale only**, alignment set so the rest re-centres when one item is hidden (`HorizontalAlignment` / `VerticalAlignment`, `HorizontalFlex` / `VerticalFlex` = SpaceBetween/SpaceEvenly when needed, `UIFlexItem` for a stretching bar). Equal spacing everywhere.
- Bars with labels (XP / level / timers) placed by hand → a row with `UIListLayout` Horizontal, centred: `56%` text → padding → bar → `lv. 25` text.
- One halftone for every style → the pattern that matches the reference; checker styles (Candybox) use the white checker `rbxassetid://4503678079` (Tile) + `UIGradient` Transparency top 1 → bottom 0.
- Icons without rays → almost every icon gets a Sunray (`rbxassetid://72235498269874` or `rbxassetid://134150243579504`) about 1.8× the icon, centred, ZIndex 1–2 BELOW the icon (ScreenGui `ZIndexBehavior = Global` so a child can sit under its parent).
- Header icon built as a button → plain ImageLabel icon + its Sunray.
- One or two strokes on a surface → THREE UIStrokes on every button / card / window / tab: (1) dark border Outer, (2) white rim Outer with `BorderOffset` = border thickness, (3) white Inner, no gradient, ~0.5 transparency (soft, not bright).
- Surfaces without gloss → static gloss ImageLabel `rbxassetid://112589768271794` on every button and header (clipped to the element).
- Square tile buttons (Rebirth, Stats, Index, Backpack, Teleport, Settings): label TextLabel directly in the button, `Size = {1,0},{0.25,0}`, `Position = {0,0},{0.825,0}` (overlaps the bottom edge like the reference).
- Card depth `UIShadow`: `Offset = {0,0},{0.06,0}`, `Spread = {0.03,0},{0,0}`, BlurRadius 0, colour = dark border tint (other elements: tune per element).
- UI built at runtime by a client script (UIKit calls in `Start`) → **frames are pre-made in `StarterGui`** (built once with `execute_luau` in edit mode and saved with the place, `Visible = false`, repeatable cards as an invisible `Template`). The controller only finds them, clones `Template`, fills text and wires buttons. Designers must be able to open and edit the frame in Studio without reading code. Applies even when the game's existing HUD is runtime-built (owner 28.11, inventory v1).
- Gloss / shine / studs / glow sticking out of a header, button or card → every decoration is clipped to its surface (`ClipsDescendants` on the surface or its BG frame; CanvasGroup only for rounded clipping). Check numerically after building: no descendant's AbsolutePosition/Size may cross its surface's bounds (owner 28.11: header shine crossed the header edge).
- Header counters without a label or icon ("1/1", "18/100") → no numbers the player cannot read at a glance; a header pill needs an icon or a word and a reason to exist.
- Simulator controls copied into a non-simulator game (Equip Best, Unequip All, Delete, slot counters) → controls follow the game's genre. One-per-slot loadouts (one sled, one trail) need only EQUIP / EQUIPPED. Deleting owned items is pointless; if items should leave the inventory it is SELL, and only in games with that economy (owner 28.11).
- UI/UX remarks written only into the game note or memory → **every UI/UX lesson goes into this skill immediately** (this list / ux-patterns), then push.
- Rounded corners on bars, backgrounds or tiles in a theme whose surfaces are square (quests 29.11: rounded bonus bar + rounded icon tile in a square Studs window) → **keep the theme's shape language everywhere**: square theme = no UICorner on anything (bars, fills, tracks, pills, badges, icon tiles); rounded theme = the theme's radius everywhere. Never add a UICorner by habit; take corners only from the theme (`UIKit.Theme.Corners`). Check before showing: list every UICorner in the frame.
- Same ScaledSize stroke fraction on everything (owner 6.12: "чем больше фрейм в фрейме, тем больше UIStroke") → ScaledSize = fraction of the PARENT's shorter side, so a big inset/well gets a fat outline (Summon Weather measured: details well 8 px, event inset 3.5 px, buttons 3 px, item tiles 1.4 px). After building call `K.EvenStrokes(window)` inside `WithVisible`: every non-text stroke gets one pixel width (0.0075 × the window's shorter side), still ScaledSize. Check by listing stroke px per element.
- Owner-approved frames from live games are the best reference: **Catch the Artist's quest frame (Bespoke kit, bought by the CTA owner) is THE quest window (owner 29.11)** — use the kit builder `roblox-starter-kit/kit/StarterGui/build_quests_frame.luau` (1:1 copy; options: 3 rows / scroll for 5+ / pinned bonus quest). The earlier quest window built from the Figma "Scene / Quests" mock was rejected ("полная хуйня") — do not rebuild it. Rule: when the owner names a live-game frame as the base, copy it 1:1 by serializing the Studio tree, never re-draw it.

## Напоминалка: Figma MCP и лимит запросов (owner 08.12.2026)

The official Figma MCP (remote or desktop) gives very few read requests on Starter/low seats, so there is no room to try things. **Before the next Figma session, set up a local server instead of relying on the official one, and check what is actually limited:**
- **Framelink / Figma-Context-MCP** (`npx figma-developer-mcp --figma-api-key=<PAT> --stdio`, GitHub GLips/Figma-Context-MCP): runs locally, reads the file through the Figma REST API with the owner's personal access token (scopes `file_content:read`, `file_dev_resources:read`). Allowed, not a hack. The REST API still has limits by the file owner's plan, but they are much looser than the MCP tool quota. Add `--skip-image-downloads` if only layout is needed.
- Cut reads: fetch the frame tree once, cache it to a local JSON in the project, and work from the cache. Write-only tools (creating nodes) are reported as not counted.
- If a "cap reached" error comes with an old token, make a new PAT first (forum report).
- Ask the owner before installing anything; the PAT is the owner's secret, it goes into the MCP config only, never into chat or files.
