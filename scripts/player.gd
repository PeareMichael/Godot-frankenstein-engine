extends CharacterBody3D
## Planet-relative first-person controller. No visible avatar is required.

@export var move_speed: float = 4.5
@export var jump_speed: float = 4.0
@export var look_sensitivity: float = 0.0025
@export var carry_distance: float = 2.0
@export var throw_strength: float = 7.0
@export var planet_radius: float = 12.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

var held_body: RigidBody3D
var control_mode := "swipe"
var movement_touch_id := -1
var look_touch_id := -1
var movement_origin := Vector2.ZERO
var swipe_move := Vector2.ZERO
var gravity_strength: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var planet_center := Vector3.ZERO

func _ready() -> void:
	add_to_group("player")
	if not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	up_direction = (global_position - planet_center).normalized()

func set_control_mode(mode: String) -> void:
	control_mode = "dpad" if mode == "dpad" else "swipe"
	swipe_move = Vector2.ZERO
	movement_touch_id = -1

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	elif event is InputEventScreenTouch:
		var width := get_viewport().get_visible_rect().size.x
		if event.pressed:
			if control_mode == "swipe" and event.position.x < width * 0.45 and movement_touch_id == -1:
				movement_touch_id = event.index
				movement_origin = event.position
				swipe_move = Vector2.ZERO
			elif event.position.x >= width * 0.45 and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == movement_touch_id:
				movement_touch_id = -1
				swipe_move = Vector2.ZERO
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == movement_touch_id and control_mode == "swipe":
			swipe_move = ((event.position - movement_origin) / 90.0).limit_length(1.0)
		elif event.index == look_touch_id:
			_apply_look(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * look_sensitivity)
	head.rotate_x(-relative.y * look_sensitivity)
	head.rotation.x = clampf(head.rotation.x, deg_to_rad(-82.0), deg_to_rad(82.0))

func touch_jump() -> void:
	if is_on_floor():
		velocity += up_direction * jump_speed

func touch_interact() -> void:
	_toggle_grab()

func touch_throw() -> void:
	if is_instance_valid(held_body):
		_throw_held()

func _physics_process(delta: float) -> void:
	var radial_up := (global_position - planet_center).normalized()
	if radial_up.length_squared() < 0.5:
		radial_up = Vector3.UP
	up_direction = radial_up
	_align_to_surface(radial_up)

	var input_vector := swipe_move if control_mode == "swipe" else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var local_direction := Vector3(input_vector.x, 0.0, input_vector.y)
	var direction := (global_basis * local_direction).slide(radial_up).normalized()
	var tangent_velocity := velocity.slide(radial_up)
	if direction.length_squared() > 0.001:
		tangent_velocity = direction * move_speed
	else:
		tangent_velocity = tangent_velocity.move_toward(Vector3.ZERO, move_speed * 5.0 * delta)

	var vertical_speed := velocity.dot(radial_up)
	if is_on_floor():
		vertical_speed = maxf(vertical_speed, 0.0)
	else:
		vertical_speed -= gravity_strength * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		vertical_speed = jump_speed

	velocity = tangent_velocity + radial_up * vertical_speed
	move_and_slide()

	radial_up = (global_position - planet_center).normalized()
	up_direction = radial_up
	_align_to_surface(radial_up)

	if Input.is_action_just_pressed("interact"):
		_toggle_grab()
	if Input.is_action_just_pressed("throw_object") and is_instance_valid(held_body):
		_throw_held()
	if is_instance_valid(held_body):
		held_body.global_position = camera.global_position + (-camera.global_basis.z * carry_distance)

func _align_to_surface(target_up: Vector3) -> void:
	var current_up := global_basis.y.normalized()
	var alignment := Quaternion(current_up, target_up)
	global_basis = Basis(alignment) * global_basis

func _toggle_grab() -> void:
	if is_instance_valid(held_body):
		_drop_held()
		return
	interaction_ray.force_raycast_update()
	if not interaction_ray.is_colliding():
		return
	var candidate := interaction_ray.get_collider()
	if candidate is RigidBody3D and candidate.is_in_group("grabbable"):
		held_body = candidate
		held_body.freeze = true
		held_body.linear_velocity = Vector3.ZERO
		held_body.angular_velocity = Vector3.ZERO

func _drop_held() -> void:
	if is_instance_valid(held_body):
		held_body.freeze = false
	held_body = null

func _throw_held() -> void:
	var body := held_body
	held_body = null
	if is_instance_valid(body):
		body.freeze = false
		body.apply_central_impulse(-camera.global_basis.z * throw_strength)
