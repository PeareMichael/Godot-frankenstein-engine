extends Node3D
## Deterministic, lightweight miniature living planet and physics props.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TOUCH_HUD_SCRIPT = preload("res://scripts/touch_hud.gd")
const PLANET_RADIUS := 12.0
const PLANET_GRAVITY := 9.8
const TERRAIN_SEED := 3407
const TERRAIN_RINGS := 16
const TERRAIN_SEGMENTS := 32
const TERRAIN_AMPLITUDE := 0.24

var terrain_surface_radius := PLANET_RADIUS

func _ready() -> void:
	_build_environment()
	_build_planet()
	_build_surface_life()
	_build_pond()
	_build_props()
	var player: CharacterBody3D = PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0.0, terrain_surface_radius + 0.035, 0.0)
	add_child(player)
	if DisplayServer.is_touchscreen_available():
		var touch_hud := CanvasLayer.new()
		touch_hud.set_script(TOUCH_HUD_SCRIPT)
		add_child(touch_hud)
		touch_hud.call("setup", player)
	_add_reticle()
	_print_planet_diagnostics(player)

func _physics_process(_delta: float) -> void:
	for item in get_tree().get_nodes_in_group("grabbable"):
		if item is RigidBody3D and not item.freeze:
			var radial_down: Vector3 = -item.global_position.normalized()
			item.apply_central_force(radial_down * PLANET_GRAVITY * item.mass)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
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
	# Lightweight depth haze: supported by the Compatibility renderer, with no volumetrics.
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.72, 0.79)
	environment.fog_density = 0.006
	environment.fog_depth_enabled = true
	environment.fog_depth_begin = 9.0
	environment.fog_depth_end = 36.0
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _terrain_height(normal: Vector3) -> float:
	var wave := sin(normal.x * 8.0 + normal.z * 3.0) * 0.42
	wave += cos(normal.z * 9.0 - normal.y * 4.0) * 0.32
	wave += sin(normal.y * 11.0 + normal.x * 5.0) * 0.26
	return wave * TERRAIN_AMPLITUDE

func _surface_point(normal: Vector3, extra_height: float = 0.0) -> Vector3:
	return normal.normalized() * (PLANET_RADIUS + _terrain_height(normal.normalized()) + extra_height)

func _build_planet() -> void:
	var planet := StaticBody3D.new()
	planet.name = "SmallPlanet"
	planet.add_to_group("planet")
	var surface := _create_terrain_mesh()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "ProceduralTerrain"
	mesh_instance.mesh = surface.mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.25, 0.43, 0.25)
	material.roughness = 1.0
	material.vertex_color_use_as_albedo = true
	mesh_instance.material_override = material
	planet.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	collision.name = "TerrainCollision"
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(surface.faces)
	collision.shape = shape
	planet.add_child(collision)
	add_child(planet)

func _create_terrain_mesh() -> Dictionary:
	var vertices := PackedVector3Array()
	for ring in range(TERRAIN_RINGS + 1):
		var latitude := PI * float(ring) / float(TERRAIN_RINGS)
		for segment in range(TERRAIN_SEGMENTS + 1):
			var longitude := TAU * float(segment) / float(TERRAIN_SEGMENTS)
			var normal := Vector3(sin(latitude) * cos(longitude), cos(latitude), sin(latitude) * sin(longitude))
			vertices.append(_surface_point(normal))
	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for ring in range(TERRAIN_RINGS):
		for segment in range(TERRAIN_SEGMENTS):
			var a := ring * (TERRAIN_SEGMENTS + 1) + segment
			var b := a + TERRAIN_SEGMENTS + 1
			var c := b + 1
			var d := a + 1
			_add_outward_triangle(surface_tool, faces, vertices[a], vertices[b], vertices[c])
			_add_outward_triangle(surface_tool, faces, vertices[a], vertices[c], vertices[d])
	surface_tool.generate_normals()
	var generated := surface_tool.commit()
	return {"mesh": generated, "faces": faces}

func _add_outward_triangle(tool: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).length_squared() < 0.00000001:
		return
	if (b - a).cross(c - a).dot((a + b + c) / 3.0) < 0.0:
		var swap := b
		b = c
		c = swap
	tool.set_color(Color(0.30, 0.48, 0.27))
	tool.add_vertex(a)
	tool.set_color(Color(0.24, 0.41, 0.23))
	tool.add_vertex(b)
	tool.set_color(Color(0.34, 0.50, 0.28))
	tool.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)

