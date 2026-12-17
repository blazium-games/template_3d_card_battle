extends Node

# Scripted demo for the preview video and a quick smoke check.
# It loads the opener, feeds real input, and prints CHECK lines to stdout.
# Run: blazium --path . res://tools/capture/capture.tscn
# Opening this scene in the editor does nothing until you press Play.
# DEMO_NO_CAPTIONS=1 hides the captions; DEMO_NO_HUD=1 also hides the 2D HUD.

const OPENER := "res://scenes/opener.tscn"
const RESULT := "res://scenes/result.tscn"
const FAST := 4.0
const CAPTION_FONT := preload("res://assets/font_m5x7/m5x7.ttf")

var game: Node
var caption: Label
var passed := 0
var failed := 0
var clean := OS.get_environment("DEMO_NO_CAPTIONS") == "1"
var bare := OS.get_environment("DEMO_NO_HUD") == "1"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	caption = Label.new()
	caption.position = Vector2(590, 22)
	caption.size = Vector2(670, 130)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.visible = not (clean or bare)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var look := LabelSettings.new()
	look.font = CAPTION_FONT
	look.font_size = 40
	look.outline_size = 12
	look.outline_color = Color(0.137, 0.11, 0.216)
	caption.label_settings = look
	layer.add_child(caption)
	_start.call_deferred()

# Move to the root so the presenter's scene change keeps this driver alive.
func _start() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	game = load(OPENER).instantiate()
	root.add_child(game)
	get_tree().current_scene = game
	if bare:
		game.get_node("Hud").visible = false
	_script_run()

func _script_run() -> void:
	_say("Card Battle: elixir regenerates, deploy to strike the tower")
	await _rest(1.2)
	_say("F deploys on your blue half for 3 elixir")
	await _tap("primary")
	_check(game.rules.tower_points == 18, "deploy hits tower for 2")
	_say("Deploy again right away: not enough elixir")
	var before: float = game.rules.elixir
	await _tap("primary")
	_check(game.last_note.contains("not enough"), "short elixir rejected")
	_check(game.rules.tower_points == 18 and game.rules.elixir >= before, "reject costs nothing")
	await _rest(0.9)
	_say("Space plays the costly card, but it needs 6 elixir")
	await _tap("leap")
	_check(game.last_note.contains("needs 6"), "costly card rejected when short")
	await _rest(1.0)
	_say("WASD moves the marker onto the far red half")
	await _hold("stride_north", 0.9)
	await _hold("stride_west", 0.4)
	await _until_elixir(3.0)
	_say("Deploying on the far half is rejected")
	await _tap("primary")
	_check(game.last_note.contains("blue half"), "far half rejected")
	_check(game.rules.tower_points == 18, "far half did not hit")
	await _rest(1.2)
	_say("Back on your half, the costly card hits for 5")
	await _hold("stride_south", 0.9)
	await _hold("stride_east", 0.4)
	_check(game.own_half(), "marker back on own half")
	await _until_elixir(6.0)
	await _tap("leap")
	_check(game.rules.tower_points == 13, "costly card hits for 5")
	await _rest(0.6)
	_say("Escape pauses")
	await _tap("halt")
	_check(get_tree().paused, "Esc pauses")
	await _rest(1.0)
	await _tap("halt")
	_check(not get_tree().paused, "Esc resumes")
	await _until_elixir(3.0)
	_say("Left click deploys too")
	await _mouse_deploy()
	_check(game.rules.tower_points == 11, "left click deploys")
	_say("Keep the pressure on")
	await _until_elixir(6.0)
	await _tap("leap")
	await _until_elixir(6.0)
	await _tap("leap")
	_check(game.rules.tower_points == 1, "tower at 1")
	await _until_elixir(3.0)
	_say("Last hit takes the tower down")
	await _tap("primary")
	await _until_scene(RESULT, 4.0)
	var now := get_tree().current_scene
	_check(now != null and now.scene_file_path == RESULT, "result scene after tower falls")
	_say("Tower down: the result scene")
	print("DEMO RESULT pass=%d fail=%d" % [passed, failed])
	await _rest(2.5)
	get_tree().quit()

# The tower crumbles for about a second before the result scene loads.
func _until_scene(path: String, limit: float) -> void:
	var waited := 0.0
	while waited < limit:
		var now := get_tree().current_scene
		if now != null and now.scene_file_path == path:
			return
		await get_tree().process_frame
		waited += get_process_delta_time()

func _say(text: String) -> void:
	caption.text = text
	print("DEMO: ", text)

func _check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
	print("CHECK %s: %s" % ["ok" if ok else "FAIL", what])

func _rest(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout

func _tap(action: String) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	await _rest(0.15)
	var lift := InputEventAction.new()
	lift.action = action
	lift.pressed = false
	Input.parse_input_event(lift)
	await _rest(0.15)

func _mouse_deploy() -> void:
	for down in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = down
		tap.position = Vector2(640, 400)
		Input.parse_input_event(tap)
		await _rest(0.15)

func _hold(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _rest(seconds)
	Input.action_release(action)

# Fast-forward while elixir refills, so the video stays short.
func _until_elixir(amount: float) -> void:
	if game.rules.elixir >= amount:
		return
	var said := caption.text
	caption.text = said + "   (fast-forward x%d)" % int(FAST)
	Engine.time_scale = FAST
	while game.rules.elixir < amount:
		await get_tree().process_frame
	Engine.time_scale = 1.0
	caption.text = said
