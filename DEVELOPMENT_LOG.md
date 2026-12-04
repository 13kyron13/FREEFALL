# FREEFALL — Development Log

Chronological record of meaningful project changes. New entries go at the top.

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
