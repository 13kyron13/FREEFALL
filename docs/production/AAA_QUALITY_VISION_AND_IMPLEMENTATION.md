# FREEFALL — Complete AAA Quality Vision & Implementation Blueprint

**Status:** Approved creative direction and production plan. Individual systems remain proposals until implemented and playtested.  
**Platform:** Roblox. **Genre:** First-person, single-player, open-world parkour / stealth / action adventure.  
**Team model:** Developer is Game Director and final decision-maker; ChatGPT is Main Creative Director and backup programmer; Claude is primary coding partner; developer is the Roblox Studio playtester.

> This is a production target, not a claim that these features already exist. Code committed to GitHub is not runtime-verified until it has been tested in Roblox Studio.

## 1. Confirmed creative foundations

- **Visual direction: REALISTIC.** Grounded, naturalistic environments, convincing material response, believable architecture, authored animation and coherent sound. Do not call the direction stylised realism. Art direction still controls composition, palette and readability, but the underlying target is realistic.
- **World structure: OPEN.** One interconnected city made of distinct districts, not one uniform map and not disconnected mission levels.
- **Project scope: FOCUSED.** A small, memorable, high-quality experience rather than a huge checklist of shallow systems.

### 1.1 Five-district city canon

The city has a circular/radial layout, concentric ring roads and routes radiating between districts. Preserve the existing map concept and map references. Do not replace it with a rectangular grid.

1. **Central Authority** — central circular hub, Directorate headquarters and government/security infrastructure.
2. **The Heights** — north/northwest; tall glass towers, rooftop gardens, skybridges and elevated walkways.
3. **Old City** — west; dense historic/residential buildings, narrow streets, abandoned structures and hidden passages. The Resistance safehouse is here.
4. **Industrial Quarter** — east; factories, machinery, pipes, metal platforms, freight depots, power stations and old research infrastructure.
5. **Outer Districts** — south and outer ring; residential neighbourhoods, markets, transport exchanges, warehouses and green spaces.

### 1.2 Developer-approved visual blend

- **The Heights + Central Authority:** near-future metropolis influence: modern, advanced, elevated, powerful architecture and central-government presence.
- **Old City:** dystopian/older-city influence: weathered, dense, layered architecture, with hints of industrial infrastructure.
- **Industrial Quarter:** remains its own district and shares selected material/infrastructure language with Old City.
- **Outer Districts:** grounded contemporary residential influence at the bottom/south of the city.

These are three visual influences applied to the existing five districts. They do not replace or merge the five districts.

### 1.3 Creative quality rule

A feature is not finished merely because it functions. It must belong in the world, have a player-facing purpose, fit the art/audio identity, work at traversal speed, be readable in first person, be maintainable, be performance-tested and be honestly labelled implemented/tested/proposed.

## 2. Scope and production philosophy

### Build a vertical slice, not five empty districts

First create one small, exceptionally convincing Old City section: a rooftop route, street below, one accessible interior, one hidden shortcut, story details and a visible connection toward the wider skyline. This is the quality benchmark, not the final map size.

Expand only after the slice has meaningful traversal, navigation, atmosphere and purpose. A small detailed open world is preferable to a huge empty one.

### Focused-release rules

- One central narrative with a beginning, middle and ending.
- A compact main cast with distinct personalities and relationships.
- Five distinct districts in the city plan; not every building or square metre needs to be explorable.
- Selected fully accessible interiors; use partially accessible, restricted-landmark and background-only categories elsewhere.
- Four base-game VOID abilities: BLINK, PULL, TIME SHIFT and AWARENESS. CONTROL remains a possible future update/DLC concept, not a base-game commitment.
- A deliberate number of side activities reinforcing traversal, exploration, relationships or worldbuilding.
- No filler buildings, generic fetch quests or systems added only because other open-world games have them.
- Preserve the established rule that after Mission 2 the whole city becomes accessible.
- Preserve existing story and character canon unless the developer explicitly approves a revision.

### Definition of done

Every major feature needs a design brief, greybox/prototype, implementation plan, working first pass, art/audio integration where relevant, Studio playtest, performance/edge-case checks, documentation and creative review.

