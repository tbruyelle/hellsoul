# AGENTS.md

Guidance for AI agents working in this repository.

## What this is

A Godot 4.7 (**GL Compatibility** renderer) 2D platformer, in early development, inspired by
*Level Devil*: short troll/trap levels that try to kill the player in unexpected ways.
The project name is `hellsoul`.

Only the first level and basic movement exist so far. Expect large structural changes.

## Run and verify

The project root is this directory (where `project.godot` lives). The main scene is
`level_1.tscn` (`uid://s4cu7pndvf8w`).

```sh
godot --path .                 # run the game
godot --path . --editor        # open the editor
godot --path . --headless --quit   # import/parse check, no window
```

- A `godot` binary is **not** installed in this environment. If it is unavailable, say so
  instead of claiming changes were tested; verify scene/script syntax by reading carefully.
- Do not hand-edit files under `.godot/`; they are generated (and git-ignored).
- `.import` files and `uid://` values are Godot-generated. Keep existing UIDs stable and let
  Godot create new ones (via the editor) when adding resources.

## Layout

```
project.godot                 project config (no custom input actions yet)
audio_manager.gd              "Audio" autoload: shared SFX player pool
level_1.tscn                  main scene: TileMapLayer geometry + Player instance
level_2.tscn                  second level with falling-wall trap
level_3.tscn                  third level (early)
level_temnplate.tscn          level template (note the spelling)
level.gd                      `Level` base class for level roots (shared level logic)
level_1.gd / level_2.gd       per-level scripts: trap handlers, `extends Level`
player.tscn / player.gd       playable character (CharacterBody2D, group "player")
door.tscn / door.gd           reusable exit door (sprite + NextLevel trigger + scene change)
assets/                       imported art, fonts, etc.
  Dungeon Platformer Tileset .../tileset.png   level tiles (16x16)
  JumpPack_CharacterSpriteSheet.png            32x32 character sheet
  sounds/                                       WAV sound effects
*.zip                         original asset packs (reference only)
hellsoul/                     STALE default project copy — not used; ignore it
```

There is no test suite, addon, or scene manager yet. `Audio` is an autoload
(`audio_manager.gd`).

## Current gameplay

`player.gd` is the stock Godot template with values adjusted:

- `SPEED = 200.0`, `JUMP_VELOCITY = -300.0`, default gravity via `get_gravity()`.
- Uses built-in `ui_left`, `ui_right`, and `ui_accept` actions (defined in `project.godot`
  by default, not a custom input map). Add a proper input map if you add controls.
- `player.gd` drives the `idle`, `run`, and `jump` animations from `is_on_floor()` and
  horizontal movement, and flips the sprite to face the movement direction.
- While moving on the floor it plays `Footsteps` (`assets/sounds/footsteps.wav`) every
  `FOOTSTEP_INTERVAL` (0.3 s) with slight pitch variation, and stops it when not running.
- Collision shape is a 21×31 rectangle on a 32×32 sprite.
- Falling below the visible viewport (`DEATH_MARGIN` past the bottom) calls `die()`, which
  hides the player, disables its collision shape, waits `DEATH_DELAY` (2 s), then reloads the
  current level.
- `_is_crushed()` is the global crush gate: it probes 1 px in all four directions with
  `test_move()` and calls `die()` when blocked both above and below, or both left and right.
  Traps do not need their own kill area.
- Touch zones (mobile/web): the screen splits into thirds — touch left to run left, middle
  to jump, right to run right. `player.gd` maps the zones onto the `ui_left` / `ui_accept` /
  `ui_right` actions from `_unhandled_input`, so keyboard and touch work together. Mouse
  clicks emulate touches (`input_devices/pointing/emulate_touch_from_mouse` in
  `project.godot`), which also makes the zones testable on desktop.

`level_1.tscn` uses scaled `TileMapLayer`s (`scale = 3`), with collision polygons on the
tileset, and places the player at `(92, 361)`. Level roots have no exit logic: level 1 and 2
attach `level_1.gd` / `level_2.gd`, which `extend Level` (`level.gd`, currently an empty base
for shared level-wide behaviour). Exits live in `door.tscn`: the `Door` instance's `NextLevel`
`Area2D` triggers `door.gd`, which loads its exported `next_level` path with
`change_scene_to_file()`. `level_1` points its door at `level_2.tscn` (by UID). A
`_changing_level` flag guards against double triggers, and the scene change is deferred so it
does not run inside a physics callback. Set the door's `next_level` to an empty string to make
that exit inert.

