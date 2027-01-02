extends Node
## Reusable, actor-led material experimentation. Outcomes are explicit and persist as actor knowledge.

const INTERACTION_RANGE := 2.4

func attempt_sharpen_stick(actor: Node3D, stick: Node3D, stone: Node3D) -> Dictionary:
	if not is_instance_valid(actor) or not is_instance_valid(stick) or not is_instance_valid(stone):
		return {"success": false, "reason": "missing_material"}
	if actor.global_position.distance_to(stick.global_position) > INTERACTION_RANGE or actor.global_position.distance_to(stone.global_position) > INTERACTION_RANGE:
		return {"success": false, "reason": "out_of_reach"}
	if str(stick.get_meta("material_kind", "")) != "wood" or str(stone.get_meta("material_kind", "")) != "stone":
		return {"success": false, "reason": "unsuitable_materials"}
	if bool(stick.get_meta("transformed", false)):
		return {"success": false, "reason": "already_transformed"}
	var inventory := actor.get_node_or_null("ActorResources")
	if inventory == null or not inventory.has_method("can_add") or not inventory.has_method("add"):
		return {"success": false, "reason": "missing_inventory"}
	if not bool(inventory.call("can_add", "sharpened_stick", 1)):
		return {"success": false, "reason": "inventory_full"}
	if not bool(inventory.call("add", "sharpened_stick", 1)):
		return {"success": false, "reason": "inventory_full"}
	stick.set_meta("transformed", true)
	var resource_mesh := stick.get_node_or_null("NaturalResourceMesh") as MeshInstance3D
	if resource_mesh != null:
		var sharpened_mesh := CylinderMesh.new()
		sharpened_mesh.top_radius = 0.006
		sharpened_mesh.bottom_radius = 0.065
		sharpened_mesh.height = 0.85
		resource_mesh.mesh = sharpened_mesh
	stick.set_meta("tool_kind", "sharpened_stick")
	stick.set_meta("durability", 65.0)
	stick.set_meta("sharpness", 0.65)
	var world_manager := actor.get_tree().get_first_node_in_group("world_state_manager")
	if world_manager != null and world_manager.has_method("save_object"):
		world_manager.call("save_object", stick)
	var persistence := actor.get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null and persistence.has_method("save_snapshot"):
		persistence.call("save_snapshot")
	if actor.has_method("_remember"):
		actor.call("_remember", "I experimented by working a stone against a wooden stick. It became a sharpened stick.")
	return {"success": true, "result": "sharpened_stick", "sharpness": 0.65, "durability": 65.0}

func describe_material(material: Node3D) -> Dictionary:
	if not is_instance_valid(material):
		return {}
	return {
		"kind": str(material.get_meta("material_kind", "unknown")),
		"hardness": float(material.get_meta("hardness", 0.0)),
		"mass": float(material.get_meta("mass", 0.0)),
		"durability": float(material.get_meta("durability", 0.0)),
		"transformed": bool(material.get_meta("transformed", false))
	}
