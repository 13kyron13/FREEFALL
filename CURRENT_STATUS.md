# FREEFALL — Current Status

Last updated: 2026-12-06  
Status: Prototype 0.6 visual-quality reset committed; Roblox Studio validation pending  
Developer: Solo

This file is the quick hand-off reference for any contributor. The latest GitHub version takes priority over chat history.

## Current milestone — Prototype 0.6

- **Prototype 0.2:** core movement and momentum foundation complete, as confirmed by the developer.
- **Prototype 0.4:** Rooftop Run course, traversal challenges, moving platform, zipline, checkpoint and finish arch implemented in source/installer.
- **Prototype 0.5:** skyline, rooftop/industrial environment dressing and an initial lighting pass implemented in source/installer.
- **Prototype 0.6:** traversal systems remain in place; the procedural first-person viewmodel, procedural movement posing, camera bob/roll and prototype placeholder movement/VOID sound cues have been removed.
- The installer removes an older FirstPersonViewmodel LocalScript if it exists from a previous install. The movement controller removes an older generated FREEFALLMovementAudio folder when the character loads.
- No replacement animation or sound assets have been created. Existing Roblox default character sounds, if enabled separately, are not custom FREEFALL audio.
- **Visual direction:** realistic / naturalistic presentation, with believable PBR materials, intentional lighting, detailed modular architecture, environmental storytelling, atmospheric depth and disciplined optimisation. The developer has explicitly rejected the earlier stylised-realism label.
- **Visual production plan:** see VISUAL_QUALITY_GUIDE.md in the repository root. It defines the art direction, Roblox-specific rendering workflow, quality standards and production order.
- **Runtime status:** code cleanup and documentation are committed; the cleaned installer and movement controller still require a Roblox Studio test.

Immediate priority: run the updated installer in a separate test place or backup. Then establish the realistic visual test scene and first Old City vertical slice; see docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md. Confirm movement and traversal still work, no generated viewmodel appears, and no FREEFALLMovementAudio folder is created. Then begin a small visual vertical slice rather than expanding the whole city.

## 1. Project identity

- **Working title:** FREEFALL (not final).
- **Platform:** Roblox.
- **Genre:** First-person, single-player, open-world parkour / stealth / action adventure.
- **Visual direction:** Realistic / naturalistic presentation.
- **World structure:** Open world built from five distinct, interconnected districts.
- **Project scope:** Focused; depth and quality take priority over map size and feature count.
- **District visual blend:** The Heights and Central Authority = near-future metropolis; Old City = dystopian/older city with industrial hints; Outer Districts = grounded contemporary residential. Industrial Quarter remains a separate, distinctly industrial district.
- **Camera:** First-person.
- **Core inspirations:** *Mirror's Edge* for movement and visual language; *Dishonored* for stealth, world reactivity and player choice.
- **Development approach:** Solo, beginner-friendly, staged production.
- **Core promise:** Fast, expressive movement through a believable dystopian city, with stealth and player choice supporting the traversal experience.

## 2. Confirmed protagonist and story premise

The player chooses the protagonist's name. The protagonist was formerly a researcher in the Directorate Research Division and helped create the technology behind Project VOID. The Resistance later wiped the protagonist's memories and retrained them as a runner. The reasons, ethics and consequences of that decision are revealed gradually.

The protagonist is not a conventional soldier. Parkour, stealth, awareness and the VOID abilities are central; direct combat is optional.

## 3. City and world structure

**District-based world rule:** FREEFALL is an open world organised into five distinct districts. The map is radial/circular with concentric ring roads and routes radiating between districts. Preserve the developer's existing map references; do not replace this with a rectangular grid. See docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md and docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md.

The city is currently **unnamed**. Its layout is circular/radial, with concentric ring roads and routes radiating between districts. Do not replace this with a rectangular grid layout. Refer to the map pictures.

Five districts:
- **Central Authority:** Central circular hub, Directorate headquarters and government/security infrastructure. The main HQ is entered only in the prologue and final mission.
- **The Heights:** North/northwest; tall glass towers, rooftop gardens, skybridges and elevated walkways.
- **Old City:** West; dense historic/residential buildings, narrow streets, abandoned structures and hidden passages. The Resistance safehouse is here.
- **Industrial Quarter:** East; factories, machinery, pipes, metal platforms, freight depots, power stations and old research infrastructure.
- **Outer Districts:** South and outer ring; residential neighbourhoods, markets, transport exchanges, warehouses and green spaces.

