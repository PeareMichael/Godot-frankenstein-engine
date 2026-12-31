extends Node3D
## Lightweight procedural miniature planet and physics props.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TOUCH_HUD_SCRIPT = preload("res://scripts/touch_hud.gd")
const PLANET_RADIUS := 12.0
const PLANET_GRAVITY := 9.8

func _ready() -> void:
	_build_environment()
	_build_planet()
	_build_props()
	var player: CharacterBody3D = PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0.0, PLANET_RADIUS + 0.035, 0.0)
	add_child(player)
	if DisplayServer.is_touchscreen_available():
		var touch_hud := CanvasLayer.new()
		touch_hud.set_script(TOUCH_HUD_SCRIPT)
		add_child(touch_hud)
		touch_hud.call("setup", player)
	_add_reticle()

func _physics_process(_delta: float) -> void:
	# Keep loose physics props attracted to the miniature planet instead of world-down gravity.
	for item in get_tree().get_nodes_in_group("grabbable"):
		if item is RigidBody3D and not item.freeze:
			var radial_down: Vector3 = -item.global_position.normalized()
			item.apply_central_force(radial_down * PLANET_GRAVITY * item.mass)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.68, 0.76)
	environment.ambient_light_energy = 0.75
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
	sun.light_energy = 1.1
	add_child(sun)

func _build_planet() -> void:
	var planet := StaticBody3D.new()
	planet.name = "SmallPlanet"
	planet.add_to_group("planet")
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = PLANET_RADIUS
	sphere.height = PLANET_RADIUS * 2.0
	sphere.radial_segments = 32
	sphere.rings = 16
	mesh_instance.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.22, 0.39, 0.24)
	material.roughness = 1.0
	mesh_instance.material_override = material
	planet.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = PLANET_RADIUS
	collision.shape = shape
	planet.add_child(collision)
	add_child(planet)

	# Small surface patches provide a first sense of scale without expensive terrain.
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var normal := Vector3(cos(angle) * 0.72, 0.68, sin(angle) * 0.72).normalized()
		var patch := MeshInstance3D.new()
		var patch_mesh := SphereMesh.new()
		patch_mesh.radius = 0.65
		patch_mesh.height = 0.22
		patch.mesh = patch_mesh
		var patch_material := StandardMaterial3D.new()
		patch_material.albedo_color = Color(0.29, 0.48, 0.25)
		patch.material_override = patch_material
		patch.position = normal * (PLANET_RADIUS + 0.04)
		patch.basis = Basis.looking_at(normal, Vector3.RIGHT).rotated(Vector3.RIGHT, PI * 0.5)
		add_child(patch)

func _build_props() -> void:
	var colors := [Color(0.82, 0.45, 0.25), Color(0.28, 0.55, 0.72), Color(0.78, 0.68, 0.32), Color(0.45, 0.68, 0.38)]
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var normal := Vector3(cos(angle) * 0.82, 0.52, sin(angle) * 0.82).normalized()
		var body := RigidBody3D.new()
		body.name = "Grabbable_%02d" % i
		body.add_to_group("grabbable")
		body.position = normal * (PLANET_RADIUS + 0.55)
		body.basis = Basis.looking_at(normal, Vector3.RIGHT).rotated(Vector3.RIGHT, PI * 0.5)
		body.mass = 0.8
		body.gravity_scale = 0.0
		var box := BoxMesh.new()
		box.size = Vector3(0.65, 0.65, 0.65)
		var mesh := MeshInstance3D.new()
		mesh.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i % colors.size()]
		mesh.material_override = material
		body.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _add_reticle() -> void:
	var overlay := CanvasLayer.new()
	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_preset(Control.PRESET_CENTER)
	reticle.offset_left = -16.0
	reticle.offset_top = -16.0
	reticle.offset_right = 16.0
	reticle.offset_bottom = 16.0
	reticle.add_theme_font_size_override("font_size", 24)
	overlay.add_child(reticle)
	add_child(overlay)
