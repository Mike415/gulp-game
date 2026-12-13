# GULP! — a puzzly hole game

Donut County-inspired, gameplay-first: no story, no text boxes, just puzzles.
Built end-to-end by an AI agent: Blender (headless, procedural `bpy`) -> GLB props
-> Godot 4.7 (GDScript, scene built in code) -> web export.
Play: https://mike415.github.io/gulp-game/

## The game
8 levels, each a raised diorama island with its own footprint — no square yards:
1. **Backyard** (L-shape, pond notch) · 2. **Kitchen Pantry** (T-shape, fridge alcove)
3. **Beach Day** (crescent cove) · 4. **Farmers Market** (plus-shaped square)
5. **Campsite Loop** (ring around a lake) · 6. **Main Street** (corridor + plaza bulges)
7. **The Harbor** (islands + bridges) · 8. **Garden Spiral** (spiral corridor)

- Eat small things to grow. The ground has a *real* circular opening: corners tip
  in, long things bridge and get stuck, gravity decides.
- Each level's gate is locked. Catapult your last snack (SPACE / EJECT) at the
  target, or drop something heavy on the red plate.
- Knock things off the island and they splash into the surround and wash back.
- Fleeing ducks, birdhouses on poles, finale props (car, boat, fridges, tree).
- Stars per level for time + eject count, saved between visits.

## Controls
WASD/arrows, drag (mouse/touch), or gamepad stick/D-pad to move.
Mouse / right stick / tap to aim, SPACE/E, A button, or EJECT to catapult.
R / Y / Reset restarts the level.

## Rebuild
```sh
blender --background --factory-startup --python blender/build_props.py
godot --headless --path project --import
godot --headless --path project -- --level 1 --test   # automated full-clear test
godot --headless --path project --export-release Web ../build/web/index.html
```
