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
	var step := maxf(0.0, delta)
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
	if next_hunger <= 8.0 or next_hydration <= 8.0:
		health = maxf(0.0, health - HEALTH_CRITICAL_RATE * step)
	else:
		health = minf(MAX_VALUE, health + 0.025 * step)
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
