# FREEFALL — Visual Quality & Art Direction Guide

**Purpose:** Define a realistic / naturalistic visual target achievable inside Roblox Studio, and establish the production pipeline before we build more of the city.

**Creative target:** A premium, cinematic first-person parkour game. The world should feel physically believable at a glance, but remain deliberately art-directed. FREEFALL's visual identity should combine the clean, graphic readability of a high-speed rooftop city with the stranger, more oppressive visual language of the VOID.

This is a quality target, not a promise that Roblox can reproduce every feature of a high-end standalone engine. The goal is to make the strongest possible Roblox experience through composition, materials, lighting, modelling, effects, sound and performance discipline.

---

## 1. The visual direction

### Realistic / naturalistic presentation

The developer has confirmed realistic visuals as the target. Use believable building scale, physically plausible materials, natural lighting, convincing wear, grounded shadows and environmental depth. Art direction still controls composition, readability and palette, but do not turn the overall presentation into stylised realism.

- **Realistic foundation:** plausible architecture, material response, light behaviour, scale, wear and atmospheric depth.
- **Controlled art direction:** strong composition, readable traversal, consistent district identities and restrained accents.
- **Avoid:** default-looking block assemblies, random neon, exaggerated colour grading, excessive bloom, noisy textures and props placed only to fill space.

### FREEFALL visual identity

- **The Heights:** realistic near-future high-rise glass/metal architecture, rooftop gardens, skybridges and elevated infrastructure.
- **Central Authority:** monumental, precise and highly maintained government architecture.
- **Old City:** weathered historic/residential buildings, dense streets, repairs, cables, pipes and industrial hints.
- **Industrial Quarter:** factories, steel, concrete, freight, machinery and research infrastructure.
- **Outer Districts:** grounded contemporary residential streets, apartments, shops, markets and green spaces.
- **VOID effects:** distinct scientific technology with controlled spatial/temporal distortion and consistent visual language.

Create a one-page style sheet for each district with material examples, reference screenshots, architectural rules, lighting examples and traversal silhouettes before producing a large asset library. For the complete five-district plan, see docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md.

## 2. Lighting — the biggest visual multiplier

1. Start with Roblox's current LightingStyle = Realistic path and test it on the target devices. It is the strongest naturalistic lighting option Roblox documents.
2. Enable global shadows and tune shadow softness to suit the mood. Do not assume the softest shadows are always best.
3. Use one deliberate sun direction and a chosen time of day for each district or mission. Keep the direction consistent so shadows help the player read space.
4. Use Atmosphere for aerial perspective: distant buildings should lose contrast and blend gently into the horizon. Keep haze subtle enough that rooftop routes remain readable.
5. Tune exposure and ambient colours so shadowed areas retain detail without looking flat. Avoid crushing dark areas into black.
6. Use post-processing sparingly:
   - ColorCorrectionEffect for a restrained palette and contrast pass.
   - BloomEffect only for bright emissive sources and selected highlights.
   - SunRaysEffect only when the sun direction and scene composition justify it.
   - DepthOfFieldEffect mainly for controlled menu or cinematic shots, not constant gameplay blur.
   - BlurEffect for brief ability/UI transitions, not as a permanent quality filter.
7. Use local PointLights / SpotLights for authored practical sources: ceiling fixtures, signs, warning lamps and windows. Give each light a reason to exist.
8. Build lighting around the scene. A beautiful lighting setup cannot rescue weak geometry or empty composition.

**Important:** Roblox's current lighting controls include LightingStyle and PrioritizeLightingQuality; old tutorials that only tell you to set Technology = Future may be out of date. Technology is deprecated in current documentation. Test visual quality and view distance on low, medium and high graphics settings.

## 3. Materials and surface realism

Use a small, reusable material library rather than a different material on every object.

- Use Roblox built-in materials for broad surfaces where they already look convincing.
- Use SurfaceAppearance or MaterialVariant on suitable MeshParts for physically based rendering (PBR).
- Build PBR materials around four maps where appropriate: colour/albedo, normal, roughness and metalness.
- Roughness variation is essential. Concrete should not reflect like polished plastic; brushed metal should not look like chrome; glass should be controlled rather than mirror-like.
- Add subtle variation: dirt near ground level, rain streaks below ledges, edge wear on frequently used objects, faded paint and water staining.
- Keep texture scale consistent with real-world object scale. Oversized texture patterns make a scene feel miniature.
- Avoid putting a unique high-resolution texture on every asset. Reuse tiling materials and trim sheets.

**FREEFALL material set to build first:** clean concrete, weathered concrete, painted concrete, asphalt, ceramic/tile, brushed steel, painted metal, rusted metal, glass, rubber, fabric, plaster, brick/stone and emissive signage.

## 4. Modelling and geometry