`level_1` also has a one-shot trap: the `trigger` `Area2D` calls `_on_trap1()` for the player,
which calls `Audio.play_trap()` (`assets/sounds/scrap1.wav`) and tweens the `Trap1`
`TileMapLayer` down 200 px in 0.15 s to open a hole.

`level_2` has a falling-wall trap: `Area2D` triggers `_on_trap2()`, which unfreezes the
`Trap2` `RigidBody2D`. The body starts frozen at rest, then gravity drops it until it lands on
the floor (it is solid, with a `CollisionShape2D` sized to its tile block). The visual
`TileMapLayer` is a child with `collision_enabled = false`, so only the body collides. `Trap2`
has `can_sleep = false`; combined with the player disabling its collider on death, the trap
keeps falling to the floor even if it was resting on the player. The player's global
`_is_crushed()` gate calls `die()` if it is squeezed between the trap and the floor or a wall.

`level_2.tscn` instances `door.tscn` near the top-left (`position = (97, 121)`) with its
`next_level` set to `level_3.tscn`; it is otherwise a copy of level 1. `level_3.tscn` and
`level_temnplate.tscn` still attach the bare `level.gd` base, and their doors also point at
`res://level_2.tscn` (placeholders).

## Conventions

- GDScript, tab indentation (Godot default, as in `player.gd`), `snake_case` for functions/variables,
  `PascalCase` for node names and classes, typed signatures where practical
  (`func _physics_process(delta: float) -> void`).
- Keep player-facing tuning values as `const` at the top of the script.
- Prefer small, reusable scenes for mechanics (door, spikes, moving platform, trap) over
  duplicating logic per level. Put level-specific trickery in that level's script.
- Node paths: reference children with `@onready var x: Type = $Path` and typed exports for
  editor wiring; avoid hard-coded absolute paths.
- Preserve the pixel-art look: texture filtering should stay nearest/off, no smooth scaling,
  and keep art on the 16/32 px grid.
- Use `Area2D` + `body_entered`/`area_entered` for triggers such as the exit; `CollisionShape2D`
  alone is only a shape.

## Assets and licensing

- `assets/Dungeon Platformer Tileset [16x16][FREE] - RottingPixels/` is free for personal and
  commercial use **with attribution to Rotting Pixels**; do not redistribute the pack itself.
- Character sheet (`JumpPack_CharacterSpriteSheet.png`) is by DANI MACCARI: usable in projects
  with attribution, but the pack must not be repackaged/redistributed/resold.
- `Levil_devil.zip` and `chars.zip` are source packs; don't commit extracted duplicates into
  `assets/` unnecessarily, and don't remove them without asking.
- Keep attribution/license text alongside assets.
- Shared non-positional sound effects play through the `Audio` autoload; levels do not need
  their own `AudioStreamPlayer`.

## Known gaps (good first tasks)

1. Set up and wire the remaining sheet animations (`roll`, `hurt`, `death`, `inactive`), and
   use a death animation in `die()`.
2. Add door open/close feedback (animation or signal) and tune the trigger shape when the
   door art changes.
3. Add a death effect/animation and a manual restart action on top of the delayed death reload.
4. Add a custom input map (left/right/jump/restart) for quick retries.
5. Build the first actual trap mechanic and a third level, then point `level_2`'s door
   `next_level` at it (it currently points at the early `level_3.tscn`).

## Gotchas

- `hellsoul/` at the repo root is an unused second Godot project (default template, no
  assets or scenes). Do not run, edit, or copy from it; the real project is at the root.
- Scene files are text but contain packed `tile_map_data`; edit them in the Godot editor when
  changing tilemaps rather than by hand.
- Scenes use `format=4`/`format=3` and `unique_id` fields from Godot 4.7. Avoid rewriting
  scene headers manually; let the editor save them.
- Committing Godot-generated `.import` files and `*.gd.uid` files is correct; do not commit
  the `.godot/` cache.
- Godot 4.7.2 has no FLAC importer. Import audio as `.wav`, `.ogg`, or `.mp3`;
  `assets/sounds/scrap1.flac` is the source for the imported `scrap1.wav`.
