# Idea sourcing: 5 ways to find a game idea before it blows up

Source: Tizzy, "Five ways to steal viral Roblox game ideas before they blow up" (owner's full
transcript breakdown, vault `05 Sources/Tizzy — 5 способов найти вирусные идеи.md`, 2026-12-12).
This file **generates** candidates. Every candidate then goes through
[idea-validation.md](idea-validation.md) (§1 one-line pin-down → §2 scorecard). Tracker guides:
[roterminal.md](roterminal.md), [ccucheck.md](ccucheck.md), [rowatcher.md](rowatcher.md).

**Tizzy's frame:** ideas are infinite and must never be the bottleneck. Execution and game design
are the hard part. Never copy blindly: understand **why** the reference worked, then add one
**meaningful twist** (our 20% rule, `reference/masterclass.md`). Tracker numbers are "somewhat
accurate" at best. RoTerminal misfiles games (Blox Fruits under *Pirates*, "Snipe for Animals"
under *PvE Shooter*), so check the games by hand.

## Method 1: Search volume (trend keywords)
1. RoTerminal → scroll down → **Most Searched**.
2. Keep keywords with **500K+ searches** that are **not brands**. Drop "mm2", "adopt me",
   "football", "gta 6", "mm2 obby": a game name gives no new concept. Keep trends, culture and
   fantasies.
3. Learn what the trend means **outside** Roblox. Example: "in this town" (~1M searches) is a
   TikTok format.
4. Search the keyword on RoTerminal: which games exist and which **genres** they are. Example:
   Survival, Adventure and Action.
5. Type the keyword into **Roblox's own search** and read the **autosuggest**. It shows what real
   players type, like Google autofill. Example: "in this town **horror**", "in this town
   **maker**".
6. Look for a **gap**: the players ask for a genre that none of the existing games are (horror vs
   action/survival).
7. Find a rising reference game for that genre ("Horror Stories": you live inside a movie). Play
   it, understand why it works, add the twist. Result: "In This Town Horror".

Niche, research-heavy, and trends die fast, so pair it with §2a "wave or evergreen". Smaller
keywords (e.g. "jupiter 2011") are examples to study, not to build on.

## Method 2: itch.io (catch Steam prototypes early)
- **Why it works:** Steam indie devs test the core loop and fantasy on itch.io first. Their path
  is itch.io → Steam → wishlists → release. Most Roblox devs copy only after a Steam hit, so
  itch.io is ahead of them. CrazyGames is no longer niche.
- **Steps:** itch.io → **Browse Games** → pick a genre (e.g. *Simulation*) → sort **New and
  Popular**. For 3D only, filter by engine tag (**Godot**, **Unity**).
- **Then search the idea on Roblox.** "Already done" is not a stop. Example: Clean the Carpet
  (itch.io) vs Carpet Cleaning Simulator on Roblox (31M visits).
  - Find what differs in the loop.
  - Make a **bigger claim in the title**: "Clean the **Giant** Carpet". This is Eugene Schwartz's
    *market sophistication*: in a crowded market, win with a bigger or newer promise.
- **Learn the business habit:** MVP, proof of concept, validating demand. Tizzy's tip is to watch
  Steam indie dev podcasts.

## Method 3: Top themes → free genre inside a popular theme
1. RoTerminal → **Top Themes** → pick one (e.g. *Pirates*).
2. List the genres of its games. Example: Action RPG, Survival, Incremental Sim, Adventure.
3. Ask which **genre is missing** in the theme. Example: "Pirate **PvP**?"
4. This is only a high-level guess. Research further, because some pirate PvP games probably
   exist already. You win with **packaging and positioning** (better PTR).

**PTR (playthrough rate)** = the share of players who see the game and then click into it.
There are two kinds of devs:
- **Packaging masters:** high PTR even with weak stats.
- **Design masters:** great loop and retention, but bad packaging, so low PTR.

This theme × genre research is how you raise PTR. Pair it with the thumbnail/icon/title work in
`reference/creator-playbook-2026.md`.

## Method 4: Low competition + high demand → bring a new fantasy
1. RoTerminal → **Top Game Types** → **Rising**. Example: *PvE Shooter* at **900K**.
2. Check how crowded it is on RoTrends (rotrends, genre page): only **771 games** in PvE Shooter,
   so it is largely untapped. See the leaders there ("Be a Sniper").
3. Play the leader and **reverse-engineer its fantasy**. "Be a Sniper" ≈ the movie *American
   Sniper*.
4. Ask an LLM for more fantasies of the same kind. Tizzy's prompt, verbatim: *"Roblox PVE game
   ideas based on famous action movies for example a big game blowing up right now is Be a
   Sniper which is akin to American Sniper the movie find me more game ideas like this"*. Results:
   "Be a Helicopter Gunner" (an accessible military fantasy), "Be a Gunship Pilot" (rain fire
   from above).

We have no paid LLM budget, so Claude writes the variations itself from the same prompt.

## Method 5: Proven core mechanic → new genre or new progression spine
- **Where to look:** "+1" games, where devs invent new mechanics. A mechanic with tens of
  millions of visits is **proven**.
- **Case 1, new progression spine:** "+1 Spider Arm" (65M visits, Oct) → same spider-arm
  mechanic on a stealing progression: "Steal with Spider Arms", **peak 150K CCU**.
- **Case 2, new genre:** "Fling Things and People" (Physics Sandbox, **3.8B visits**) → the same
  flinging as **PvP**: "Flinging Arena", **2–2.2K CCU**. That is "~$10K a month" by Tizzy's
  estimate; not a mega hit, but a good business.
- **How:** RoTrends → genres → e.g. *Physics Sim* → take a leader's core mechanic → put it into
  another genre (PvP, Tycoon, Obby…) or another progression (steal, collect, rebirth…).

## Output: candidate list
For each candidate, one row:
`method | source (keyword / itch game / theme / type / mechanic) | numbers seen (with tracker,
date) | reference game | our twist | one-line idea (type + theme + hook + session shape)`.
Then score the top 3 with the idea-validation scorecard. ❓-mark any tracker number you could
not open yourself.

## Tools from the video
- RoTerminal (Most Searched, Top Themes, Top Game Types → Rising)
- Roblox search autosuggest
- itch.io
- RoTrends (genre size, leaders)
- an LLM for fantasy variations
- Steam indie dev podcasts

RoTrends is new to our tracker set: ❓ its accuracy and API are not checked yet.