- Use Blender or another dedicated modelling tool for hero assets, architectural modules, props and detailed silhouettes; use Studio Parts for blockouts and simple structural geometry.
- Use bevels/chamfers on hard edges that catch light. Perfectly sharp edges everywhere make objects look artificial.
- Model believable thickness: window frames, roof parapets, doors, railings, stairs, vents and wall panels should not be paper-thin.
- Use weighted normals / clean smoothing where appropriate and check for shading artifacts after import.
- Build modular kits: wall sections, corners, windows, doors, roof trims, ledges, stair modules, balcony modules and utility modules. Modules should snap together cleanly.
- Create a few high-quality hero assets per location rather than hundreds of generic props.
- Use decals and mesh details to break repetition, but avoid noisy grunge overlays on every surface.
- Keep traversal geometry deliberate. Decorative detail must never create invisible collision traps or obscure a valid route.

## 5. Architecture and environmental storytelling

A believable city is more than a skyline made of towers.

- Give each building a purpose, footprint, height, entrance, service access and believable rooftop infrastructure.
- Add roof drainage, HVAC units, access ladders, antennae, maintenance walkways, vents, cables, skylights, safety rails and service doors where they make sense.
- Use windows to suggest real interiors: varied lighting, curtains/blinds, furniture silhouettes and occasional movement.
- Design street-level views and interiors, not only rooftops. Players should be able to infer how the city works.
- Add small story clues: patched walls, abandoned equipment, propaganda, warning notices, resistance markings, delivery crates and signs of daily life.
- Use a controlled density gradient: detailed playable foreground, readable midground buildings, simplified distant skyline.
- Compose every route as a sequence of strong views and landmarks. Give the player something memorable to look toward.

## 6. Glass, reflections and emissive elements

- Treat glass as a material with thickness, frames, tint and reflections; avoid huge flat transparent planes everywhere.
- Use reflective surfaces selectively. Excessive transparency and layered glass can become expensive and visually confusing.
- Use emissive materials for signs, screens, route markers and selected windows. Emissive colour should support the palette, not replace lighting.
- Add actual light sources only where the light needs to illuminate nearby geometry. A glowing sign does not need to cast a powerful light across the whole district.
- Keep the route-accent colour consistent so players can identify traversal affordances quickly.

## 7. Weather, particles and atmosphere

Use effects as environmental storytelling, not decoration spam.

- Rooftop wind: subtle dust, loose paper or small vegetation movement in protected areas.
- Rain: use carefully controlled particles, wet material response and puddles in selected locations; do not blanket every scene with dense particles.
- Steam: use short-lived, localised plumes from vents with restrained opacity.
- Dust and debris: reserve for disturbed spaces, abandoned interiors and VOID events.
- Clouds and sky: choose a sky that supports the time of day and skyline composition.
- Use ParticleEmitter, Beam, Trail and Attachment effects selectively, with distance and rate limits.
- For the VOID, establish a small effect vocabulary: displacement, fracture, pull, time distortion and awareness. Reuse the same visual rules so abilities feel like one technology.

## 8. Animation, characters and first-person presentation

The procedural arm viewmodel and procedural movement posing added for the prototype have been removed. Do not reintroduce them as a shortcut.

When this discipline is revisited, use a dedicated animation workflow:
- Start from a proper character rig and a consistent first-person body/hand model.
- Use authored, reviewed animation clips for locomotion and traversal transitions rather than ad-hoc Motor6D offsets.
- Create a movement animation list: idle, walk, sprint, jump start, airborne, landing, slide, vault, mantle, ledge hang, shimmy, climb, wall-run, wall-jump, zipline and ability casts.
- Use clear transition rules, animation priorities, blending and interruption handling.
- Make hands interact with the environment only when the interaction is visually important and technically reliable.
- Test first-person camera clipping, body visibility, different avatar rigs and respawns.
- Commission or collaborate with an animator for this system. Do not treat animation as a quick code-only polish task.

## 9. Audio direction

The prototype placeholder sound cues added by the code pass have been removed. This document does not author or install replacement audio.

For a later audio production pass:
- Record or source original / properly licensed Foley for footsteps, landings, cloth, surfaces, vaults, slides and ziplines.
- Build layered environmental beds: wind, distant traffic, ventilation, electrical hum and interior room tone.
- Give VOID abilities their own coherent sound identity with space, transient shape and controlled low-frequency energy.
- Use distance, occlusion, reverb zones and mixing priorities so important cues remain clear.
- Avoid using the same generic sound for unrelated actions.

## 10. UI and typography

- Use a small typography system: display, heading, body, label and numeric styles.
- Use consistent spacing, alignment, icon weight and motion timing.
- Keep the gameplay HUD minimal; do not cover the centre of the screen.
- Use subtle panels, fine rules and controlled accent colour rather than default Roblox frames.
- Design menus, mission screens, map, ability selection, prompts and loading screens as one family.
- Support readable text sizes, colour contrast, controller navigation and mobile safe areas.

## 11. Camera and presentation

