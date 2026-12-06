# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## Project

**tank_you** is a 2D tank game built with Godot 4.7 in the style of artillery games like Worms: the terrain is shown from the side, and at least two players fight each other with tanks, the goal being to shoot the other tanks. Unlike turn-based artillery games, play happens in real time: all players move, aim and fire at the same time.

The game is an early prototype: two local players share one keyboard on a single fixed arena.

Empty folders hold a `dummy.txt` placeholder so Git tracks them. Delete a folder's `dummy.txt` once real files go into it.

## Architecture

- **Scene flow.** The main scene is `scenes/main/scene_handler.tscn`. Its root runs `scripts/global/scene_handler.gd` as an ordinary scene script; the project defines no autoloads. It adds `MainMenu` (`main_menu.tscn`) or `GameScene` (`game_scene.tscn`) as a child and swaps them in response to signals: `new_game_pressed` / `settings_pressed` from the menu, `goto_main_menu` from the game. Each signal carries an `origin` string (`"main_menu"`, `"end_game_screen"`) that tells the handler which child to free. Settings, about and exit are not wired up yet, and `settings_scene.tscn` is an empty placeholder.
- **Game scene.** `game_scene.gd` instances `scenes/maps/map.tscn`, assigns `player_id` 1 and 2 to `Map/Player1` and `Map/Player2`, and mirrors Player1's sprites. When a player emits `game_over`, it disables both players and returns to the main menu.
- **Map.** `map.tscn` holds the parallax backgrounds (`Clouds`, `Landscape`), a `Camera2D`, the `Terrain` and both players. `map.gd` drifts the clouds and shifts the camera slightly toward the players' midpoint.
- **Terrain.** `scenes/main/terrain.gd` builds the ground from a real elevation profile (Bärschwil to Laufen, an array of heights in `scripts/data/baerschwil_to_laufen.gd`). The profile is scaled to a hard-coded 1500×800 area, the same as the viewport size. The ground is made of chunks, created at runtime: each chunk is a `Polygon2D` under `Chunks` plus a `CollisionPolygon2D` with the same polygon under `StaticBody2D`. The map starts as one chunk. `destroy(area)` cuts a global-space polygon out of the terrain; a chunk that splits apart becomes several chunks, pieces under `MIN_CHUNK_AREA` are dropped, and since polygons cannot have holes, a cut fully inside a chunk splits the chunk vertically through the cut. Detached chunks stay where they are (no falling). Static `WallLeft`, `WallRight` and `Bedrock` bodies close off the arena.
- **Tanks.** `scenes/entities/player/player.tscn` is a `CharacterBody2D` with `Body` and `Turret` sprites and a `HealthBar`. `player.gd` reads input actions named `p<player_id>_<action>`, moves the tank along slopes and lets it jump. Holding shoot charges `shooting_force`; releasing spawns a projectile with that impulse in the turret's direction. `take_dmg()` lowers the hitpoints and emits `game_over(loser_id)` at zero, but no code calls it yet.
- **Projectiles.** `scenes/entities/projectiles/catBullet.tscn` is a `RigidBody2D`. When it touches any body, it passes its `Area2D/ExplosionRadius` polygon to the terrain's `destroy()` and frees itself. It looks up the terrain as the sibling node `Terrain`, so it must be added under the map.
- Scripts sit next to the scene that uses them (`foo.tscn` + `foo.gd`). Godot writes a `.gd.uid` file next to every script; commit it together with the script.

## Controls and physics layers

Input actions are defined in `project.godot`:

| Action | Player 1 | Player 2 |
| --- | --- | --- |
| `move_left` / `move_right` | A / D | ← / → |
| `aim_left` / `aim_right` | W / S | ↓ / ↑ |
| `jump` | Left Shift | Right Shift |
| `shoot` (hold to charge) | Left Ctrl | Right Ctrl |

2D physics layers: 1 `Map`, 2 `Player`, 3 `Projectiles`.

## Art

- `assets/sprites/style_guide.md` sets out which rows of the color palette (`assets/sprites/Pallet_large.png`) to use for terrain, players and vehicles. Follow it for new sprites.
- The font Doto (`assets/fonts/`, SIL OFL, licence text in `assets/fonts/OFL.txt`) is imported but not used by any scene yet.

## Engine and configuration

- All scripts are written in GDScript. The `[dotnet]` section in `project.godot` comes from the editor build the project was created with; the project uses no C#.
- `project.godot` is edited by the Godot editor. Avoid hand-editing it except for small, well-understood keys (input actions, autoloads, display settings), and keep its INI format intact.
- `config/name` is `"Tank You"`. The base viewport is 1500×800.
- The renderer is Forward Plus. The 3D physics engine is set to Jolt, which does not matter for 2D; 2D physics uses Godot's built-in engine.
- Stretch mode is `canvas_items` with `expand` aspect, so UI and the game world scale with the window. On startup, `scene_handler.gd` multiplies the window size by `DisplayServer.screen_get_scale()`, so on HiDPI screens (Retina) the window keeps its intended size instead of opening at half size.
- `.godot/` (editor cache and import data) is ignored by Git. `*.import` files next to assets (such as `icon.svg.import`) are tracked and must be committed together with their asset.
- Line endings are normalized to LF (`.gitattributes`); files are UTF-8 (`.editorconfig`).

## Commands

With a Godot 4.7 binary available as `godot`:

- Open the editor: `godot --editor --path .`
- Run the game (starts at the main menu): `godot --path .`
- Run a specific scene: `godot --path . res://scenes/main/<scene>.tscn`
- Re-import assets / check that the project loads without the editor: `godot --headless --import --path .`

No test framework, linter or build/export preset is set up yet.

## Directory layout

The folders define where new content belongs:

- `assets/` — raw imported files: `sprites/` (`player/`, `enemies/`, `ammunition/`, `backgrounds/`, `explosion/`), `environment/` (`tiles/`, `tilesheets/`, `textures/`, `props/`), `audio/` (`music/`, `sfx/`), `effects/`, `fonts/`, `ui/` (`art/`, `buttons/`, `elements/`, `icons/`).
- `resources/` — Godot resources (`.tres`) built on top of assets: `tilesets/`, `materials/`, `shaders/`, `fonts/`.
- `scenes/` — `.tscn` scenes: `main/` (entry/main scenes), `entities/` (tanks, projectiles), `maps/` (terrain/arenas), `effects/` (explosions etc.), `support/` (helper scenes), `template/` (base scenes to inherit from).
- `scripts/` — `global/` for game-wide scripts such as the scene handler and future autoload singletons (e.g. game state, match/score management), `data/` for data definitions such as the terrain elevation profile.
- `licences/` — licence files for third-party assets placed in `assets/`.
