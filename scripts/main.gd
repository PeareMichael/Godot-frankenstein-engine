extends Node3D
## Deterministic low-poly island, ocean, lightweight vegetation and physics props.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TOUCH_HUD_SCRIPT = preload("res://scripts/touch_hud.gd")
const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/survival_interactable.gd")
const ISLAND_RADIUS := 18.0
const TERRAIN_RINGS := 18
const TERRAIN_SEGMENTS := 48
const TERRAIN_SEED := 3407
const SEA_LEVEL := 0.0

func _ready() -> void:
	_build_environment()
	_build_island()
	_build_ocean()
	_build_surface_life()
	_build_pond()
	_build_props()
	_build_survival_world()
	var player: CharacterBody3D = PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0.0, _terrain_height(Vector2.ZERO) + 0.04, 0.0)
	var resources := Node.new()
	resources.name = "ActorResources"
	resources.set_script(RESOURCE_SCRIPT)
	player.add_child(resources)
	add_child(player)
	if DisplayServer.is_touchscreen_available():
		var touch_hud := CanvasLayer.new()
		touch_hud.set_script(TOUCH_HUD_SCRIPT)
		add_child(touch_hud)
		touch_hud.call("setup", player)
	_add_reticle()
	_print_island_diagnostics(player)

func _physics_process(_delta: float) -> void:
	pass

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "WorldEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.25, 0.43)
	sky_material.sky_horizon_color = Color(0.58, 0.72, 0.79)
	sky_material.ground_bottom_color = Color(0.10, 0.14, 0.18)
	sky_material.ground_horizon_color = Color(0.48, 0.57, 0.56)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.68, 0.76)
	environment.ambient_light_energy = 0.8
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.72, 0.79)
	environment.fog_density = 0.006
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _terrain_height(point: Vector2) -> float:
	var radial := clampf(point.length() / ISLAND_RADIUS, 0.0, 1.0)
	var inland := clampf((1.0 - radial) / 0.24, 0.0, 1.0)
	var beach_ramp := clampf((radial - 0.78) / 0.22, 0.0, 1.0)
	beach_ramp = beach_ramp * beach_ramp * (3.0 - 2.0 * beach_ramp)
	var hills := 0.62 * exp(-((point - Vector2(-4.0, -2.0)).length_squared()) / 42.0)
	hills += 0.48 * exp(-((point - Vector2(5.0, 3.0)).length_squared()) / 30.0)
	hills += 0.30 * exp(-((point - Vector2(1.0, -7.0)).length_squared()) / 22.0)
	var gentle := (sin(point.x * 0.31) * cos(point.y * 0.27) + sin((point.x + point.y) * 0.19)) * 0.12 * inland
	return -0.28 + 0.78 * (1.0 - beach_ramp) + hills * inland + gentle

func _build_island() -> void:
	var island := StaticBody3D.new()
	island.name = "IslandTerrain"
	island.add_to_group("island")
	var vertices := PackedVector3Array()
	vertices.append(Vector3(0.0, _terrain_height(Vector2.ZERO), 0.0))
	for ring in range(1, TERRAIN_RINGS + 1):
		var radial := float(ring) / float(TERRAIN_RINGS)
		for segment in range(TERRAIN_SEGMENTS):
			var angle := TAU * float(segment) / float(TERRAIN_SEGMENTS)
			var point := Vector2(cos(angle), sin(angle)) * (ISLAND_RADIUS * radial)
			vertices.append(Vector3(point.x, _terrain_height(point), point.y))
	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for segment in range(TERRAIN_SEGMENTS):
		_add_terrain_triangle(surface_tool, faces, vertices[0], vertices[1 + segment], vertices[1 + ((segment + 1) % TERRAIN_SEGMENTS)])
	for ring in range(1, TERRAIN_RINGS):
		var ring_start := 1 + (ring - 1) * TERRAIN_SEGMENTS
		var next_start := ring_start + TERRAIN_SEGMENTS
		for segment in range(TERRAIN_SEGMENTS):
			var next := (segment + 1) % TERRAIN_SEGMENTS
			var a := ring_start + segment
			var b := next_start + segment
			var c := next_start + next
			var d := ring_start + next
			_add_terrain_triangle(surface_tool, faces, vertices[a], vertices[b], vertices[c])
			_add_terrain_triangle(surface_tool, faces, vertices[a], vertices[c], vertices[d])
	surface_tool.generate_normals()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "ProceduralIslandMesh"
	mesh_instance.mesh = surface_tool.commit()
	var terrain_material := StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 1.0
	mesh_instance.material_override = terrain_material
	island.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	collision.name = "IslandCollision"
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	collision.shape = shape
	island.add_child(collision)
	add_child(island)