## 3. World design and architecture

### 3.1 City-scale planning

Treat the city as a connected network of spaces. Plan district boundaries, ring roads, radial routes, main/secondary/service streets, rooftop networks, vertical links, bridges, tunnels, skybridges, transit, landmarks, sightlines, playable footprints and natural transitions.

Create a top-down radial map with all five districts, landmarks, route connections, mission locations, safehouse, transit and boundaries. Build modular neighbourhood blocks that fit the radial geometry rather than forcing a square grid.

### 3.2 Building-purpose system

Give every important building a short brief:
- What is it and who uses it?
- Why is it located here?
- Where are its public entrance, service access and maintenance routes?
- What belongs on its roof?
- What can be seen through its windows?
- What can the player traverse?
- Does it support a mission, shortcut, story clue or landmark?
- What is its access category?

Access categories:
- **Fully explorable:** designed and tested as a gameplay space.
- **Partially accessible:** selected floors, rooms, roof or service areas.
- **Restricted landmark:** visible and important, but not generally enterable.
- **Background-only:** skyline/streetscape asset without gameplay access.

Do not create full interiors for every skyline building.

### 3.3 Modular architecture kit

Build reusable modules in Blender and assemble them in Studio:
- Wall sections: straight, corner, end cap, inset and damaged variants.
- Facades: window bays, mullions, frames, lintels, sills and panels.
- Doors: public, service, secure, maintenance and emergency.
- Roofs: parapets, roof edges, hatches, skylights, drains and access doors.
- Vertical circulation: stairs, ladders, lift shafts, fire escapes and maintenance platforms.
- Links: balconies, bridges, skybridges, catwalks and covered walkways.
- Structure: columns, beams, brackets, foundations and expansion joints.
- Utilities: HVAC, vents, pipes, cable trays, antennae, tanks and generators.
- Streets: kerbs, pavements, road markings, drains, bollards, signs and streetlights.
- Interiors: floors, ceilings, partitions, trim, doors, windows and service corridors.

Use consistent module dimensions and snap increments. Assemble buildings from proven modules, then add unique hero details where a location needs identity.

### 3.4 Believable construction

Buildings need plausible scale, floor heights, wall/roof thickness, window depth, structural supports, drainage, HVAC, fire exits, maintenance access, roof equipment, service doors, signs and public entrances. Rooftop equipment must have a believable operational purpose and worker access.

### 3.5 Traversal-first architecture

Design each playable block in three layers:
1. Ground route: street movement, entrances, cover, public spaces and exits.
2. Interior route: stairs, corridors, rooms, balconies and vertical transitions.
3. Roof route: gaps, ledges, parapets, HVAC, catwalks, bridges and skyline connections.

Draw route diagrams before detailed modelling. Mark high-speed routes, slower/safer alternatives, shortcuts, skill challenges, recovery areas, momentum build-up areas and stealth overlaps. Decorative meshes must not create invisible collision traps. Test collision and clearance at sprint speed and first-person camera height.

## 4. District design requirements

### 4.1 Central Authority

**Role:** Central hub, Directorate headquarters and visible expression of centralised power.

**Architecture:** Monumental, precise, highly maintained, advanced glass, pale stone, metal, formal geometry, civic spaces and disciplined repetition. Powerful and intimidating, not generic neon cyberpunk.

**Environment:** Security checkpoints, controlled public routes, surveillance, official transit, civic displays, restricted access and immaculate plazas.

**Gameplay:** Perimeter traversal, restricted approaches, selected public/restricted spaces and major story destination. Main Directorate HQ is entered only in the prologue and final mission.

**Story:** Official messaging, institutional history, surveillance and the gap between public order and hidden practices.

**Audio:** Public announcements, distant transit, controlled crowd ambience, security devices and large reverberant interiors.

### 4.2 The Heights

**Role:** North/northwest towers, corporate spaces, rooftop gardens, skybridges and elevated walkways.

**Architecture:** High-rise glass and metal, advanced but believable facades, clean concrete, planted terraces and sophisticated infrastructure.

