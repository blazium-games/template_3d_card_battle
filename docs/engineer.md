# Card Battle

Elixir regenerates. Primary deploys on the marker and strikes the tower, but only on your half. Leap plays the costly card for 6 elixir.

This is a starter, not a full game. The opener stays the main scene. The follow-on scene is scenes/result.tscn. Advance only when the new rule allows it.

## Files

- scenes/opener.tscn is the main scene. The layout lives here so the editor is not empty.
- scenes/result.tscn is the follow-on scene.
- scripts/rules.gd holds the loop and the reject. Autowork tests this file. It does not need a window.
- scripts/presenter.gd reads input and calls the rules. It looks up nodes in the scene.
- scripts/hand_view.gd draws the 3D hand of cards under RigEye/Hand. scripts/knight_art.gd builds the animated Knight. scripts/strike_fx.gd makes sparks and the fireball. scripts/board_art.gd lays the board tiles and flags. None of them change the rules.
- scripts/result_view.gd sends primary on the result scene back to the opener.
- assets/ holds the CC0 art, sound, and font. assets/CREDITS.md lists them. The card PNGs are imported as Image resources and become textures at runtime (see docs/review.md).
- tools/capture/ holds a scripted demo that drives real input and prints CHECK lines.
- autoload/boot_guard.gd checks the input map, clamps volume to 0..1, and pauses on halt.
- autoload/launch_events.gd sends session_start, boot_ok, first_input, session_end, and quit only after app_id and build_id are both set.
- mcp/register.gd registers the game MCP tools.
- tests/gdscript holds the Autowork tests.
- tools/check_names.py fails if a gameplay declaration matches the source template.
- docs/crash-reporting.md explains the sidecar.

## Extend

`draw_card(hand)` rejects a sixth card. The costly leap stays. `scenes/result.tscn` draws only while the hand is under the cap. After that, add a second tower the hand can strike.

Change the rule first, then the scene, then the presenter. Add an Autowork test for the new reject. Run the name check before you save a new declaration.

## Editor MCP

http://127.0.0.1:6506/mcp

This is the engine catalog. Use it to inspect the scene, scripts, and Autowork tools. The project sets blazium/justamcp/server_enabled and override_editor_settings so the editor listens on 6506. Autowork tools are enabled. Headless Autowork still needs --enable-mcp or the editor host stays off. Do not dump the whole catalog. Call blazium_list_toolsets, then one toolset.

## Game MCP

http://127.0.0.1:6507/mcp

This host only exposes tools from res://mcp/register.gd:

- read_cards reads the live rules on /root/Opener. If the scene is not running, the tool returns scene_down.
- reset_cards resets those live rules.
- set_halt pauses through BootGuard. Pass halted, or omit it to toggle.
- exercise_cards calls one rule function. Pass action and an args array. Actions: deploy, tick_elixir, strike_tower, reset_match. Names that start with an underscore are rejected. This is not eval.
- starter_brief is a prompt with this same guidance.

.cursor/mcp.json points Cursor at both hosts when this folder is the workspace.

Only one starter can listen at a time. Every starter uses ports 6506 and 6507.

## Tests

```
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Autowork can print a missing-camera line because the test runner is the main loop, and that line must not fail the process.
