extends Node3D

# Lays the KayKit board tiles: blue on your half (z > 0), red on the far half.
# Also plants team flags around the edge. Pure decoration; the rules never read it.
const TILE_BLUE := preload("res://assets/kaykit_board_game/tile_blue.gltf")
const TILE_RED := preload("res://assets/kaykit_board_game/tile_red.gltf")
const FLAG_BLUE := preload("res://assets/kaykit_board_game/flag_A_blue.gltf")
const FLAG_RED := preload("res://assets/kaykit_board_game/flag_A_red.gltf")

func _ready() -> void:
	for gx in 8:
		for gz in 8:
			var tile: Node3D = (TILE_BLUE if gz >= 4 else TILE_RED).instantiate()
			tile.position = Vector3(gx - 3.5, -0.2, gz - 3.5)
			add_child(tile)
	for spot in [Vector3(-4.7, 0, 3.8), Vector3(4.7, 0, 3.8), Vector3(-4.7, 0, 1.2), Vector3(4.7, 0, 1.2)]:
		_plant(FLAG_BLUE, spot)
	for spot in [Vector3(-4.7, 0, -3.8), Vector3(4.7, 0, -3.8), Vector3(-4.7, 0, -1.2), Vector3(4.7, 0, -1.2)]:
		_plant(FLAG_RED, spot)

func _plant(kind: PackedScene, spot: Vector3) -> void:
	var flag: Node3D = kind.instantiate()
	flag.position = spot + Vector3(0, -0.15, 0)
	flag.scale = Vector3.ONE * 0.9
	add_child(flag)