**Gameplay:** Strong vertical parkour district: long rooftop chains, skybridges, maintenance routes, lift structures, tall drops and controlled infiltration.

**Story:** Wealth, private access, corporate influence, technology and privilege.

**Audio:** Wind at height, distant traffic, HVAC, transit hum and glass/metal resonance.

### 4.3 Old City

**Role:** West district of dense historic/residential buildings, narrow streets, abandoned structures, hidden passages and Resistance safehouse.

**Architecture:** Weathered masonry, older concrete, patched walls, faded paint, shutters, balconies, narrow facades, external stairs, cables and layered repairs. Add industrial hints through old service pipes, ducts, utility structures and repurposed machinery. It should feel accumulated over time, not like one abandoned ruin.

**Gameplay:** Dense multi-level routes, short rooftop gaps, ledges, balconies, internal staircases, hidden passages and street-to-roof connections.

**Story:** People adapting to neglect, local history, abandoned belongings, resistance markings and traces of former uses.

**Audio:** Close voices, pipes, old ventilation, distant trams, loose signs and alley wind.

### 4.4 Industrial Quarter

**Role:** East district of factories, machinery, pipes, metal platforms, freight depots, power stations and old research infrastructure.

**Architecture:** Steel frames, concrete, large spans, loading bays, tanks, ducts, pipes, catwalks and robust utility buildings. Every machine should have a plausible purpose.

**Gameplay:** Catwalks, large vertical interiors, moving machinery, wide gaps and opportunities for PULL/TIME SHIFT.

**Story:** Labour, logistics, power, research and the city's dependence on industrial systems.

**Audio:** Machinery beds, ventilation, electrical hum, metal resonance and freight activity.

### 4.5 Outer Districts

**Role:** South/outer ring residential neighbourhoods, markets, transport exchanges, warehouses and green spaces.

**Architecture:** Recognisable contemporary residential forms: apartment blocks, modest commercial buildings, local shops, practical infrastructure and mixed building ages. Grounded and lived in, not uniformly poor.

**Gameplay:** Street-to-roof routes, lower building heights, balconies, awnings, service alleys, parks, markets and selected accessible interiors. Prologue escape ends here; Mission 1 begins here.

**Story:** Everyday life, civilians, neighbourhood relationships and the effects of Directorate policy on ordinary people.

**Audio:** Local traffic, markets, public transport, voices, domestic sounds, birds and neighbourhood ambience.

### 4.6 District transitions

Use changes in building height, facade language, road width, transit, maintenance, signs, lighting and soundscape. Districts should not end at invisible walls. Players should recognise an area through skyline, street shape, materials and ambience before seeing a district label.

## 5. Realistic art direction and rendering

### 5.1 Target and limitations

Aim for realistic, naturalistic presentation within Roblox's actual capabilities. Roblox is not a custom offline renderer; do not assume a custom shader pipeline. Use mesh quality, PBR materials, Lighting, Atmosphere, local lights, post effects, composition and disciplined reuse.

### 5.2 Lighting workflow

1. Create a neutral lighting test place with concrete, glass, metal, painted surfaces, foliage, street and interior.
2. Set LightingStyle to Realistic and enable global shadows.
3. Establish baseline time of day and sun direction.
4. Tune exposure and ambient values so highlights and shadows retain detail.
5. Use Atmosphere for subtle aerial perspective.
6. Add PointLights/SpotLights only where fixtures justify them.
7. Use ColorCorrectionEffect for final balance, not to disguise poor lighting.
8. Use Bloom sparingly for strong emissive highlights.
9. Reserve DepthOfField for cinematics/menu shots, not constant gameplay.
10. Test multiple graphics levels and devices; Roblox may scale lighting features.
11. Capture fixed comparison screenshots at consistent camera positions.

Create daytime, overcast, evening and interior lighting references. Keep shared city sun direction coherent; use local lighting and authored time-of-day choices to differentiate spaces.

### 5.3 Shared material library

Build reusable materials: clean/weathered/painted concrete, asphalt, pavement/stone, brick, plaster, glass variants, brushed/painted/rusted metal, ceramic/tile, rubber, wood, fabric, foliage and emissive signage.