func _add_terrain_triangle(tool: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).dot(Vector3.UP) < 0.0:
		var swap := b
		b = c
		c = swap
	var centre := (a + b + c) / 3.0
	var radial := Vector2(centre.x, centre.z).length() / ISLAND_RADIUS
	var color := Color(0.24, 0.40, 0.22)
	if radial > 0.80:
		color = Color(0.72, 0.64, 0.43)
	elif centre.y > 1.05:
		color = Color(0.34, 0.39, 0.30)
	tool.set_color(color)
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)

func _build_ocean() -> void:
	var ocean := MeshInstance3D.new()
	ocean.name = "SurroundingOcean"
	ocean.add_to_group("ocean")
	var plane := PlaneMesh.new()
	plane.size = Vector2(180.0, 180.0)
	ocean.mesh = plane
	ocean.position.y = SEA_LEVEL - 0.08
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.24, 0.38)
	material.roughness = 0.32
	material.metallic = 0.12
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	ocean.material_override = material
	add_child(ocean)

func _build_surface_life() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = TERRAIN_SEED
	var trunk_material := _make_material(Color(0.28, 0.19, 0.12))
	var leaf_material := _make_material(Color(0.20, 0.42, 0.22))
	var bush_material := _make_material(Color(0.30, 0.52, 0.25))
	var rock_material := _make_material(Color(0.43, 0.47, 0.46))
	var grass_material := _make_material(Color(0.43, 0.61, 0.30))
	for i in range(28):
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(0.03, 0.70)) * ISLAND_RADIUS
		var point := Vector2(cos(angle), sin(angle)) * radius
		var height := _terrain_height(point)
		var choice := rng.randi_range(0, 3)
		if choice == 0:
			var trunk := MeshInstance3D.new()
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.09
			trunk_mesh.bottom_radius = 0.14
			trunk_mesh.height = 0.72
			trunk.mesh = trunk_mesh
			trunk.material_override = trunk_material
			trunk.position = Vector3(point.x, height + 0.36, point.y)
			add_child(trunk)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 0.43
			crown_mesh.height = 0.78
			crown.mesh = crown_mesh
			crown.material_override = leaf_material
			crown.position = Vector3(point.x, height + 0.88, point.y)
			add_child(crown)
		elif choice == 1:
			var bush := MeshInstance3D.new()
			var bush_mesh := SphereMesh.new()
			bush_mesh.radius = 0.28
			bush_mesh.height = 0.42
			bush.mesh = bush_mesh
			bush.material_override = bush_material
			bush.position = Vector3(point.x, height + 0.18, point.y)
			add_child(bush)
		elif choice == 2:
			var rock := MeshInstance3D.new()
			var rock_mesh := SphereMesh.new()
			rock_mesh.radius = 0.24
			rock_mesh.height = 0.30
			rock.mesh = rock_mesh
			rock.material_override = rock_material
			rock.position = Vector3(point.x, height + 0.13, point.y)
			rock.scale = Vector3(1.3, 0.8, 0.9)
			add_child(rock)
		else:
			var grass := MeshInstance3D.new()
			var grass_mesh := PrismMesh.new()
			grass_mesh.size = Vector3(0.22, 0.34, 0.18)
			grass.mesh = grass_mesh
			grass.material_override = grass_material
			grass.position = Vector3(point.x, height + 0.15, point.y)
			add_child(grass)

func _build_pond() -> void:
	var point := Vector2(-4.0, -2.0)
	var pond := MeshInstance3D.new()
	pond.name = "DecorativePond"
	var disk := CylinderMesh.new()
	disk.top_radius = 1.05
	disk.bottom_radius = 1.05
	disk.height = 0.025
	disk.radial_segments = 20
	pond.mesh = disk
	var water := _make_material(Color(0.12, 0.43, 0.62))
	water.metallic = 0.08
	water.roughness = 0.28
	pond.material_override = water
	pond.position = Vector3(point.x, _terrain_height(point) + 0.045, point.y)
	add_child(pond)

func _build_props() -> void:
	var colors := [Color(0.82, 0.45, 0.25), Color(0.28, 0.55, 0.72), Color(0.78, 0.68, 0.32), Color(0.45, 0.68, 0.38)]
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var point := Vector2(cos(angle), sin(angle)) * 4.0
		var body := RigidBody3D.new()
		body.name = "Grabbable_%02d" % i
		body.add_to_group("grabbable")
		body.position = Vector3(point.x, _terrain_height(point) + 0.55, point.y)
		body.mass = 0.8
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


