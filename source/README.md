# GULP! — puzzly hole prototype

Donut County-inspired, gameplay-first: no story, no text boxes, just puzzles.
Built end-to-end by an AI agent: Blender (headless, procedural `bpy`) -> GLB props
-> Godot 4.7 (GDScript, scene built in code) -> web export.

## The level
One backyard, two zones, 36 things to eat.
- Eat small things to grow (apples -> pots -> chairs -> grill -> bench).
- The patio gate is locked. Catapult your last snack (SPACE / EJECT) at the
  target in the corner to open it. Aim = your movement direction.
- A birdhouse sits on a pole — knock it down with a catapulted snack
  (or come back huge).
- Patio finish: picnic table, tree, shed, car. Clear everything to win.
- Ejected snacks poof back into your belly after 5s at rest, so you can
  never soft-lock. Reset button / R if you want a clean run.
- Stars for time + eject count.

## Controls
WASD/arrows or drag (mouse/touch) to move. SPACE/E or EJECT button to catapult.

## Rebuild
```sh
blender --background --factory-startup --python blender/build_props.py
godot --headless --path project --import
godot --headless --path project -- --test        # automated playthrough test
godot --headless --path project --export-release Web ../build/web/index.html
```

## Next ideas
Fire/water hole states, order-matters bridge level, more dioramas
(kitchen, beach, farmers market), level select, sound pass.
