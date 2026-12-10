# FREEFALL — First-Person Interaction System
**Status:** Proposed implementation brief. This is a design and coding hand-off, not a claim that the system exists.
**Scope:** A small reusable interaction framework, tested in an isolated Roblox place.

## 1. Purpose

Create a reusable first-person interaction system that supports doors, switches, terminals, pickups and environmental storytelling in later milestones. It must feel natural at parkour speed, remain visually unobtrusive, and avoid showing prompts for every nearby object.

## 2. First implementation target

Build the framework and demonstrate it with three isolated test objects:

1. **Door:** open and close a simple hinged/pivoted door. No keys, locks or inventory yet.
2. **Switch:** activate a linked test object, such as a light or simple barrier. This proves interactables can trigger behaviour without hard-coding every object into the input controller.
3. **Document:** open a small inspection panel containing original sample text, then close it. Clearly label the text as prototype content; do not create story canon.

These are test examples, not a commitment to place these objects in OC-01 before review.

## 3. Player experience

- Look toward a valid interactable within a configurable range.
- Show one small contextual prompt only while the object is usable.
- Initial keyboard/mouse binding may be E, but keep it configurable and do not hard-wire it into each object.
- Prompt examples: “E — Open”, “E — Close”, “E — Activate”, “E — Read”.
- Pressing the input triggers the focused object once.
- Hide the prompt when the player looks away, leaves range, the object becomes unavailable, or an inspection UI takes focus.
- Prevent one key press from triggering multiple times.
- Do not interfere with sprinting, jumping, vaulting, sliding, wall-running or VOID abilities.
- Keep the UI restrained and consistent with FREEFALL. Avoid large floating labels, arcade styling, permanent outlines and decorative clutter.

## 4. Input and platform considerations

Use Roblox's current input facilities and a central configurable input action where practical. Keyboard/mouse is the immediate test target. Structure the input layer so gamepad and touch prompts can be added later without rewriting each interactable. Do not build a keybind settings menu in this task. The interaction key is not final canon.

## 5. Technical architecture

Inspect the live project hierarchy and existing code before choosing implementation details. Reuse established conventions where sensible.

Keep responsibilities separate:
- **Client controller:** detects the currently focused candidate, displays the prompt and sends an interaction request.
- **Interactable definitions/components:** describe prompt text, range, availability and interaction type without embedding global input logic in every object.
- **Server handler:** validates requests and changes shared world state.
- **UI:** one reusable prompt and, when needed, a simple document inspection panel.

Use a modular approach. A ModuleScript or small component pattern is preferable to one large controller full of special cases. CollectionService tags, attributes or an existing project convention may be used; choose one consistent approach and document it.

### Validation and authority

Even though the game is currently single-player, do not trust arbitrary client-supplied object paths or client-only state changes for shared world behaviour.

For any RemoteEvent request, validate on the server:
- The target is a registered/allowed interactable.
- The character and root part exist.
- The player is within the configured range.
- The target is enabled and currently usable.
- The requested action is valid for that target.
- Repeated requests are rate-limited or safely handled.

Never let the client invoke arbitrary functions or modify arbitrary Instances.

### Focus detection

Use a first-person camera raycast or an equally robust targeting method. Respect obstruction: a wall between the camera and an object must prevent interaction. Exclude the player's character and appropriate non-target geometry. Keep range configurable.

Avoid expensive raycasts or rebuilding UI unnecessarily. Clean up event connections correctly.

## 6. Door behaviour

The first door must open and close reliably, use a stable pivot/hinge arrangement compatible with its model hierarchy, and prevent repeated activation while transitioning. Ensure it does not unexpectedly collide with or trap the player. Keep its state consistent for observers. If obstructed, choose a safe simple behaviour and document it. No lock/key/inventory support yet.

## 7. Switch behaviour

The first switch toggles a linked test object and gives clear, restrained state feedback. Keep switch logic separate from the generic input controller. Validate the linked target; do not allow arbitrary untrusted Instance references. This is not a full power-network system.

## 8. Document inspection

The sample document opens a readable inspection panel with a clear close/back action. Handle input focus so movement or ability inputs do not accidentally activate while the panel is open. Restore controls cleanly when it closes or the character respawns. Do not leave controls disabled after an error or respawn.

## 9. UI and art direction

Use the project's approved typography and restrained UI direction where available; do not silently substitute a different brand typeface. Keep the prompt small and consistently positioned near the centre/lower-centre of the view, readable without obscuring traversal. Support no-target, available-target, in-progress, unavailable and document-inspection states.

Do not add procedural hands, camera bob, generic placeholder sound effects or decorative animation. These were previously removed by explicit user preference.

## 10. Test-place safety

- Do not install or test this system in the main FREEFALL place.
- Use a separate disposable test place or a clearly isolated approved test place.
- Inspect the actual Roblox Studio hierarchy and report existing FREEFALL folders/scripts before modifying anything.
- Preserve unrelated objects and scripts. Never use broad name-based deletion.
- If OC-01 is not yet validated, do not combine this test with an unverified OC-01 installation. Keep tests isolated so failures can be diagnosed.
- Do not change movement tuning, traversal detection, VOID abilities or OC-01 as part of this task.

## 11. Implementation sequence

1. Read PROJECT_RULES.md, CURRENT_STATUS.md, src/prototype/README.md and the current movement/installer source.
2. Inspect the live Studio hierarchy before changes.
3. Report existing structure, conflicts and a short implementation plan.
4. Implement generic focus detection, prompt and central input.
5. Add the three isolated test interactables.
6. Add server validation for shared state changes.
7. Test each interaction in Roblox Studio: out of range, blocked line of sight, disabled target, repeated input, respawn and document close.
8. Confirm movement and abilities still work when no interaction UI is open.
9. Keep standalone source and embedded installer copies synchronised where applicable.
10. Update setup instructions and development documentation.
11. Commit the implementation and report exact files, commit SHA, test results and known limitations.

If Studio access or a required tool is unavailable, stop at that boundary and report what was and was not completed. Do not claim runtime testing based only on static checks or a mock environment.

## 12. Explicitly out of scope

No full inventory, weapons/combat interactions, lock-and-key progression, hacking minigames, complex physics object manipulation, NPC dialogue framework, mission scripting framework, full gamepad/touch implementation, persistent world-state saving, large power networks, new VOID abilities or additional district blocks.

The framework should make future systems possible without implementing them now.

## 13. Definition of done

- The player focuses a valid interactable and sees the correct contextual prompt.
- The test door opens and closes reliably.
- The switch changes its linked object reliably.
- The sample document opens and closes without leaving controls stuck.
- Out-of-range, obstructed, disabled and repeated interactions are handled safely.
- Core movement and abilities remain functional.
- The implementation is modular, documented and maintainable.
- Standalone source and installer copies are synchronised where applicable.
- Actual Roblox Studio test results are recorded separately from static checks.

**Review gate:** Present the implementation and test results to the Game Director. Do not expand into inventory, hacking, mission objects or broader interactions until the user reviews and approves the foundation.