Districts connect through ring roads, radial streets, bridges, tunnels, elevated walkways and skytrains. The city should feel functional and inhabited. Interiors should support traversal, missions, story, characters, resources, shortcuts or atmosphere; avoid empty filler.

Architecture combines clean white/glass futuristic design with industrial and gothic details. Each district has its own identity.

Building access categories:
- Fully explorable.
- Partially accessible.
- Restricted landmark.
- Background-only.

## 4. Factions

### Directorate

Core belief: **"Freedom creates disorder. Order creates peace."**

The Directorate believes monitoring and centralised control prevent instability. Some members genuinely believe they protect the population, but the organisation accepts oppression, secrecy, experimentation and loss of freedom.

Divisions:
- Civic Security — patrols and checkpoints.
- Surveillance Division — cameras, tracking and information control.
- Research Division — Project VOID.
- Enforcement Division — special operations.

### Resistance

A loose underground network of former government workers, couriers, engineers, informants and citizens. It is divided internally:
- **Liberators:** expose the Directorate, prioritise civilians and avoid unnecessary destruction.
- **Breakers:** believe infrastructure must be destroyed and favour aggressive action.
- **Network:** hackers, couriers and informants focused on information and connectivity.

The Resistance wiped the protagonist's memories, claiming it protected secrets. Some members disagree with that choice.

Independent citizens, traders, mechanics, couriers and brokers may help for personal reasons.

The player can develop relationships with the Resistance, Directorate or independent people. Avoid an early forced faction-selection menu; let relationships develop naturally.

## 5. Main characters

- **Protagonist:** Player-named former Directorate researcher; helped create Project VOID; memory wiped and retrained by the Resistance.
- **Commander Vale:** Senior Directorate Enforcement Division figure and the protagonist's former friend/colleague. Believes control is necessary for stability; not a simple villain.
- **Mara:** Resistance leader and former Directorate communications specialist. Made or approved the memory-wipe decision.
- **Dr. Elias Voss:** Former Project VOID researcher who knows more than he initially admits.
- **Juno:** Resistance courier; skilled runner, impulsive and playful; involved in side missions and races.

### Confirmed voice casting (ElevenLabs)

- Commander Vale — **Callum**: deceptively gravelly, unsettling edge.
- Mara — **Sarah**: confident, warm, mature, reassuring and professional.
- Dr. Elias Voss — **Bill**: wise, mature, balanced, friendly and comforting.
- Juno — **Jessica**: playful, bright, warm and young.
- Male protagonist — **Will**: relaxed optimist, conversational and laid back.
- Female protagonist — **Bella**: professional, bright and warm.

These are the user's confirmed selections. Do not replace them with earlier tentative suggestions.

## 6. Project VOID abilities

Project VOID is scientific technology, not supernatural.

Four planned base-game abilities:
- **BLINK:** Short-range spatial displacement.
- **PULL:** Pull the protagonist towards a targeted surface/ledge; also intended to pull movable objects, loot and weapons.
- **TIME SHIFT:** Temporarily slow nearby environmental processes.
- **AWARENESS:** Detect movement, electronics, points of interest, guards, cameras and routes.

In Mission 1 the technology breaks, leaving one ability operational. The player chooses which one. The other three can be recovered optionally.

Regional recovery locations:
- Heights office — BLINK; supports vertical traversal.
- Industrial Quarter office — PULL; machinery, objects and industrial work.
- Old City office — TIME SHIFT; older architecture contrasted with modern technology.
- Outer Districts office — AWARENESS; busy neighbourhood awareness.

The Central Authority HQ contains original Project VOID records and advanced research, not a regional ability module.

Recovery locations are optional; the main campaign must be completable without collecting every ability. Warehouses around the city contain spare parts for ability upgrades. Warehouse types include small storage, industrial warehouses, abandoned Directorate depots, restricted storage and Resistance caches.

A possible fifth ability, **CONTROL**, may be considered for a future update/DLC. It is not part of the current base-game scope. It would manipulate compatible technology such as doors, machinery, surveillance and environmental devices.

## 7. Story framework

### Prologue

The protagonist is sent to break into the main Directorate HQ in Central Authority and steal Project VOID technology. The mission fails. The protagonist escapes the HQ across rooftops/buildings towards the Outer Residential Districts, not Old City.

