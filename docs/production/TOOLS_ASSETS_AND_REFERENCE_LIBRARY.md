# FREEFALL — Production Tools, Resources & Reference Library

**Purpose:** Practical websites, software, asset sources, workflows and inspiration for building FREEFALL's realistic open-world city in Roblox. This is a curated starting library, not an endorsement of every asset or a guarantee that every item is free. Re-check current terms before using anything in a published game.

## 1. Core development tools

### Roblox Studio
- Creator Hub: https://create.roblox.com/docs
- Use for greyboxing, level assembly, collision, lighting tests, animation integration, gameplay iteration and final playtests.
- Keep a separate backup/test place before running installers or major changes.
- A successful script upload is not a successful Studio test.

### Visual Studio Code
- https://code.visualstudio.com/
- Recommended editor for Luau and project documentation.
- Use a consistent workspace, formatting conventions and small reviewable Git changes.
- It does not replace Studio; gameplay must still be tested there.

### Rojo
- Creator Hub guide: https://create.roblox.com/docs/projects/rojo
- Documentation: https://rojo.space/
- GitHub: https://github.com/rojo-rbx/rojo
- Rojo syncs filesystem project files with Roblox Studio and supports Git-based code workflows.
- Recommended evaluation: partially managed workflow first. Keep scripts/configuration in Git; keep art and level assembly in Studio initially.
- Test in a separate place before migrating the live prototype.
- Pin Rojo/plugin versions and document setup. Do not let two systems overwrite the same content.
- Roblox describes Rojo as a community tool, not a Roblox-maintained product. Treat it as a dependency that needs version control and testing.

### Blender
- https://www.blender.org/
- Manual: https://docs.blender.org/manual/en/latest/
- Use for modular architecture, hero props, facade pieces, UVs, bevels, normals, collision proxies and custom mesh preparation.
- Do not model every tiny object. Use Studio parts for simple blockouts and efficient geometry.
- Establish scale/export conventions before creating a large library.
- Keep low-complexity collision meshes where detailed render geometry would make traversal unreliable.

### GitHub
- Repository: https://github.com/13kyron13/FREEFALL
- Shared source of truth for scripts, canon, design docs, asset manifests, decisions and development logs.
- Never commit credentials or private account information.
- Keep binary source assets and large textures organised; use an asset register when raw files are unsuitable for Git.

## 2. Material, texture and HDRI sources

### Poly Haven
- https://polyhaven.com/
- License: https://polyhaven.com/license
- Useful for PBR textures, HDRIs and 3D reference assets.
- Poly Haven states its assets are CC0. Record asset name/source in the FREEFALL asset register for traceability.
- Best use: concrete, asphalt, brick, metal, stone and lighting references. Convert/repack maps to formats and resolutions Roblox supports.

### ambientCG
- https://ambientcg.com/
- License: https://docs.ambientcg.com/license/
- ambientCG states its assets are CC0 1.0.
- Useful for PBR materials: concrete, plaster, brick, tile, metal, wood and ground surfaces.
- Check maps and resolution; do not use oversized textures by default.

### Quixel / Fab
- Quixel licensing: https://quixel.com/license
- Fab: https://www.fab.com/
- Useful for studying real-world scanned materials and props. Distribution and licensing can vary by asset/listing.
- Do not assume an asset is free or usable in Roblox because it is on a marketplace. Read the current license for the exact asset and intended use.
- High-density photogrammetry assets may need optimisation for Roblox.

### Roblox Creator Store
- https://create.roblox.com/store
- Useful for Roblox-native models, plugins, audio and materials.
- Inspect creator, permissions, scripts, dependencies and quality. Avoid blindly inserting free models with unknown scripts.
- Prefer references or understood components; audit third-party code.

## 3. Sound and music sources

### Roblox Creator Store audio
- https://create.roblox.com/store/audio
- Check creator permissions and current platform usage rules.
- Test loudness, looping, spatial behaviour and quality in Studio.

### Freesound
- https://freesound.org/
- Useful for sound reference and properly licensed Foley/ambience.
- Each sound can have its own license. Check attribution, commercial-use and modification terms.
- Record file URL, creator, license, date accessed and attribution text.
- Do not assume all Freesound content shares one license.

### OpenGameArt
- https://opengameart.org/
- Audio/art references may be available, but licenses differ by asset.
- Verify each asset's license and attribution before use.

### Original recordings
- Record footsteps, cloth, room tone and simple Foley where practical.
- Use a quiet room, consistent microphone distance and a naming system.
- Audacity: https://www.audacityteam.org/
- Keep original recordings and edited exports separate.

### Music
- Prefer original compositions created or commissioned for FREEFALL.
- For libraries, confirm game redistribution rights, platform coverage, commercial use and attribution.
- Never use a track merely because it is downloadable or appears in a video.
- Maintain a cue sheet with track name, source, license, usage and loop points.

