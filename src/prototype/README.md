# FREEFALL Movement Prototype

This folder contains source extracted from Claude's updated one-click Roblox Studio setup script.

## Source layout

- `setup/FreefallSetup.commandbar.lua` — standalone installer that builds the test course, test district and scripts.
- `client/MovementController.client.lua` — first-person movement controller (LocalScript).
- `client/Abilities.lua` — VOID abilities, energy and HUD (ModuleScript; parent it under MovementController).
- `server/FallReset.server.lua` — fall reset (Script).
- `server/WorldAnimator.server.lua` — moving hazards/platforms and Time Shift handler (Script).

## Installation (Roblox Studio)

**Use the Command Bar installer.** It creates everything for you, so you do not need to place any script by hand.

1. Open a **separate test place**, or make a backup of your Roblox place first.
2. If this place ever had an earlier FREEFALL prototype, read "Older prototypes" below first.
3. In Roblox Studio open the **View** tab and click **Command Bar**.
4. Open `setup/FreefallSetup.commandbar.lua` on GitHub, copy the **entire** file, paste it into the Command Bar and press **Enter**.
5. Watch the **Output** window (View → Output). Success ends with `FREEFALL ready: ...`. Red text starting `FREEFALL stopped BEFORE changing anything` means older prototype objects were found; nothing was built or changed (see below).
6. Press **Play** (the ▶ button). You spawn in the plaza of the test district.

### Where everything ends up (the installer does this automatically)

| What | Where in Studio |
|---|---|
| Generated world (training course, test district, ziplines, spawn) | `Workspace/FREEFALL_PrototypeWorld` |
| `MovementController` (LocalScript) | `StarterPlayer/StarterPlayerScripts/FREEFALL_PrototypeClient` |
| `Abilities` (ModuleScript) | a child of `MovementController` |
| `FallReset` and `WorldAnimator` (Scripts) | `ServerScriptService/FREEFALL_PrototypeScripts` |
| Time Shift event | `ReplicatedStorage/FREEFALL_TimeShiftEvent` |

The installer also sets `StarterPlayer` (first-person lock, walk speed 14, jump height 5), `Workspace.Gravity` (196.2) and a few `Lighting` values.

## Older prototypes

Earlier versions of the installer put their scripts and folders directly in `Workspace`, `StarterPlayerScripts` and `ServerScriptService`. Leaving those next to the new copy runs two movement controllers and two world animators at once, which breaks movement.

The installer now checks for these first. If it finds any, it **stops before changing anything** and lists them. You then either:

- delete the listed objects yourself in the Explorer, or
- change `local REMOVE_OLD_PROTOTYPE_OBJECTS = false` to `true` near the top of the installer and run it again. It then deletes **only** objects it recognises as old FREEFALL prototype objects (scripts whose source contains the header comment `-- FREEFALL`, the old `TimeShiftEvent`, and the old `TrainingCourse` / `TestDistrict` / `Ziplines` folders when they contain the old parts). Your own objects, the `Baseplate` and any `SpawnLocation` are never touched.

If your place has its own `Baseplate` or `SpawnLocation` it is left alone, so it may overlap the test world. Delete or move it yourself if it gets in the way.

## Safety

The installer rebuilds only folders and scripts carrying the `FREEFALLGenerated` attribute, and refuses to replace unowned same-named instances inside its own folders. It never deletes the `Baseplate`, `SpawnLocation` or other unowned objects.

The abilities are not part of the Rooftops core, so `MovementController` runs them behind a safety wrapper: if the Abilities module fails to load or throws an error, it is switched off with a `[FREEFALL] Abilities disabled ...` warning and movement keeps working.

## Movement update test — 2026-12-06

After installing the updated source, also test:
1. Sprint top speed should be noticeably higher, but acceleration should still build progressively rather than snapping to full speed.
2. Release Shift while running and check that speed eases off rather than disappearing immediately.
3. Jump from a sprint, release movement keys in mid-air, and check that horizontal momentum carries through.
4. Land while moving and check that momentum transitions smoothly without a sudden speed reset.
5. Try the starter zipline from its ramp, then approach other cables while airborne. Check both directions, Space to jump off, and C to drop.
6. Check that the player cannot get stuck anchored after a zipline ends or is cancelled.