Use PBR maps where appropriate: albedo/colour, normal, roughness and metalness. Apply through Roblox-supported SurfaceAppearance or MaterialVariant workflows. Check current Creator Hub requirements before export.

Concrete must not look like plastic; brushed metal must not look like chrome; glass should have controlled tint/reflection. Keep texture scale believable.

### 5.4 Wear by cause

- Rain streaks below ledges and frames.
- Dirt near ground level.
- Hand wear near doors and rails.
- Rust around water exposure and neglected joints.
- Faded paint on sun-exposed surfaces.
- Repairs where maintenance occurred.
- Foot traffic wear on stairs and thresholds.
- Industrial residue near machinery.
- Clean surfaces in maintained government/corporate spaces.

Avoid applying identical grunge decals everywhere.

### 5.5 Geometry standards

Use bevels on important edges, believable thickness, clean UVs, consistent texel density, clean normals, reusable trim sheets and modular pieces. Separate render geometry from collision geometry where needed. Create hero assets for landmarks and foreground spaces; use simplified silhouettes for distant buildings.

### 5.6 Glass and atmosphere

Use frames, mullions, thickness and controlled tint. Avoid huge overlapping transparent planes. Use interior lighting/silhouettes to imply occupied windows. Use rain, wet ground, puddles, steam, dust and wind only where location and weather justify them. ParticleEmitter, Beam, Trail and Attachment effects need rate, lifetime and distance budgets.

## 6. Character design and presentation

The protagonist needs a clear silhouette and practical runner clothing. Develop clothing, footwear, gloves, utility equipment, VOID technology, colour/wear language, first-person sleeves/hands, rig and scale standards.

Main cast canon:
- Protagonist: player-named former Directorate Research Division researcher; helped create Project VOID; memory wiped and retrained by Resistance.
- Commander Vale: former friend/colleague; Directorate Enforcement; believes control is necessary.
- Mara: Resistance leader and former Directorate communications specialist; made or approved the memory-wipe decision.
- Dr. Elias Voss: former Project VOID researcher with hidden knowledge.
- Juno: Resistance courier, skilled runner, impulsive and playful.

For each character create front/side/back concept sheets, silhouette, clothing/material breakdown, face/hair references, palette, personality, motivations, flaws, relationships, dialogue patterns, animation list and voice notes.

Confirmed ElevenLabs voices must not be silently changed:
- Vale — Callum.
- Mara — Sarah.
- Voss — Bill.
- Juno — Jessica.
- Male protagonist — Will.
- Female protagonist — Bella.

NPC archetypes should be limited and reusable: residents, shopkeepers, commuters, workers, couriers, officials and security personnel.

## 7. Authored animation production

The previous procedural first-person viewmodel, procedural character posing, camera bob/roll and prototype feedback experiment were removed. Do not reintroduce these as shortcuts.

### Workflow
1. Finalise rig and first-person hand/arm model.
2. Create animation list and transition chart.
3. Block animations in a dedicated animation tool.
4. Refine timing, weight, contact and silhouette.
5. Import into Roblox and organise stable asset names.
6. Build a state-driven controller that plays authored clips.
7. Test transitions, interruption, respawn, camera clipping and avatar rigs.
8. Review in first-person at normal and high speed.

### Player library
Idle/walk/run/sprint; jump takeoff/air/landing; slide entry/loop/exit; vault/mantle; ledge grab/hang/shimmy/climb/drop; wall-run/jump; zipline attach/ride/detach; springboard; VOID ability casts; important interactions; story gestures.

Prioritise frequent, visible actions. Check foot/hand contact, weight transfer, acceleration, foot sliding, pose snapping, camera clipping, intersections and readability at FREEFALL speed.

## 8. Audio and music

No prototype placeholder audio is final. Build an original or properly licensed library and record source/license details.

### Foley
Footsteps by concrete, metal, glass, gravel, tile and wood; sprinting/stopping; jump/landing; slide/vault; wall-run/jump; ledge grab/shimmy/climb; zipline/springboard; cloth/equipment; doors/switches/pickups/terminals. Use small variations to avoid repetitive loops.