The main HQ is entered only in the prologue and final mission.

### Opening missions

1. **Ghost** — Hide in the Outer Residential Districts while the Directorate searches. Introduces stealth; protagonist initially has no weapons. Later the player finds a hideout/weapons cache and can choose a stealthy or louder/direct approach. Project VOID technology breaks, leaving one ability operational; player chooses it.
2. **Shelter** — Travel from the Outer Districts to Old City and find an abandoned house that becomes the safehouse. Introduces checkpoints, civilians and Resistance contacts. After this mission, the entire city is accessible; do not hard-gate districts.

### Main mission framework

3. **Loose Ends** — Old City / Heights; investigate why the Directorate hunts the protagonist.
4. **Old Friends** — Heights; encounter Vale and explore their past relationship.
5. **The Divide** — Industrial Quarter; Resistance disagreements.
6. **The Researcher** — Abandoned research facility; protagonist's past work and memory wipe.
7. **Beyond the Walls** — Outer Districts; show the Directorate's impact on civilians.
8. **Control** — Directorate regional office in Heights; Directorate offers the protagonist a return, not at the main HQ.
9. **Breaking Point** — Multiple districts; decisions affect factions and the city.
10. **Final Act: FREEFALL** — Return to the main Central Authority HQ and resolve Project VOID.

Mission titles and ordering are a framework and may evolve with developer approval.

## 8. Movement, stealth and combat

Movement is the core priority and should feel fluid and momentum-driven:
- Walking and sprinting.
- Jumping.
- Sliding.
- Wall-running and wall-jumping.
- Vaulting.
- Ledge grabbing and climbing.
- Ziplines.

Speed should influence jump distance. Poor timing or interrupted traversal affects FLOW.

**FLOW** is a minor movement-quality/scoring system. It can influence traversal score or mission ranking, but must not punish stealth or gate progression.

Stealth includes patrols, detection, hiding/cover, distractions, cameras and alternate routes. Combat is optional. Support multiple approaches in a Dishonored-like way.

## 9. Narrative delivery

Use missions, character interactions, radio conversations and environmental storytelling. Keep cutscenes short and reserve them for major moments.

Optional narrative objects include emails, memos, notes, photos, terminals and recordings. Store collected material in an archive at the safehouse. Do not force players to read everything.

## 10. Open world and safehouse

After Mission 2, the abandoned Old City house becomes the safehouse. It should include:
- Mission board.
- City map.
- Collected documents/clues archive.
- Meeting space.
- Equipment and ability modification.
- Visual changes reflecting relationships and story progress.

Activities include ability recovery offices, warehouses, courier jobs, traversal challenges, hidden routes, side missions, faction assignments, civilian support and information gathering.

## 11. Transport

Transport is part of the world and supports fast travel after discovery:
- Heights — sky trains.
- Industrial Quarter — freight lifts, worker shuttles and trams.
- Old City — street trams, compact metro, buses and repurposed tunnels.
- Central Authority — secure express transit and checkpoints.
- Outer Districts — commuter and local transit.

Stations should be physical, explorable locations. Transport should be visible from rooftops and used for missions, meetings and restricted entries. Traversal remains the core experience.

## 12. Reputation and endings

Track faction relationships, public perception and significant decisions, not only stealth versus loud play.

Planned endings:
- **A New Beginning** — Liberation.
- **Perfect Order** — Directorate.
- **No Masters** — Independent.
- **Total Collapse** — Catastrophic.

Stealth/loud behaviour should influence context, not operate as a simplistic binary meter.

## 13. Creative production documentation

The approved creative direction and implementation plan are documented in:
- docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md
- docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md
- docs/production/TOOLS_ASSETS_AND_REFERENCE_LIBRARY.md

These documents describe target features and implementation concepts; they do not mean those features have been built or tested.

## 14. Current technical prototype

Claude's updated one-click Roblox Studio Command Bar setup script is now preserved in GitHub at `src/prototype/setup/FreefallSetup.commandbar.lua`. Its embedded scripts have also been extracted into individual source files:

- `src/prototype/client/MovementController.client.lua` — LocalScript for first-person movement.
- `src/prototype/client/Abilities.lua` — ModuleScript for BLINK, PULL, TIME SHIFT, AWARENESS, energy and HUD; parent it under MovementController.
- `src/prototype/server/FallReset.server.lua` — Script for resetting players who fall out of the test area.
- `src/prototype/server/WorldAnimator.server.lua` — Script for moving hazards/platforms and the Time Shift handler.
- `src/prototype/README.md` — setup instructions, source layout and known limitations.

