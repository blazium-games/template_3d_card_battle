extends Node3D

const Rules = preload("res://scripts/rules.gd")
const KnightArt = preload("res://scripts/knight_art.gd")
const StrikeFx = preload("res://scripts/strike_fx.gd")
var rules = Rules.new()

# How fast WASD slides the deploy marker, and how hard the costly card hits.
const MARK_PACE := 4.0
const COSTLY_HIT := 5
const NOTE_OK := Color(0.75, 1.0, 0.75)
const NOTE_NO := Color(1.0, 0.45, 0.4)
const MARK_OWN := Color(1, 0.84, 0.2)
const MARK_FAR := Color(1, 0.3, 0.25)
const TOWER_SPOT := Vector3(0, 0, -3.4)
const TOWER_SINK := 1.6

@onready var tower: Node3D = $Tower
@onready var rig_eye: Camera3D = $RigEye
@onready var mark: MeshInstance3D = $DeployMark
@onready var hand: Node3D = $RigEye/Hand
@onready var tower_tag: Label3D = $Tower/PointsTag
@onready var stats_line: Label = $Hud/Stats
@onready var status_line: Label = $Hud/Status
@onready var elixir_meter: ProgressBar = $Hud/ElixirMeter
@onready var tower_meter: ProgressBar = $Hud/TowerMeter
@onready var veil: Control = $Hud/Veil
@onready var sound_ok: AudioStreamPlayer = $Sounds/Confirm
@onready var sound_no: AudioStreamPlayer = $Sounds/Error
@onready var sound_fire: AudioStreamPlayer = $Sounds/Fireball
@onready var sound_hit: AudioStreamPlayer = $Sounds/Impact
@onready var sound_fall: AudioStreamPlayer = $Sounds/Collapse

var last_note := ""
var shown_points := 20
var tremor := 0.0

func _ready() -> void:
	# Always process so the HUD can say "Paused" while BootGuard halts the tree.
	process_mode = Node.PROCESS_MODE_ALWAYS
	rig_eye.rotation_degrees = Vector3(-46, 0, 0)

func _process(_delta: float) -> void:
	veil.visible = get_tree().paused
	if get_tree().paused:
		status_line.text = "Paused. Press Esc to resume."
		return
	rules.tick_elixir(_delta)
	_steer_mark(_delta)
	hand.show_costs(rules.elixir, _delta)
	_settle_camera(_delta)
	_paint_hud()

func _steer_mark(step: float) -> void:
	var dir := Input.get_vector("stride_west", "stride_east", "stride_north", "stride_south")
	var spot := mark.position + Vector3(dir.x, 0, dir.y) * MARK_PACE * step
	spot.x = clampf(spot.x, -3.6, 3.6)
	spot.z = clampf(spot.z, -3.6, 3.6)
	mark.position = spot
	var paint: StandardMaterial3D = mark.get_surface_override_material(0)
	paint.albedo_color = MARK_OWN if own_half() else MARK_FAR
	paint.emission = paint.albedo_color * 0.5

func own_half() -> bool:
	return mark.position.z > 0.0

func _paint_hud() -> void:
	# The tower count follows the hits as they land, not as cards are played.
	stats_line.text = "Elixir %.1f / 10      Tower %d / 20" % [rules.elixir, shown_points]
	elixir_meter.value = rules.elixir
	tower_meter.value = shown_points
	status_line.text = last_note if last_note != "" else (
		"Marker on your blue half" if own_half() else "Marker on the far red half: no deploys here")

func _show_note(text: String, ok: bool) -> void:
	last_note = text
	status_line.modulate = NOTE_OK if ok else NOTE_NO
	(sound_ok if ok else sound_no).play()
	print("card_battle: ", text)

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed("primary"):
		if rules.draw_card(rules.hand):
			rules.hand += 1
		var outcome: String = rules.deploy(3, own_half())
		if outcome == "deployed":
			_hit_tower(2)
			hand.toss(0)
			_send_knight(2)
			_show_note("Deployed for 3 elixir. Tower takes 2.", true)
		elif outcome == "far_half":
			hand.wobble(0)
			_pulse_mark()
			_show_note("Rejected: deploy only on your blue half.", false)
		else:
			hand.wobble(0)
			_show_note("Rejected: not enough elixir (need 3).", false)
	if event.is_action_pressed("leap"):
		if rules.play_costly() == "deployed":
			_hit_tower(COSTLY_HIT)
			hand.toss(1)
			_send_orb(COSTLY_HIT)
			_show_note("Costly card for 6 elixir. Tower takes %d." % COSTLY_HIT, true)
		else:
			hand.wobble(1)
			_show_note("Rejected: the costly card needs 6 elixir.", false)
	if rules.may_result():
		_go("res://scenes/result.tscn")