### District soundscapes
- Heights: wind, distant traffic, HVAC, skytrain, glass/metal resonance.
- Central Authority: announcements, secure transit, controlled crowds, large interiors.
- Old City: voices, old pipes, ventilation, trams, loose signs and lived-in interiors.
- Industrial Quarter: machinery, ventilation, metal resonance, electrical hum and freight.
- Outer Districts: residential life, shops, markets, buses, birds and domestic sounds.

Each location needs a sound brief: continuous bed, intermittent events, points of interest, indoor/outdoor reverb, distance falloff, occlusion, gameplay cues and mix priority.

Use distance attenuation, directional sound, occlusion, reverb zones, district crossfades, priority rules and separate volume sliders. Use current Roblox audio APIs and documentation.

### VOID audio
BLINK: spatial displacement and arrival. PULL: acquisition, attraction and release. TIME SHIFT: temporal change and altered environmental layer. AWARENESS: restrained scan and information cues.

### Music
Plan original/licensed menu, exploration, traversal, stealth, character, VOID and mission themes. A small memorable soundtrack is better than many generic tracks. Adaptive layers only when useful.

## 9. Narrative and worldbuilding

Create a world bible covering city history, district development, political/social structure, Directorate, Resistance, independent citizens, technology, economy, transport, Project VOID rules and consequences, district histories and cultural identity.

Preserve the Directorate belief: **“Freedom creates disorder. Order creates peace.”** The Directorate is not a simplistic villain group: some members believe they protect people, while the organisation accepts oppression, secrecy and experimentation.

Preserve established story:
- Prologue: attempt to steal Project VOID technology at Central Authority HQ; failure and escape toward Outer Residential Districts.
- Mission 1, Ghost: hide in Outer Districts, evade search, find hideout/cache; system breaks, leaving one selected ability.
- Mission 2, Shelter: travel to Old City and find abandoned house safehouse. After this mission, whole city becomes accessible.
- Later missions investigate Directorate, Vale, Resistance divisions, VOID and protagonist's past.
- Final mission returns to main Central Authority HQ.

Use concise cutscenes, conversations/radio, environmental storytelling, optional documents, terminals, archive and NPC reactions. Do not force players to read everything. Essential story must remain understandable without optional collectibles.

For dialogue, establish character goals, distinct speech patterns, subtext and relationship changes. Keep radio dialogue concise during traversal.

## 10. Missions and level design

A mission may include briefing, approach, route choice, exploration/infiltration, objective discovery, complication, escape/resolution and debrief. Vary pacing; not every mission needs every stage.

Parkour routes need multiple paths, vertical/horizontal progression, momentum build-up, shortcuts, skill expression, recovery, landmarks, readable traversal affordances, stealth alternatives and risk/reward. Greybox first and test movement before art dressing.

Mission variety: story, escape, infiltration, exploration, timed traversal, character side missions, hidden locations and information gathering. Activities must reinforce movement, district identity, relationships, story/factions or discovery. Avoid meaningless map icons.

## 11. NPC behaviour and AI

Civilian routines: idle, walk between nearby points, talk, sit/use simple objects, enter/exit, react to disturbance and return to routine. Use authored paths/interaction points rather than full-city simulation for every NPC.

Security state machine: patrol, notice cue, investigate, search, confirm/lose sight, communicate/raise alert, return to patrol or transition. Perception may use line of sight, distance, visibility, noise and player actions. Detection must be fair and readable; guards must not be omniscient.

Simulate nearby NPCs at full detail; simplify distant behaviour; reduce routines outside relevant streaming areas; reuse rigs/animations; avoid expensive per-frame scans. Profile the busiest street/market.

## 12. VOID and visual effects

Project VOID is scientific technology, not supernatural. Effects must feel like one coherent research system.

- BLINK: destination readability, brief displacement, restrained distortion, arrival.
- PULL: target acquisition, force direction, movement response, release.
- TIME SHIFT: clear temporal state change; environmental motion/audio respond consistently.
- AWARENESS: restrained scan, target/route information, clear distinction from normal vision.