## First Studio test (about 10 minutes)

Controls: **WASD** move, **Shift** sprint, **Space** jump, **C** slide. Hold **Space** while running at a low obstacle to vault or mantle it. Q / E / R / F are the VOID abilities (not part of Prototype 0.1).

The training course is a straight route about 250 studs from the spawn: leave the plaza, follow the street to its end, cross the long white bridge, and you reach the first white platform. Please report, for each line, **Pass / Fail / Notes**:

1. Installer finished with `FREEFALL ready` and no red errors in Output.
2. First-person camera: mouse looks around, you cannot leave first person.
3. Sprint: holding Shift builds speed over about 2 seconds rather than instantly; FOV widens.
4. Jump: low and snappy rather than floaty. Check whether the jump height feels right or too low.
5. Sprint jump: the 14-stud gap on the training course should clear after about 1.5 seconds of sprinting, and should NOT clear from a standing start.
6. Slide: sprint then press C. You should surge forward and the camera should dip.
7. Vault: sprint at the low red block on the runway while holding Space. You should go over it without stopping.
8. Mantle: the same, at the wide grey block further along.
9. Audio: write down which sounds you hear (footsteps, jump, landing) and which are missing (slide, vault).
10. Copy anything starting with `[FREEFALL]` or any red text from the Output window.

## Verification status

Checked without Roblox Studio (see `DEVELOPMENT_LOG.md` for details): all Luau files parse, no undefined names, installer and extracted scripts are identical, a simulated test world ran the movement scripts through sprint, jump, slide, vault, mantle, ledge, zipline and ability scenarios without errors, and the installer's safety logic was exercised against simulated places. **None of this is a Roblox Studio test.** The simulation is an approximation and cannot confirm real Roblox behaviour or feel.

## Limitations

- The installer remains the runnable, self-contained source. Extracted scripts are editable copies of its embedded scripts; keep both copies in sync when changing gameplay code.
- Nothing in this folder has been tested in Roblox Studio yet.
- Movement audio beyond Roblox's default character sounds is not implemented, and there is no dedicated rooftop route yet (only the straight training course and the test district).
- Guards are visual placeholders without patrol/detection AI.
- PULL still needs movable-object pulling.
- Time Shift request validation is prototype-level and needs hardening before production/multiplayer.
- Test wall-run corners, vault detection, Blink collision/landing, ledge/PULL recovery, moving platforms and death/reset behaviour in Studio.


## Version display and zipline notes

The movement LocalScript displays **FREEFALL | Prototype 0.1** in the top-right corner. The label is small, has no background, and uses 50% text transparency. SprintSpeed remains 34 studs/s as the normal powered-speed target, but it is no longer a hard cap: momentum from movement, jumps and ziplines can exceed it. Above-target speed is preserved while sprint is held and naturally brakes when sprint is released. Update the `GAME_VERSION` constant in both the extracted MovementController and the installer-embedded copy when the prototype version changes.

Zipline models must contain BaseParts named `A` and `B` (they may be nested), and should be tagged `Zipline`. The controller also checks the generated `FREEFALL_PrototypeWorld/Ziplines` folder as a fallback if a tag is missed or arrives late. It refreshes the cable list twice per second while checking for a catch. To attach, jump into/near the cable or press Space while within the catch radius. Space jumps off; C drops.

**Studio verification still required:** test the starter cable from the ramp, each long cable, both approach directions, and jump/drop at both ends. The source update is not a substitute for a Roblox Studio runtime test.


## Ground momentum cap — 2026-12-06

Momentum remains uncapped while airborne and during wall-runs. After **1.0 continuous second on ordinary ground**, horizontal speed is capped at **34 studs/s** (the normal sprint target). Touching down and jumping again before that second expires resets the ground timer, so quick jump chains preserve their momentum. Leaving the ground or entering a wall-run also resets the timer. This is a sustained-ground-contact cap, not an immediate landing clamp.