## 4. Animation and character tools

### Roblox Animation Editor
- https://create.roblox.com/docs/animation/editor
- Use for Roblox rig animation, testing and integration.
- Build a clear animation state list before production.
- Test first-person camera clipping and transitions.

### Blender
- https://www.blender.org/
- Useful for custom rigging, animation blocking and visualisation. Confirm export/import path before committing to a complete pipeline.
- Imported animation assets must be tested on the final Roblox rig.

### Character design
- Use original concept sheets, clothing references and material boards.
- Avoid copying recognisable outfits or character designs from inspirations.
- Keep established protagonist and cast canon intact.

## 5. UI and graphic design tools

### Figma
- https://www.figma.com/
- Useful for HUD layouts, menu flows, typography, map screens, icons and design systems.
- Create desktop/controller/mobile layout frames if those platforms are supported.
- Maintain components for spacing, typography, icons, panels and interaction states.

### Photopea
- https://www.photopea.com/
- Browser-based image editing for quick texture/layout work. Check export dimensions and image licensing.

### Krita
- https://krita.org/
- Free painting tool for concept art, texture masks, decals and visual development.

## 6. Planning, references and research

### PureRef
- https://www.pureref.com/
- Organise reference boards by district, architecture, materials, lighting, character, animation and VFX.
- Store source links and a note describing what is being studied.

### Google Maps / Street View
- https://maps.google.com/
- Study real street layouts, building proportions, service access and neighbourhood patterns.
- Use as visual research, not permission to reproduce private property or copyrighted imagery.
- Do not trace a real city block directly; build original layouts informed by multiple references.

### Wikimedia Commons
- https://commons.wikimedia.org/
- Public reference photography and historical architecture.
- Verify the exact file license and attribution requirements.

### Architectural research topics
Study contemporary high-rise facade systems, civic/brutalist buildings, older mixed-use streets, industrial factories/freight infrastructure, transit stations, pedestrian bridges, apartment balconies, service alleys and rooftop plant rooms.

Collect references by production question, not just mood.

## 7. Inspiration library — what to study

### Mirror's Edge / Mirror's Edge Catalyst
Study route readability, vertical city movement, momentum, rooftop composition and how the environment frames movement. Do not copy levels, logos, assets or distinctive compositions.

### Dishonored
Study multiple approaches, vertical infiltration, environmental storytelling, social-class cues, guard readability and consequences.

### Deus Ex
Study dense city spaces, interiors, mission hubs, environmental clues and alternate routes.

### Watch Dogs
Study contemporary/near-future infrastructure, street detail, transport and city ambience.

### Half-Life 2
Study believable industrial/residential spaces, environmental storytelling and readable architectural progression.

### Control
Study monumental institutional interiors and unusual technology presentation. FREEFALL's world remains its own.

For each reference, record what makes it believable, scale, materials, lighting, composition, movement support, what FREEFALL can reinterpret and what must not be copied. Build reference boards per district and discipline.

## 8. Asset licensing and source register

Every external asset must have a record:
- Asset name.
- Creator/author.
- Original URL.
- Date accessed.
- License name/version.
- Commercial-use permission.
- Modification permission.
- Attribution requirement and text.
- Roblox upload/asset ID if applicable.
- Where it is used in FREEFALL.

Never assume search images are free, a free download means unrestricted redistribution, a marketplace license permits every use, or an audio file can be used in a published game just because it is online. If the license is unclear, do not ship the asset until clarified or replaced.

## 9. Recommended asset workflow

1. Gather real-world references.
2. Save them to a PureRef board with source links.
3. Write an asset brief.
4. Greybox and test scale in Studio.
5. Model in Blender only if custom geometry improves the result.
6. Create/source PBR maps.
7. Import to Studio and test materials/lighting.
8. Optimise mesh, texture and collision.
9. Record source/license.
10. Add to reusable library.
11. Test in the actual district at traversal speed.
12. Add screenshots and implementation notes to district documentation.

## 10. Official Roblox technical references

- Creator Hub: https://create.roblox.com/docs
- Artist onboarding: https://create.roblox.com/docs/onboarding/artists
- Lighting and effects: https://create.roblox.com/docs/environment
- Global lighting: https://create.roblox.com/docs/environment/lighting
- Meshes: https://create.roblox.com/docs/parts/meshes
- Performance optimisation: https://create.roblox.com/docs/performance-optimization/improve
- Performance design: https://create.roblox.com/docs/performance-optimization/design
- Rojo workflow: https://create.roblox.com/docs/projects/rojo
- Roblox Animation Editor: https://create.roblox.com/docs/animation/editor

Roblox changes engine features and creator workflows. Re-check official documentation when implementing each system instead of relying on old tutorials.