The installer now groups generated world content under `Workspace/FREEFALL_PrototypeWorld`, server scripts under `ServerScriptService/FREEFALL_PrototypeScripts`, and the movement LocalScript under `StarterPlayer/StarterPlayerScripts/FREEFALL_PrototypeClient`. The Abilities ModuleScript is parented under MovementController. The Time Shift RemoteEvent is namespaced as `ReplicatedStorage/FREEFALL_TimeShiftEvent`.

**Installer safety correction:** the previous cleanup deleted Workspace objects by name, including `Baseplate` and `SpawnLocation`, and could replace same-named scripts. The updated installer only rebuilds explicitly marked FREEFALL-owned folders and refuses to replace unowned same-named scripts. Objects from older installer versions are never deleted silently. Since 2026-12-05 the installer first checks for them and **stops before changing anything**, listing what it found; the developer either deletes them or sets `REMOVE_OLD_PROTOTYPE_OBJECTS = true`, which removes only objects recognised as old FREEFALL prototype objects.

Prototype features in the supplied code include sprint/acceleration, slide, vault, wall-run/wall-jump, ledge grab/climbing, ziplines, BLINK, PULL, TIME SHIFT, AWARENESS, energy/HUD, a training course and a multi-district test environment with moving platforms/hazards, camera and guard placeholders.

Known limitations and required tests:
- PULL still focuses mainly on moving the player; movable-object pulling remains outstanding.
- TIME SHIFT server request validation is prototype-level and needs hardening before production/multiplayer.
- Guards are visual placeholders without patrol/detection AI.
- Test wall-run corners, vault detection, Blink collision/landing, ledge/PULL recovery, moving platforms and death/reset behaviour.
- The extracted files are editable copies of scripts embedded in the standalone installer. Keep both copies in sync when changing gameplay code.
- **Not verified:** this repository update has not been run in Roblox Studio. Do not assume the installer or movement systems work correctly until the developer tests them.

### Prototype 0.1 audit — 2026-12-05 (Claude)

**Verified without Roblox Studio** (none of this is a Studio test):
- All five Luau files parse and have no undefined names; the four embedded scripts are identical to the extracted files.
- A simulated Roblox world (an approximation written for this audit, not committed) ran the real scripts through 12 scenarios without errors: idle, sprint ramp, sprint jump, slide, vault, no-Space-no-vault, mantle, ledge grab only when facing, zipline grab/ride/jump-off, abilities, death. Simulated numbers: sprint reaches 26 studs/s after about 2 s; full-speed sprint jump is about 4.6 studs high, 0.38 s in the air and about 17 studs long (about 11 studs after 0.4 s of sprinting, about 16 studs after 1.5 s).
- The installer's older-prototype check and ownership logic were run against simulated places (fresh, old prototype present, switch on, look-alike developer objects, rerun).

**Problems found and fixed:**
- The installer left older prototype objects in place and built a second copy beside them (two movement controllers, two world animators, overlapping worlds). It now stops and lists them first.
- Any error inside the Abilities module aborted the whole movement update for that frame (in simulation, sprint and slide stopped working). Abilities now run behind a guard so movement keeps working and a warning is printed.

**Potential issues, not verified:**
- Jump boost timing: the Jumping-state handler rewrites horizontal velocity and keeps the current vertical velocity. If Roblox applies the jump impulse after that event, jumps could come out low. First suspect if jumps feel wrong.
- Roblox's own air control may slow the boosted air speed.
- Slide re-applies velocity every Heartbeat after Humanoid physics; it may feel jittery. Slide cannot pass under low obstacles (no collision shrink).
- Vault and mantle use fixed-height raycasts and may misfire near parapets or odd geometry.
- Moving platforms are moved by the server; whether the player is carried is unconfirmed.
- Movement audio: no audio in our scripts. Roblox's default character sounds may cover footsteps, jump and landing; slide and vault have no sound.
- The Command Bar must accept a paste of about 2,650 lines.

**Not yet built for Prototype 0.1:** a dedicated rooftop route (only the straight training course and the test district exist) and movement feedback beyond FOV and the slide camera dip (head bob, landing feedback, sounds).

