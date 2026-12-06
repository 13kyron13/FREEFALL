# FREEFALL — Development Roadmap

This roadmap is deliberately staged for a solo beginner developer. Complete and test each stage before expanding scope.

## Prototype version milestones

This version track is separate from the numbered production stages below.

| Version | Scope | Status |
|---|---|---|
| Prototype 0.2 | Core movement and momentum foundation | **Complete** — developer-confirmed |
| Prototype 0.3 | Initial movement feedback experiment | Removed from source; replaced by authored-asset plan |
| Prototype 0.4 | Connected Rooftop Run traversal course and checkpoint | Implemented in installer/source; Studio validation pending |
| Prototype 0.5 | Skyline, rooftop/industrial dressing and lighting pass | Implemented in installer; Studio validation pending |
| Prototype 0.6 | Traversal polish and visual-quality foundation | **In progress** — procedural viewmodel/poses/camera effects and placeholder SFX removed; realistic art-direction guide and full AAA production blueprint added |

**Current target:** verify the cleaned movement installer, then create a realistic visual vertical slice in Old City using VISUAL_QUALITY_GUIDE.md and docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md. The city remains five district-based regions on the existing radial map. Animation and audio are deferred to dedicated authored-asset workflows. "Implemented" means committed to the source; it does not mean Roblox runtime-tested.

## Stage 0 — Project foundations

- [ ] Keep project canon, decisions and progress documented in GitHub.
- [ ] Establish a safe backup/version-control workflow for Roblox Studio.
- [ ] Organise Roblox Studio services, folders and script naming.
- [ ] Decide whether/when to introduce Rojo for syncing source files.

**Exit condition:** The project is organised and changes can be backed up and tracked.

## Stage 1 — Rooftops movement prototype (Prototype 0.1)

Build a small rooftop route. Focus on:
- [ ] First-person camera.
- [ ] Sprinting and acceleration.
- [ ] Jumping and momentum.
- [ ] Sliding.
- [ ] Vaulting.
- [ ] Basic movement audio (deferred until original / properly licensed assets and a dedicated audio pass are ready).
- [ ] A simple test route with readable traversal challenges.

Do not add enemies, campaign missions, the complete city or all VOID abilities yet.

**Exit condition:** The route is consistently fun to traverse, controls are understandable and core movement bugs are resolved.

## Stage 2 — Movement expansion

- [ ] Wall-running.
- [ ] Wall-jumping.
- [ ] Ledge grabbing and climbing.
- [ ] Ziplines.
- [ ] Moving-platform support (carry code implemented; Studio validation pending).
- [ ] Catalyst-style springboard launches (implemented; Studio validation pending).
- [ ] Ledge shimmy left/right (implemented; Studio validation pending).
- [ ] Immediate 30 studs/s grounded momentum cap with slide exemption (implemented; Studio validation pending).
- [ ] Respawn/reset reliability.
- [ ] FLOW scoring as a light optional quality measure.

**Exit condition:** Movement actions connect smoothly and edge cases have been tested.

## Stage 3 — First-person interaction

- [ ] Interaction prompt/system.
- [ ] Doors and simple switches.
- [ ] Pickups and basic inventory hooks.
- [ ] Reusable interaction components.
- [ ] Basic accessibility and control feedback.

## Stage 4 — First playable Old City block

Create one compact, polished block with:
- [ ] Rooftop route.
- [ ] Street-level route.
- [ ] At least one explorable interior.
- [ ] A hidden shortcut.
- [ ] Safehouse exterior/interior greybox.
- [ ] District visual identity.

The block should feel coherent before adding more city area.

## Stage 5 — Project VOID prototype

Implement and test each ability independently:
- [ ] BLINK.
- [ ] PULL (including movable-object interaction).
- [ ] TIME SHIFT.
- [ ] AWARENESS.
- [ ] Energy/limitations and readable feedback.
- [ ] Server-side validation for gameplay-critical effects.
- [ ] Recovery/unlock system later.

## Stage 6 — Stealth foundation

- [ ] Guard perception and patrol prototype.
- [ ] Detection states and clear feedback.
- [ ] Cover/hiding rules.
- [ ] Distraction interactions.
- [ ] Camera/surveillance interactions.
- [ ] Multiple routes and approaches.

## Stage 7 — Story and presentation

- [ ] Prologue greybox.
- [ ] Mission 1: Ghost.
- [ ] Mission 2: Shelter.
- [ ] Safehouse mission board and archive.
- [ ] Dialogue/radio framework.
- [ ] Character moments and environmental storytelling.
- [ ] Voice and cinematic work only when the underlying game supports it.

## Stage 8 — Expand the city

The world is district-based: Central Authority, The Heights, Old City, Industrial Quarter and Outer Districts. Preserve the radial city map. The developer-approved visual blend is near-future metropolis for The Heights/Central Authority, dystopian older-city for Old City (with industrial hints), and grounded contemporary residential for Outer Districts. Industrial Quarter remains its own district.

Expand district by district:
1. Old City.
2. Outer Districts.
3. The Heights.
4. Industrial Quarter.
5. Central Authority.

This order is a suggested production sequence, not a change to the canonical map geography. Keep the radial city structure. Use modular building kits and meaningful interiors; avoid empty filler.

## Stage 9 — Campaign, factions and world systems

- [ ] Main missions and side missions.
- [ ] Resistance faction relationships.
- [ ] Directorate relationships.
- [ ] Independent characters and activities.
- [ ] Reputation/public perception.
- [ ] Transport and discoverable fast-travel stations.
- [ ] Ability offices and warehouses.
- [ ] Endings and consequences.

## Stage 10 — Polish and release preparation

- [ ] Performance optimisation.
- [ ] Mobile/console/PC control decisions.
- [ ] Accessibility and onboarding.
- [ ] Save data reliability.
- [ ] Exploit/security review.
- [ ] Playtesting and bug triage.
- [ ] Audio, lighting and visual polish.
- [ ] Release checklist and post-launch support.

## Scope rules

- Do not build the whole city before the movement prototype is fun.
- Build the city as distinct, interconnected districts; do not flatten it into one uniform environment.
- Prioritise a polished Old City vertical slice before expanding district coverage.
- Use the confirmed realistic visual direction; do not revert to stylised realism without developer approval.
- Keep the project focused: meaningful spaces and systems only.
- Do not implement all abilities before testing the movement foundation.
- Do not create large numbers of empty buildings.
- Every new system must have a clear player-facing purpose.
- Optional systems should not block completion of the main campaign.
- CONTROL is a possible future update/DLC concept, not part of the current base-game commitment.
