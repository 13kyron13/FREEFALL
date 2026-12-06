# FREEFALL — Prototype 0.6

This folder contains the source and one-click Roblox Studio installer for the current movement/world prototype.

## Source layout

- `setup/FreefallSetup.commandbar.lua` — standalone installer for the training course, city test district, Prototype 0.4 rooftop route, Prototype 0.6 visual pass and scripts.
- `client/MovementController.client.lua` — first-person movement, momentum, traversal and camera FOV handling (LocalScript).
- `client/Abilities.lua` — BLINK, PULL, TIME SHIFT, AWARENESS, energy and HUD (ModuleScript; parented under MovementController).
- `server/FallReset.server.lua` — fall reset and rooftop-course checkpoints (Script).
- `server/WorldAnimator.server.lua` — moving hazards/platforms and Time Shift handler (Script).


## Visual quality direction

The target is stylised realism: believable scale, lighting and PBR materials combined with deliberate art direction. The full production plan, Roblox rendering workflow, asset pipeline and quality checklist are in the repository root at VISUAL_QUALITY_GUIDE.md.

Procedural first-person arms, procedural movement posing, camera bob/roll and prototype placeholder sound cues have been removed. Animation and audio should be revisited later as dedicated authored-asset disciplines, not quick procedural placeholders.

## Installation (Roblox Studio)

**Use the Command Bar installer.** It creates the world and places all scripts automatically.

1. Open a **separate test place**, or make a backup of your Roblox place first.
2. If this place has ever contained an older FREEFALL prototype, read **Older prototypes** below.
3. In Roblox Studio open **View → Command Bar**.
4. Open `setup/FreefallSetup.commandbar.lua` on GitHub, copy the **entire file**, paste it into the Command Bar and press **Enter**.
5. Watch **View → Output**. Success ends with `FREEFALL ready: Prototype 0.5 rooftop course and city test district built...`. A red `FREEFALL stopped BEFORE changing anything` message means the older-prototype safety check found something; nothing was built or changed.
6. Press **Play**. You now spawn at the start of the Rooftop Run course.

### Where everything ends up

| What | Where in Studio |
|---|---|
| Generated course and city | `Workspace/FREEFALL_PrototypeWorld` |
| Movement controller | `StarterPlayer/StarterPlayerScripts/FREEFALL_PrototypeClient/MovementController` |
| VOID abilities module | Child of `MovementController` |
| Fall reset/checkpoints and world animator | `ServerScriptService/FREEFALL_PrototypeScripts` |
| Time Shift event | `ReplicatedStorage/FREEFALL_TimeShiftEvent` |

The installer also sets first-person camera, starter movement settings, gravity and generated Lighting effects. It rebuilds only explicitly marked FREEFALL-owned folders.

## Older prototypes and safety

Earlier installers placed scripts and folders directly into Workspace, StarterPlayerScripts and ServerScriptService. Running both versions can create duplicate movement controllers and overlapping worlds.

The installer checks for recognised older FREEFALL objects and **stops before changing anything**. Either delete only the listed old FREEFALL objects yourself, or set `REMOVE_OLD_PROTOTYPE_OBJECTS = true` near the top of the installer and run it again. That switch deletes only objects the script recognises as old FREEFALL content. It never deletes your Baseplate, SpawnLocation or unrelated objects.

If your place has its own Baseplate or SpawnLocation, it is left alone and may overlap the generated test environment. Use a separate test place to avoid that.

## What Prototype 0.3–0.5 adds

### Prototype 0.3 — Earlier movement feedback (removed)

- The initial procedural camera feedback, additive rig poses and placeholder sound cues were removed in the visual-quality reset.
- Standard Roblox character locomotion and a stable first-person camera are retained; traversal mechanics are unchanged.

### Prototype 0.4 — Rooftop Run course

The course is a connected route of elevated roofs. It includes:

- Sprint-jump gaps between roof sections.
- Low vault barriers.
- A parallel-wall wall-run corridor.
- A marked slide runway.
- A moving platform across a gap.
- A rooftop zipline.
- A mid-course checkpoint and finish arch.

The original straight training course and larger city test district remain in the place.

### Prototype 0.5 — Visual environment pass

- Futuristic glass-and-concrete skyline around the new route.
- Rooftop HVAC units, vents, illuminated edges and route beacons.
- Industrial pipes and stacks.
- Late-afternoon lighting, atmosphere, colour grading, restrained bloom and sun rays.

This is a stronger prototype environment, not the final complete city or finished Old City block.

## Controls