- Keep the first-person camera stable and comfortable. Do not add camera shake, bob or sway just to make movement feel active.
- Communicate speed through world motion, FOV changes only where justified, animation authored by an animator, sound and environmental cues.
- Use authored camera work for menus and cutscenes; gameplay camera control must remain responsive.
- Avoid constant depth-of-field, heavy motion blur or extreme FOV distortion.
- Create a repeatable screenshot/capture route for visual reviews: same position, camera angle, graphics quality and time of day.

## 12. Performance is part of visual quality

The best-looking scene is not successful if it stutters or streams in late.

- Use Workspace.StreamingEnabled for a large world and configure streaming behaviour deliberately.
- Build modular assets with sensible mesh complexity and use automatic mesh render fidelity where appropriate.
- Use distant building silhouettes and simplified set dressing instead of full-detail assets across the entire skyline.
- Reuse meshes and materials; avoid thousands of unique Parts where a combined mesh or sensible model structure is better.
- Limit overlapping transparent surfaces, excessive dynamic lights, high-rate particles and unnecessary real-time effects.
- Use collision proxies where detailed render meshes do not need detailed collision.
- Keep decorative objects non-collidable unless the player needs to stand on or interact with them.
- Profile on a lower-end device as well as a powerful PC. Set a frame-rate and memory budget before the city expands.
- Test streaming transitions at sprint speed; parkour makes late-loading geometry especially noticeable.
- Keep a graphics scalability plan: essential readability at low settings, full lighting/material richness at high settings.

## 13. Asset pipeline and quality control

1. Collect reference images for a specific asset or location.
2. Write a short asset brief: purpose, dimensions, material, palette, silhouette, collision and target detail.
3. Block it out in Studio and test gameplay scale.
4. Model and UV it in Blender (or equivalent) if a custom mesh is justified.
5. Create/reuse PBR materials and import with consistent naming.
6. Test the asset under the actual district lighting, not only in a modelling viewport.
7. Check collision, first-person visibility, traversal readability and performance.
8. Add it to a reusable kit only after it passes review.

Every major environment pass should be reviewed in Studio with:
- A wide establishing screenshot.
- A mid-distance traversal screenshot.
- A close material/prop screenshot.
- A low-graphics screenshot.
- A short sprint-through test for streaming and readability.

## 14. Production order — build one excellent block first

Do not try to make the entire city beautiful at once. Build one small vertical slice and raise its quality until it becomes the standard.

| Priority | Work package | Exit condition |
|---|---|---|
| 1 | Visual style sheet and reference board | Palette, materials, architecture and lighting rules approved |
| 2 | Lighting test scene | One rooftop, one interior and one street scene look coherent |
| 3 | PBR material library | Core FREEFALL materials look correct under multiple lighting angles |
| 4 | Modular architecture kit | One complete building can be assembled without visible seams |
| 5 | Hero props and rooftop dressing | Rooftop feels functional, inhabited and traversal-ready |
| 6 | Skyline and atmospheric depth | Foreground, midground and distant city read as one place |
| 7 | Weather and restrained VFX | Effects add mood without obscuring navigation or harming performance |
| 8 | UI visual system | HUD and menus match the world and remain readable |
| 9 | Character/animation/audio production | Specialist-authored assets are integrated and reviewed |
| 10 | Optimisation and final art pass | Target devices maintain stable performance and consistent quality |

**First visual vertical slice:** one Old City rooftop block with a playable route, one believable building exterior, one small interior, a visible street below, a distant skyline, authored lighting, a material set and a handful of story props. Do not expand the district until this block is a convincing quality benchmark.

## 15. What “highest quality possible” means for FREEFALL

Our quality bar is not “maximum effects enabled”. It is:
- Every surface has a believable material response.
- Every building has coherent scale and purpose.
- Every scene has intentional composition and lighting.
- Every traversal route is immediately readable.
- Every district has a distinct but related identity.
- Effects and audio reinforce the same world.
- Performance remains stable at parkour speed.
- The game looks coherent in motion, not just in a still screenshot.

A small, polished, carefully art-directed district will look more premium than a huge city made from repetitive assets. We will use that principle throughout production.

---

## Expanded production blueprint

The complete AAA quality vision, discipline-by-discipline implementation concepts, production phases, tools, websites and asset sources are documented in:
- docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md
- docs/world/CITY_AND_DISTRICT_DESIGN_BIBLE.md
- docs/production/TOOLS_ASSETS_AND_REFERENCE_LIBRARY.md

## Official Roblox Creator documentation

- [Lighting and effects](https://create.roblox.com/docs/environment)
- [Global lighting and LightingStyle](https://create.roblox.com/docs/environment/lighting)
- [Artist onboarding: PBR, materials and lighting](https://create.roblox.com/docs/onboarding/artists)
- [Meshes, SurfaceAppearance and render fidelity](https://create.roblox.com/docs/parts/meshes)
- [Atmospheric effects](https://create.roblox.com/docs/environment/atmosphere)

Re-check the Creator Hub when beginning each production pass because Roblox rendering features and device behaviour can change.
