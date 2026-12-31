extends CharacterBody3D
## Planet-relative first-person controller with responsive movement and physical carrying.

@export var move_speed: float = 4.5
@export var jump_speed: float = 4.0
@export var look_sensitivity: float = 0.0025
@export var carry_distance: float = 2.0
@export var throw_strength: float = 7.0
@export var planet_radius: float = 12.0
@export var ground_acceleration: float = 18.0
@export var ground_deceleration: float = 24.0
@export var air_acceleration: float = 8.0
@export var air_deceleration: float = 3.0
@export var carry_spring_strength: float = 28.0
@export var carry_damping: float = 8.0
@export var carry_max_acceleration: float = 55.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

var held_body: RigidBody3D
var control_mode := "dpad"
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
	# Keep the capsule attached to the curved surface while traversing triangle seams.
	floor_snap_length = 0.45
	floor_constant_speed = true

func _process(_delta: float) -> void:
	var reticle := get_tree().get_first_node_in_group("interaction_reticle") as Label
	if reticle == null:
		return
	if is_instance_valid(held_body):
		reticle.text = "+"
		reticle.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28))
	elif interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target is RigidBody3D and target.is_in_group("grabbable"):
			reticle.add_theme_color_override("font_color", Color(0.35, 1.0, 0.48))
		else:
			reticle.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	else:
		reticle.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))

func set_control_mode(mode: String) -> void:
	control_mode = "dpad" if mode == "dpad" else "swipe"
	_reset_touch_state()
	_release_movement_actions()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_touch_state()
		_release_movement_actions()

func _reset_touch_state() -> void:
	swipe_move = Vector2.ZERO
	movement_touch_id = -1
	look_touch_id = -1

func _release_movement_actions() -> void:
	Input.action_release("move_forward")
	Input.action_release("move_back")
	Input.action_release("move_left")
	Input.action_release("move_right")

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
	var grounded := is_on_floor()
	var tangent_velocity := _calculate_tangent_velocity(velocity.slide(radial_up), direction, delta, grounded)

	var vertical_speed := velocity.dot(radial_up)
	if grounded:
		vertical_speed = maxf(vertical_speed, 0.0)
	else:
		vertical_speed -= gravity_strength * delta
	if Input.is_action_just_pressed("jump") and grounded:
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
		_update_held_body()

func _calculate_tangent_velocity(current: Vector3, direction: Vector3, delta: float, grounded: bool) -> Vector3:
	var acceleration := ground_acceleration if grounded else air_acceleration
	var deceleration := ground_deceleration if grounded else air_deceleration
	var target := direction * move_speed
	var rate := acceleration if direction.length_squared() > 0.001 else deceleration
	return current.move_toward(target, rate * delta)

func _update_held_body() -> void:
	if not is_instance_valid(held_body):
		held_body = null
		return
	var target_position := camera.global_position + (-camera.global_basis.z * carry_distance)
	var position_error := target_position - held_body.global_position
	var desired_acceleration := position_error * carry_spring_strength - held_body.linear_velocity * carry_damping
	desired_acceleration = desired_acceleration.limit_length(carry_max_acceleration)
	held_body.apply_central_force(desired_acceleration * held_body.mass)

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
	if candidate is RigidBody3D and candidate.is_in_group("grabbable") and not candidate.freeze:
		held_body = candidate
		held_body.add_collision_exception_with(self)

func _release_held_body() -> RigidBody3D:
	var body := held_body
	held_body = null
	if is_instance_valid(body):
		body.remove_collision_exception_with(self)
	return body

func _drop_held() -> void:
	var body := _release_held_body()
	if is_instance_valid(body):
		body.sleeping = false

func _throw_held() -> void:
	var body := _release_held_body()
	if is_instance_valid(body):
		body.sleeping = false
		body.apply_central_impulse(-camera.global_basis.z * throw_strength)
