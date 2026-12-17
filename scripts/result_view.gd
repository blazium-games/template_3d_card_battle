extends Node3D

const KnightArt = preload("res://scripts/knight_art.gd")

# Follow-on scene. A Knight hops on the rubble; primary starts a fresh match.
func _ready() -> void:
	var champ := KnightArt.knight_with("Jump_Full_Short")
	champ.scale = Vector3.ONE * 0.6
	champ.position = Vector3(0, 0.55, 0.6)
	add_child(champ)
	var spin := create_tween().set_loops()
	spin.tween_property($Hud/Banner, "scale", Vector2(1.04, 1.04), 0.6)
	spin.tween_property($Hud/Banner, "scale", Vector2.ONE, 0.6)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		set_process_unhandled_input(false)
		get_tree().change_scene_to_file.call_deferred("res://scenes/opener.tscn")