**Requires the developer in Roblox Studio:** the first-test checklist in `src/prototype/README.md`.

### Movement update — 2026-12-06

The current movement source has been tuned for a higher top speed and better momentum retention:
- Sprint top speed: 34 (previously 26); the acceleration value and falloff are unchanged.
- Ground deceleration reduced; airborne deceleration is gentler and horizontal momentum is retained when no directional input is held.
- Slide and wall-run speed caps raised to suit the faster pace.
- Zipline catch detection now checks both body and raised-hand proximity with a wider radius, and handles zero-length cable segments safely.

**Not yet verified in Roblox Studio.** The developer must test ziplines from the starter ramp and while airborne, both travel directions, jump/drop at each end, sprint acceleration, stopping, jump momentum and landings. Tune further from actual Studio feedback.

### Old City vertical slice add-on — 2026-12-08 (Claude, paused)

An add-on installer (`src/prototype/setup/FreefallOldCitySlice.commandbar.lua`) builds Old City block OC-01, a late-afternoon lighting profile and a lighting/material test scene. See `docs/world/OLD_CITY_BLOCK_OC-01.md` and the README section for layout, switches and the test checklist.

**Verified without Roblox Studio:** the file parses with no undefined names; it executes against a mock of the Roblox API and creates about 3,430 Parts, 25 lights and 29 Models; no invalid sizes; spawn and lane centre line are clear; with the main world present it creates 2 ziplines and 3 checkpoints and switches the spawn to the slice.

**Not verified (needs Roblox Studio):** all visuals and lighting values; stair climbability and interior headroom; the plank ramp over alley L2; the hidden courtyard stair; ledge grabs on balconies and awnings; performance of about 3,400 Parts and 25 lights; text and marking readability; whether every Lighting property exists in the installed Studio.

**Known slice defect (confirmed from the generator code, not fixed):** the lighting/material test scene LT-01 cannot be reached on foot from the lane because background massing closes off the west side. View it in edit mode with the review cameras.

**Known controller defect (confirmed, not fixed):** a vault is refused when the far side is a drop-off, so roof-edge vaults are blocked.

**Not done:** asset briefs for authored meshes and materials, the review procedure for the test scene, reference boards. This slice uses built-in materials and Parts only and does not meet the AAA quality bar; it is a layout, route and dressing benchmark for later authored assets.

## 14. Development priorities

The staged production plan is in [ROADMAP.md](ROADMAP.md). Immediate priority is a small first-person rooftop movement prototype, not the full city.

### Prototype 0.1 — Rooftops

Build a small rooftop route that proves:
- First-person camera.
- Sprinting and momentum.
- Jumping.
- Sliding.
- Vaulting.
- Movement audio.

No enemies, story campaign, full city or VOID ability systems are required for this first proof of concept.

## 15. Known constraints

- Solo developer and beginner-friendly workflow.
- Scope must remain achievable.
- Developer uses Roblox Studio and performs in-Studio testing.
- Contributors should explain code placement, setup and test steps.
- Use free tools/workflows where practical.
- Never claim an in-Studio test has passed unless the developer has actually tested it.

## 16. Open questions / unverified items

- Has the current installer been run in Roblox Studio? (Earlier in chat the developer reported that ziplines did not work in an older build and that the map and graphics felt lacking; zipline fixes were made afterwards and have not been retested.)
- Which sounds does Roblox's default character audio actually provide in this prototype?
- Which specific movement bugs remain after the next in-Studio test?
- What is the final name of the game? FREEFALL is a working title.
- What is the final visual style guide and colour palette?
- What is the eventual Roblox project/source synchronisation workflow (for example, whether to adopt Rojo)?


## 2026-12-06 — Zipline and version-display update

- Zipline detection has been hardened with a generated-folder fallback, endpoint validation, live endpoint positions, more frequent refresh, and a 12-stud catch radius.
- Added a small, background-free top-left version label: **FREEFALL | Prototype 0.1**, with 50% text transparency.
- Sprint remains tuned to 34 studs/s with the original acceleration curve; momentum-retention tuning remains in place.
- **Not yet verified in Roblox Studio.** Follow the zipline and movement test checklist in `src/prototype/README.md`.


## 2026-12-06 — Uncapped momentum and right-side version label

