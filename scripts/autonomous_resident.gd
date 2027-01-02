extends CharacterBody3D
## FRANKENSTEIN: persistent offline AI resident, upgraded from Gen 10.
const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const SURVIVAL_MODEL_SCRIPT = preload("res://scripts/survival_capability_model.gd")
const MATERIAL_EXPERIMENT_SCRIPT = preload("res://scripts/material_experiment_system.gd")
const COGNITIVE_CORE_SCRIPT = preload("res://scripts/frank_cognitive_core.gd")
const PROMPT_CONTEXT_SCRIPT = preload("res://scripts/frank_prompt_context.gd")
const NAVIGATION_STEERING_SCRIPT = preload("res://scripts/autonomous_navigation_steering.gd")
const LITERT_PROVIDER_SCRIPT = preload("res://scripts/frank_litert_language_provider.gd")
const LANGUAGE_UNDERSTANDING_SCRIPT = preload("res://scripts/frank_language_understanding.gd")
const GRAVITY := 9.8
const MOVE_SPEED := 1.9
const INTERACTION_DISTANCE := 2.1
const WORLD_DISCOVERY_RANGE := 42.0
const MEMORY_PATH := "user://frankenstein_memory_gen19.cfg"
const MAX_MEMORIES := 24
const MAX_WORLD_FACTS := 64
var stable_actor_id := "resident_frankenstein_001"
var hunger := 82.0
var hydration := 82.0
var energy := 92.0
var curiosity := 58.0
var survival_status := "alive"
var health := 100.0
var _survival_model: Variant
var _cognitive_core: Variant
var _language_provider: Variant
var _language_understanding: Variant
var _language_request_id := 0
var _active_language_request_id := 0
var is_thinking := false
var _last_player_message := ""
var _last_dialogue_topic := ""
signal local_language_response_ready(request_id: int, response: String)
signal local_language_generation_failed(request_id: int, reason: String)
var _material_experiment: Node
var _passout_clock := 0.0
var _passout_grace_clock := 0.0
var _sleep_clock := 0.0
var _knows_sleep_restores_stamina := false
var _sleep_gain_target := 0.0
var _water_retry_clock := 0.0
var _food_retry_clock := 0.0
var _rest_retry_clock := 0.0
var _travel_watch_clock := 0.0
var _travel_stuck_clock := 0.0
var _travel_recovery_attempts := 0
var _last_travel_position := Vector3.ZERO
var _survival_action_clock := 0.0
const NEED_WARNING := 35.0
const NEED_CRITICAL := 8.0
const PASSOUT_DURATION := 6.0
const SIMULATION_TIMER_EPSILON := 0.000001
const FOOD_RESTORE := 32.0
const WATER_RESTORE := 38.0
const SLEEP_RECOVERY := 5.0
var traits := {"curiosity": 0.72, "caution": 0.64, "sociability": 0.58}
var state := "idle"
var target: Node3D
var held_body: RigidBody3D
var _resources: Node
var _nameplate: Label3D
var _nickname: Label3D
var _speech_bubble: Label3D
var _speech_time := 0.0
var _scan_clock := 1.25
var _think_clock := 0.0
var _reflection_clock := 0.0
var _eat_clock := 0.0
var _save_clock := 0.0
var _explore_clock := 0.0
var _explore_target := Vector3.ZERO
var _memories: Array[Dictionary] = []
var _world_facts: Dictionary = {}
var _learned_facts: Dictionary = {}
var player_name := ""
var _asked_player_name := false
var _social_intro_clock := 2.5
var _rng := RandomNumberGenerator.new()
var _object_interest_cooldown := 0.0
var _object_carry_clock := 0.0
var _object_carry_duration := 1.8
var _held_object_was_frozen := false
var _held_object_direction := Vector3.FORWARD
var _held_object_start := Vector3.ZERO
var _navigation_agent: NavigationAgent3D
var _navigation_goal_active := false
var _navigation_goal_position := Vector3.ZERO
var _navigation_goal_target_id := 0
var _navigation_direction := Vector3.ZERO
var _last_action_cancel_reason := ""

var _action_record: Dictionary = {}
var _action_sequence := 0
var _action_session_id := ""
var _action_history: Array[Dictionary] = []

func _action_family(action_state: String) -> String:
	match action_state:
		"seek_food", "collect_food", "eat":
			return "food"
		"seek_water", "collect_water", "drink":
			return "water"
		"seek_rest", "sleep", "rest":
			return "rest"
		"approach_object", "carry_object":
			return "manipulate"
		_:
			return action_state

func _learning_action_for_state(action_state: String) -> String:
	match action_state:
		"seek_food", "collect_food", "eat":
			return "seek_food"
		"seek_water", "collect_water", "drink":
			return "seek_water"
		"seek_rest", "sleep", "rest":
			return "seek_rest"
		"approach_object", "carry_object":
			return "move_object"
		_:
			return action_state

func _action_timeout_for_state(action_state: String) -> float:
	match action_state:
		"seek_food", "seek_water", "seek_rest", "approach_object", "approach_player":
			return 90.0
		"collect_food", "collect_water", "eat", "drink", "sleep", "rest", "carry_object":
			return 30.0
		"explore":
			return 120.0
		_:
			return 0.0

func _sync_action_lifecycle() -> void:
	var action_state := str(state)
	var active := action_state not in ["idle", "dead", "unconscious"]
	var live_target: Node3D = target if is_instance_valid(target) else null
	var target_id := ""
	var target_name := ""
	if live_target != null:
		target_name = str(live_target.name)
		for property in live_target.get_property_list():
			var property_name := str(property.get("name", ""))
			if property_name in ["stable_id", "stable_object_id", "stable_resource_id"]:
				target_id = str(live_target.get(property_name))
				break
	var family := _action_family(action_state)
	var started_new_action := false
	if not active:
		if not _action_record.is_empty() and str(_action_record.get("status", "")) == "active":
			var terminal_result := "interrupted" if action_state in ["dead", "unconscious"] else ("cancelled" if not _last_action_cancel_reason.is_empty() else str(_action_record.get("result", "completed_unverified")))
			if terminal_result not in ["success", "failure", "interrupted", "cancelled"]:
				terminal_result = "completed_unverified"
			_action_record["status"] = terminal_result
			_action_record["result"] = terminal_result
			_action_record["phase"] = action_state
			_action_record["cancel_reason"] = _last_action_cancel_reason if not _last_action_cancel_reason.is_empty() else str(_action_record.get("outcome_reason", ""))
			_archive_action_record()
		return
	# A supported action keeps its identity while its phase or target is
	# refined (for example seek_food -> collect_food -> eat). Only a new goal
	# family or a terminal prior record starts a new action identity.
	if _action_record.is_empty() or str(_action_record.get("status", "")) != "active" or str(_action_record.get("goal", "")) != family:
		_archive_action_record()
		_action_sequence += 1
		var target_required := action_state in ["seek_food", "collect_food", "seek_water", "collect_water", "seek_rest", "approach_object", "carry_object", "approach_player"]
		_action_record = {
			"action_id": "%s:%d:%s" % [stable_actor_id, _action_sequence, _action_session_id],
			"goal": family,
			"learning_action": _learning_action_for_state(action_state),
			"context_key": _cognitive_context_key(),
			"phase": action_state,
			"status": "active",
			"result": "pending",
			"started_at_unix": Time.get_unix_time_from_system(),
			"started_at_ticks_msec": Time.get_ticks_msec(),
			"elapsed_seconds": 0.0,
			"timeout_seconds": _action_timeout_for_state(action_state),
			"retry_budget": 3,
			"retry_count": _travel_recovery_attempts,
			"target_name": target_name,
			"target_id": target_id,
			"preconditions": {"target_required": target_required, "target_available": live_target != null, "actor_alive": survival_status == "alive"},
			"cancel_reason": ""
		}
		started_new_action = true
	else:
		_action_record["phase"] = action_state
		_action_record["target_name"] = target_name
		_action_record["target_id"] = target_id
		_action_record["elapsed_seconds"] = maxf(0.0, float(Time.get_ticks_msec() - int(_action_record.get("started_at_ticks_msec", Time.get_ticks_msec()))) / 1000.0)
		_action_record["retry_count"] = _travel_recovery_attempts
		_action_record["preconditions"] = {"target_required": action_state in ["seek_food", "collect_food", "seek_water", "collect_water", "seek_rest", "approach_object", "carry_object", "approach_player"], "target_available": live_target != null, "actor_alive": survival_status == "alive"}
	# Bind the originating decision once, when this canonical action is first
	# created. Repeated phase/physics updates must never attach an older action
	# to a newer, unrelated decision cycle.
	if started_new_action and not _cognitive_core.get("decision_cycles").is_empty():
		var latest_cycle: Dictionary = _cognitive_core.get("decision_cycles").back()
		var selected_action := str(latest_cycle.get("selected_action", ""))
		var action_learning_goal := str(_action_record.get("learning_action", _action_record.get("goal", "")))
		if not selected_action.is_empty() and selected_action == action_learning_goal:
			_cognitive_core.call("update_decision_cycle", str(latest_cycle.get("cycle_id", "")), {"action_id": str(_action_record.get("action_id", "")), "dispatch_status": "action_active"})