func _build_survival_world() -> void:
	# A small, ready-to-use camp sits beside the starting area.
	var camp_point := Vector2(2.8, 1.8)
	var camp := _new_interactable("campfire", "campfire_start", camp_point)
	var fire_mesh := MeshInstance3D.new()
	var flame := SphereMesh.new()
	flame.radius = 0.28
	flame.height = 0.62
	fire_mesh.mesh = flame
	fire_mesh.position.y = 0.36
	fire_mesh.material_override = _make_material(Color(1.0, 0.34, 0.06))
	camp.add_child(fire_mesh)
	var fire_light := OmniLight3D.new()
	fire_light.position.y = 0.55
	fire_light.light_color = Color(1.0, 0.42, 0.12)
	fire_light.light_energy = 0.65
	fire_light.omni_range = 4.0
	camp.add_child(fire_light)
	_add_camp_prop(camp_point + Vector2(1.1, 0.2), Vector3(0.9, 0.22, 0.28), Color(0.32, 0.19, 0.10), "LogSeat")
	_add_camp_prop(camp_point + Vector2(-0.9, -0.2), Vector3(0.8, 0.18, 0.5), Color(0.48, 0.38, 0.25), "Bedroll")
	# A shoreline marker is visible and targetable from the beach.
	var fish_point := Vector2(16.0, 0.0)
	var fishing := _new_interactable("fishing_spot", "shore_fishing_spot", fish_point)
	var ripple := MeshInstance3D.new()
	var ripple_mesh := CylinderMesh.new()
	ripple_mesh.top_radius = 0.62
	ripple_mesh.bottom_radius = 0.62
	ripple_mesh.height = 0.025
	ripple.mesh = ripple_mesh
	ripple.position.y = 0.10
	ripple.material_override = _make_material(Color(0.10, 0.48, 0.68))
	fishing.add_child(ripple)
	# Two harvestable trees with clear, stable world identities.
	_new_harvest_tree(Vector2(-3.0, 4.0), "harvest_tree_oak_01")
	_new_harvest_tree(Vector2(4.0, -4.0), "harvest_tree_oak_02")

func _new_interactable(kind: String, object_id: String, point: Vector2) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.set_script(INTERACTABLE_SCRIPT)
	body.set("stable_id", object_id)
	body.set("interaction_kind", kind)
	body.name = object_id
	body.position = Vector3(point.x, _terrain_height(point), point.y)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.9
	collision.shape = shape
	collision.position.y = 0.45
	body.add_child(collision)
	add_child(body)
	return body

func _new_harvest_tree(point: Vector2, object_id: String) -> void:
	var tree := _new_interactable("harvest_tree", object_id, point)
	tree.add_to_group("harvestable_tree")
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.18
	trunk_mesh.height = 1.2
	trunk.mesh = trunk_mesh
	trunk.position.y = 0.6
	trunk.material_override = _make_material(Color(0.30, 0.19, 0.11))
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.68
	crown_mesh.height = 1.0
	crown.mesh = crown_mesh
	crown.position.y = 1.45
	crown.material_override = _make_material(Color(0.16, 0.39, 0.18))
	tree.add_child(crown)

func _add_camp_prop(point: Vector2, dimensions: Vector3, color: Color, object_name: String) -> void:
	var prop := MeshInstance3D.new()
	prop.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	prop.mesh = mesh
	prop.position = Vector3(point.x, _terrain_height(point) + dimensions.y * 0.5, point.y)
	prop.material_override = _make_material(color)
	add_child(prop)

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material

func _add_reticle() -> void:
	var overlay := CanvasLayer.new()
	var reticle := Label.new()
	reticle.text = "+"
	reticle.add_to_group("interaction_reticle")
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

func _print_island_diagnostics(player: CharacterBody3D) -> void:
	if OS.is_debug_build():
		var rig := player.get_node("CharacterVisual/HumanoidSkeleton") as Skeleton3D
		print("GEN7 WORLD: island_radius=%.1f player_spawn=(%.2f, %.2f, %.2f) camera_fov=%.1f terrain_rings=%d segments=%d skeleton_bones=%d" % [ISLAND_RADIUS, player.global_position.x, player.global_position.y, player.global_position.z, player.camera.fov, TERRAIN_RINGS, TERRAIN_SEGMENTS, rig.get_bone_count()])