- Normal sprint target remains **34 studs/s** with acceleration unchanged.
- Momentum is no longer hard-capped at sprint speed; jump boosts and wall-runs preserve speeds above that target.
- Sprinting maintains above-target momentum; releasing sprint applies normal braking.
- Zipline exit speed now seeds the movement speed state.
- Version label moved to the top-right; text remains small and 50% transparent.
- **New changes require Roblox Studio testing.**


### 2026-12-06 — Delayed ground momentum cap

- Horizontal momentum is capped at **34 studs/s** only after **1.0 uninterrupted second on ordinary ground**.
- Airborne momentum and wall-running remain uncapped.
- Jumping again before the one-second ground timer expires resets the timer and preserves momentum for quick jump chains.
- Extracted controller and installer copy synchronized. **Studio testing required; not runtime-verified.**


## 2026-12-06 — Air acceleration tuning

- Added `AirAcceleration = 3`, compared with normal ground `Acceleration = 9`.
- The lower rate affects speed gained while airborne, not carried momentum; airborne and wall-running movement remain uncapped.
- The 34 studs/s cap activates only after one uninterrupted second on ordinary ground; jumping earlier resets the grounded timer.
- Studio testing is required to tune the feel in live play.


## 2026-12-06 — Sprint and air acceleration tuning

- Sprint target and delayed grounded momentum cap reduced from 34 to **30 studs/s**.
- Air acceleration reduced from 3 to **1.5**; this slows additional speed gain in the air without removing carried momentum.
- Normal ground acceleration remains 9. Airborne and wall-running momentum remain uncapped under the existing rules.
- Studio testing is required to confirm the new feel.


## 2026-12-06 — Slide momentum update

- Sliding now preserves the actual incoming horizontal speed and eases it down gradually rather than forcing a fixed slide-speed curve.
- The ground momentum cap is bypassed for the entire slide. The one-second grounded cap timer is reset while sliding and starts fresh after the slide ends.
- Controller and installer copies are synchronized. Studio testing required; not runtime-verified.


## Latest movement additions — 2026-12-06

- **Springboarding:** Catalyst-inspired launch surfaces are activated by tagging a BasePart or Model `Springboard`, or setting `FREEFALLSpringboard = true`. Requires at least 12 studs/s approach speed; launch uses 58 studs/s upward velocity and retains 88% horizontal momentum (minimum 30 studs/s).
- **Ledge shimmy:** While hanging, A moves left and D moves right relative to the camera. The move is only allowed when the next wall/ledge is detected at a similar height. W or Space climbs; C drops.
- The installer embeds the same MovementController source as the standalone file. These additions have not yet been runtime-tested in Studio.


## 2026-12-06 — Springboard, shimmy, immediate ground cap and platform carry

- Springboard surfaces use the Catalyst-inspired contact launch already present in the controller; the installer now places a clearly marked `SpringboardPanel` on Rooftop Run.
- Ledge shimmy uses A/D, with W/Space to climb and C to drop; existing ledge-continuity checks remain in place.
- Removed the one-second ground timer. Ordinary grounded movement now immediately clamps horizontal velocity and the movement speed state to 30 studs/s.
- Sliding remains exempt from the ground cap and continues to preserve its incoming momentum. Airborne and wall-running momentum remain uncapped.
- Added local frame-delta carry for players standing on tagged sliding `Mover` platforms.
- Synchronized the standalone controller with the embedded installer copy.
- Static source checks only; Roblox Studio runtime verification is still required.


### 2026-12-06 — Space input traversal update

- Tap Space to vault/mantle; hold Space while running into any geometry recognised by the vault detector to springboard.
- Springboard no longer depends on a special tag, attribute or dedicated panel.
- A held press that reaches no vaultable object falls back to a normal jump when released.
- Studio runtime testing required; not yet verified.


### 2026-12-06 — Vault-then-springboard input correction

- Space starts vaults immediately on key-down. Holding through vault completion triggers the springboard; releasing during the vault leaves it as a normal vault.
- Removed the old hold-to-detect-before-vault mechanism.
- Not yet Studio-tested.


### 2026-12-06 — Double-press springboard and stronger launch

- Hold Space through a vault OR press Space a second time during the vault to springboard on landing.
- Springboard cooldown is now 0.25 seconds; upward launch is 72 studs/s, horizontal momentum retention is 100%, and minimum horizontal launch speed is 40 studs/s.
- Standalone controller and installer copy synchronized. Not yet Studio-tested.
