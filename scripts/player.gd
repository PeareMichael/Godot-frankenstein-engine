extends CharacterBody3D
## Minimal first-person controller with grab, carry, drop and throw.
## Kept isolated so another movement/interaction implementation can replace it.

@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.0025
@export var carry_distance: float = 2.0
@export var throw_strength: float = 7.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

var held_body: RigidBody3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	if not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	if event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.35:
			_apply_look(event.relative)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	head.rotate_x(-relative.y * mouse_sensitivity)
	head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))

func touch_jump() -> void:
	if is_on_floor():
		velocity.y = jump_velocity

func touch_interact() -> void:
	_toggle_grab()

func touch_throw() -> void:
	if is_instance_valid(held_body):
		_throw_held()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction.length_squared() > 0.0:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		_toggle_grab()
	if Input.is_action_just_pressed("throw_object") and is_instance_valid(held_body):
		_throw_held()
	if is_instance_valid(held_body):
		held_body.global_position = camera.global_position + (-camera.global_basis.z * carry_distance)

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