func _archive_action_record() -> void:
	if _action_record.is_empty() or str(_action_record.get("status", "")) == "active":
		return
	var action_id := str(_action_record.get("action_id", ""))
	if action_id.is_empty():
		return
	for existing in _action_history:
		if str(existing.get("action_id", "")) == action_id:
			return
	_action_history.append(_action_record.duplicate(true))
	_cognitive_core.call("record_terminal_outcome", _action_record, bool(_action_record.get("verified_world_effect", false)))
	while _action_history.size() > 16:
		_action_history.pop_front()

func _record_instant_action_outcome(action_name: String, result: String, reason: String, verified_world_effect: bool, cycle_id: String, target_name: String = "") -> void:
	if result not in ["success", "failure", "interrupted", "cancelled"]:
		return
	_action_sequence += 1
	var action_id := "%s:%d:%s" % [stable_actor_id, _action_sequence, _action_session_id]
	var record := {
		"action_id": action_id,
		"goal": action_name,
		"learning_action": action_name,
		"phase": action_name,
		"status": result,
		"result": result,
		"context_key": _cognitive_context_key(),
		"started_at_unix": Time.get_unix_time_from_system(),
		"completed_at_unix": Time.get_unix_time_from_system(),
		"started_at_ticks_msec": Time.get_ticks_msec(),
		"elapsed_seconds": 0.0,
		"timeout_seconds": 0.0,
		"retry_budget": 0,
		"retry_count": 0,
		"target_name": target_name,
		"target_id": "",
		"cancel_reason": "",
		"preconditions": {"target_available": not target_name.is_empty(), "actor_alive": survival_status == "alive"},
		"outcome_reason": reason,
		"verified_world_effect": verified_world_effect
	}
	_action_history.append(record.duplicate(true))
	if not cycle_id.is_empty():
		_cognitive_core.call("update_decision_cycle", cycle_id, {"action_id": action_id, "selected_action": action_name, "dispatch_status": "action_dispatched"})
	_cognitive_core.call("record_terminal_outcome", record, verified_world_effect)
	if not cycle_id.is_empty():
		_cognitive_core.call("update_decision_cycle", cycle_id, {"dispatch_status": "terminal"})
	while _action_history.size() > 16:
		_action_history.pop_front()

func set_action_result(result: String, reason: String = "", verified_world_effect: bool = false) -> bool:
	if result not in ["success", "failure", "interrupted", "cancelled"]:
		return false
	_sync_action_lifecycle()
	if _action_record.is_empty():
		return false
	_action_record["result"] = result
	_action_record["outcome_reason"] = reason
	_action_record["verified_world_effect"] = verified_world_effect
	if result in ["failure", "interrupted", "cancelled"]:
		_action_record["status"] = result
		_action_record["cancel_reason"] = reason
		_archive_action_record()
	return true

func get_action_history() -> Array[Dictionary]:
	return _action_history.duplicate(true)

func get_action_record() -> Dictionary:
	_sync_action_lifecycle()
	return _action_record.duplicate(true)

func _ready() -> void:
	add_to_group("autonomous_ai")
	add_to_group("frankenstein_resident")
	_navigation_agent = NavigationAgent3D.new()
	_navigation_agent.name = "NavigationAgent3D"
	# Carved production obstacles can leave a small vertical voxel offset at the first waypoint; advance across that height-only gap instead of stalling with zero horizontal direction.
	_navigation_agent.path_desired_distance = 0.6
	# Action approach goals sit just outside an interactable collision footprint.
	# A large target tolerance can mark that offset goal complete while Frank is
	# still outside the authoritative interaction radius of the actual target.
	_navigation_agent.target_desired_distance = 0.2
	_navigation_agent.path_max_distance = 1.5
	_navigation_agent.avoidance_enabled = false
	add_child(_navigation_agent)
	_rng.seed = 110031
	_survival_model = SURVIVAL_MODEL_SCRIPT.new()
	_cognitive_core = COGNITIVE_CORE_SCRIPT.new()
	_language_understanding = LANGUAGE_UNDERSTANDING_SCRIPT.new()
	_language_provider = LITERT_PROVIDER_SCRIPT.new()
	_language_provider.response_ready.connect(_on_local_language_response)
	_language_provider.generation_failed.connect(_on_local_language_failure)
	_material_experiment = Node.new()
	_material_experiment.name = "MaterialExperimentSystem"
	_material_experiment.set_script(MATERIAL_EXPERIMENT_SCRIPT)
	add_child(_material_experiment)
	_resources = Node.new()
	_resources.name = "ActorResources"
	_resources.set_script(RESOURCE_SCRIPT)
	add_child(_resources)
	var visual_scene := load("res://scenes/frankenstein_visual.tscn") as PackedScene
	if visual_scene != null:
		add_child(visual_scene.instantiate())
	_nameplate = Label3D.new()
	_nameplate.name = "ResidentStatus"
	_nameplate.text = "FRANKENSTEIN"
	_nameplate.position = Vector3(0.0, 2.55, 0.0)
	_nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_nameplate.font_size = 34
	_nameplate.pixel_size = 0.0035
	_nameplate.modulate = Color(0.72, 1.0, 0.72)
	add_child(_nameplate)
	_nickname = Label3D.new()
	_nickname.name = "ResidentNickname"
	_nickname.text = "\"Frank\""
	_nickname.position = Vector3(0.0, 2.28, 0.0)
	_nickname.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_nickname.font_size = 25
	_nickname.pixel_size = 0.0035
	add_child(_nickname)
	_speech_bubble = Label3D.new()
	_speech_bubble.name = "SpeechBubble"
	_speech_bubble.position = Vector3(0.0, 3.05, 0.0)
	_speech_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_speech_bubble.font_size = 22
	_speech_bubble.pixel_size = 0.0038
	_speech_bubble.outline_size = 8
	_speech_bubble.outline_modulate = Color(0.12, 0.17, 0.14, 0.95)
	_speech_bubble.modulate = Color(1.0, 1.0, 0.88)
	_speech_bubble.visible = false
	add_child(_speech_bubble)
	up_direction = Vector3.UP
	floor_snap_length = 0.3
	_load_memory()
	_action_session_id = "%d-%d-%d-%d" % [int(Time.get_unix_time_from_system() * 1000.0), OS.get_process_id(), Time.get_ticks_usec(), get_instance_id()]
	_last_travel_position = global_position
	_social_intro_clock = 2.5
	_remember("I woke up alone on a natural island, surrounded by unfamiliar plants, trees, stones and water.")

