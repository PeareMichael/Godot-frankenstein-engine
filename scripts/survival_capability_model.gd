extends RefCounted
## Capability-driven survival model. Needs change according to what Frank is physically doing.
## This model intentionally keeps death as a separate policy decision so future experiment modes
## can override fatal outcomes without disabling needs, health, learning, or world simulation.

const MAX_VALUE := 100.0
const HUNGER_BASE_RATE := 0.22
const HUNGER_ACTIVITY_RATE := 0.07
const HYDRATION_BASE_RATE := 0.27
const HYDRATION_ACTIVITY_RATE := 0.13
const STAMINA_WALK_RATE := 0.20
const STAMINA_CARRY_RATE := 0.18
const STAMINA_REST_RECOVERY := 0.32
const HEALTH_CRITICAL_RATE := 0.08

var health := 100.0

func advance(delta: float, hunger: float, hydration: float, stamina: float, movement_speed: float, carrying: bool, resting: bool, sleeping: bool) -> Dictionary:
	var step := maxf(0.0, delta) if is_finite(delta) else 0.0
	var active := movement_speed > 0.15
	var activity_scale := clampf(movement_speed / 1.9, 0.0, 1.5) if active else 0.0
	var hunger_rate := HUNGER_BASE_RATE + HUNGER_ACTIVITY_RATE * activity_scale
	var hydration_rate := HYDRATION_BASE_RATE + HYDRATION_ACTIVITY_RATE * activity_scale
	if carrying:
		hunger_rate += HUNGER_ACTIVITY_RATE * 0.35
		hydration_rate += HYDRATION_ACTIVITY_RATE * 0.45
	var next_hunger := clampf(hunger - hunger_rate * step, 0.0, MAX_VALUE)
	var next_hydration := clampf(hydration - hydration_rate * step, 0.0, MAX_VALUE)
	var next_stamina := clampf(stamina, 0.0, MAX_VALUE)
	if sleeping:
		# The existing learned sleep action grants its discrete +5 recovery on wake.
		pass
	elif resting:
		next_stamina = minf(MAX_VALUE, next_stamina + STAMINA_REST_RECOVERY * step)
	elif active or carrying:
		var stamina_rate := STAMINA_WALK_RATE * activity_scale
		if carrying:
			stamina_rate += STAMINA_CARRY_RATE
		next_stamina = maxf(0.0, next_stamina - stamina_rate * step)
	# Integrate health across the exact point at which either need becomes critical.
	# Applying the final threshold state to the entire frame made large and small time steps
	# produce different health outcomes.
	var hunger_critical_after := 0.0 if hunger <= 8.0 else (hunger - 8.0) / hunger_rate
	var hydration_critical_after := 0.0 if hydration <= 8.0 else (hydration - 8.0) / hydration_rate
	var critical_starts_after := minf(hunger_critical_after, hydration_critical_after)
	var non_critical_duration := minf(step, critical_starts_after)
	var critical_duration := maxf(0.0, step - non_critical_duration)
	health = clampf(health + 0.025 * non_critical_duration - HEALTH_CRITICAL_RATE * critical_duration, 0.0, MAX_VALUE)
	return {
		"hunger": next_hunger,
		"hydration": next_hydration,
		"stamina": next_stamina,
		"health": health,
		"hunger_rate": hunger_rate,
		"hydration_rate": hydration_rate,
		"active": active,
		"carrying": carrying,
		"resting": resting,
		"sleeping": sleeping
	}

func condition_summary(hunger: float, hydration: float, stamina: float) -> String:
	var conditions: Array[String] = []
	if hunger <= 8.0:
		conditions.append("starving")
	elif hunger <= 35.0:
		conditions.append("hungry")
	if hydration <= 8.0:
		conditions.append("severely dehydrated")
	elif hydration <= 35.0:
		conditions.append("thirsty")
	if stamina <= 8.0:
		conditions.append("exhausted")
	elif stamina <= 35.0:
		conditions.append("tired")
	if conditions.is_empty():
		return "I feel well and have enough energy to explore."
	return "I feel " + ", ".join(PackedStringArray(conditions)) + "."

func save_state() -> Dictionary:
	return {"health": health}

func restore_state(data: Dictionary) -> void:
	health = clampf(float(data.get("health", 100.0)), 0.0, MAX_VALUE)
