extends CharacterBody3D
## Small deterministic autonomous resident; uses the same interactable contract as the player.

const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const GRAVITY := 9.8
const MOVE_SPEED := 1.9
const INTERACTION_DISTANCE := 2.1
const HUNGER_DRAIN := 1.1
const SEEK_THRESHOLD := 65.0
const SCAN_INTERVAL := 1.25

var hunger := 42.0
var state := "idle"
var target: Node3D
var held_body: RigidBody3D
var _scan_clock := 0.0
var _eat_clock := 0.0
var _resources: Node
var _nameplate: Label3D
var _status_clock := 0.0

func _ready() -> void:
	add_to_group("autonomous_ai")
	_resources = Node.new()
	_resources.name = "ActorResources"
	_resources.set_script(RESOURCE_SCRIPT)
	add_child(_resources)
	var visual_scene := load("res://scenes/character_visual.tscn") as PackedScene
	if visual_scene != null:
		add_child(visual_scene.instantiate())
	_nameplate = Label3D.new()
	_nameplate.name = "ResidentStatus"
	_nameplate.text = "Hungry resident"
	_nameplate.position = Vector3(0.0, 2.35, 0.0)
	_nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_nameplate.font_size = 30
	_nameplate.pixel_size = 0.004
	add_child(_nameplate)
	up_direction = Vector3.UP
	floor_snap_length = 0.3

func _process(delta: float) -> void:
	hunger = maxf(0.0, hunger - HUNGER_DRAIN * delta)
	_scan_clock += delta
	if state == "idle" and hunger <= SEEK_THRESHOLD:
		state = "seek_food"
	if state == "seek_food":
		if not is_instance_valid(target) or _scan_clock >= SCAN_INTERVAL:
			_scan_clock = 0.0
			_select_food()
		if is_instance_valid(target):
			_move_to_food(delta)
	elif state == "collect_food":
		_collect_food_target()
	elif state == "eat":
		_eat_clock += delta
		if _eat_clock >= 0.8:
			_eat_clock = 0.0
			if bool(_resources.call("consume", "fruit")):
				hunger = minf(100.0, hunger + 32.0)
			state = "idle" if hunger > SEEK_THRESHOLD else "seek_food"
	_status_clock += delta
	if _nameplate != null and _status_clock >= 0.5:
		_status_clock = 0.0
		_nameplate.text = "Resident  •  %s  •  %d%%" % [state.to_upper(), roundi(hunger)]

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.1
	move_and_slide()

func _select_food() -> void:
	target = null
	var best_distance := INF
	for candidate in get_tree().get_nodes_in_group("survival_interactables"):
		if not is_instance_valid(candidate) or candidate.get("interaction_kind") != "fruit_tree":
			continue
		if not bool(candidate.call("can_interact", self)):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			target = candidate
	if target == null:
		state = "idle"
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED)

func _move_to_food(delta: float) -> void:
	if not is_instance_valid(target):
		state = "seek_food"
		return
	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= INTERACTION_DISTANCE:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 2.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * 2.0 * delta)
		state = "collect_food"
		return
	var direction := offset / maxf(distance, 0.001)
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	rotation.y = atan2(-direction.x, -direction.z)


func _collect_food_target() -> void:
	if not is_instance_valid(target):
		state = "seek_food"
		return
	if not bool(target.call("can_interact", self)) or not bool(target.call("interact", self)):
		target = null
		state = "seek_food"
		return
	state = "eat"
	_eat_clock = 0.0