func _process(delta: float) -> void:
	# Sanitize time once at the simulation boundary. Every clock, action timer,
	# cognition update and movement decision must observe the same valid step.
	delta = maxf(0.0, delta) if is_finite(delta) else 0.0
	_sync_action_lifecycle()
	if survival_status == "dead":
		velocity.x = 0.0
		velocity.z = 0.0
		return
	# Zero health is terminal and must not be revived by the model's passive
	# recovery branch on the next frame.
	if health <= 0.0:
		_die_from_deprivation("I died because my health reached zero.")
		return
	var movement_speed := Vector2(velocity.x, velocity.z).length()
	var survival_result: Dictionary = _survival_model.call("advance", delta, hunger, hydration, energy, movement_speed, state == "carry_object", state == "rest", state == "sleep")
	hunger = float(survival_result.get("hunger", hunger))
	hydration = float(survival_result.get("hydration", hydration))
	energy = float(survival_result.get("stamina", energy))
	health = float(survival_result.get("health", health))
	_water_retry_clock = maxf(0.0, _water_retry_clock - delta)
	_food_retry_clock = maxf(0.0, _food_retry_clock - delta)
	_rest_retry_clock = maxf(0.0, _rest_retry_clock - delta)
	curiosity = minf(100.0, curiosity + 0.08 * delta)
	_object_interest_cooldown = maxf(0.0, _object_interest_cooldown - delta)
	if health <= 0.0:
		_die_from_deprivation("I died because my health reached zero.")
		return
	if hunger <= 0.0 or hydration <= 0.0:
		_die_from_deprivation()
		return
	if survival_status == "unconscious":
		_passout_clock = maxf(0.0, _passout_clock - delta)
		velocity.x = 0.0
		velocity.z = 0.0
		if _passout_clock <= SIMULATION_TIMER_EPSILON:
			survival_status = "alive"
			_passout_grace_clock = 30.0
			state = "idle"
			say("I'm awake... I need food and water. I must find them quickly.")
			_remember("I regained consciousness after passing out from severe hunger or thirst.")
		return
	if _passout_grace_clock > SIMULATION_TIMER_EPSILON:
		_passout_grace_clock = maxf(0.0, _passout_grace_clock - delta)
	else:
		_passout_grace_clock = 0.0
	# Evaluate eligibility after decrementing the grace clock. The tiny timer
	# tolerance prevents floating-point residue from delaying exact boundaries.
	if _passout_grace_clock <= SIMULATION_TIMER_EPSILON and (hunger <= NEED_CRITICAL or hydration <= NEED_CRITICAL):
		_pass_out("My hunger or thirst became overwhelming.")
		return
	_update_social_curiosity(delta)
	_scan_clock += delta
	_think_clock += delta
	_save_clock += delta
	if _speech_time > 0.0:
		_speech_time -= delta
		if _speech_time <= 0.0:
			_speech_bubble.visible = false
	if _scan_clock >= 1.25:
		_scan_clock = 0.0
		_scan_world()
	if _think_clock >= 0.5:
		_think_clock = 0.0
		_choose_goal()
	_reflection_clock += delta
	if _reflection_clock >= 15.0:
		_reflection_clock = 0.0
		var reflection: Dictionary = _cognitive_core.call("reflect")
		_cognitive_core.call("remember_working_item", "self_reflection", "I have " + str(reflection.get("known_facts", 0)) + " grounded facts and " + str(reflection.get("uncertain_facts", 0)) + " uncertain facts. Next I should " + str(reflection.get("next_step", "observe more")), 0.45)
	if state == "approach_object":
		_move_to_manipulable_object()
	elif state == "carry_object":
		_continue_object_carry(delta)
	elif state == "seek_food":
		# Pause during watchdog backoff without discarding the active survival
		# action or its still-valid observed target.
		if is_instance_valid(target) and _food_retry_clock <= 0.0:
			_move_to_food()
	elif state == "seek_water":
		_move_to_resource_target("inland_pond", "collect_water")
	elif state == "collect_water":
		var water_collected := false
		if is_instance_valid(target) and target.has_method("collect_fresh_water"):
			water_collected = bool(target.call("collect_fresh_water", self))
		if water_collected:
			set_action_result("success", "Fresh water collected into inventory.", true)
			state = "drink"
			_survival_action_clock = 0.0
			say("I've collected fresh water. I can carry this and drink when I need it.")
			_remember("I collected fresh water from the pond and stored it in my inventory.")
		else:
			set_action_result("failure", "The target did not provide collectable fresh water.")
			target = null
			state = "seek_water"
			_water_retry_clock = 4.0
	elif state == "drink":
		_survival_action_clock += delta
		if _survival_action_clock >= 1.0:
			_survival_action_clock = 0.0
			if bool(_resources.call("consume", "water")):
				set_action_result("success", "Consumed carried fresh water and restored hydration.", true)
				_cognitive_core.call("learn_causal_relation", "drink fresh water", "hydration restoration", "observed", 0.9)
				var water_definition: Dictionary = _resources.call("get_definition", "water")
				hydration = minf(100.0, hydration + float(water_definition.get("hydration_restore", WATER_RESTORE)))
				state = "idle"
				target = null
				say("That fresh water helped. I feel better.")
				_remember("I drank fresh water from my inventory to restore hydration.")
			else:
				set_action_result("failure", "No carried water was available to drink.")
				state = "idle"
				target = null
				_water_retry_clock = 2.0
	elif state == "seek_rest":
		_move_to_resource_target("frank_rest_spot", "sleep")
	elif state == "sleep":
		velocity.x = 0.0
		velocity.z = 0.0
		_sleep_clock += delta
		if _sleep_clock >= 2.0:
			_sleep_clock = 0.0
			energy = minf(100.0, _sleep_gain_target + SLEEP_RECOVERY)
			set_action_result("success", "Sleep restored stamina.", true)
			_knows_sleep_restores_stamina = true
			_cognitive_core.call("learn_causal_relation", "sleep", "stamina recovery", "observed", 0.9)
			state = "idle"
			say("I'm awake. Sleeping restores my stamina by five percent. I should remember that.")
			_remember("I learned through experience that sleeping restores five percent of my stamina. I should seek sleep before becoming exhausted.")
	elif state == "collect_food":
		_collect_food_target()
	elif state == "eat":
		_eat_clock += delta
		if _eat_clock >= 0.8:
			_eat_clock = 0.0
			var food_item := _best_food_item()
			if not food_item.is_empty() and bool(_resources.call("consume", food_item)):
				_cognitive_core.call("learn_causal_relation", "eat " + food_item, "hunger restoration", "observed", 0.9)
				var food_definition: Dictionary = _resources.call("get_definition", food_item)
				var restore := float(food_definition.get("hunger_restore", FOOD_RESTORE))
				hunger = minf(100.0, hunger + restore)
				set_action_result("success", "Consumed %s and restored hunger." % food_item, true)
				_remember("I used food from my inventory to satisfy my hunger.")
				say("That helped. I was getting hungry.")
			if food_item.is_empty():
				set_action_result("failure", "No edible food remained in inventory.")
			elif not bool(_resources.call("has", food_item)):
				set_action_result("failure", "The selected food was no longer available for consumption.")
			state = "idle" if hunger > 65.0 else "seek_food"
	elif state == "explore":
		_move_to_explore_target(delta)
	elif state == "rest":
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * delta * 3.0)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * delta * 3.0)
		energy = minf(100.0, energy + SLEEP_RECOVERY)
		set_action_result("success", "Rest restored stamina.", true)
		state = "idle"
		_remember("I rested and learned that sleep restores five percent stamina.")
	elif state == "approach_player":
		_move_toward_player()
	_update_travel_watchdog(delta)
	if _save_clock >= 30.0:
		_save_clock = 0.0
		_save_memory()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.1
	_update_navigation_path()
	move_and_slide()
	_update_held_object_transform()

func _navigation_map_is_ready() -> bool:
	if _navigation_agent == null:
		return false
	var map := _navigation_agent.get_navigation_map()
	if not map.is_valid() or NavigationServer3D.map_get_iteration_id(map) <= 0:
		return false
	# The engine's default navigation map can be valid and synchronised while
	# containing no NavigationRegion3D at all. Treat that empty map as unavailable
	# so isolated fixtures/startup states retain the bounded local-steering fallback.
	return not NavigationServer3D.map_get_regions(map).is_empty()

func _clear_navigation_goal() -> void:
	_navigation_goal_active = false
	_navigation_goal_target_id = 0
	_navigation_direction = Vector3.ZERO

func _navigation_direction_to_target(destination: Node3D, stop_distance: float) -> Vector3:
	if not is_instance_valid(destination):
		_clear_navigation_goal()
		return Vector3.ZERO
	var offset := destination.global_position - global_position
	offset.y = 0.0
	if offset.length() <= stop_distance + 0.001:
		_clear_navigation_goal()
		return Vector3.ZERO
	# Interactable pivots commonly sit inside the resource/object collision
	# footprint. Route to a stable point on the reachable perimeter instead
	# of asking NavigationAgent3D to enter the obstacle or reach its pivot.
	# Keep the chosen approach side fixed for this target so the goal does not
	# orbit around the object as Frank moves.
	if not _navigation_map_is_ready():
		_clear_navigation_goal()
		return NAVIGATION_STEERING_SCRIPT.direction_to(self, destination, stop_distance)
	var target_id := destination.get_instance_id()
	if _navigation_goal_active and _navigation_goal_target_id == target_id:
		return _navigation_direction
	var approach_offset := -offset.normalized()
	var approach_distance := minf(maxf(stop_distance * 0.78, 0.8), 1.6)
	var approach_position := destination.global_position + approach_offset * approach_distance
	return _navigation_direction_to_position(approach_position, target_id)

func _navigation_direction_to_position(destination: Vector3, target_id: int = 0) -> Vector3:
	if not _navigation_map_is_ready():
		_clear_navigation_goal()
		return Vector3.ZERO
	if not _navigation_goal_active or _navigation_goal_target_id != target_id or _navigation_goal_position.distance_to(destination) > 0.4:
		_navigation_agent.target_position = destination
		_navigation_goal_position = destination
		_navigation_goal_target_id = target_id
		_navigation_goal_active = true
		_navigation_direction = Vector3.ZERO
	return _navigation_direction

func _update_navigation_path() -> void:
	if not _navigation_goal_active or not _navigation_map_is_ready():
		_navigation_direction = Vector3.ZERO
		return
	# Godot requires exactly one path-follow update per physics frame while
	# active. Never call this after the agent reports navigation finished.
	if _navigation_agent.is_navigation_finished():
		# A navmesh endpoint can be valid while an interactable's pivot lies
		# outside the baked walkable surface. Do not mistake that route endpoint
		# for successful arrival: use the existing short-range, collision-aware
		# steering only for the final approach to a live Node3D target.
		if _navigation_goal_target_id != 0:
			var live_target := instance_from_id(_navigation_goal_target_id) as Node3D
			if is_instance_valid(live_target):
				var remaining := live_target.global_position - global_position
				remaining.y = 0.0
				if remaining.length() > INTERACTION_DISTANCE + 0.001:
					_navigation_direction = NAVIGATION_STEERING_SCRIPT.direction_to(self, live_target, INTERACTION_DISTANCE)
					return
		_navigation_direction = Vector3.ZERO
		return
	var next_path_position := _navigation_agent.get_next_path_position()
	var offset := next_path_position - global_position
	offset.y = 0.0
	_navigation_direction = offset.normalized() if offset.length_squared() > 0.0025 else Vector3.ZERO