Build reusable effect families: spatial displacement, attraction, temporal distortion, information scan, electrical feedback, debris/dust, surface interaction and cooldown/failure. Avoid random neon particles. Each effect needs shape, timing, colour, sound and gameplay meaning.

World effects include sparks, dust, steam, smoke, rain, electrical faults and small debris. Localise and budget them.

## 13. UI and UX

Build one design system for main menu, continue/new game, settings, credits, loading, pause, HUD, ability indicators, interaction prompts, objective updates, city map, safehouse board, mission briefing/results, archive and checkpoint feedback.

Rules: minimal HUD, protect screen centre, clear typography, consistent icons/spacing, subtle transitions, restrained accents, no default Roblox-frame appearance. Support keyboard/mouse and any approved controller/mobile targets, aspect ratios, safe areas, sensitivity, subtitles, text size, colour/contrast, audio sliders and camera comfort.

The map preserves the radial layout and five districts. Show landmarks and discovered locations; avoid premature icon clutter. Boundaries should be clear without implying hard gameplay walls.

## 14. Cinematics

Create authored sequences for prologue, important introductions, mission transitions, reveals, selected conversations, endings and finale. Each needs a shot list, camera framing, character blocking, lighting, environment activity, animation/facial requirements, dialogue, sound, duration and skip behaviour.

Avoid static avatars standing still. Use authored poses, gestures, eye lines, cuts and environmental activity. Keep sequences concise and return to movement.

## 15. Game feel and interactions

Create reusable interaction patterns for doors/access panels, buttons/switches, terminals, pickups/documents, mission objects, safehouse stations, transport and ability recovery/modification.

Each interaction needs range/line-of-sight, prompt, input, success/failure feedback, animation/sound, server validation where state matters and save/progression behaviour where persistent.

Movement priorities: predictable collision, responsive input, smooth transitions, consistent momentum rules, reliable ledges/ziplines/vault clearance, recovery, first-person comfort, stable camera and clear unavailable-action feedback.

Do not add camera bob/shake or procedural posing as a shortcut. FLOW remains a minor movement-quality/scoring system; it must not punish stealth or gate story progression.

## 16. Technical architecture and implementation concepts

This is implementation guidance, not code to paste. Claude is primary coder; ChatGPT can review/debug and act as backup programmer.

### 16.1 Roblox organisation

Use clear ownership:
- ReplicatedStorage: shared configuration, remotes, shared modules and client-visible assets.
- ServerScriptService: authoritative gameplay services, persistence, NPC/mission state.
- ServerStorage: server-only assets/templates.
- StarterPlayerScripts: client movement, camera, HUD and local presentation.
- StarterGui: UI.
- Workspace: streamed world content and active instances.
- SoundService: audio groups and global audio configuration.

Avoid one giant LocalScript controlling movement, UI, abilities, missions, audio and AI.

### 16.2 Suggested module/service boundaries

Introduce only when needed:
- MovementController — input and movement state.
- TraversalService — shared traversal queries/validation.
- AbilityController — local ability input/presentation.
- AbilityService — authoritative ability effects/cooldowns.
- InteractionController and InteractionService.
- MissionService — mission/objective state.
- DistrictService — district metadata, ambience and map data.
- NPCService — spawning/activation/simulation budgets.
- GuardAI — perception/state transitions.
- AudioController — ambience, transitions and mixing.
- UIController — HUD/menus.
- SaveService — persistence and validation.
- CheckpointService — safe respawn.
- SettingsService — preferences.
- Development-only debug/profiling tools.

Do not create all modules immediately. Add boundaries as systems are built; keep the current prototype stable.

### 16.3 Client/server responsibility

Client: input, camera, responsive local animation/effects, HUD/prompts and non-authoritative prediction where needed.

Server: persistent progression, mission completion/rewards, important ability validation/cooldowns, shared world interactions, gameplay-affecting NPC decisions and save data.

Validate, bound and rate-limit remote requests even in a single-player experience.

### 16.4 District data and tags

