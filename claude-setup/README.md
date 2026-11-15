# claude-setup (not a skill)

Model and subagent setup for working on these skills and the games. Copy `agents/` into
`~/.claude/agents/` on every computer. Don't copy this folder into the skills directory.

**Hard rule:** never upload or publish assets to Roblox through the owner's account (ban risk). Read
[`NO-UPLOADS.md`](NO-UPLOADS.md).

## Install

Windows (PowerShell, from the repo root):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\agents" | Out-Null
Copy-Item ".\claude-setup\agents\*.md" "$env:USERPROFILE\.claude\agents\" -Force
```

macOS / Linux: `mkdir -p ~/.claude/agents && cp claude-setup/agents/*.md ~/.claude/agents/`

Then run `claude update` (Fable 5.2 needs Claude Code v2.1.321 or later), restart Claude Code and check
the list with `/agents`.

## The agents

| File | Model | Job |
|---|---|---|
| `Explore.md` | Haiku | Replaces the built-in Explore. On a subscription the built-in Explore runs on Opus even in a Fable session; a user agent named `Explore` with its own `model` overrides it ([docs](https://code.claude.com/docs/en/sub-agents)). Read-only. |
| `builder.md` | Opus, effort medium | Executes a decided spec: Luau kits, refactors, file moves, merges. Stops and asks when the spec is unclear. |
| `reviewer.md` | Opus, effort medium | Fresh-eyes check of a result against the reference and a rubric (visual and RemoteEvent security). Read-only. |

- The main session can pass a model per call ("use builder with sonnet" for mechanical edits). A per-call model beats the file's `model`.
- A subagent without a `model:` line inherits the main model. With Fable as the main model that is the most expensive option, so every file here sets one.

## Setups

### A. Fable phase (hard thinking)
- Main: **Fable 5.2**, `/effort medium` (high for architecture or a new skill; skip xhigh/max: more tokens, often no better).
- Fable **plans and reviews** (owner's rule): plans, SKILL.md rules, module APIs, rubrics, the final check. The bulk work goes to `builder`.
- `builder` (Opus) writes the bulk code, `Explore` (Haiku) searches, `reviewer` (Opus) checks.
- No advisor: a Fable main session accepts only a Fable advisor, which doubles the Fable cost. A Fable advisor on another main model only while Fable is included in the plan.

### B. Opus phase (default)
- Main: **Opus 5.5**, `/effort medium`. `Explore` on Haiku, `reviewer` on Opus, `builder` on Opus (or `sonnet` per call for mechanical edits).

### C. Cheap mode (notes, small fixes, git, docs, reading X posts)
- Main: `/model sonnet` + `/advisor opus`. Claude consults Opus before a plan locks, after the same error twice and before calling it done ([docs](https://code.claude.com/docs/en/advisor)). Advisor calls count toward the plan's limits.
- Haiku as the main model is enough for data chores: downloading media, contact sheets, renames.

## Rules that save limits
- One big, fully specified task per session. Prompt template: Goal / Context / Reference / Constraints / Done when. Plan mode first for anything new.
- Answer open questions before the session (`mvks-star/Homework` → `projects/x-inbox.md`), not during it.
- `/clear` between unrelated tasks. Keep CLAUDE.md files short.
- Check logic with numbers and logs (~100-150 tokens); screenshots (~1.5k) only for visuals; a video = one 4x3 contact sheet per clip.
- At most 2-3 create → review → fix loops. After 2 bad art iterations change the source (generator, asset, Blender), not the prompt.
- Images and references: `roblox-image-gen` skill.

## Limits and resets (Pro plan, as of 2026-11-13)

| What | Effect | Valid until |
|---|---|---|
| Fable 5.2 included in Pro | Up to 50% of the weekly limit may go to Fable. After that, or after the date, Fable bills to usage credits | 2026-11-16 23:59 PT = Tue 17 Nov 09:59 Kyiv |
| Fable limit reset (Pro: one) | Weekly limit: gives back **only the usage spent on Fable**. 5-hour limit: **refilled completely**, all models ([support article](https://support.claude.com/en/articles/17506494-claude-fable-5-2-launch-offers)) | same moment as above |
| Full reset (one, all paid plans) | 5-hour and weekly limits back to zero on all models; the weekly reset day doesn't move. Known from news coverage, so confirm it in Settings → Usage | 2026-12-10 14:00 PT = Fri 11 Dec 00:00 Kyiv |

- Resets are pressed by hand: Settings → Usage → Limit resets → "Reset for free". They don't raise the limits.
- Press one when you're blocked and days (not hours) of the week are left. Never right before the natural weekly reset.
- **Usage credits are forbidden on this account (owner's rule), even if some appear.** Keep them off. If Claude Code offers to continue Fable on usage credits, pick the default model instead.
- After the Fable window ends, `claude -p` and Agent SDK scripts on Fable bill usage credits **without asking**: switch the default model back to Opus first.