func _scan_world() -> void:
	var seen := 0
	for candidate in get_tree().get_nodes_in_group("survival_interactables"):
		if seen >= MAX_WORLD_FACTS:
			break
		if not is_instance_valid(candidate) or not candidate is Node3D:
			continue
		var distance := global_position.distance_to(candidate.global_position)
		# The island spans roughly 39 metres from its centre; scan the full
		# playable landmass so distant natural water sources are not invisible.
		if distance > WORLD_DISCOVERY_RANGE:
			continue
		var observation: Dictionary = candidate.call("get_observation", self) if candidate.has_method("get_observation") else {}
		var fact_id := str(observation.get("id", candidate.name))
		var fact := {"kind": str(observation.get("kind", "unknown")), "position": candidate.global_position, "distance": distance, "available": bool(observation.get("available", false)), "observed_at": Time.get_ticks_msec()}
		_world_facts[fact_id] = fact
		_cognitive_core.call("observe_fact", fact_id, fact, "observed", 0.9)
		_cognitive_core.call("remember_working_item", fact_id, str(fact.get("kind", "unknown")) + " observed nearby", 0.55 if bool(fact.get("available", false)) else 0.35)
		seen += 1
	var now := Time.get_ticks_msec()
	for fact_id in _world_facts.keys():
		if now - int(_world_facts[fact_id].get("observed_at", 0)) > 60000:
			_world_facts.erase(fact_id)
	while _world_facts.size() > MAX_WORLD_FACTS:
		_world_facts.erase(_world_facts.keys()[0])

func _cognitive_context_key() -> String:
	return "h%d:w%d:e%d" % [int(floor(hunger / 15.0)), int(floor(hydration / 15.0)), int(floor(energy / 15.0))]

func _choose_goal() -> void:
	if survival_status != "alive" or state in ["collect_food", "eat", "approach_player", "collect_water", "drink", "sleep"]:
		return
	# Compare time-to-critical for each active need so the fastest-deteriorating need wins.
	# Carried consumables are treated as immediately actionable; sleep remains a learned priority.
	var sleep_threshold := NEED_WARNING if _knows_sleep_restores_stamina else NEED_CRITICAL + 7.0
	var priorities: Array[Dictionary] = []
	if hydration <= NEED_WARNING and (bool(_resources.call("has", "water")) or _water_retry_clock <= 0.0):
		priorities.append({"need": "water", "seconds": maxf(0.0, (hydration - NEED_CRITICAL) / 0.27)})
	if hunger <= NEED_WARNING and (not _best_food_item().is_empty() or _food_retry_clock <= 0.0 or state == "seek_food"):
		priorities.append({"need": "food", "seconds": maxf(0.0, (hunger - NEED_CRITICAL) / 0.22)})
	if energy <= sleep_threshold and _rest_retry_clock <= 0.0:
		priorities.append({"need": "rest", "seconds": maxf(0.0, (energy - sleep_threshold) / 0.20)})
	for priority in priorities:
		var action_name := "seek_" + str(priority["need"])
		priority["score"] = _cognitive_core.call("evaluate_action", action_name, 100.0 - float(priority["seconds"]))
	var current_goal := str(priorities[0]["need"]) if not priorities.is_empty() else state
	_cognitive_core.call("update_working_context", {"hunger": hunger, "hydration": hydration, "stamina": energy, "state": state, "active_goal": current_goal, "observed_facts": _world_facts.size()})
	_cognitive_core.call("remember_working_item", "active_goal", current_goal.replace("_", " "), 0.95)
	var cycle_id := str(_cognitive_core.call("begin_decision_cycle", {"hunger": hunger, "hydration": hydration, "stamina": energy, "state": state, "active_goal": current_goal, "observed_facts": _world_facts.size()}, "food water rest survival"))
	for priority in priorities:
		priority["action"] = "seek_" + str(priority.get("need", ""))
	var selected_goal: Dictionary = _cognitive_core.call("select_action", priorities, {"curiosity": float(traits.get("curiosity", 0.5)), "context_key": _cognitive_context_key()})
	if not selected_goal.is_empty():
		var candidate_trace: Array[Dictionary] = []
		var ranked_candidates: Array = selected_goal.get("ranked_candidates", priorities)
		for candidate in ranked_candidates:
			candidate_trace.append({
				"action": str(candidate.get("action", "")),
				"score": float(candidate.get("decision_score", candidate.get("score", 0.0))),
				"reason": str(candidate.get("reason", "urgency and feasibility fallback")),
				"reliability": float(candidate.get("reliability", 0.5)),
				"cooldown_penalty": float(candidate.get("cooldown_penalty", 0.0)),
				"seconds_to_critical": float(candidate.get("seconds", 0.0))
			})
		_cognitive_core.call("update_decision_cycle", cycle_id, {
			"candidates": candidate_trace,
			"selected_action": str(selected_goal.get("action", "")),
			"selected_score": float(selected_goal.get("decision_score", selected_goal.get("score", 0.0))),
			"selection_reason": str(selected_goal.get("reason", "urgency and feasibility fallback")),
			"dispatch_status": "resident_precondition_check"
		})
		for index in range(priorities.size()):
			if "seek_" + str(priorities[index].get("need", "")) == str(selected_goal.get("action", "")):
				var chosen_goal: Dictionary = priorities[index]
				priorities.remove_at(index)
				priorities.push_front(chosen_goal)
				break
	if selected_goal.is_empty():
		priorities.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("score", 0.0)) > float(b.get("score", 0.0)))
	if not priorities.is_empty():
		if state == "approach_object":
			target = null
		if is_instance_valid(held_body):
			release_held_object(false)
		_cognitive_core.call("update_decision_cycle", cycle_id, {"selected_action": str(priorities[0].get("action", "")), "dispatch_status": "resident_goal_dispatched"})
		match str(priorities[0]["need"]):
			"water":
				if bool(_resources.call("has", "water")):
					state = "drink"
				else:
					if state != "seek_water":
						say("I'm getting thirsty. I need to find fresh water.")
					state = "seek_water"
			"food":
				if not _best_food_item().is_empty():
					if state != "eat":
						say("I'm hungry. I have food in my inventory.")
					state = "eat"
				else:
					if state != "seek_food":
						say("I'm getting hungry. I need to find food.")
					state = "seek_food"
					if not is_instance_valid(target):
						_select_food()
			"rest":
				if state != "seek_rest":
					say("My stamina is getting low. I need to sleep before I become exhausted.")
				state = "seek_rest"
		return
	if state in ["approach_object", "carry_object"]:
		return
	if state == "seek_food":
		state = "idle"
		target = null
	if state in ["idle", "explore"]:
		var object_candidate := find_nearest_manipulable_object()
		var curiosity := float(traits.get("curiosity", 0.5))
		var caution := float(traits.get("caution", 0.5))
		var free_object_available := object_candidate != null and _object_interest_cooldown <= 0.0
		var goal_candidates: Array[Dictionary] = [
			{"action": "move_object", "score": 38.0, "feasibility": 1.0 if free_object_available else 0.0, "risk": 0.12 + caution * 0.08, "novelty": 0.85},
			{"action": "experiment_material", "score": 37.0, "feasibility": 1.0, "risk": 0.10 + caution * 0.08, "novelty": 1.0},
			{"action": "explore", "score": 36.0, "feasibility": 1.0, "risk": 0.05 + caution * 0.05, "novelty": 0.55}
		]
		var selected_activity: Dictionary = _cognitive_core.call("select_action", goal_candidates, {"curiosity": curiosity, "caution": caution, "observed_facts": _world_facts.size(), "context_key": _cognitive_context_key()})
		var activity_trace: Array[Dictionary] = []
		var ranked_activities: Array = selected_activity.get("ranked_candidates", goal_candidates)
		for candidate in ranked_activities:
			activity_trace.append({
				"action": str(candidate.get("action", "")),
				"score": float(candidate.get("decision_score", candidate.get("score", 0.0))),
				"reason": str(candidate.get("reason", "deterministic fallback")),
				"reliability": float(candidate.get("reliability", 0.5)),
				"cooldown_penalty": float(candidate.get("cooldown_penalty", 0.0)),
				"feasibility": float(candidate.get("feasibility", 0.0)),
				"risk": float(candidate.get("risk", 0.0)),
				"novelty": float(candidate.get("novelty", 0.0))
			})
		var activity_action := str(selected_activity.get("action", "explore"))
		_cognitive_core.call("update_decision_cycle", cycle_id, {
			"candidates": activity_trace,
			"selected_action": activity_action,
			"selected_score": float(selected_activity.get("decision_score", 0.0)),
			"selection_reason": str(selected_activity.get("reason", "deterministic fallback")),
			"dispatch_status": "resident_precondition_check"
		})
		match activity_action:
			"move_object":
				if free_object_available:
					target = object_candidate
					state = "approach_object"
					_cognitive_core.call("update_decision_cycle", cycle_id, {"dispatch_status": "resident_goal_dispatched"})
					return
			"experiment_material":
				if _try_autonomous_material_experiment(cycle_id):
					_cognitive_core.call("update_decision_cycle", cycle_id, {"dispatch_status": "resident_experiment_dispatched"})
					return
			"explore":
				_cognitive_core.call("update_decision_cycle", cycle_id, {"dispatch_status": "resident_goal_dispatched"})
			_:
				_cognitive_core.call("update_decision_cycle", cycle_id, {"dispatch_status": "no_feasible_candidate"})
	if _explore_clock <= 0.0:
		_explore_clock = 3.0 + (1.0 - float(traits.get("curiosity", 0.5))) * 5.0 + _rng.randf_range(0.0, 2.0)
		_explore_target = global_position + Vector3(_rng.randf_range(-3.0 - float(traits.get("caution", 0.5)) * 2.0, 3.0 + (1.0 - float(traits.get("caution", 0.5))) * 2.0), 0.0, _rng.randf_range(-3.0 - float(traits.get("caution", 0.5)) * 2.0, 3.0 + (1.0 - float(traits.get("caution", 0.5))) * 2.0))
		_explore_target.x = clampf(_explore_target.x, -27.0, 27.0)
		_explore_target.z = clampf(_explore_target.z, -27.0, 27.0)
		state = "explore"
	else:
		_explore_clock -= 0.5

