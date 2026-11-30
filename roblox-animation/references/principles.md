# Animation craft for Roblox block characters (checklist + starting numbers)

Starting numbers are from general animation practice, **untested in our games** — adjust to the reference; the
reference always wins.

## IK vs FK — decide per body part, per moment
| Situation | Legs | Arms |
|---|---|---|
| Walk / run / sprint | IK, feet planted on contact frames | FK swing (opposite to legs) |
| Idle / breathing | IK, both feet planted the whole loop | FK, small drift; IK if a hand rests on a hip/weapon |
| Attack with a one-hand weapon | IK (stance, weight transfer onto the front foot) | FK for the swing arc, IK for the off hand if it touches |
| Two-hand weapon / carry / push | IK | IK, both hands on the object (parent IK targets to the object/bone) |
| Jump / fall / airborne | FK in the air, IK on take-off and landing frames | FK |
| Ledge / climb / wall | IK | IK on the grip points |
| Emote standing | IK | FK (or IK if hands touch the body) |
Switching mid-clip: key the IK/FK property on the frame before the change and match the pose on both sides
(no jump). R6: limbs are single parts → "IK" = aim the limb at a target; still plant targets for stable stance.

## Checklist (the critic uses it too)
1. **Weight**: the body sits over the support foot; heavier = lower and slower. Root bobs down on contact, up on push.
2. **Contacts**: planted feet do not slide (`foot_slide` < 0.05), hands on objects stay on them.
3. **Anticipation → action → follow-through → recover** for every attack/jump (anticipation opposite to the action).
4. **Overlap / drag**: head and arms lag the torso by 2-4 frames (60 fps); nothing starts and stops together.
5. **Arcs**: hands and feet move on curves, not straight lines (check the trail of a hand over the clip).
6. **Spacing**: ease out of extremes, fast in the middle; holds 4-8 frames on impacts so they read.
7. **No twinning**: left and right are never mirror-identical on the same frame (except a deliberate pose).
8. **Silhouette**: each key pose reads from the in-game camera (behind, above) — check the `game` view.
9. **Loop**: first = last, no pop; cycle speed matches the game's WalkSpeed (feet must not skate in game).
10. **Light**: as few keys as the motion needs; bake only at export.

## Starting timings at 60 fps (Roblox defaults WalkSpeed 16)
| Clip | Length | Notes |
|---|---|---|
| Idle | 120-240 frames loop | breath up/down, slight weight shift, head look |
| Walk | ~60 frames loop (2 steps) | contact 0 / down 8 / passing 15 / up 22 / contact 30, mirror |
| Run | ~36-40 frames loop | contact, down, push, flight; lean forward 10-20° |
| Sprint | ~30 frames loop | longer flight, bigger arm swing, lean 20-30° |
| Jump | 6-10 anticipation, take-off, air (loop or hold), land 6-12 with recover | airborne is FK |
| Light attack | 20-36 total | anticipation 6-10, strike 3-5, hold 4-8, recover 10-16 |
| Heavy attack | 40-70 total | longer anticipation and recover |
Stride must match WalkSpeed: feet travel per cycle = speed × cycle time (16 studs/s × 1 s walk = 16 studs per 2 steps).
