# Icon packs

`GvessterFreePack/` — 420 PNG icons (256 px). Variants per icon: "1st Outline" (dark outline),
"2nd Outline" (white outline), "White" (flat white, for tinting with ImageColor3).
Prefer these images over emoji everywhere (emoji render differently per device).

## Using an icon in Roblox
Roblox only shows uploaded images, and **Claude never uploads** (`claude-setup/NO-UPLOADS.md`: the
account Studio is logged in as is the owner's, and a moderated image can get it banned). Use an id
from the table below. If an icon is missing: copy the PNG to a short name (e.g. `named/LockIcon.png`;
the file name becomes the asset name), give the owner the list, the owner uploads it by hand and
sends the id; use a placeholder id until then. Check an existing id's owner with
`MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset).Creator`.

## Already uploaded by the owner (account exotusizm, user 5150166103), reuse these IDs
The left column names come from the game they were first uploaded for — use the icon by what the
picture shows (right columns), e.g. for templates: Golden Coin = coins, Clock = time, Target =
win/goal, Dice = reroll, Blue Potion = potion, Golden Upgrade = level up, Wheel = spin.
| Name | Source file | Asset |
|---|---|---|
| QuickRollIcon | Wheel 1st Outline | rbxassetid://73752160093088 |
| BouncyRindIcon | Golden Upgrade 1st Outline | rbxassetid://89894406098582 |
| SlipperyGlazeIcon | Blue Potion 1st Outline | rbxassetid://120978487621508 |
| SmokeBombIcon | Bomb 1st Outline | rbxassetid://86779381281500 |
| GhostPhaseIcon | Aura Purple Outline | rbxassetid://131963067843593 |
| GoldenShieldIcon | Shield 1st Outline | rbxassetid://101303791063668 |
| SprintBootsIcon | Blue Shoe 1st Outline | rbxassetid://107828222124868 |
| StickyGlovesIcon | Arm 1st Outline | rbxassetid://77848183233409 |
| GrappleHookIcon | Magnet 1st Outline | rbxassetid://134124711901657 |
| CheeseRadarIcon | Target 1st Outline | rbxassetid://116659440541435 |
| PounceIcon | Golden Paw 1st Outline | rbxassetid://130855775372447 |
| TimeFreezeIcon | Clock 1st Outline | rbxassetid://71375269602278 |
| LockIcon (asset name: "Lock 1st Outline 256px") | Lock 1st Outline | rbxassetid://127840518509577 |
| CheckmarkIcon | Checkmark 1st Outline | rbxassetid://113622468789402 |
| DebugIcon | Hammer 1st Outline | rbxassetid://126327050526733 |
| HopIcon | Blue Coil 1st Outline | rbxassetid://136027671055797 |
| CrumbDecoyIcon | Cookie 1st Outline | rbxassetid://122162741849710 |
| GreaseTrailIcon | Yellow Trail 1st Outline | rbxassetid://126951886223068 |
| StinkCloudIcon | Cloud 1st Outline | rbxassetid://113013849044113 |
| FonduePuddleIcon | Yellow Potion 1st Outline | rbxassetid://82781837159953 |
| HoleyPhaseIcon | Blue Aura 1st Outline | rbxassetid://135466551243684 |
| WheelStampedeIcon | Golden Coin 1st Outline | rbxassetid://78815215542894 |
| TripleSplitIcon | Dice 1st Outline | rbxassetid://120761386242490 |
| MoonCheeseIcon | Golden Planet 1st Outline | rbxassetid://79390006749709 |
| DiveIcon | Rocket 1st Outline | rbxassetid://136820448140013 |
| TumbleMasterIcon | Full Body 1st Outline | rbxassetid://108284300536074 |
| ShoveIcon | Red Arm 1st Outline | rbxassetid://134724196822776 |
| CheeseSnifferIcon | Magnifying Glass 1st Outline | rbxassetid://107201932102970 |
| BananaPeelIcon | Banana 1st Outline | rbxassetid://128454799243948 |
| GrappleIcon | Location Pin 1st Outline | rbxassetid://87411528164680 |
| HumanBowlingBallIcon | Golden Bubble Gum 1st Outline | rbxassetid://77671482723908 |
| FreezeRayIcon | Blue Lighting 1st Outline | rbxassetid://128077488507342 |
| BlinkIcon | Purple Magical Teleport 1st Outline | rbxassetid://107598191524069 |
| CheeseMagnetIcon | Golden Magnet 1st Outline | rbxassetid://106217452184846 |
| Icon_Warning (group 803068801, 2026-12-08) | Warning 1st Outline | rbxassetid://104031226130472 |
| Icon_X (group 803068801, 2026-12-08) | Red X 1st Outline | rbxassetid://140060673465399 |
| Icon_ArrowLeft (group 803068801, 2026-12-08) | owner-generated, Gvesster style, blue left arrow | rbxassetid://99147350525095 |

Add ids the owner uploads to this table.

**Asset names:** the older ids above were uploaded through Roblox Assistant and are named `Assistant_<hash>.png` on the account. They cannot be renamed through Open Cloud from the Assistant token (JSON PATCH /assets/v1/assets/{id} = 404, the API wants multipart with a file; user-owned assets = 403 "User not authenticated"). Rename them by hand on create.roblox.com (Creations → Images → asset → Edit name) using the Name column. New uploads always get a readable `displayName`.
**Open Cloud upload that works (owner OK, 2026-12-08):** `POST /assets/v1/assets` with `creationContext.creator.groupId = 803068801` (CTA group). The same call with `userId` returns 403 "User not authenticated".