func _best_food_item() -> String:
	for item_id in ["cooked_fish", "fruit", "raw_fish"]:
		if bool(_resources.call("has", item_id)):
			var definition: Dictionary = _resources.call("get_definition", item_id)
			if float(definition.get("hunger_restore", 0.0)) > 0.0:
				return item_id
	return ""

func _has_observed_available_resource(candidate: Node3D) -> bool:
	if not is_instance_valid(candidate) or not candidate.has_method("get_observation"):
		return false
	var observation: Dictionary = candidate.call("get_observation", self)
	var fact_id := str(observation.get("id", candidate.name))
	var remembered_observation: Dictionary = _world_facts.get(fact_id, {})
	return not remembered_observation.is_empty() and bool(remembered_observation.get("available", false))

func _move_to_resource_target(group_name: String, arrival_state: String) -> void:
	var candidates := get_tree().get_nodes_in_group(group_name)
	if group_name == "frank_rest_spot" and candidates.is_empty():
		# A bedroll is not part of a new start; Frank can rest directly on natural ground.
		velocity.x = 0.0
		velocity.z = 0.0
		target = self
		state = arrival_state
		_sleep_gain_target = energy
		_sleep_clock = 0.0
		say("I am tired. I can rest here on the ground.")
		return
	var nearest: Node3D = null
	var nearest_distance := INF
	for candidate in candidates:
		if not is_instance_valid(candidate) or not candidate is Node3D:
			continue
		if group_name == "inland_pond" and not _has_observed_available_resource(candidate):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	if nearest == null:
		if arrival_state == "collect_water":
			set_action_result("failure", "No observed available freshwater target could be reached.")
		state = "idle"
		if arrival_state == "collect_water":
			_water_retry_clock = 4.0
		elif arrival_state == "sleep":
			state = "idle"
		return
	var offset := nearest.global_position - global_position
	offset.y = 0.0
	if offset.length() <= INTERACTION_DISTANCE:
		_clear_navigation_goal()
		velocity.x = 0.0
		velocity.z = 0.0
		target = nearest
		state = arrival_state
		_survival_action_clock = 0.0
		_sleep_clock = 0.0
		if arrival_state == "sleep":
			_sleep_gain_target = energy
			say("I am tired. I'll sleep here for a moment.")
		return
	# Keep the survival intent explicit while travelling; arrival changes it to the interaction action.
	state = "seek_water" if arrival_state == "collect_water" else ("seek_rest" if arrival_state == "sleep" else arrival_state)
	var direction: Vector3 = _navigation_direction_to_target(nearest, INTERACTION_DISTANCE)
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)

func _try_autonomous_material_experiment(cycle_id: String = "") -> bool:
	for stick in get_tree().get_nodes_in_group("natural_resources"):
		if not is_instance_valid(stick) or str(stick.get_meta("material_kind", "")) != "wood" or bool(stick.get_meta("transformed", false)):
			continue
		if not _has_observed_available_resource(stick):
			continue
		for stone in get_tree().get_nodes_in_group("natural_resources"):
			if not is_instance_valid(stone) or str(stone.get_meta("material_kind", "")) != "stone":
				continue
			if not _has_observed_available_resource(stone):
				continue
			if global_position.distance_to(stick.global_position) > 2.4 or global_position.distance_to(stone.global_position) > 2.4:
				continue
			var result: Dictionary = _material_experiment.call("attempt_sharpen_stick", self, stick, stone)
			var succeeded := bool(result.get("success", false))
			var outcome_reason := str(result.get("result", result.get("reason", "unknown outcome")))
			_record_instant_action_outcome("experiment_material", "success" if succeeded else "failure", outcome_reason, succeeded, cycle_id, str(stick.name))
			if succeeded:
				say("I worked the stone against the stick. I've made a sharpened tool!")
				_remember("I discovered that working a hard stone against a wooden stick can make a sharpened stick.")
				_save_memory()
				return true
	return false

func find_nearest_manipulable_object(max_distance: float = 10.0) -> RigidBody3D:
	var nearest: RigidBody3D = null
	var nearest_distance := max_distance
	for candidate in get_tree().get_nodes_in_group("world_manipulable"):
		if not is_instance_valid(candidate) or not candidate is RigidBody3D:
			continue
		if not candidate.has_method("get_world_affordances") or not candidate.has_method("can_be_manipulated_by"):
			continue
		if candidate.is_in_group("natural_resources") and not _has_observed_available_resource(candidate):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		var affordances: Dictionary = candidate.call("get_world_affordances", self)
		if distance < nearest_distance and bool(affordances.get("can_pick_up", false)) and not candidate.freeze:
			nearest = candidate
			nearest_distance = distance
	return nearest

func _move_to_manipulable_object() -> void:
	if not is_instance_valid(target) or not target is RigidBody3D:
		set_action_result("failure", "The selected physical object disappeared before approach.")
		_clear_navigation_goal()
		target = null
		state = "idle"
		_object_interest_cooldown = 5.0
		return
	var body := target as RigidBody3D
	if not body.has_method("get_world_affordances"):
		set_action_result("failure", "The selected object does not expose supported manipulation affordances.")
		target = null
		state = "idle"
		_object_interest_cooldown = 5.0
		return
	var affordances: Dictionary = body.call("get_world_affordances", self)
	if not bool(affordances.get("can_pick_up", false)) or body.freeze:
		set_action_result("failure", "The selected object is no longer available for pickup.")
		target = null
		state = "idle"
		_object_interest_cooldown = 5.0
		return
	var offset := body.global_position - global_position
	offset.y = 0.0
	if offset.length() <= INTERACTION_DISTANCE:
		_clear_navigation_goal()
		velocity.x = 0.0
		velocity.z = 0.0
		if not _begin_object_carry(body):
			set_action_result("failure", "The selected object rejected the pickup preconditions.")
			target = null
			state = "idle"
			_object_interest_cooldown = 5.0
		return
	var direction: Vector3 = _navigation_direction_to_target(body, INTERACTION_DISTANCE)
	velocity.x = direction.x * MOVE_SPEED * 0.7
	velocity.z = direction.z * MOVE_SPEED * 0.7
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)

func _begin_object_carry(body: RigidBody3D) -> bool:
	if not is_instance_valid(body) or not body.has_method("can_be_manipulated_by"):
		return false
	if not bool(body.call("can_be_manipulated_by", self)):
		return false
	var affordances: Dictionary = body.call("get_world_affordances", self)
	_held_object_was_frozen = body.freeze
	_held_object_start = body.global_position
	_held_object_direction = -global_transform.basis.z
	_held_object_direction.y = 0.0
	if _held_object_direction.length_squared() < 0.001:
		_held_object_direction = Vector3.FORWARD
	_held_object_direction = _held_object_direction.normalized()
	body.freeze = true
	body.sleeping = true
	held_body = body
	target = body
	_object_carry_clock = 0.0
	state = "carry_object"
	var material := str(affordances.get("material", "unknown material"))
	say("I wonder what I can do with this " + material + ".")
	_remember("I discovered and picked up a " + material + " object. I can move it and examine it.")
	return true

func _update_held_object_transform() -> void:
	if not is_instance_valid(held_body):
		return
	var carry_position := global_position + _held_object_direction * 1.0 + Vector3.UP * 1.0
	held_body.global_position = carry_position
	held_body.global_rotation = Vector3.ZERO

func _continue_object_carry(delta: float) -> void:
	if not is_instance_valid(held_body):
		set_action_result("failure", "The carried object disappeared before it could be released.")
		held_body = null
		target = null
		state = "idle"
		return
	_object_carry_clock += delta
	velocity.x = _held_object_direction.x * MOVE_SPEED * 0.42
	velocity.z = _held_object_direction.z * MOVE_SPEED * 0.42
	if _object_carry_clock >= _object_carry_duration:
		release_held_object(true)

