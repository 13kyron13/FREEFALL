# FREEFALL — Development Log

Chronological record of meaningful project changes. New entries go at the top.

## 2026-12-06 — Zipline reliability and momentum tuning

**Change**
- Increased sprint top speed from 26 to 34 while preserving the existing acceleration value and falloff curve.
- Reduced ground deceleration and added gentler airborne deceleration plus horizontal momentum retention when no directional input is held.
- Increased slide and wall-run speed limits to better match the faster sprint pace.
- Made zipline catches more forgiving by checking both the character centre and raised-hand position, increasing the catch radius, and guarding against zero-length cable segments.
- Synchronized the extracted MovementController and the installer-embedded copy.

**Testing**
- Source-level consistency checks only. No Roblox Studio runtime test has been performed.
- Developer testing is required to confirm zipline attachment, ride direction, detach behaviour, sprint feel, air momentum and landing transitions.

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
