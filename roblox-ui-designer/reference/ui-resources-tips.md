# ui-resources.com — Tips & Docs (owner's mandatory UI source)

Analysed from the site's Tips/Documentation tabs (screenshots in `ui-resources/`). Apply on every
screen together with the theme; when a rule here conflicts with a reference the owner gave, the
reference wins (shared rule 1). More screenshots will be added — extend this file, don't replace it.

## 1. Contrast first (`color-good-vs-bad.png`)
- Text must be easy to read on its background. Bad: saturated red panel + bright green title + light-grey
  placeholder on white input + yellow button. Good: calm light panel, dark title, dark-grey input with light
  placeholder, ONE accent colour (blue) for the main button.
- Few colours per screen: background family + text colour + one accent for the primary action. Too many
  colours confuse; important elements must be the ones that stand out.

## 2. Colour theory → how we pick a palette (`colour-theory.png`)
| Concept | Use in Roblox UI |
|---|---|
| Complementary (opposite on the wheel) | Primary/CTA button vs panel colour, promo badges — maximum contrast |
| Analogous (neighbours) | Panel, header, tabs of one window — harmony |
| Triadic (3 evenly spaced) | Rarity / category colours that must stay distinct |
| Monochromatic (one hue, different value/saturation) | Layers of one window: body → inset rows → borders → hover |
| Warm vs cool | Warm (gold, orange, red) = energy: rewards, buy, alerts. Cool (blue, navy, teal) = calm: menus, backgrounds |
| Hue / Saturation / Value | Change **value** for layers and states, change **hue** only for meaning (accent, rarity, danger) |
Rule: pick a base hue, build the window monochromatically, add one complementary accent for the CTA.

## 3. Dark themes: near-black, not #000 (`dark-palette.png`)
Never use pure `#000000` for big surfaces; use near-blacks and step the **value** up for each layer
(background → panel → inset/row → hover/selected), ~6–12 RGB points per step.
| Neutral | Cool/blue-ish | Warm |
|---|---|---|
| `#0A0A0A` Rich Black, `#0C0C0C` Oil Black, `#121212` Charcoal Gray, `#161618` Jet Black, `#181818` Iridium, `#191919` Dark Slate Gray, `#1B1B1B` Coffee Bean, `#212121` Midnight Blue, `#252525` Outer Space, `#2A2A2A` Jet | `#0B1215` Obsidian, `#11181C` Arsenic, `#101720` Smoky Black, `#1D1F21` Gunmetal, `#212427` Dark Gray, `#212124` Charleston Green, `#222428` Ebony, `#242526` Black Olive, `#212A37` Oxford Blue | `#100D08` Black Chocolate, `#232023` Eerie Black |
Example ladder (cool): `#101720` bg → `#1D1F21` panel → `#212A37` row → `#2A2A2A`/lighter hover.

## 4. Text-on-background grid (`text-on-bg-contrast-grid.png`)
Readable text colours per background (plain text, no stroke). Anything not listed = poor.
| Background | Good text colours |
|---|---|
| Red | yellow, green, blue, cyan, white, dark grey, black |
| Orange | blue, black |
| Yellow | red, blue, purple, pink, brown, black |
| Green | red, blue, pink, brown, black |
| Blue | red, yellow, green, cyan, white |
| Cyan | red, orange, yellow, purple, pink, brown, black |
| Purple | red, blue, green, white, brown, black |
| Pink | red, blue, white, brown, black |
| White | red, yellow*, blue, purple, brown, dark grey, black (*only bold/stroked) |
| Brown | yellow, green, cyan, purple, pink, white, black |
| Dark grey | red, orange, yellow, green, cyan, purple, pink, white, brown |
| Black | red, orange, yellow, green, cyan, purple, pink, white, brown |
Notes: white and black are the safest text colours; orange/pink/green text is the riskiest on colour.
Our default **UIStroke on text** raises legibility, but don't rely on it to rescue a POOR pair — change the colour.
(Grid read from the image by Claude; if a cell looks wrong, re-check `text-on-bg-contrast-grid.png`.)

## 5. UIAspectRatioConstraint — don't spam it (`aspect-ratio-constraints.png`)
- Good: one constraint per **window/region** so sizes stay right on every device; on a TextLabel when the
  text must scale.
- Bad: on a child whose parent already has one for no layout reason; on every frame in the tree. It is
  visually messy and can degrade performance.
- Good tree: `Window(ARC) > Center(ARC) > Frame + UICorner > Close, Header > TextLabel(ARC + UIPadding),
  ScrollingFrame > UIGridLayout > cells (no ARC each)`, `Left(ARC) + UIListLayout`, `Right(ARC) + UIListLayout`.
- Kit note: UIKit adds ARC to windows and to **rows sized by width inside a UIListLayout** — that's a valid
  layout reason, keep it. Don't add extra ARCs to cells of a UIGridLayout or to nested plain frames.