func release_held_object(remember_result: bool = true) -> bool:
	if not is_instance_valid(held_body):
		held_body = null
		return false
	var body := held_body
	var material := "object"
	if body.has_method("get_world_affordances"):
		var affordances: Dictionary = body.call("get_world_affordances", self)
		material = str(affordances.get("material", material))
	body.freeze = _held_object_was_frozen
	body.sleeping = false
	body.linear_velocity = velocity * 0.25
	body.angular_velocity = Vector3.ZERO
	var world_state_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_state_manager != null and world_state_manager.has_method("save_object"):
		world_state_manager.call("save_object", body)
	if remember_result:
		set_action_result("success", "Moved and safely released the carried %s object." % material, true)
	held_body = null
	target = null
	state = "idle"
	_object_interest_cooldown = 10.0
	if remember_result:
		_remember("I carried and moved a " + material + " object to a different place. I learned that I can rearrange my surroundings.")
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null and persistence.has_method("save_snapshot"):
		persistence.call("save_snapshot")
	return true

func _update_travel_watchdog(delta: float) -> void:
	var monitored_states := ["seek_food", "seek_water", "seek_rest", "approach_object", "approach_player", "explore"]
	if state not in monitored_states:
		_travel_watch_clock = 0.0
		_travel_stuck_clock = 0.0
		_travel_recovery_attempts = 0
		_last_travel_position = global_position
		return
	_travel_watch_clock += delta
	if _travel_watch_clock < 2.0:
		return
	_travel_watch_clock = 0.0
	# Measure real horizontal displacement. Small animation/vertical changes
	# must not disguise a blocked route.
	var previous_position := Vector2(_last_travel_position.x, _last_travel_position.z)
	var current_position := Vector2(global_position.x, global_position.z)
	if current_position.distance_to(previous_position) < 0.25:
		_travel_stuck_clock += 2.0
	else:
		_travel_stuck_clock = 0.0
		_travel_recovery_attempts = 0
	_last_travel_position = global_position
	if _travel_stuck_clock < 4.0:
		return
	if _travel_recovery_attempts < 1:
		# One bounded re-path attempt: preserve the action/target, invalidate the
		# cached route, and let the next action update submit the same live goal.
		_travel_recovery_attempts += 1
		_clear_navigation_goal()
		velocity.x = 0.0
		velocity.z = 0.0
		_travel_watch_clock = 0.0
		_travel_stuck_clock = 0.0
		_last_travel_position = global_position
		print("GEN28 NAVIGATION: bounded_repath state=%s attempt=%d" % [state, _travel_recovery_attempts])
		return
	var failed_state := state
	_clear_navigation_goal()
	_travel_watch_clock = 0.0
	_travel_stuck_clock = 0.0
	_travel_recovery_attempts = 0
	if failed_state == "seek_food" and is_instance_valid(target):
		# Do not convert an observed food need into exploration after one failed
		# recovery cycle. Preserve the target and retry after a short backoff.
		_food_retry_clock = 2.0
		velocity.x = 0.0
		velocity.z = 0.0
		say("That route is difficult. I'll pause and try reaching the same food again.")
		return
	set_action_result("failure", "Navigation made no progress after the bounded re-path recovery for %s." % failed_state)
	state = "idle"
	target = null
	match failed_state:
		"seek_food":
			_food_retry_clock = 8.0
		"seek_water":
			_water_retry_clock = 8.0
		"seek_rest":
			_rest_retry_clock = 8.0
		"approach_object":
			_object_interest_cooldown = 8.0
		"approach_player":
			_social_intro_clock = maxf(_social_intro_clock, 4.0)
		"explore":
			_explore_clock = maxf(_explore_clock, 3.0)
	say("I'm blocked from reaching that place. I'll try a different task for now.")

func _pass_out(reason: String) -> void:
	if survival_status != "alive":
		return
	_clear_navigation_goal()
	survival_status = "unconscious"
	state = "unconscious"
	_passout_clock = PASSOUT_DURATION
	target = null
	velocity.x = 0.0
	velocity.z = 0.0
	say("I have passed out. I need help.")
	_remember(reason)

func _die_from_deprivation(reason: String = "I died because hunger or hydration reached zero.") -> void:
	health = 0.0
	_survival_model.call("restore_state", {"health": 0.0})
	survival_status = "dead"
	state = "dead"
	velocity = Vector3.ZERO
	target = null
	say(reason)
	_remember(reason)
	_save_memory()

func _select_food() -> void:
	target = null
	var best_distance := INF
	for candidate in get_tree().get_nodes_in_group("survival_interactables"):
		if not is_instance_valid(candidate) or candidate.get("interaction_kind") != "fruit_tree":
			continue
		var observation: Dictionary = candidate.call("get_observation", self) if candidate.has_method("get_observation") else {}
		var fact_id := str(observation.get("id", candidate.name))
		var remembered_observation: Dictionary = _world_facts.get(fact_id, {})
		if remembered_observation.is_empty() or not bool(remembered_observation.get("available", false)):
			continue
		if not bool(candidate.call("can_interact", self)):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < best_distance:
			best_distance = distance
			target = candidate
	if target == null:
		set_action_result("failure", "No observed available food target satisfies the collection preconditions.")
		state = "idle"
		_food_retry_clock = 5.0

func _move_to_food() -> void:
	if not is_instance_valid(target):
		set_action_result("failure", "The selected food target disappeared during approach.")
		target = null
		state = "seek_food"
		_food_retry_clock = 2.0
		return
	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= INTERACTION_DISTANCE:
		_clear_navigation_goal()
		velocity.x = 0.0
		velocity.z = 0.0
		state = "collect_food"
		return
	var direction: Vector3 = _navigation_direction_to_target(target, INTERACTION_DISTANCE)
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)

func _collect_food_target() -> void:
	if not is_instance_valid(target):
		set_action_result("failure", "Food target disappeared before collection.")
		state = "seek_food"
		return
	if not bool(target.call("can_interact", self)) or not bool(target.call("interact", self)):
		set_action_result("failure", "Food target was unavailable or collection was rejected.")
		target = null
		state = "seek_food"
		return
	set_action_result("success", "Fruit was collected.", true)
	_remember("I found a fruit tree and collected fruit.")
	state = "eat"
	_eat_clock = 0.0
	target = null

func _move_to_explore_target(delta: float) -> void:
	var offset := _explore_target - global_position
	offset.y = 0.0
	if offset.length() < 0.8:
		_clear_navigation_goal()
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * delta * 3.0)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * delta * 3.0)
		set_action_result("success", "Exploration destination reached.", true)
		state = "idle"
		curiosity = maxf(0.0, curiosity - 12.0)
		_remember("I explored a nearby part of the island.")
		return
	var direction := _navigation_direction_to_position(_explore_target)
	velocity.x = direction.x * MOVE_SPEED * 0.65
	velocity.z = direction.z * MOVE_SPEED * 0.65
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)

func _move_toward_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		set_action_result("failure", "Player target no longer exists.")
		state = "idle"
		return
	var offset := player.global_position - global_position
	offset.y = 0.0
	if offset.length() > 18.0:
		set_action_result("failure", "Player moved outside the approach range.")
		state = "idle"
		return
	if offset.length() <= 2.6:
		velocity.x = 0.0
		velocity.z = 0.0
		set_action_result("success", "Reached the player and completed the approach.", true)
		state = "idle"
		if player_name.is_empty() and not _asked_player_name:
			_asked_player_name = true
			say("Hello! I've never met you before. What is your name?")
		return
	var direction := offset.normalized()
	velocity.x = direction.x * MOVE_SPEED * 0.7
	velocity.z = direction.z * MOVE_SPEED * 0.7
	rotation.y = atan2(-direction.x, -direction.z)

func _update_social_curiosity(delta: float) -> void:
	if not player_name.is_empty() or _asked_player_name or survival_status != "alive":
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var distance := global_position.distance_to(player.global_position)
	if distance > 18.0:
		return
	_social_intro_clock = maxf(0.0, _social_intro_clock - delta)
	if _social_intro_clock > 0.0:
		return
	if state in ["seek_food", "collect_food", "eat", "seek_water", "collect_water", "drink", "seek_rest", "sleep"]:
		return
	if distance > 2.6:
		if state != "approach_player":
			state = "approach_player"
			say("Someone is here! I want to meet them.")
	else:
		_asked_player_name = true
		say("Hello! I've never met you before. What is your name?")

func _extract_player_name(message: String) -> String:
	var candidate := message.strip_edges()
	var lower := candidate.to_lower()
	var explicit_introduction := false
	for prefix in ["my name is ", "i am ", "i'm ", "call me "]:
		if lower.begins_with(prefix):
			candidate = candidate.substr(prefix.length()).strip_edges()
			explicit_introduction = true
			break
	if not explicit_introduction and not _asked_player_name:
		return ""
	if lower in ["hello", "hi", "hey", "yes", "no", "thanks", "thank you"]:
		return ""
	candidate = candidate.trim_suffix(".").trim_suffix("!").trim_suffix("?").strip_edges()
	if candidate.is_empty() or candidate.length() > 32:
		return ""
	var pattern := RegEx.new()
	pattern.compile("^[A-Za-z][A-Za-z '-]{0,31}$")
	var match_result := pattern.search(candidate)
	if match_result == null:
		return ""
	return candidate

func get_player_name() -> String:
	return player_name

