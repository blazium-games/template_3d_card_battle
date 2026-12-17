extends RefCounted

# Small one-shot effects built in code so they need no extra files.

# A puff of glowing bits that frees itself when done.
static func puff(host: Node, spot: Vector3, tint: Color, count: int) -> void:
	var bits := CPUParticles3D.new()
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * 0.12
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint
	paint.vertex_color_use_as_albedo = true
	cube.material = paint
	bits.mesh = cube
	bits.amount = count
	bits.one_shot = true
	bits.explosiveness = 0.95
	bits.lifetime = 0.7
	bits.direction = Vector3.UP
	bits.spread = 70.0
	bits.initial_velocity_min = 2.0
	bits.initial_velocity_max = 4.5
	bits.gravity = Vector3(0, -9.0, 0)
	bits.scale_amount_min = 0.5
	bits.scale_amount_max = 1.2
	host.add_child(bits)
	bits.global_position = spot
	bits.emitting = true
	bits.finished.connect(bits.queue_free)

# A glowing orb with a light and a short trail, for the costly card.
static func fire_orb() -> Node3D:
	var orb := Node3D.new()
	var core := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.28
	ball.height = 0.56
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(1.0, 0.35, 0.08)
	paint.emission_enabled = true
	paint.emission = Color(1.0, 0.28, 0.04)
	paint.emission_energy_multiplier = 2.0
	ball.material = paint
	core.mesh = ball
	orb.add_child(core)
	var shine := OmniLight3D.new()
	shine.light_color = Color(1.0, 0.6, 0.25)
	shine.light_energy = 3.0
	shine.omni_range = 4.0
	orb.add_child(shine)
	var trail := CPUParticles3D.new()
	var bead := SphereMesh.new()
	bead.radius = 0.1
	bead.height = 0.2
	bead.material = paint
	trail.mesh = bead
	trail.amount = 24
	trail.lifetime = 0.35
	trail.local_coords = false
	trail.gravity = Vector3(0, 1.0, 0)
	trail.scale_amount_min = 0.4
	trail.scale_amount_max = 1.0
	orb.add_child(trail)
	return orb
