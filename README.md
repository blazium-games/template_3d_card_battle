# Card Battle

![Card Battle](https://raw.githubusercontent.com/blazium-games/template_3d_card_battle/master/docs/media/header.png)

![Card Battle screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_card_battle/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_card_battle/blob/master/docs/media/preview.mp4)

Elixir regenerates. Your hand of two cards sits in 3D at the bottom of the screen. The deploy card sends a Knight from the marker to strike the tower. The costly card throws a fireball.

Follow-on scene: `scenes/result.tscn`.

## What you get

- A small 3D board of KayKit tiles: your blue half, the far red half, and an enemy tower with a banner and flag.
- A 3D hand of cards in front of the camera, with a deck. Cards you can afford rise and glow. The rest dim. A played card flies out and a new one is drawn. A rejected card shakes red.
- A rigged KayKit Knight runs from the marker to the tower on each deploy. The costly card throws a fireball.
- Elixir that refills one per second, up to 10.
- A HUD with elixir and tower bars, and a line that says what just happened. Rejected plays show in red and play an error sound.
- Two rules that say no: you can only deploy on your own half, and you can only play a card you can afford. The marker turns red on the far half.
- Hits shake the camera, throw sparks, and sink the tower. The last hit crumbles it before the result scene.
- Sound effects, a quiet music loop, a pause veil, and a "Made with Blazium" line.
- A result scene when the tower falls. Press F or click there to play again.

## How to play

- WASD or the d-pad moves the yellow deploy marker.
- F, left click, or the west gamepad button plays the deploy card (left card) on the marker for 3 elixir. The tower takes 2.
- Space or the south gamepad button plays the costly fireball card (right card) for 6 elixir. The tower takes 5.
- Escape or Start pauses and resumes.
- Bring the tower from 20 to 0 to win.

## Where to start editing

- `scripts/rules.gd` holds elixir, costs, the half check, and the tower. Autowork tests it.
- `scripts/presenter.gd` reads input, moves the marker, writes the HUD, and plays the hit effects and sounds.
- `scripts/hand_view.gd` draws the 3D hand under `RigEye/Hand`. `scripts/knight_art.gd` builds the animated Knight. `scripts/strike_fx.gd` makes sparks and the fireball. `scripts/board_art.gd` lays the board tiles and flags.
- `scenes/opener.tscn` is the arena layout and HUD. `scenes/result.tscn` with `scripts/result_view.gd` is the win screen.
- `assets/` holds the CC0 art, sounds, and font. See [Credits](#credits).
- `tools/capture/capture.tscn` replays a scripted match and prints `CHECK` lines. It made the preview video. `DEMO_NO_CAPTIONS=1` hides its captions, and `DEMO_NO_HUD=1` also hides the HUD.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the d-pad moves the marker. Space or the south gamepad button (the `leap` action) plays the costly card. Escape or Start pauses. F, left click, or the west gamepad button (the `primary` action) plays the deploy card.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_cards, reset_cards, set_halt, exercise_cards`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

All art, sound, music, and the font are CC0. Packs, authors, and files are listed in [assets/CREDITS.md](assets/CREDITS.md).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