func receive_item_from_player(item_id: String, amount: int = 1) -> bool:
	if amount < 1 or amount > 99 or not _resources.call("add", item_id, amount):
		return false
	_remember("The player gave me %d %s. I should remember this gift." % [amount, item_id])
	say("Thank you. I'll keep this %s safe." % item_id.replace("_", " "))
	return true

func receive_teaching(topic: String, explanation: String) -> String:
	var clean_topic := topic.strip_edges().to_lower().left(40)
	var clean_explanation := explanation.strip_edges().left(180)
	if clean_topic.is_empty() or clean_explanation.is_empty():
		return "Could you explain that again? I want to learn it properly."
	_learned_facts[clean_topic] = clean_explanation
	_cognitive_core.call("teach_fact", clean_topic, clean_explanation)
	while _learned_facts.size() > 32:
		_learned_facts.erase(_learned_facts.keys()[0])
	_remember("The player taught me about %s: %s" % [clean_topic, clean_explanation])
	_save_memory()
	var reply := "I think I understand. I'll remember that %s." % clean_topic.replace("_", " ")
	say(reply)
	return reply

func receive_player_message(message: String) -> String:
	var cleaned := message.strip_edges()
	if cleaned.is_empty():
		return ""
	if player_name.is_empty():
		var learned_name := _extract_player_name(cleaned)
		if not learned_name.is_empty():
			player_name = learned_name
			_asked_player_name = true
			_remember("I learned that the player's name is %s." % player_name)
			_save_memory()
			var greeting := "It's nice to meet you, %s. I'll remember your name." % player_name
			say(greeting)
			return greeting
	_remember("The player told me: " + cleaned.left(150))
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null and global_position.distance_to(player.global_position) > 2.6 and global_position.distance_to(player.global_position) < 12.0 and float(traits.get("sociability", 0.5)) > 0.5:
		state = "approach_player"
	var reply := _make_contextual_reply(cleaned)
	var interpretation: Dictionary = _language_understanding.call("interpret", cleaned, _last_dialogue_topic)
	var dialogue_topic := str(interpretation.get("topic", ""))
	if bool(interpretation.get("is_follow_up", false)):
		dialogue_topic = _last_dialogue_topic
	_last_dialogue_topic = dialogue_topic
	_cognitive_core.call("remember_dialogue", cleaned, dialogue_topic, reply)
	say(reply)
	if _language_provider != null and bool(_language_provider.call("is_available")):
		if _active_language_request_id > 0:
			_language_provider.call("cancel", _active_language_request_id)
		_language_request_id += 1
		_active_language_request_id = _language_request_id
		_last_player_message = cleaned
		is_thinking = true
		_language_provider.call("generate_async", _active_language_request_id, cleaned, build_local_ai_context(), self)
	return reply

func _on_local_language_response(request_id: int, response: String, provider_id: String) -> void:
	if request_id != _active_language_request_id:
		return
	is_thinking = false
	if not _is_grounded_language_response(response):
		return
	_cognitive_core.call("remember_dialogue", _last_player_message, _last_dialogue_topic, response)
	# The optional model may enrich wording only when its content overlaps Frank's evidence.
	say(response)
	local_language_response_ready.emit(request_id, response)

func _on_local_language_failure(request_id: int, reason: String) -> void:
	if request_id != _active_language_request_id:
		return
	is_thinking = false
	local_language_generation_failed.emit(request_id, reason)

func build_local_ai_context() -> Dictionary:
	## Exposes bounded, evidence-labelled context to an optional provider.
	## The provider receives no write access to Frank's state.
	return PROMPT_CONTEXT_SCRIPT.new().build_context(_cognitive_core, {
		"hunger": hunger,
		"hydration": hydration,
		"stamina": energy,
		"survival_status": survival_status,
		"current_activity": state,
		"player_name": player_name
	}, _last_player_message)

func _make_contextual_reply(message: String) -> String:
	var cleaned := message.strip_edges()
	var lower := cleaned.to_lower().trim_suffix("?").trim_suffix("!").trim_suffix(".").strip_edges()
	var interpretation: Dictionary = _language_understanding.call("interpret", cleaned, _last_dialogue_topic)
	var question_parts: Array = interpretation.get("parts", [])
	if question_parts.size() > 1:
		var part_replies: Array[String] = []
		for part in question_parts:
			var part_reply := _make_contextual_reply(str(part))
			if not part_reply.strip_edges().is_empty():
				part_replies.append(part_reply)
		return " ".join(PackedStringArray(part_replies))
	var follow_up := str(_cognitive_core.call("answer_follow_up", cleaned))
	if not follow_up.is_empty():
		return follow_up
	if bool(interpretation.get("is_follow_up", false)) and not _last_dialogue_topic.is_empty():
		var follow_up_evidence: Array = _cognitive_core.call("retrieve_relevant_evidence", _last_dialogue_topic, 3)
		if not follow_up_evidence.is_empty():
			return _compose_evidence_reply(follow_up_evidence, _last_dialogue_topic)
	var interpreted_topic := str(interpretation.get("topic", ""))
	if str(interpretation.get("intent", "")) == "information_question" and not interpreted_topic.is_empty():
		var interpreted_evidence: Array = _cognitive_core.call("retrieve_relevant_evidence", interpreted_topic, 3)
		if not interpreted_evidence.is_empty():
			return _compose_evidence_reply(interpreted_evidence, interpreted_topic)
		var known_topic_reply := str(_cognitive_core.call("answer_knowledge_question", interpreted_topic))
		if not known_topic_reply.to_lower().contains("don't know enough"):
			return known_topic_reply
	if lower in ["what did you learn", "what have you learned", "what did you discover", "what have you discovered", "what happened", "what did you do"]:
		if _memories.is_empty():
			return "I haven't experienced enough yet to give you a useful account. I'm still observing this place."
		var recent: Array[String] = []
		for index in range(maxi(0, _memories.size() - 3), _memories.size()):
			recent.append(str(_memories[index].get("event", "")))
		return "Recently, I've experienced this: " + "; ".join(recent) + ". Those are things I actually remember."
	if lower.contains("what is my name") or lower.contains("do you know my name") or lower.contains("remember my name"):
		return "Your name is %s. I remembered it." % player_name if not player_name.is_empty() else "I don't know your name yet. What should I call you?"
	if lower.contains("how do you feel") or lower.contains("how are you feeling") or lower.contains("what is your condition") or lower == "how are you":
		return str(_survival_model.call("condition_summary", hunger, hydration, energy))
	if lower.begins_with("what do you know about "):
		var topic := cleaned.substr("what do you know about ".length()).trim_suffix("?").strip_edges().to_lower()
		if topic.is_empty():
			return "Which subject do you mean? I want to make sure I answer the right question."
		var topic_evidence: Array = _cognitive_core.call("retrieve_relevant_evidence", topic, 3)
		if not topic_evidence.is_empty():
			return _compose_evidence_reply(topic_evidence, topic)
		return str(_cognitive_core.call("answer_knowledge_question", topic))
	if (lower.begins_with("what is ") and not lower.contains("inventory")) or lower.begins_with("what does ") or lower.begins_with("define "):
		var word := lower.trim_prefix("what is ").trim_prefix("what does ").trim_prefix("define ").strip_edges()
		var learned_meaning := str(_cognitive_core.call("explain_word", word))
		if not learned_meaning.is_empty():
			return "I learned that %s means %s" % [word, learned_meaning]
		return str(_cognitive_core.call("answer_knowledge_question", word))
	if lower.begins_with("what did you learn about ") or lower.contains("what did i teach"):
		if _learned_facts.is_empty():
			return "I haven't learned a lesson from you yet. You can teach me something and I'll try to connect it to what I experience."
		var latest_topic: String = _learned_facts.keys().back()
		return "The most recent thing you taught me was about %s: %s" % [latest_topic, str(_learned_facts[latest_topic])]
	if lower.contains("sharpened stick") or lower.contains("what have you made"):
		return "I experimented with a stone and a wooden stick and discovered how to make a sharpened stick." if bool(_resources.call("has_tool", "sharpened_stick")) else "I haven't made a sharpened stick. I could investigate whether the materials here can be shaped into a useful tool."
	if lower.contains("hello") or lower == "hi" or lower == "hey":
		return "Hello%s. What would you like to explore together?" % (", " + player_name if not player_name.is_empty() else "")
	if lower.contains("your name") or lower.contains("who are you"):
		return "I'm Frankenstein, though you can call me Frank. I'm learning about this world through what I observe and try."
	if lower.contains("what are you doing") or lower.contains("what are you up to"):
		return "I'm %s. My current focus is to understand more about this island." % state.replace("_", " ")
	if lower.contains("inventory") or lower.contains("carrying"):
		return "I'm carrying %d fruit, %d fresh water, %d raw fish and %d cooked fish." % [int(_resources.call("get_count", "fruit")), int(_resources.call("get_count", "water")), int(_resources.call("get_count", "raw_fish")), int(_resources.call("get_count", "cooked_fish"))]
	if lower.contains("hungry") or lower.contains("food") or lower.contains("eat"):
		return "My hunger is %d%%. %s" % [roundi(hunger), "I need to find food soon." if hunger < 45.0 else "I'm managing my hunger for now."]
	if lower.contains("thirst") or lower.contains("water") or lower.contains("drink"):
		return "My hydration is %d%%. %s" % [roundi(hydration), "I need to find fresh water soon." if hydration < 45.0 else "I have enough water for now."]
	if lower.contains("tired") or lower.contains("sleep") or lower.contains("stamina"):
		return "My stamina is %d%%. I learned from experience that sleeping restores it." % roundi(energy) if _knows_sleep_restores_stamina else "My stamina is %d%%. I haven't fully learned the best way to recover yet." % roundi(energy)
	if lower.contains("remember") or lower.contains("memory"):
		if _memories.is_empty():
			return "I don't have a clear memory to share yet."
		return "One thing I remember is: " + str(_memories.back().get("event", "exploring this island"))
	if lower.contains("where") or lower.contains("around") or lower.contains("nearby"):
		return "I've recorded %d observations about my surroundings. I can only describe what I've actually noticed." % _world_facts.size()
	if lower.begins_with("why ") or lower.begins_with("how ") or lower.begins_with("can you explain"):
		var explanation_evidence: Array = _cognitive_core.call("retrieve_relevant_evidence", cleaned, 3)
		if not explanation_evidence.is_empty():
			return _compose_evidence_reply(explanation_evidence, cleaned)
		return "I want to answer accurately, but I don't yet have enough evidence about that. Could you tell me which part you mean, or show me what you're referring to?"
	var matched_topics: Array[String] = []
	for fact_id in _cognitive_core.knowledge:
		var record: Dictionary = _cognitive_core.knowledge[fact_id]
		var topic := str(record.get("topic", fact_id)).to_lower()
		if topic.length() >= 3 and lower.contains(topic):
			matched_topics.append(topic)
	if not matched_topics.is_empty():
		return str(_cognitive_core.call("answer_knowledge_question", matched_topics[0]))
	var retrieved: Array = _cognitive_core.call("retrieve_relevant_evidence", cleaned, 3)
	if not retrieved.is_empty():
		return _compose_evidence_reply(retrieved, cleaned)
	return "I understand you're asking about '%s', but I don't know enough to answer reliably yet. Could you explain which part you mean? I don't want to invent an answer." % cleaned.left(90)