- **WASD:** move
- **Shift:** sprint
- **Space:** jump; hold while approaching a low obstacle to vault; wall-jump during/just after a wall-run; jump off a zipline
- **C:** slide; drop from a ledge or zipline
- **Q / E / R / F:** prototype VOID abilities (optional; not required to complete Rooftop Run)

## Prototype 0.5 Studio test checklist

Please test in this order and report **Pass / Fail / Notes**:

1. Installer completes with the `FREEFALL ready` message and no red Output errors.
2. Spawn: you appear on the first rooftop, facing along the course.
3. Sprint: speed builds progressively; the camera widens and bobs subtly.
4. Jump and landing: jump cue plays and a harder landing gives a short camera response.
5. Slide: press C while sprinting; the camera dips and the slide cue plays.
6. Vault: hold Space while sprinting at each low red barrier.
7. Wall-run: jump into the parallel-wall corridor while moving quickly and hold a movement direction.
8. Moving platform: cross the gap using the amber platform.
9. Zipline: approach the glowing cable from the taller roof; Space jumps off and C drops.
10. Checkpoint: touch the mid-course checkpoint, then deliberately fall. You should respawn at the checkpoint rather than the start.
11. Finish: reach the finish arch.
12. Visuals: check whether the lighting is too dark/bright, the fog obscures the route, or any props block movement.
13. Output: copy any red errors or messages beginning with `[FREEFALL]`.

## Verification and known limitations

- The standalone movement controller and installer-embedded copy must remain synchronised.
- The previous procedural viewmodel, movement posing, camera bob/roll and placeholder movement/VOID sound cues have been removed from source and installer.
- The installer removes an older FirstPersonViewmodel LocalScript if one exists from a previous installation. Existing runtime FREEFALLMovementAudio folders are removed when the character controller starts.
- Existing Roblox default character sounds, if enabled separately, are not custom FREEFALL audio and are not modified by this cleanup.
- Roblox Studio runtime testing is still required for the cleaned installer and core movement.
- See the root VISUAL_QUALITY_GUIDE.md for the visual production standard and staged quality plan.

## Springboarding and ledge shimmy

- Springboard surfaces: tag a BasePart or Model with `Springboard`, or set `FREEFALLSpringboard` to boolean `true`. Contact at sufficient running speed launches the player upward while retaining most horizontal momentum.
- Ledge controls: while hanging, press **A** to shimmy left and **D** to shimmy right along a continuous ledge. Press **W** or **Space** to climb up; **C** drops.
- Shimmying checks for a connected ledge at a similar height and refuses to move across gaps.


## Recent movement additions — springboards, shimmy, landing cap and moving platforms

- **Springboard:** The Rooftop Run installer adds a red neon `SpringboardPanel` tagged `Springboard` and marked with `FREEFALLSpringboard = true`. Run into it at 12+ studs/s to trigger a vertical launch while retaining most horizontal momentum.
- **Ledge shimmy:** While hanging, press **A** to move left and **D** to move right along a connected ledge. Press **W** or **Space** to climb up; **C** drops.
- **Ground cap:** Ordinary ground contact immediately clamps horizontal speed to 30 studs/s. The former one-second delay is removed.
- **Slide exception:** Sliding bypasses the ground cap and continues to preserve the incoming slide momentum.
- **Moving platforms:** The movement controller applies the moving platform's frame-to-frame transform while the player stands on a tagged sliding `Mover` platform.
- These systems have been committed to source but still require live Roblox Studio testing. In particular, verify that the moving platform carries the player smoothly without jitter or unwanted double movement.


### Space: vault or springboard

- Press Space near a valid vaultable obstacle to start the normal vault immediately.
- Keep holding Space until the vault completes to springboard from the landing, retaining 88% of horizontal momentum (minimum 30 studs/s) and launching upward at 58 studs/s.
- Release Space during the vault to complete a normal vault without springboarding.
- Springboarding uses the same geometry accepted by the vault detector; no special obstacle tag or attribute is required.


### Updated Space springboard input

- Hold Space through the vault to springboard, or release Space and press it again while the vault is still in progress to queue the springboard.
- Springboard cooldown is 0.25 seconds. Launch strength is increased to 72 studs/s upward, with 100% horizontal momentum retention and a 40 studs/s minimum horizontal launch speed.
- These changes require Roblox Studio playtesting.


## Prototype 0.6 — Visual quality reset

- Removed the procedural first-person viewmodel, procedural character poses, camera bob/roll and prototype movement/VOID placeholder sound cues.
- The camera retains only the vertical offset needed for the slide stance and existing FOV transitions used by traversal/abilities.
- A dedicated visual quality plan now lives in the repository root: VISUAL_QUALITY_GUIDE.md.
- No replacement animations or sounds have been authored or installed.