func _hit_tower(amount: int) -> void:
	rules.strike_tower(amount)

# A Knight runs from the marker to the tower so a deploy is visible.
func _send_knight(amount: int) -> void:
	var runner := KnightArt.knight_with("Running_A")
	add_child(runner)
	runner.position = Vector3(mark.position.x, 0, mark.position.z)
	# KayKit characters face +Z, so look away from the tower.
	runner.look_at(runner.position * 2.0 - TOWER_SPOT, Vector3.UP)
	runner.scale = Vector3.ONE * 0.46
	StrikeFx.puff(self, mark.global_position, Color(0.4, 0.6, 1.0), 14)
	var goal := TOWER_SPOT + Vector3(randf_range(-0.4, 0.4), 0, 0)
	var trip := create_tween()
	trip.tween_property(runner, "position", goal, 0.9)
	trip.tween_callback(_tower_struck.bind(amount, goal))
	trip.tween_callback(runner.queue_free)

# The costly card throws a fireball in an arc from your side.
func _send_orb(amount: int) -> void:
	var orb := StrikeFx.fire_orb()
	add_child(orb)
	var start := Vector3(mark.position.x, 1.0, 4.0)
	orb.position = start
	sound_fire.play()
	var trip := create_tween()
	trip.tween_method(func(t: float): orb.position = start.lerp(TOWER_SPOT + Vector3(0, 1.4, 0), t) + Vector3(0, sin(t * PI) * 2.5, 0), 0.0, 1.0, 0.65)
	trip.tween_callback(_tower_struck.bind(amount, TOWER_SPOT + Vector3(0, 1.4, 0)))
	trip.tween_callback(orb.queue_free)

# Visual side of a hit: shake, sparks, and the tower sinks as points drop.
func _tower_struck(heft: int, spot: Vector3) -> void:
	shown_points = maxi(shown_points - heft, rules.tower_points)
	tower_tag.text = str(shown_points)
	StrikeFx.puff(self, spot + Vector3(0, 0.6, 0), Color(1.0, 0.7, 0.3), 10 + heft * 3)
	sound_hit.play()
	tremor = 0.08 + heft * 0.03
	var left := float(shown_points) / 20.0
	var drop := create_tween()
	drop.tween_property(tower, "position:y", -TOWER_SINK * (1.0 - left), 0.25)
	var jolt := create_tween()
	jolt.tween_property(tower, "rotation_degrees:z", 4.0, 0.05)
	jolt.tween_property(tower, "rotation_degrees:z", -3.0, 0.07)
	jolt.tween_property(tower, "rotation_degrees:z", 0.0, 0.08)

func _settle_camera(step: float) -> void:
	tremor = maxf(tremor - step * 0.5, 0.0)
	rig_eye.h_offset = randf_range(-tremor, tremor)
	rig_eye.v_offset = randf_range(-tremor, tremor)

func _pulse_mark() -> void:
	var pop := create_tween()
	pop.tween_property(mark, "scale", Vector3(1.5, 1, 1.5), 0.08)
	pop.tween_property(mark, "scale", Vector3.ONE, 0.15)

# Last hit: the tower crumbles, then the result scene loads.
func _go(next_path: String) -> void:
	set_process_unhandled_input(false)
	await get_tree().create_timer(0.5).timeout
	sound_fall.play()
	tremor = 0.35
	shown_points = 0
	tower_tag.text = "0"
	StrikeFx.puff(self, TOWER_SPOT + Vector3(0, 1.0, -0.6), Color(0.75, 0.7, 0.65), 40)
	$Tower/Rubble.visible = true
	var fall := create_tween()
	fall.tween_property($Tower/Pillar, "position:y", -4.0, 0.9).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file.call_deferred(next_path)
