# WILD UNKNOWN

**Wildlife Observation & Research Complex**

WILD UNKNOWN is a landscape-first wildlife observation game built with Godot 4. You operate a conservation reserve, monitor trail cameras, document animal behavior, and investigate a slow-building mystery.

## Visual foundation — 0.1.0

- Original WILD UNKNOWN insignia and matching app icon.
- A cinematic, full-screen landscape main menu.
- A procedural 3D savanna environment with rolling terrain, acacia trees, grass, a watering point, and three visible camera installations.
- A surveillance operations room with three selectable camera positions.
- Live 3D camera feeds with color, monochrome infrared, and green phosphor modes.
- A first-person field-observation scene with keyboard and virtual touch controls.
- First procedural animal models: two giraffes and four plains zebras.
- Landscape orientation and the mobile renderer.

## Open the project

1. Install a stable Godot 4 release.
2. Import this repository's `project.godot`.
3. Open the project and run the main scene.

The project is configured for a 1920×1080 landscape canvas and full-screen presentation. Desktop testing uses WASD and mouse look. Touch devices use the on-screen joystick and right-side look area.

## First scenario — Savanna Sector A

The first playable slice is a compact environment, not the full planned 4 km² reserve.

- **CAM-01 — Waterhole West:** broad view across the zebra plains and watering point.
- **CAM-02 — Acacia Corridor:** the giraffe browsing route and acacia tree line.
- **CAM-03 — North Ridge:** elevated overview of the savanna sector.

The habitat is one continuous savanna with two recognizable sub-zones: the open zebra range and the taller acacia browsing area used by giraffes. Camera positions are shown in the operations room and are represented by physical trail-camera installations in the environment.

## Current prototype limits

This is a visual and interaction foundation. The landscape and animals are procedural 3D prototypes. Animal rigs, production-quality anatomy, detailed PBR vegetation, advanced animation, audio, persistence, and full reserve-scale streaming are not complete yet.

The planned advanced ecosystem includes species-specific routines, social relationships, seasonal dry/rainy cycles, births, offspring growth, and persistent observations. Those are design targets, not features claimed to be complete in this first build.
