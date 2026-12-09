# Old City block OC-01 — as-built first pass

**Status:** first pass built as scripted Roblox Parts by `src/prototype/setup/FreefallOldCitySlice.commandbar.lua`. **Not tested in Roblox Studio.** This is a layout, route and dressing benchmark, not final-quality art. Reaching the quality bar in `docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md` needs authored meshes, PBR materials, animation and audio (see "What this does not do").

The block follows the route design template in `docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md`. It does not claim exact streets, district boundaries or coordinates for the final city; the coordinates below are for this prototype only.

## Identity

| Field | Value |
|---|---|
| District / block ID | Old City / OC-01 |
| Purpose | Vertical-slice benchmark for Old City: layered ground, interior and roof routes on a dense, older-city block |
| Lighting profile | `OldCity_LateAfternoon` (warm key light, haze) |
| Ambience profile | `OldCity_Bed_Pending_Audio` — placeholder name only; no audio exists (audio is deferred to authored assets) |
| Palette | Weathered warm plaster (sand, ochre, sage, slate, rose), brick, limestone trim, soot, rust, muted painted wood, dark cool glass |
| Placement | Prototype-only. Origin at world (1350, -31, 300): street level continues the main installer's DistrictFoundation (y = -31). Local x east, z north. Ground slab spans local x -175..185, z -165..165 |

## Layout (local coordinates; roof heights are above street level)

North of the lane (south faces front the lane):

| Lot | x range | z range | Roof | Notes |
|---|---|---|---|---|
| N1 | -150..-96 | 9..62 | 38.4 | Corner block; balconies; the Rooftop Run zipline lands on its roof |
| N2 | -90..-34 | 9..53 | 31.9 | **Enterable apartments**, 3 storeys, stairs to a roof stair head |
| N3 | -25..25 | 9..58 | 36 | Shops with awnings; roof tank |
| N4 | 31..76 | 9..56 | 41 | Highest ordinary roof |
| N5 | 82..132 | 9..60 | 24 | **Boiler house (landmark)**, brick, with a 62-stud chimney |

South of the lane (north faces front the lane):

| Lot | x range | z range | Roof | Notes |
|---|---|---|---|---|
| S1 | -150..-100 | -62..-9 | 27 | |
| S2 | -94..-34 | -56..-9 | 36 | Three shopfronts |
| S3 | -25..28 | -64..-9 | 36 | Brick; same roof height as N3 (laundry-line zipline links them) |
| S4 | 28..68 | -22..-9 | 21 | Arched passage into the courtyard (x 44..52) |
| S5 | 68..104 | -66..-9 | 32 | Courtyard east wall; hidden stair reaches its roof |
| S6 | 28..68 | -78..-66 | 21 | Courtyard back wall |
| S7 | 110..150 | -60..-9 | 31 | Roof water tanks |

Streets: main lane L1 (16 wide with pavements, cobbled carriageway, asphalt repairs, sunk tram rails, overhead tram wire), alley L2 (9 wide, x -34..-25), four 6-stud service gaps, courtyard (x 28..68, z -66..-22), small rear yard behind N2. The block is closed by background-only massing; the west end of the lane has a vaultable barricade.

## Routes

- **Ground route:** spawn (x -138) east along the lane past market stalls and shopfronts to the courtyard passage and the alley.
- **Interior route:** street door of N2 (x -79..-73) → three straight stair flights (0.7 rise, 1.5 run) → roof stair head → roof. Upper floors are partly collapsed (partial partitions) so every route stays open.
- **Roof route:** N2 roof → plank ramp over alley L2 (9 stud gap, up 4.1) → N3 roof → 6-stud service gap up to N4 (+5) → N5 boiler house roof (drop). Laundry-line zipline from N3 roof to S3 roof across the lane.
- **Hidden shortcut:** behind a rusted screen in the courtyard. The only entry is a 4-stud gap behind a 3-stud crate stack (vault over it). Two steel stair flights with a landing reach S5's roof (32 above street).
- **High-speed route:** roofs of N3/N4 and the lane-crossing zipline; the Rooftop Run finish roof also connects by zipline to N1's roof (only built when the main installer's world exists).
- **Stealth route, recovery points beyond the three checkpoints:** not designed yet.

## Landmark and skyline

The boiler house chimney (top about 86 above street) is visible along the lane. Six distant glass towers to the north-east give a Heights silhouette. The lane's west end looks back toward the Rooftop Run skyline.

## Access categories (recorded as the `AccessCategory` attribute on each building Model)

FullyExplorable: N2. RestrictedLandmark: N5. PartiallyAccessible: N1, N3, N4, S1–S5, S7, ServiceStair. BackgroundOnly: S6 and the background fabric.

## Budget (from the last mock run, not measured in Studio)

About 3,430 Parts (about 410 collidable; the rest are non-collidable detail), 25 point lights, 29 Models. A warning prints above 9,000 Parts. Nothing has been profiled.

## What this does not do

- No authored meshes, PBR textures, animation or audio. Every part uses a built-in Roblox material plus an `FFMaterial` attribute naming its role (37 roles), so authored MaterialVariants can replace them later.
- No NPCs, guards, stealth, interiors beyond N2, or district streaming.
- Non-collidable decoration (windows, trim, cables, shutters) is deliberate, to avoid invisible collision traps; the traversal-relevant pieces (parapets, balconies, awnings, crates, roof equipment, stairs) do collide.

## Known defects

- The lighting/material test scene (LT-01, south of the block) cannot be reached on foot: background massing on the west side closes off the route. Use the review cameras in edit mode.

## Known uncertainties to check in Studio

Stair step height and interior headroom; the plank ramp; hidden-stair entry vault; ledge grabs onto balconies and awnings; whether parapets block vaulting at roof edges (the controller currently refuses a vault when the far side is a drop-off); lighting realism and exposure; text and marking readability; performance.
