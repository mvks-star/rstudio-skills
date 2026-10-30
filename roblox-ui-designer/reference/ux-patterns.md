# UX patterns & screen recipes

## Universal rules
1. **Hierarchy**: header (what is this) → toolbar/tabs (where am I) → content → primary action
   bottom/right. One green primary action per view.
2. **Feedback**: hover/press/click on every button (UIMotion.Buttons, automatic), busy state while waiting on the server
   ("Opening...", "Buying..."), failure = shake + keep state, success = pop/sunray.
3. **Honesty**: price on the button, disabled-but-visible when unaffordable, duplicates and
   conversions spelled out ("DUPLICATE +$600"), gacha odds identical to server config.
4. **State, not mode**: show current state on the item (EQUIPPED pill, level pill, lock veil)
   instead of hidden toggles.
5. **Recoverability**: every modal has Continue/Close; destructive or expensive (> ~10× base
   price) actions get a confirm popup (Notifications V2 style: header, question, Decline red /
   Accept green).
6. **Consistency**: same component for the same job everywhere; same colour = same meaning.
7. **Data in configs**: never hard-code prices/odds/names in UI. Controllers overwrite Studio
   placeholder text from configs on Init.
8. **Lifecycle**: windows close when a round/match starts; open/close through the game's window
   manager so only one main window is open at a time. Overlays (reveal, results) sit above with
   high ZIndex and are not managed as main windows.

## Recipes

### Shop / Store (wide or standard panel, Pink header for Robux, Yellow/Amber for soft currency)
Sections in a vertical ScrollingFrame: banner offers (gradient inset, title in caps, price buttons
row), then grids of products. Each product: card + price button. Limited offers: timer text in
gradient + "LIMITED TIME ONLY" multi-colour word art.

### Inventory (standard 1.61 panel, Rust header)
TabBar (one tab per category, each its own colour) → left: "Collected X / Y" + 4–5 column
ScrollGrid; right: Details inset (rarity word, name, big preview card, level pips, description,
primary button). Owned first, then by rarity. Locked: veil + "?" + hint + button that leads to
the source ("Open Crates"). Primary button states: Equip (Green) / Equipped (Grey) / Open Crates
(Yellow) / Locked (Grey + shake).

### Crate / Gacha / Egg (wide 1.75 panel, Amber header)
Info bar (cash + "Live server odds • every pull is independent"). One column per crate tier:
title bar in tier colour + price pill, preview well (3D viewport of the crate + tinted sunray +
"BETTER ODDS!" tag on the premium tier), DROP CHANCES list (one light row per rarity: swatch,
rarity word in rarity gradient, exact % right-aligned, Common→Mythic), category split note,
x1/x3/x5 buttons with total cost subtext, grey when unaffordable.
- Single open → full-screen reveal (choreography in the roblox-ui-motion skill): dim fades in,
  crate drops in, charges ~1.3 s (growing shake + swell + pulse rings; click/Space/A skips), burst
  = rarity-tinted flash + shockwave ring + confetti scaled by rarity (Legendary+: screen shake +
  second confetti wave from the top), then twin counter-rotating rays, card lands with an elastic
  swing, labels/pill/buttons pop in sequence, card breathes. Outcome pill: NEW! / ↑ UPGRADE I /
  DUPLICATE +$X (no "!" after roman numerals — "I!" reads as "II"). Open Again (with cost) + Continue.
- Multi open → results panel (Violet header): summary line ("Premium Crate x5 • 2 New •
  1 Upgrade • +$600"), all cards in one row, revealed one by one (0.18 s apart) with alternating
  elastic swing, ring per card, confetti + rays only behind Epic+, refund floats up as "+$600";
  Open Again xN + Continue. Never replay the single animation N times.

### Rewards / Daily / Playtime (standard panel)
Grid of day cards; claimed = Grey + check, today = highlighted outline + pulse, future = dim.
Big Claim button (Green) bottom; countdown text when nothing to claim.

### Quests (standard panel, Violet header)
Tabs Daily/Weekly; rows = light inset with title, progress bar (gradient fill in dark inset),
reward pill, Claim button per row; Claim All bar at bottom.

### Confirm / Notification
Confirm (V2): small panel, header colour of the action, one-line question, Decline (Red) /
Accept (Green) side by side. Toast (Popup): bottom-right dark box, Heavy title + ExtraBold line,
auto-dismiss 3–4 s.

### HUD
Left/right column of square icon buttons (dark tile, coloured outline, icon, caps label below,
red "!" badge for attention). Currency box bottom-left: dark inset, green gradient number,
green "+" button. Never cover the centre during gameplay; hide menus during rounds.

## Accessibility & platforms
- Text never below ~14 px at 1366×768; use `UITextSizeConstraint` max to stop giant text on 4K.
- Colour is never the only signal: rarity word + colour, lock icon + veil, pill text + colour.
- Gamepad: keep buttons `Selectable`, give windows a sensible first selection, Space/A skips
  animations. Touch: whole card is the hit area (`Hit` button), not just a small label.
