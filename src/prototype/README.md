# FREEFALL Movement Prototype

This folder contains source extracted from Claude's updated one-click Roblox Studio setup script.

## Source layout

- `setup/FreefallSetup.commandbar.lua` — standalone installer that builds the test course, test district and scripts.
- `client/MovementController.client.lua` — first-person movement controller (LocalScript).
- `client/Abilities.lua` — VOID abilities, energy and HUD (ModuleScript; parent it under MovementController).
- `server/FallReset.server.lua` — fall reset (Script).
- `server/WorldAnimator.server.lua` — moving hazards/platforms and Time Shift handler (Script).

## Installation

**Recommended for the current prototype:** use the Command Bar installer.

1. Open a separate test place or make a backup of your Roblox place.
2. In Roblox Studio, open **View → Command Bar**.
3. Paste the complete contents of `setup/FreefallSetup.commandbar.lua`.
4. Press Enter and wait for the output message.
5. Press Play and test the movement course and district.

The installer places generated world content in `Workspace/FREEFALL_PrototypeWorld`, server scripts in `ServerScriptService/FREEFALL_PrototypeScripts`, and the movement LocalScript in `StarterPlayer/StarterPlayerScripts/FREEFALL_PrototypeClient`. The Abilities ModuleScript is a child of MovementController. It creates `ReplicatedStorage/FREEFALL_TimeShiftEvent`.

## Safety changes

The installer no longer deletes `Baseplate`, `SpawnLocation`, or arbitrary same-named scripts. It rebuilds only folders carrying the `FREEFALLGenerated` attribute. Existing objects created by older versions are deliberately left untouched because their ownership cannot be proven; remove old test objects manually after checking them.

## Limitations

- The installer remains the runnable, self-contained source. Extracted scripts are editable copies of its embedded scripts; keep both copies in sync when changing gameplay code.
- This repository update has not been tested in Roblox Studio.
- Guards are visual placeholders without patrol/detection AI.
- PULL still needs movable-object pulling.
- Time Shift request validation is prototype-level and needs hardening before production/multiplayer.
- Test wall-run corners, vault detection, Blink collision/landing, ledge/PULL recovery, moving platforms and death/reset behaviour in Studio.
