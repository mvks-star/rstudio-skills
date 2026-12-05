# Lessons (problem → what worked)

Add one line after every job (`claude-setup/LEARNING.md`).

## Carried over from upstream (4ghouls jobs)
- The core rows survive 2 px shifts and JPEG, so they can miss a missing 1-px side face or a 3-5 px corner nub
  (restroom sign job) → qualify lossless references with `--rows rows_rim.py`.
- Most of a job's time went into hand-nudged numbers (85 of 106 minutes) → one settings file + `fit.py`.
- A texture system that is wrong won't converge by adjusting (camo crown) → rebuild that part, don't keep nudging.
- A capture that changes by itself flips rows with no build change → fix seeds, timing and animation before round 1
  (`pass` captures twice on the first pass and warns).

## Ours
- 2026-12-05: python.org MSI fails in the Claude Code sandbox → NuGet build (`setup.md`).
- 2026-12-05 first real test (Ragdoll Sledding quests screenshot, 1174x655, JPEG source):
  - `estimate-capture` → `jpeg:96,soft=0.35`.
  - qualify took 33 s and gave 305 gate rows, catching 21/21 negatives.
  - The reference passes its own gate; a red patch over "Resets in" fails 18 rows and the tool names the regions to revert.
  - Gotcha: `study_tools start` auto-regions on dark UI came out as three huge "flat" boxes → name real regions by hand
    (title, tabs, each row, claim button, bonus bar) before qualifying.
- `study_tools` line width prints `inf` for a region that is 100% ink (no background to measure from), harmless.
