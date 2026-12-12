---
name: roblox-scripting
description: The owner's scripting standard for ALL Luau code in Roblox (scripts, LocalScripts, ModuleScripts, kit systems, bug fixes, refactors, code reviews) - ponytail "lazy senior dev" rules (smallest complete change, no speculative code, delete beats add) merged with the owner's own rules - readable code the owner understands, no spaghetti, clear architecture (Config + Services + Controllers), no OOP unless truly needed - plus unit tests for risky logic with Roblox's rbx-unit-test. Use whenever Claude writes, edits, fixes, reviews or audits any Roblox script or system, in any game, together with the role skill (starter-kit, ui, vfx...).
---

# Roblox scripting (ponytail + owner rules)

Approved by the owner 2026-12-12: «по скриптингу теперь постоянно юзать понитейл с гибридом».
Every piece of Luau goes through this skill. The role skill (starter-kit, ui-designer, vfx…) says
WHAT to build; this skill says HOW the code must look.

## 0. Load order
1. This file.
2. The `ponytail` skill (level **full**), vendored next to this one (`../ponytail/SKILL.md`).
   All of it applies. Where it conflicts with section 1 below, **section 1 wins**.
3. The role skill for the task.

## 1. Owner rules (beat ponytail on conflict)
1. **Readable first. The owner must understand every script.**
   - Full-word names (`playerData`, `coinsToGive`, not `pd`, `c2g`).
   - Every script or module starts with a ONE-line header: what it does and where its settings
     live. The owner's older rule stands: no other comments except one-line WHYs the code can't
     show. Never comment the obvious WHAT.
   - A clever one-liner that needs decoding is not allowed (ponytail says the same).
   - `warn()` on errors, `print()` only while debugging (remove after), whole files when
     handing over code.
2. **No spaghetti.**
   - One script / module = one job (saving, shop, daily reward…).
   - Functions are split by job and kept short. Use early returns instead of nesting; no more than
     3 levels deep.
   - No hidden global state. Data flows in through arguments and out through return values or
     clear remotes.
   - No copy-paste blocks: two near-copies that must change together become one function.
3. **Architecture (the starter-kit shape, same in every game).**
   - `ReplicatedStorage.Kit.Config` (+ own config files) holds all numbers, prices and ids. No
     magic numbers in logic.
   - `ServerScriptService.Kit.Services.<Name>` — server systems. Plain modules with `Init`/`Start`
     where needed.
   - Client controllers wire the **pre-made** UI frames (UI is static in StarterGui, scripts only
     wire it).
   - Remotes are named per system, and the server checks everything the client sends.
   - New code follows the existing layout. Don't invent a new layer.
4. **No OOP by default.**
   - Write modules of plain functions plus data tables: no classes, no `setmetatable`, no
     inheritance.
   - OOP is allowed only when there are many live copies, each with its own state and methods (a
     round, a projectile, a pet), AND the plain version would be clearly harder to read.
   - Mark that place with one line: `-- OOP: <why plain functions don't fit>`.
   - Existing OOP in our kits (Rounds/Round, Leaderboard, UIMotion parts, Cutscene Director…) is
     NOT rewritten unasked (surgical changes). Only mention it.
5. **Short code.** Bloated code gets shortened.
   - If 200 lines can be 50, rewrite it, keeping every behaviour and check.
   - Use what Roblox already has (built-in services, TweenService, CollectionService,
     ProfileStore in the kit) before writing your own.
6. **Plain language to the owner.**
   - After the code, say in Russian, in simple words, what changed and where.
   - Add one or two lines on what was not checked and the risks (ponytail's closing lines).

## 2. Unit tests (Roblox `rbx-unit-test`)
- **What needs a test:** new non-trivial logic in a ModuleScript — money and currencies, Robux
  product grants, saving and data migrations, codes, daily / playtime rewards, shop checks, any
  parser or math. One good test, not full coverage. UI wiring and visuals are checked in Play and
  on screenshots instead.
- **Bug fix:** first write the test that reproduces the bug (it fails), then fix the bug, then the
  test passes.
- **How:** load the Studio skill `rbx-unit-test` (`get_roblox_skill`) and follow it; it writes and
  runs Luau tests for ModuleScripts. Keep tests next to the module the way that skill says.
- **Where to write it up:** when a test framework layout is settled for the kit, record it here
  with the paths. ❓ Not done yet; pilot on one kit system (Codes or DailyReward) first.
- A deliberate shortcut gets `-- shortcut: <limit>, <when to upgrade>`. Because Luau comments start
  with `--`, run `ponytail-debt` with the pattern `-- ?(shortcut|ponytail):`.

## 3. Review and audit
- **Bigger change (a new system, a refactor, money or data code):** run a `ponytail-review` pass on
  your own diff before telling the owner it's done. Fix the **Must fix** findings first.
- **Whole kit or game check:** `ponytail-audit`. It writes a report only, changes nothing; the
  owner picks what to fix.
- Reports to the owner are in Russian. The 4-part finding format (what / problem / fix / if we
  skip) stays.

## Lessons
(add here: problem → what worked, after every scripting job)
