# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## Project

**tank_you** is a 2D tank game built with Godot 4.7 in the style of artillery games like Worms: the terrain is shown from the side, and at least two players fight each other with tanks, the goal being to shoot the other tanks. Unlike turn-based artillery games, play happens in real time: all players move, aim and fire at the same time.

The repository is still an empty scaffold. There is no gameplay code, scene or test yet; every folder only holds a `dummy.txt` placeholder so Git tracks it. Delete a folder's `dummy.txt` once real files go into it.

## Engine and configuration

- All scripts are written in GDScript. The `[dotnet]` section in `project.godot` comes from the editor build the project was created with; the project uses no C#.
- `project.godot` is edited by the Godot editor. Avoid hand-editing it except for small, well-understood keys (input actions, autoloads, display settings), and keep its INI format intact.
- `config/name` is still the default `"New Game Project"`.
- The renderer is Forward Plus. The 3D physics engine is set to Jolt, which does not matter for 2D; 2D physics uses Godot's built-in engine.
- Stretch mode is `canvas_items` with `expand` aspect, so UI and the game world scale with the window.
- `.godot/` (editor cache and import data) is ignored by Git. `*.import` files next to assets (such as `icon.svg.import`) are tracked and must be committed together with their asset.
- Line endings are normalized to LF (`.gitattributes`); files are UTF-8 (`.editorconfig`).

## Commands

The Godot binary is not on `PATH` on this machine. With a Godot 4.7 binary available as `godot`:

- Open the editor: `godot --editor --path .`
- Run the game: `godot --path .`
- Run a specific scene: `godot --path . res://scenes/main/<scene>.tscn`
- Re-import assets / check that the project loads without the editor: `godot --headless --import --path .`

No test framework, linter or build/export preset is set up yet.

## Directory layout

The folders define where new content belongs:

- `assets/` — raw imported files: `sprites/` (`player/`, `enemies/`), `environment/` (`tiles/`, `tilesheets/`, `textures/`, `props/`), `audio/` (`music/`, `sfx/`), `effects/`, `fonts/`, `ui/` (`art/`, `buttons/`, `elements/`, `icons/`).
- `resources/` — Godot resources (`.tres`) built on top of assets: `tilesets/`, `materials/`, `shaders/`, `fonts/`.
- `scenes/` — `.tscn` scenes: `main/` (entry/main scenes), `entities/` (tanks, projectiles), `maps/` (terrain/arenas), `effects/` (explosions etc.), `support/` (helper scenes), `template/` (base scenes to inherit from).
- `scripts/` — `global/` for autoload singletons (e.g. game state, match/score management), `data/` for data definitions.
- `licences/` — licence files for third-party assets placed in `assets/`.