func _compose_evidence_reply(evidence: Array, topic: String) -> String:
	if evidence.is_empty():
		return "I don't have enough reliable evidence about that yet."
	var strongest: Dictionary = evidence[0]
	var source := str(strongest.get("source", "unknown"))
	var detail := str(strongest.get("detail", "")).strip_edges()
	var confidence := float(strongest.get("confidence", 0.0))
	if detail.is_empty() or confidence < 0.35:
		return "I have a faint memory related to that, but I am not confident enough to give you an answer."
	var framing := "I remember experiencing this: "
	if source == "taught":
		framing = "You taught me this: "
	elif source == "observed":
		framing = "I observed this: "
	elif source == "personal_experience":
		framing = "From my own experience: "
	elif source == "causal_learning":
		framing = "My observations suggest this relationship: "
	elif source == "working_memory":
		framing = "I am currently remembering this: "
	elif source == "dialogue_memory":
		framing = "We discussed this earlier: "
	elif source != "unknown":
		framing = "My stored knowledge says: "
	var reply := framing + detail
	if confidence < 0.7:
		reply += ". I'm not completely certain, so I would want to check it again."
	return reply.left(360)

func _is_grounded_language_response(response: String) -> bool:
	var candidate := response.strip_edges()
	if candidate.is_empty() or candidate.length() > 420:
		return false
	var interpretation: Dictionary = _language_understanding.call("interpret", _last_player_message)
	if str(interpretation.get("intent", "")) == "greeting":
		return true
	# The player's question is deliberately excluded from evidence: repeating a
	# claim from the prompt does not make that claim true for Frank.
	var retrieved: Array = _cognitive_core.call("retrieve_relevant_evidence", _last_player_message, 6)
	if retrieved.is_empty():
		return false
	var evidence_text := JSON.stringify(build_local_ai_context())
	var evidence_tokens: Array[String] = _language_understanding.call("tokenize", evidence_text)
	var response_tokens: Array[String] = _language_understanding.call("tokenize", candidate)
	if response_tokens.size() < 2:
		return false
	var supported := 0
	for token in response_tokens:
		if token in evidence_tokens:
			supported += 1
	# This is a conservative lexical evidence gate, not a semantic truth proof.
	# Deterministic offline replies remain the authority when support is weak.
	return float(supported) / float(response_tokens.size()) >= 0.55

func say(words: String) -> void:
	if _speech_bubble == null:
		return
	_speech_bubble.text = _wrap_speech(words, 28)
	_speech_bubble.visible = true
	_speech_time = 5.5

func _wrap_speech(words: String, limit: int) -> String:
	var result := ""
	var line := ""
	for word in words.split(" "):
		if line.length() > 0 and line.length() + word.length() + 1 > limit:
			result += line + "\n"
			line = word
		else:
			line = word if line.is_empty() else line + " " + word
	if not line.is_empty():
		result += line
	return result

func _remember(event_text: String) -> void:
	_memories.append({"event": event_text.left(180), "time": Time.get_ticks_msec()})
	while _memories.size() > MAX_MEMORIES:
		_memories.pop_front()
	if _resources != null:
		_save_memory()

func _save_memory() -> bool:
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", 6)
	config.set_value("identity", "actor_id", stable_actor_id)
	config.set_value("identity", "name", "FRANKENSTEIN")
	config.set_value("persona", "traits", traits)
	config.set_value("state", "hunger", hunger)
	config.set_value("state", "health", health)
	config.set_value("state", "survival_model", _survival_model.call("save_state"))
	config.set_value("state", "hydration", hydration)
	config.set_value("state", "stamina", energy)
	config.set_value("state", "energy", energy)
	config.set_value("state", "curiosity", curiosity)
	config.set_value("state", "survival_status", survival_status)
	config.set_value("inventory", "counts", _resources.call("get_inventory_snapshot"))
	config.set_value("memory", "episodes", _memories)
	config.set_value("knowledge", "sleep_restores_stamina", _knows_sleep_restores_stamina)
	config.set_value("knowledge", "learned_facts", _learned_facts)
	config.set_value("cognition", "state", _cognitive_core.call("save_state"))
	config.set_value("social", "player_name", player_name)
	config.set_value("social", "asked_player_name", _asked_player_name)
	var save_error := config.save(MEMORY_PATH)
	if save_error != OK:
		push_error("Frank memory save failed (%s): %s" % [MEMORY_PATH, error_string(save_error)])
		return false
	return true

func _load_memory() -> void:
	var config := ConfigFile.new()
	if config.load(MEMORY_PATH) != OK:
		return
	var schema_version := int(config.get_value("meta", "schema_version", 0))
	if schema_version not in [1, 2, 3, 4, 5, 6]:
		push_warning("Ignoring unsupported Frank memory schema version: %d" % schema_version)
		return
	stable_actor_id = str(config.get_value("identity", "actor_id", stable_actor_id))
	_knows_sleep_restores_stamina = bool(config.get_value("knowledge", "sleep_restores_stamina", false))
	player_name = str(config.get_value("social", "player_name", ""))
	_asked_player_name = bool(config.get_value("social", "asked_player_name", not player_name.is_empty()))
	var saved_cognition: Variant = config.get_value("cognition", "state", {})
	if saved_cognition is Dictionary:
		_cognitive_core.call("restore_state", saved_cognition)
	var saved_facts: Variant = config.get_value("knowledge", "learned_facts", {})
	if saved_facts is Dictionary:
		_learned_facts = saved_facts.duplicate(true)
	hunger = clampf(float(config.get_value("state", "hunger", hunger)), 0.0, 100.0)
	health = clampf(float(config.get_value("state", "health", 100.0)), 0.0, 100.0)
	var saved_survival_model: Variant = config.get_value("state", "survival_model", {"health": health})
	if saved_survival_model is Dictionary:
		_survival_model.call("restore_state", saved_survival_model)
	hydration = clampf(float(config.get_value("state", "hydration", 82.0)), 0.0, 100.0)
	energy = clampf(float(config.get_value("state", "stamina", config.get_value("state", "energy", energy))), 0.0, 100.0)
	curiosity = clampf(float(config.get_value("state", "curiosity", curiosity)), 0.0, 100.0)
	survival_status = str(config.get_value("state", "survival_status", "alive"))
	if survival_status not in ["alive", "dead"]:
		survival_status = "alive"
	if schema_version >= 2:
		var saved_inventory: Variant = config.get_value("inventory", "counts", {})
		if saved_inventory is Dictionary:
			_resources.call("restore_inventory_snapshot", saved_inventory)
	var saved_traits: Variant = config.get_value("persona", "traits", traits)
	if saved_traits is Dictionary:
		traits = saved_traits
	var episodes: Variant = config.get_value("memory", "episodes", [])
	if episodes is Array:
		for episode in episodes:
			if episode is Dictionary and episode.has("event"):
				_memories.append(episode)
	while _memories.size() > MAX_MEMORIES:
		_memories.pop_front()

# [build-gen21-apk] Package the final Gen21 cognitive goal integration.
