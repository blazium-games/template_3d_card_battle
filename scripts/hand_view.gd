extends Node3D

# The hand of cards, drawn in 3D in front of the camera (this node is a child
# of RigEye). Slot 0 is the deploy card (F, 3 elixir), slot 1 the costly card
# (Space, 6 elixir). A stack of card backs on the right is the deck.
# The card PNGs are imported as Image resources and turned into textures here;
# this engine build's texture importer scrambles detailed PNGs (docs/review.md).
const FACES: Array[Image] = [
	preload("res://assets/quaternius_card_kit_fantasy/card_block.png"),
	preload("res://assets/quaternius_card_kit_fantasy/card_fireball.png"),
]
const BACK_FACE: Image = preload("res://assets/quaternius_card_kit_fantasy/card_back.png")
const HUD_FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const COSTS := [3, 6]
const KEYS := ["F / click", "Space"]
const SLOT_X := [-0.19, 0.19]
const CARD_DIM := Vector2(0.3, 0.42)
const ACCENT_GLOW := Color(0.678, 0.255, 0.871)
const LIFT := 0.07

var slots: Array[Node3D] = []
var faces: Array[StandardMaterial3D] = []
var glows: Array[MeshInstance3D] = []
var ready_flags := [false, false]
var moving := [null, null]
var blush := [0.0, 0.0]
var clock := 0.0

func _ready() -> void:
	for i in 2:
		_add_slot(i)
	_add_deck()

func _add_slot(i: int) -> void:
	var holder := Node3D.new()
	holder.name = "Slot%d" % i
	add_child(holder)
	holder.position = _rest_spot(i, false)
	holder.rotation_degrees = Vector3(0, 0, -5.0 + 10.0 * i)
	var glow := _quad(CARD_DIM + Vector2(0.04, 0.04), null, ACCENT_GLOW)
	glow.position.z = -0.003
	holder.add_child(glow)
	glows.append(glow)
	var front := _quad(CARD_DIM, _art(FACES[i]), Color.WHITE)
	holder.add_child(front)
	faces.append(front.material_override)
	var cost := _tag(str(COSTS[i]), 64, Vector3(-0.105, 0.16, 0.004))
	cost.modulate = Color(0.95, 0.85, 1.0)
	cost.outline_modulate = Color(0.137, 0.11, 0.216)
	holder.add_child(cost)
	var key := _tag(KEYS[i], 32, Vector3(0, 0.245, 0.004))
	holder.add_child(key)
	slots.append(holder)

# A short stack of card backs: the deck that refills the hand.
func _add_deck() -> void:
	var back_art := _art(BACK_FACE)
	for n in 3:
		var back := _quad(CARD_DIM * 0.7, back_art, Color.WHITE)
		back.position = Vector3(0.82 + n * 0.014, -0.1 + n * 0.014, -0.02 * n)
		back.rotation_degrees.z = 8.0
		add_child(back)
	var deck_tag := _tag("deck", 32, Vector3(0.84, -0.3, 0.0))
	add_child(deck_tag)

func _art(source: Image) -> ImageTexture:
	var picture := source.duplicate()
	picture.generate_mipmaps()
	return ImageTexture.create_from_image(picture)

func _quad(dim: Vector2, tex: Texture2D, tint: Color) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = dim
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint
	paint.albedo_texture = tex
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var card := MeshInstance3D.new()
	card.mesh = mesh
	card.material_override = paint
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return card

func _tag(text: String, px: int, spot: Vector3) -> Label3D:
	var tag := Label3D.new()
	tag.text = text
	tag.font = HUD_FONT
	tag.font_size = px
	tag.outline_size = 10
	tag.pixel_size = 0.0012
	tag.position = spot
	tag.shaded = false
	tag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return tag

func _rest_spot(i: int, raised: bool) -> Vector3:
	return Vector3(SLOT_X[i], -0.05 + (LIFT if raised else 0.0) - absf(SLOT_X[i]) * 0.1, 0.0)

# Called every frame: affordable cards rise, glow, and bob; the rest dim.
func show_costs(elixir: float, step: float) -> void:
	clock += step
	for i in 2:
		var can_pay: bool = elixir >= float(COSTS[i])
		ready_flags[i] = can_pay
		faces[i].albedo_color = Color.WHITE if can_pay else Color(0.42, 0.42, 0.5)
		if blush[i] > 0.0:
			blush[i] -= step
			faces[i].albedo_color = Color(1.0, 0.35, 0.35)
		glows[i].visible = can_pay
		if moving[i] == null:
			var spot := _rest_spot(i, can_pay)
			spot.y += sin(clock * 3.0 + i) * 0.006 if can_pay else 0.0
			slots[i].position = slots[i].position.lerp(spot, minf(step * 10.0, 1.0))

# The card flies up toward the board, then a fresh one is drawn from the deck.
func toss(i: int) -> void:
	var card := slots[i]
	_stop(i)
	var trip := create_tween()
	moving[i] = trip
	trip.tween_property(card, "position", Vector3(SLOT_X[i] * 0.4, 0.45, -0.6), 0.22).set_ease(Tween.EASE_IN)
	trip.parallel().tween_property(card, "scale", Vector3.ONE * 0.4, 0.22)
	trip.tween_callback(func(): card.position = Vector3(0.82, -0.1, -0.05))
	trip.tween_property(card, "scale", Vector3.ONE, 0.0)
	trip.tween_property(card, "position", _rest_spot(i, false), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	trip.tween_callback(func(): moving[i] = null)

# A rejected card shakes and blinks red.
func wobble(i: int) -> void:
	var card := slots[i]
	_stop(i)
	var shake := create_tween()
	moving[i] = shake
	var base_z := -5.0 + 10.0 * i
	for n in 4:
		shake.tween_property(card, "rotation_degrees:z", base_z + (7.0 if n % 2 == 0 else -7.0), 0.04)
	shake.tween_property(card, "rotation_degrees:z", base_z, 0.04)
	shake.tween_callback(func(): moving[i] = null)
	blush[i] = 0.35

func _stop(i: int) -> void:
	if moving[i] != null:
		moving[i].kill()
		moving[i] = null
	slots[i].scale = Vector3.ONE
	slots[i].rotation_degrees.z = -5.0 + 10.0 * i
