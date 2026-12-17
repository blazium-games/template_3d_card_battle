extends RefCounted

# Builds the KayKit Knight and lends it a clip from the shared Rig_Medium
# animation file. Both files use the same skeleton, so the tracks line up.
const KNIGHT_GLB := preload("res://assets/kaykit_adventurers/Knight.glb")
const MOVES_GLB := preload("res://assets/kaykit_adventurers/Rig_Medium_MovementBasic.glb")

static var moves: AnimationLibrary

# clip is one of Running_A, Walking_A, Jump_Full_Short, ... (see the glb).
static func knight_with(clip: String) -> Node3D:
	var body: Node3D = KNIGHT_GLB.instantiate()
	var player := AnimationPlayer.new()
	player.name = "Moves"
	body.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("", _moves_once())
	player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.autoplay = clip
	return body

static func _moves_once() -> AnimationLibrary:
	if moves == null:
		var rig: Node = MOVES_GLB.instantiate()
		var source: AnimationPlayer = rig.find_children("*", "AnimationPlayer")[0]
		moves = source.get_animation_library("")
		rig.free()
	return moves
