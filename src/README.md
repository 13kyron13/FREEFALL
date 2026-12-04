# Source Code

This folder contains version-controlled Roblox Luau source.

## Current prototype

See [prototype/README.md](prototype/README.md) for the current movement prototype source layout and Roblox Studio installation instructions.

- `prototype/setup/` — standalone Command Bar installer.
- `prototype/client/` — LocalScripts and client-side ModuleScripts.
- `prototype/server/` — server Scripts.

## Important

The installer and extracted script files are both maintained for now. When changing gameplay code, update the corresponding embedded script in the installer as well as the extracted source file. The current code has not yet been verified in Roblox Studio.

Before making changes:
1. Read the latest GitHub project rules and status.
2. Confirm the target script and Roblox service/location.
3. Make a focused change and preserve unrelated work.
4. Explain setup and test steps.
5. Record meaningful changes in the development log.

Consider Rojo when the project is ready for a structured Studio-to-GitHub source-sync workflow.