Store district ID/name, bounds/region markers, theme/material references, ambience profile, lighting profile, landmarks, transit connections, activity locations, streaming grouping and transition points as structured data.

Use CollectionService tags and attributes for reusable categories such as interactables, movers, ziplines, vents, sound zones and mission objects. Document tag names and ownership.

### 16.5 Open-world streaming

Evaluate Workspace.StreamingEnabled early. Divide the city into logical neighbourhood chunks. Use sensible model streaming settings. Keep critical areas persistent only when necessary. Test sprint-speed district crossings; ensure traversal collision loads before the player reaches it. Avoid one enormous city model. Use simplified distant skyline assets. Ensure scripts tolerate streamed objects unloading/reloading.

### 16.6 Saves

When progression is ready, save mission progress, discovered locations, ability unlocks, safehouse changes, settings and relevant relationships. Use versioned schemas, validate on load, handle missing/corrupt/old data, retry failures, avoid saving every frame and test multiple profiles/failure cases.

### 16.7 IDE and Rojo workflow

Recommended direction: keep GitHub as source of truth for code. Evaluate Rojo for syncing local files with Studio while initially keeping art/level assembly in Studio (partially managed workflow).

1. Back up the current place.
2. Install VS Code or another editor.
3. Install a pinned Rojo version and Studio plugin.
4. Create a separate test project.
5. Sync one harmless test ModuleScript.
6. Verify ownership and sync behaviour.
7. Migrate one existing script only after success.
8. Keep art/models in Studio or exported packages initially.
9. Pin versions and document setup.
10. Preserve a known-good installer workflow until migration is stable.

Claude should make small reviewable commits and keep installer-embedded scripts synchronised until that workflow is intentionally retired.

### 16.8 Debugging

Create development-only visualisers for movement state/speed, traversal detection, district/streaming boundaries, NPC state, mission objectives, ability cooldown/energy and performance. Disable them in production. Test each system alone and then in combination.

## 17. Performance, devices and accessibility

Set measurable budgets before expanding: target frame rate by device class, memory, draw calls/instance density, active NPCs, particles, dynamic lights, streaming and audio. Measure on actual devices; do not invent universal limits.

Optimisation methods:
- Reuse MeshIds and textures for instancing.
- Reuse materials and trim sheets.
- Avoid importing a whole city as one enormous model.
- Preserve logical streaming/editing groups.
- Use RenderFidelity Automatic/Performance where appropriate.
- Evaluate supported SLIM/LOD options.
- Simplify collision geometry.
- Disable CanCollide/CanTouch/CanQuery when not needed.
- Reduce unnecessary shadows on small props.
- Limit overlapping transparency, particles and unique high-resolution textures.
- Profile with Studio MicroProfiler and rendering statistics.
- Test from high-speed traversal viewpoints.
- Test low/medium/high graphics and representative PC/mobile devices.

Accessibility: sensitivity, remappable controls where supported, controller support if included, subtitles, text size, colour/contrast-safe indicators, audio sliders, camera comfort, clear tutorials and UI safe areas.

## 18. Asset pipeline and quality control

For each asset:
1. Gather real-world references.
2. Write an asset brief.
3. Block it in Studio and verify scale/gameplay purpose.
4. Model in Blender if custom geometry is justified.
5. UV unwrap and create/reuse materials.
6. Export with consistent naming/scale.
7. Import and configure collision, render fidelity and tags.
8. Test under actual district lighting.
9. Check first-person visibility and traversal collision.
10. Profile performance.
11. Record source/license.
12. Add to reusable library.
13. Test in the district at traversal speed.

Suggested naming examples:
- FF_ENV_OldCity_Building_Wall_A
- FF_ENV_Heights_Window_Module_B
- FF_PROP_Industrial_Vent_Large_A
- FF_MAT_Concrete_Weathered_01
- FF_VFX_VOID_Blink_Arrival
- FF_SFX_OldCity_Ambience_Loop_01

Review gates:
- Greybox: route is fun, readable and physically valid.
- Art: scale, silhouette, materials and lighting meet district standards.
- Gameplay: collision/interactions/traversal work.
- Audio: ambience and effects support the space.
- Performance: representative hardware tested.
- Narrative: environment and mission have a clear purpose.
- Release: accessibility, saves, onboarding and bug triage complete.

