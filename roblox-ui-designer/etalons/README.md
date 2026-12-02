# Etalons — "make it look like THIS"

An etalon is a screen the owner approved as the target look. Visual work is done only when the
result stands next to its etalon and is not worse. Taste and kit defaults never replace it.

Default-look etalon set: **X-24 CfxZidan Stud UI Pack** (owner 2026-11-25: "almost ideal" for the
default theme). Images: `x24/`. Written rules per screen: `reference/ux-patterns.md` →
"Default theme frames (X-24)". A game with its own reference overrides this set.

## The gate (every window, no skipping)
1. **Pick the etalon** from the table below. No row → ask the owner for one; don't build blind.
2. **Measure it first** with `kit/measure.ps1` (`Size`, `Runs`, `Col`, `Row`) and write a spec card
   `specs/<window>.md`: window aspect ratio, header height %, outline px, corner, padding/gaps %,
   tile grid, text size ratios, every colour as hex (header stops, panel, tile rarities, buttons, text
   outline). Numbers, not adjectives.
3. **Build** with UIKit from the spec card (colours and proportions from the card, not theme defaults).
4. **Capture** with `kit/capture-studio.ps1`, scale to the etalon's pixel size, make a composite:
   `ETALON | MINE vN | 50% OVERLAY`. Save to `compare/<window>-vN.png`.
5. **Diff by numbers:** re-measure your capture with the same calls. Tolerances: sizes and positions
   ±5%, outline ±1 px, colours visibly the same hue/brightness (hex within ~12 per channel), same tile
   count and button order. Write the misses as a list.
6. **Fix and repeat** (max 3 rounds), then show the owner the composite. Only the owner's "ok" marks
   the row ✅; the window then becomes a master template in `ux-patterns.md`.
7. **Lesson** — what was off and how it was fixed → "Lessons from the user" in `SKILL.md`.

## Kit windows → etalon
| Kit window | Etalon | Status |
|---|---|---|
| Gifts / Playtime rewards | `x24/04-playtime-rewards.png` | v3 built (compare/playtime-v3.png), waiting owner |
| Spin wheel | `x24/05-spin-wheel-buy-spins.png` | — |
| Shop (gamepasses) | `x24/02-shop-gamepass-cards.png` | — |
| Daily shop | `x24/03-daily-shop.png` | — |
| Quests | Catch the Artist quests frame 1:1 (approved 29.11), alt `x24/07-quests.png` | ✅ CTA |
| Inventory | `x24/09-inventory-pets.png` | — |
| Invite friends / social | `x24/17-invite-friends.png`, `x24/18-free-reward-checkboxes.png` | — |
| Confirm popups | `x24/19-confirm-popups.png` | — |
| Notifications | `x24/01a-hud-notifications.png` | — |
| HUD | `x24/01-hud.png` | — |
| Daily reward (streak), Codes, Settings, Admin | none yet ❓ — ask the owner | — |