func _build_surface_life() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = TERRAIN_SEED
	var trunk_material := _make_material(Color(0.28, 0.19, 0.12))

	var leaf_material := _make_material(Color(0.20, 0.42, 0.22))
	var bush_material := _make_material(Color(0.30, 0.52, 0.25))
	var rock_material := _make_material(Color(0.43, 0.47, 0.46))
	var grass_material := _make_material(Color(0.43, 0.61, 0.30))
	for i in range(28):
		var normal := _random_surface_normal(rng)
		var point := _surface_point(normal, 0.035)
		var basis := _surface_basis(normal)
		var choice := rng.randi_range(0, 3)
		if choice == 0:
			var trunk := MeshInstance3D.new()
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.09
			trunk_mesh.bottom_radius = 0.14
			trunk_mesh.height = 0.72
			trunk.mesh = trunk_mesh
			trunk.material_override = trunk_material
			trunk.position = point + normal * 0.36
			trunk.basis = basis
			add_child(trunk)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 0.43
			crown_mesh.height = 0.78
			crown.mesh = crown_mesh
			crown.material_override = leaf_material
			crown.position = point + normal * 0.88
			crown.basis = basis
			add_child(crown)
		elif choice == 1:
			var bush := MeshInstance3D.new()
			var bush_mesh := SphereMesh.new()
			bush_mesh.radius = 0.28
			bush_mesh.height = 0.42
			bush.mesh = bush_mesh
			bush.material_override = bush_material
			bush.position = point + normal * 0.18
			bush.basis = basis
			add_child(bush)
		elif choice == 2:
			var rock := MeshInstance3D.new()
			var rock_mesh := SphereMesh.new()
			rock_mesh.radius = 0.24
			rock_mesh.height = 0.30
			rock.mesh = rock_mesh
			rock.material_override = rock_material
			rock.position = point + normal * 0.13
			rock.scale = Vector3(1.3, 0.8, 0.9)
			rock.basis = basis
			add_child(rock)
		else:
			var grass := MeshInstance3D.new()
			var grass_mesh := PrismMesh.new()
			grass_mesh.size = Vector3(0.22, 0.34, 0.18)
			grass.mesh = grass_mesh
			grass.material_override = grass_material
			grass.position = point + normal * 0.15
			grass.basis = basis
			add_child(grass)

func _random_surface_normal(rng: RandomNumberGenerator) -> Vector3:
	var y := rng.randf_range(-0.78, 0.92)
	var angle := rng.randf_range(0.0, TAU)
	var horizontal := sqrt(maxf(0.0, 1.0 - y * y))
	return Vector3(cos(angle) * horizontal, y, sin(angle) * horizontal).normalized()

func _surface_basis(normal: Vector3) -> Basis:
	var tangent := Vector3.FORWARD.cross(normal)
	if tangent.length_squared() < 0.001:
		tangent = Vector3.RIGHT.cross(normal)
	tangent = tangent.normalized()
	return Basis(tangent, normal, tangent.cross(normal).normalized()).orthonormalized()

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material

func _build_pond() -> void:
	var normal := Vector3(0.24, 0.91, 0.34).normalized()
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
	pond.position = _surface_point(normal, 0.045)
	pond.basis = _surface_basis(normal)
	add_child(pond)

func _build_props() -> void:
	var colors := [Color(0.82, 0.45, 0.25), Color(0.28, 0.55, 0.72), Color(0.78, 0.68, 0.32), Color(0.45, 0.68, 0.38)]
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var normal := Vector3(cos(angle) * 0.82, 0.52, sin(angle) * 0.82).normalized()
		var body := RigidBody3D.new()
		body.name = "Grabbable_%02d" % i
		body.add_to_group("grabbable")
		body.position = _surface_point(normal, 0.55)
		body.basis = _surface_basis(normal)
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

func _print_planet_diagnostics(player: CharacterBody3D) -> void:
	if not OS.is_debug_build():
		return
	var eye_radius := player.camera.global_position.length()
	var horizon_distance := sqrt(maxf(0.0, eye_radius * eye_radius - PLANET_RADIUS * PLANET_RADIUS))
	print("GEN5 WORLD: radius=%.2f centre=%s player_radial=%.2f theoretical_horizon=%.2fm terrain_rings=%d segments=%d" % [PLANET_RADIUS, Vector3.ZERO, player.global_position.length(), horizon_distance, TERRAIN_RINGS, TERRAIN_SEGMENTS])