## 19. Inspiration and reference analysis

Use inspirations as study material, not templates to copy.

- **Mirror's Edge / Catalyst:** route readability, vertical city movement, momentum, rooftop composition.
- **Dishonored:** multiple approaches, vertical infiltration, environmental storytelling, guard readability and consequences.
- **Deus Ex:** dense city spaces, interiors, mission hubs and alternate routes.
- **Watch Dogs:** contemporary/near-future infrastructure, street detail, transport and city ambience.
- **Half-Life 2:** believable industrial/residential spaces and environmental storytelling.
- **Control:** monumental institutional interiors and unusual technology presentation.

For each reference, record what makes it believable, scale, materials, lighting, composition, movement support, what FREEFALL can reinterpret and what must not be copied. Build reference boards per district and discipline.

## 20. Staged production roadmap

### Phase 0 — Foundation and stability
Verify Prototype 0.6 cleanup in Studio, back up place, confirm movement baseline, synchronise installer/source, organise asset folders and establish repeatable test route.

**Exit:** current movement prototype is stable and reproducible.

### Phase 1 — Creative and technical bible
Finalise five-district identity/map references, district boards, realistic art bible, material/lighting test scene, asset naming, evaluate Rojo in separate test project and establish target device plan.

**Exit:** art/technical standards can be followed consistently.

### Phase 2 — Old City vertical slice
Greybox compact block; validate ground/interior/roof routes; build hero building and modular facade kit; create materials/interior/story props; test ambience, streaming and performance.

**Exit:** one block is a quality benchmark in motion, not just a screenshot.

### Phase 3 — Core world systems
District metadata/boundaries, streaming chunks, reusable interactions, map/landmark navigation, safehouse/checkpoints, audio zones and progression architecture when needed.

### Phase 4 — District production
Expand using five-district plan and radial layout. Build connected blocks, not entire districts at once. Preserve visual identities and transitions.

### Phase 5 — Character and animation
Protagonist presentation, first-person hands, authored traversal animations, main cast, NPC archetypes, voice integration.

### Phase 6 — Narrative and missions
Prologue/opening missions, safehouse, mission framework, dialogue, environmental storytelling, side activities and faction/ending consequences.

### Phase 7 — Audio, VFX and UI
Foley, district soundscapes, VOID audio/VFX, music, HUD/map/menus, accessibility and cinematics.

### Phase 8 — Final gameplay, optimisation and release
Movement/ability polish, stealth/NPC behaviour, mission pacing, saves, platform compatibility, performance, security review, accessibility, playtests and bug triage.

## 21. Immediate next actions

1. Verify Prototype 0.6 setup/movement in a backup Studio place.
2. Review existing radial city map references and confirm five district positions.
3. Create a reference board for each district.
4. Build a neutral realistic lighting/material test scene.
5. Establish the first shared PBR material library.
6. Greybox one Old City block with ground/interior/roof routes.
7. Validate traversal before dressing.
8. Create one finished Old City building exterior and small interior.
9. Review at sprint speed and across graphics levels.
10. Only then use it as the standard for further blocks.

### First playable art benchmark

One connected rooftop route, one street route, one accessible interior, one hidden shortcut, one landmark, one visible connection toward another district, believable facade modules/rooftop equipment, shared materials, realistic lighting, subtle atmosphere, story props, district ambience test, collision review and performance review.

## 22. Final quality standard

FREEFALL should feel like a coherent place, not a pile of individually impressive assets. Buildings have purpose and believable maintenance access. Districts have history, architecture, sound and social identity. Rooftops support momentum and route choice. Characters have memorable silhouettes and authored performances. Animations have weight. Sounds belong to their material and space. Missions have purpose and pacing. Abilities have clear feedback. UI belongs to the world. The open city is interconnected without being empty. Effects do not obscure gameplay. Systems are not called finished until tested.

**The goal is not to imitate a large studio's asset count. It is to apply professional discipline to every part of a focused Roblox experience.**
