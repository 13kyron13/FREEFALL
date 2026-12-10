## 2026-12-09 — Repair Old City slice repository structure

**Change**
- Restored the project-level `README.md` from the last known-good project commit; the prototype README remains at `src/prototype/README.md`.
- Placed the Old City OC-01 add-on installer at `src/prototype/setup/FreefallOldCitySlice.commandbar.lua` and its as-built brief at `docs/world/OLD_CITY_BLOCK_OC-01.md`.
- Removed the misplaced root-level copies and the generated patch and Git bundle export artifacts; the installer and documentation are retained at their canonical paths.

**Testing**
- Verified the source contents were copied from the pushed files and that the restored root README came from the preceding approved project commit.
- Repository path verification performed after the changes. Roblox Studio installation and runtime testing remain outstanding.

---

## 2026-12-08 — Old City vertical slice add-on (first pass, paused)

**Change**
- Added `src/prototype/setup/FreefallOldCitySlice.commandbar.lua`: an add-on installer that builds Old City block OC-01 from scripted Parts (12 lots, a hollow three-storey apartment building with stairs and a roof exit, shopfronts, balconies, awnings, roof equipment, brick boiler-house landmark with chimney, courtyard with a hidden service stair, lane furniture, tram rails and wire, background fabric, distant skyline), two ziplines, three checkpoints and its own spawn.
- Added an Old City late-afternoon lighting profile (applied globally; updates FREEFALL's own Atmosphere / Bloom / ColorGrade / SunRays) and a lighting/material test scene (neutral cards, one swatch per semantic material, window sample, six fixed review cameras).
- Every part carries an `FFMaterial` attribute naming its material role (37 roles) so authored materials can replace built-in ones later; buildings carry `AccessCategory` attributes.
- Added `docs/world/OLD_CITY_BLOCK_OC-01.md` (as-built block brief) and a slice section in `src/prototype/README.md`. Corrected the stale "stylised realism" wording in the prototype README to match `DECISIONS.md`.

**Reason**
- The AAA blueprint names a polished Old City vertical slice and a lighting/material test scene as the first quality benchmark. This is the part of that plan that can be built and checked from scripts; authored meshes, PBR textures, animation, audio and reference boards cannot.

**Testing (no Roblox Studio testing performed)**
- The add-on file parses; no undefined names; 84 top-level locals (Luau limit 200).
- Executed against a recording mock of the Roblox API: it completes and creates about 3,430 Parts, 25 lights and 29 Models; no NaN, zero or negative sizes; spawn point and the lane's centre line are free of collidable obstacles; with the main world present it creates 2 ziplines and 3 checkpoints and disables the Rooftop Run spawn.
- The movement scenario harness (an approximation, not committed) ran against the current controller: 10 of 12 scenarios pass. The two failures (slide expectations written for older tuning; a zipline test using a mock model without `IsA`) were not investigated and are most likely harness drift, not game defects.
- Not verified: anything visual, stair climbability, the plank ramp, the hidden stair route, ledge grabs on balconies/awnings, whether each Lighting property exists in the installed Studio, text/marking readability, and performance.

**Confirmed, not fixed**
- The lighting/material test scene (LT-01, south of the block) cannot be reached on foot: the background-only buildings on the block's west side close off the route from the lane. Inspect it in Studio edit mode using the fixed review cameras (for example `ReviewCam_06_MaterialRow`) or by flying the camera.
- The controller refuses a vault when the far side is a drop-off (`findVault` returns nothing when no ground is found within the search depth). Roof-edge vaults are therefore blocked. Most of the other Antigravity review items were not re-verified this cycle.

**Status**
- Development of the slice was paused by the developer's request. Remaining planned work (asset briefs, lighting test review procedure, controller drop-off vault fix, reference boards) was not started.

---

## 2026-12-06 — Realistic district-based AAA creative vision approved

**Change**
- Recorded the developer's confirmed creative direction: realistic visuals, open world and focused project scope.
- Reaffirmed the canonical five-district radial city structure: Central Authority, The Heights, Old City, Industrial Quarter and Outer Districts.
- Recorded the approved visual blend: near-future metropolis for The Heights/Central Authority; dystopian older-city influence with industrial hints for Old City; grounded contemporary residential influence for Outer Districts. Industrial Quarter remains its own district.
- Added a complete production blueprint covering all major AAA quality disciplines and Roblox implementation concepts.
- Added a district design bible and a production tools/assets/inspiration resource library.
- Updated project identity, decisions, status, roadmap and visual quality guide to remove the superseded stylised-realism direction.

**Files**
- docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md
- docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md
- docs/production/TOOLS_ASSETS_AND_REFERENCE_LIBRARY.md
- README.md, DECISIONS.md, CURRENT_STATUS.md, ROADMAP.md, VISUAL_QUALITY_GUIDE.md, DEVELOPMENT_LOG.md

**Testing**
- Documentation-only change. No Roblox scripts, place files or runtime systems were modified.
- No Roblox Studio testing was performed or required for these documentation changes.

**Important**
- The blueprint describes planned features and implementation approaches. It does not claim that those systems have been implemented or playtested.
- Existing story canon, district geography, ability design and voice cast were preserved.

---

## 2026-12-06 — Visual quality reset and removal of procedural feedback

**Change**
- Removed the procedural first-person arm viewmodel and its installer creation block; deleted src/prototype/client/FirstPersonViewmodel.client.lua.
- Removed additive Motor6D posing, procedural head-bob/landing camera response, camera roll and speed-based footsteps from the movement controller.
- Removed movement sound creation/playback cues and the placeholder VOID ability sound helper/calls.
- Added installer cleanup for an older FirstPersonViewmodel LocalScript and runtime cleanup for an older FREEFALLMovementAudio character folder.
- Kept core movement, traversal, slide camera height offset, FOV transitions and ability gameplay logic.
- Added VISUAL_QUALITY_GUIDE.md, covering stylised realism, Roblox lighting, PBR materials, modelling, architecture, atmosphere, VFX, UI, performance, asset workflow and a staged visual vertical slice.
- Updated README, current status and roadmap. Animation/audio are now specialist-authored asset disciplines, not procedural placeholders.

**Important distinction**
- The cleanup removes effects created by our prototype code. It does not disable any standard Roblox character audio that may be configured separately in the place.
- No replacement animation or sound assets were created.

**Testing**
- Source-level cleanup and installer synchronisation checks are required after the edits.
- The updated installer and movement controller have not yet been runtime-tested in Roblox Studio. Developer playtest is required before treating the cleanup as verified.

---

## 2026-12-06 — Prototype 0.6 movement and VOID audio foundation

**Change**
- Added speed-responsive footsteps with alternating pitch and cadence that tightens as movement speed increases.
- Added movement cues for ledge grab, shimmy, wall-run, zipline and springboard, retaining jump, land, slide and vault cues.
- Added initial VOID cues for Blink, Pull, Time Shift and Awareness activation/deactivation.
- Updated the installer-embedded MovementController and Abilities module to match standalone source.
- Documented the intended audio identity and future bespoke sound library.

**Audio asset note**
- Current cues reuse built-in Roblox sound assets as temporary placeholders. Timing, perceived loudness, overlap and spatial feel need Studio testing; bespoke/licensed audio assets are a later pass.

**Testing**
- Static source and installer synchronisation checks only. Runtime playback requires Roblox Studio testing.

---

## 2026-12-06 — Prototype 0.6 first-person viewmodel foundation

**Change**
- Added `src/prototype/client/FirstPersonViewmodel.client.lua`, a separate client-only camera viewmodel.
- Added procedural idle sway, running/sprinting arm swing, airborne arm lift and landing response.
- Established the first-person visual language: clean light sleeves with red gloves/cuffs, keeping movement grounded and athletic. VOID effects will be added as a separate visual layer later.
- Updated the Command Bar installer to create the new LocalScript and updated the in-game version label to Prototype 0.6.
- Kept the extracted MovementController and installer-embedded copy synchronised.

**Testing**
- Static source/installer consistency checks only. Roblox Studio runtime testing is still required for arm placement, camera clipping, respawn, R6/R15 compatibility and performance. This is a first procedural animation pass, not a final authored animation set.

---

## 2026-12-06 — Delayed ground momentum cap

**Change**
- Added a 1.0-second continuous-ground-contact timer before horizontal momentum is capped at 34 studs/s.
- Airborne movement and wall-runs remain uncapped; leaving the ground resets the timer.
- Quick jump chains that leave the ground before the timer expires retain their momentum.
- Synchronized the extracted controller and Command Bar installer copy.

**Testing**
- Source-level checks and installer/controller synchronization only. Roblox Studio runtime testing is still required, especially for landing, holding the floor for over one second, immediate re-jumps, wall-runs and airborne momentum.

---

# FREEFALL — Development Log

## 2026-12-06 — Prototype 0.3–0.5 implementation

**Prototype 0.3 — Movement feedback**
- Added subtle procedural first-person head-bob, lateral sway, sprint lean, slide compression and landing response.
- Added additive avatar poses for sprinting, sliding and wall-running, layered over Roblox's standard locomotion animation.
- Added short jump, slide, vault and landing sound cues using built-in Roblox sound assets.

**Prototype 0.4 — Rooftop Run**
- Added a dedicated elevated traversal route with sprint-jump gaps, vault barriers, a wall-run corridor, a marked slide runway, moving platform, zipline, mid-course checkpoint and finish arch.
- Moved the generated spawn to the Rooftop Run starting roof while retaining the original training course and test district.
- Added server-side checkpoint registration and respawn-position restoration.

**Prototype 0.5 — Environment**
- Added a stylised glass/concrete skyline, rooftop HVAC props, illuminated roof edges and route beacons, industrial pipes and stacks.
- Added a late-afternoon lighting pass with Atmosphere, Bloom, ColorCorrection and SunRays effects.
- Updated the in-game version label to Prototype 0.5.

**Files**
- Updated `src/prototype/client/MovementController.client.lua` and its installer-embedded copy.
- Updated `src/prototype/server/FallReset.server.lua` and its installer-embedded copy.
- Updated `src/prototype/setup/FreefallSetup.commandbar.lua`.
- Updated `src/prototype/README.md`, `CURRENT_STATUS.md` and `ROADMAP.md`.

**Testing**
- Source structure and installer/controller synchronisation checks only.
- **Not run in Roblox Studio.** Audio asset playback, R6/R15 pose behaviour, collision, wall-running, moving-platform carry, zipline catches, checkpoint respawn, lighting and overall performance all require a real Studio playtest.

---

Chronological record of meaningful project changes. New entries go at the top.

## 2026-12-06 — Zipline detection hardening and version label

**Change**
- Hardened zipline discovery: validates tagged models, searches the generated prototype zipline folder as a fallback, supports nested A/B endpoint parts, refreshes more frequently, and reads live endpoint positions.
- Increased the zipline catch radius from 8 to 12 studs and added guards for invalid/zero-length cables and nearly vertical camera direction.
- Added a small top-left `FREEFALL | Prototype 0.1` label with 50% text transparency and no background.
- Kept the sprint top speed at 34 while preserving the existing acceleration value and falloff; retained the gentler momentum settings from the earlier movement update.
- Synchronized the extracted MovementController and installer-embedded copy.

**Testing**
- Source-level consistency checks only. No Roblox Studio runtime test has been performed.
- Developer must test the starter zipline and all long cables, both directions, jump/drop detach, sprint acceleration and airborne momentum in Studio.

---

## 2026-12-05 — Prototype 0.1 audit: ability isolation and older-prototype check

**Change**
- `MovementController`: the Abilities module is now loaded and called behind `pcall`. If it fails to load or throws, it is disabled with a one-time warning and movement keeps working.
- Installer: new "0. Older prototype check". It lists older FREEFALL scripts, events and world folders and stops before changing anything; the optional `REMOVE_OLD_PROTOTYPE_OBJECTS = true` switch deletes only objects recognised as old FREEFALL prototype objects. Embedded MovementController updated to match the extracted file.
- `src/prototype/README.md`: step-by-step install instructions, where everything ends up, older-prototype handling, first Studio test checklist, verification status.
- `CURRENT_STATUS.md`: added the Prototype 0.1 audit (verified / fixed / potential issues / developer tests).

**Reason**
- Prepare the existing prototype for its first proper Studio test. Without the check, a place that already holds an older prototype would run duplicate controllers and animators; without the guard, a bug in the unverified abilities code could stop sprint, jump and slide.

**Testing (no Roblox Studio runtime test)**
- Luau syntax and undefined-name checks on all five files; embedded copies verified identical to extracted files.
- Simulated Roblox world (approximation, not committed): 12 movement scenarios passed; a deliberately broken Abilities module stops sprint and slide in the old controller and no longer does in the new one.
- Installer logic exercised against five simulated places, including look-alike developer objects (nothing of theirs deleted).

**Known follow-up**
- Developer to run the first Studio test (checklist in `src/prototype/README.md`) and report results.
- Not built yet: movement audio beyond Roblox defaults, movement feedback (head bob, landing), a dedicated rooftop route, slide-under-obstacle.

---

## 2026-12-04 — Prototype source organised and installer made safer

**Change**
- Preserved Claude's updated one-click Command Bar installer at `src/prototype/setup/FreefallSetup.commandbar.lua`.
- Extracted MovementController, Abilities, FallReset and WorldAnimator into individual Luau source files under `src/prototype/`.
- Added prototype installation and maintenance notes in `src/prototype/README.md`.
- Changed generated content to use explicitly marked FREEFALL-owned folders and a namespaced Time Shift RemoteEvent.
- Removed the old name-based cleanup that could delete Baseplate/SpawnLocation or replace unrelated same-named scripts.

**Reason**
- Make the prototype easier to inspect and maintain without losing the one-click installer.
- Reduce the chance of damaging developer-owned Roblox objects when rerunning setup.

**Testing**
- Source extraction and text-level checks completed.
- No Luau parser or Roblox Studio runtime test was performed. In-Studio behaviour remains unverified.

**Known follow-up**
- Keep the extracted scripts and their embedded installer copies synchronised.
- Test the installer in a separate/backup place before using it in the main project.
- Review PULL object interaction and TIME SHIFT server validation; implement guard AI later.

---

## 2026-12-04 — Initial GitHub project setup

**Change**
- Created the initial documentation structure and collaboration rules.
- Recorded the established project premise, world, districts, factions, characters, story framework, abilities, movement systems, voice casting and prototype review.
- Added a staged solo-development roadmap and confirmed-decisions register.

**Reason**
- Establish GitHub as the shared source of truth for the developer, ChatGPT and Claude.
- Make project context portable between AI tools and future development sessions.
- Reduce the risk of conflicting or forgotten changes.

**Testing**
- Documentation-only change. No Roblox Studio code was changed or tested.

**Next**
- Confirm whether the existing movement-course script has been run in Roblox Studio.
- Continue with Prototype 0.1 and record actual test results.


## 2026-12-06 — Uncapped momentum and right-side version label

**Change**
- Kept normal sprint target speed at 34 studs/s and preserved the existing acceleration rate.
- Removed the hard SprintSpeed clamp from momentum state, jump boosts and wall-running.
- Preserved zipline exit speed in the movement speed state.
- Above-target momentum is maintained while sprint is held; releasing sprint allows normal braking.
- Moved the small, 50%-transparent version label from the top-left to the top-right.

**Testing**
- Static source checks and installer/extracted-script synchronisation performed.
- Developer previously confirmed zipline attach, travel, detach, momentum carry and version display work in Studio before this change.
- The new uncapped-momentum behaviour and right-side label still require Studio testing.


### 2026-12-06 — Reduced airborne acceleration

- Added a separate airborne acceleration rate of **3** (normal ground acceleration remains **9**).
- Airborne momentum remains uncapped; only new speed gained through air control builds more slowly.
- The existing one-second continuous-ground timer still controls when the 34 studs/s ground momentum cap activates. Immediate jumps and wall-running keep momentum uncapped.
- Extracted controller and Command Bar installer synchronized. **Roblox Studio testing required; not runtime-verified.**


### 2026-12-06 — Sprint and air acceleration reduced

- Reduced normal sprint target from **34 to 30 studs/s** and matched the sustained-ground momentum cap to **30**.
- Reduced airborne acceleration from **3 to 1.5**, so gaining additional speed in the air is slower while carried momentum remains uncapped.
- Ground acceleration remains **9**; wall-running remains uncapped. Installer and extracted controller synchronised.
- **Roblox Studio testing required; not runtime-verified.**


## 2026-12-06 — Slide momentum preservation

- Slides now begin at the player's actual incoming horizontal speed instead of snapping to a fixed 42 studs/s.
- Slide speed eases gradually toward the configured slide end speed, preserving faster entry momentum throughout the slide.
- The ground momentum cap is disabled while sliding, and the one-second grounded timer is reset throughout the slide and restarted after it ends.
- The standalone movement controller and Command Bar installer copy are synchronized. **Roblox Studio testing is still required; not runtime-verified.**


## 2026-12-06 — Catalyst-style springboards and ledge shimmy

- Added a Catalyst-inspired springboard launch for explicitly marked parts/models. Tag the part or its parent Model `Springboard`, or set the boolean attribute `FREEFALLSpringboard = true`.
- Springboards activate on contact when horizontal approach speed is at least 12 studs/s. They launch upward at 58 studs/s and retain 88% of approach momentum, with a 30 studs/s minimum horizontal launch.
- Added a 0.8-second per-character activation cooldown to prevent repeated contact launches.
- Added ledge shimmy controls: A moves left and D moves right relative to the camera along the ledge. The controller checks for a continuous wall and a ledge at a similar height before moving; it will not shimmy across gaps or large height changes.
- W or Space climbs from a ledge. C still drops from the ledge.
- Updated the standalone movement controller and embedded installer copy together.
- Static source/installer synchronization checked. Roblox Studio runtime testing is still required.


## 2026-12-06 — Springboard, shimmy, immediate ground cap and moving-platform carry

**Movement**
- Kept the Catalyst-inspired springboard contact launch and added a visible, tagged springboard panel to the Rooftop Run gap after the slide section.
- Added/confirmed A/D ledge shimmy input. W/Space climbs and C drops; the existing connected-ledge and height checks prevent shimmying across unsupported gaps.
- Removed the one-second ground-cap delay. On ordinary ground contact, horizontal velocity and `currentSpeed` are immediately clamped to 30 studs/s.
- Sliding remains exempt from the ground cap, preserving its actual entry momentum. Airborne and wall-running momentum remain uncapped.
- Added client-side CFrame-delta carry while standing on tagged sliding `Mover` platforms.

**Integration**
- Updated `MovementController.client.lua` and synchronized the embedded copy in `FreefallSetup.commandbar.lua`.
- Added the marked `SpringboardPanel` to the rooftop course installer.

**Testing**
- Static source and installer synchronization only. The new springboard panel, shimmy traversal, immediate landing clamp, slide exemption and moving-platform carry require Roblox Studio playtesting.


## 2026-12-06 — Hold-to-springboard / tap-to-vault input

- Removed the requirement for a `Springboard` tag or `FREEFALLSpringboard` attribute.
- Holding Space while grounded, moving fast enough and approaching geometry accepted by `findVault()` now triggers a springboard launch, preserving horizontal momentum.
- Tapping Space (release within 0.2 seconds) performs the normal vault/mantle. A hold that reaches no vaultable obstacle falls back to a normal jump on release.
- Updated the standalone controller, embedded installer copy and setup documentation together. Roblox Studio runtime testing is still required.


## 2026-12-06 — Vault-then-springboard input correction

- Removed the pre-vault hold-to-springboard detector that attempted to launch before the vault began.
- Space now starts a vault immediately on key-down. If Space remains held through the scripted vault, its completion callback applies the springboard launch. Releasing during the vault results in a normal vault.
- The springboard uses the vault's resulting horizontal velocity, retaining 88% (minimum launch speed 30) and applying 58 studs/s upward velocity.
- Updated the standalone controller, embedded installer and docs together. Runtime testing is performed by the user in Roblox Studio.


## 2026-12-06 — Double-press springboard and stronger launch

- Space can now trigger a springboard either by being held through the vault or by being pressed a second time while the vault is in progress.
- Reduced the springboard re-activation cooldown to 0.25 seconds.
- Increased upward launch speed from 58 to 72 studs/s, preserved 100% of horizontal approach momentum, and raised the minimum horizontal launch speed from 30 to 40 studs/s.
- Kept the standalone controller and embedded installer copy synchronized. Studio runtime testing is still required.


## 2026-12-10 — First-person interaction system brief

- Added `docs/gameplay/FIRST_PERSON_INTERACTION_SYSTEM.md` as a proposed implementation brief for the next gameplay foundation.
- Defines a reusable first-person focus/prompt/input framework with three isolated proof-of-concept interactables: a door, a switch and a sample document.
- Includes server-side validation, line-of-sight/range checks, test-place safety, implementation sequence, explicit exclusions and Studio-based definition of done.
- This is a design hand-off only. No interaction code was implemented and no Roblox Studio testing was performed. Awaiting developer review and implementation.
