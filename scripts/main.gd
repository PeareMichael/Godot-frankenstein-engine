extends Node3D
## Procedural test area: avoids external assets and keeps the first build small.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TOUCH_HUD_SCRIPT = preload("res://scripts/touch_hud.gd")

func _ready() -> void:
	_build_environment()
	_build_floor()
	_build_props()
	var player: CharacterBody3D = PLAYER_SCENE.instantiate() as CharacterBody3D
	player.position = Vector3(0, 0.1, 5)
	add_child(player)
	if DisplayServer.is_touchscreen_available():
		var touch_hud := CanvasLayer.new()
		touch_hud.set_script(TOUCH_HUD_SCRIPT)
		add_child(touch_hud)
		touch_hud.call("setup", player)
	_add_instructions()
	_add_reticle()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.65, 0.75)
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_floor() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(24, 0.5, 24)
	mesh.mesh = plane
	mesh.position.y = -0.25
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.2, 0.19)
	mesh.material_override = material
	floor_body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = plane.size
	collision.shape = shape
	collision.position.y = -0.25
	floor_body.add_child(collision)
	add_child(floor_body)

func _build_props() -> void:
	var colors := [Color(0.9, 0.35, 0.16), Color(0.2, 0.65, 0.9), Color(0.85, 0.72, 0.2), Color(0.45, 0.75, 0.38)]
	for i in range(8):
		var row := int(i / 4.0)
		var body := RigidBody3D.new()
		body.name = "Grabbable_%02d" % i
		body.add_to_group("grabbable")
		body.position = Vector3((i % 4) * 1.35 - 2.0, 0.65 + float(row) * 1.3, -2.0 - float(row) * 0.2)
		body.mass = 1.0
		var box := BoxMesh.new()
		box.size = Vector3(0.8, 0.8, 0.8)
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

func _add_instructions() -> void:
	var hint := Label3D.new()
	hint.text = "WASD move  |  Mouse look  |  Space jump\nE grab / drop  |  Q or left-click throw"
	hint.position = Vector3(0, 2.8, -3.8)
	hint.font_size = 32
	hint.pixel_size = 0.006
	hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(hint)

func _add_reticle() -> void:
	var overlay := CanvasLayer.new()
	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_preset(Control.PRESET_CENTER)
	reticle.offset_left = -16
	reticle.offset_top = -16
	reticle.offset_right = 16
	reticle.offset_bottom = 16
	reticle.add_theme_font_size_override("font_size", 24)
	overlay.add_child(reticle)
	add_child(overlay)
