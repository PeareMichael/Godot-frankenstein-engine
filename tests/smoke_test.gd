extends SceneTree
## Gen 10 resource/AI acceptance with Gen 9/8/7 gameplay regression checks.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	assert(main_scene != null, "Main scene must load")
	var world := main_scene.instantiate()
	root.add_child(world)
	await process_frame
	for _frame in range(6):
		await physics_frame

	var island := world.get_node_or_null("IslandTerrain") as StaticBody3D
	assert(island != null and island.is_in_group("island"), "Island terrain must exist")
	assert(island.get_node_or_null("IslandCollision") != null, "Island collision must exist")
	assert(island.get_node_or_null("CoastalCliffMesh") != null, "Island must have a visible coastal side wall")
	assert(island.get_node_or_null("CoastalCliffCollision") != null, "Coastal cliff must prevent walking off the terrain edge")
	var terrain_collision := island.get_node("IslandCollision") as CollisionShape3D
	var collision_mesh := terrain_collision.shape as ConcavePolygonShape3D
	assert(collision_mesh != null and collision_mesh.get_faces().size() >= 20000, "Walkable collision must contain the generated island surface")
	var terrain_mesh := island.get_node("ProceduralIslandMesh") as MeshInstance3D
	assert(terrain_mesh != null and terrain_mesh.mesh != null, "Procedural island mesh must exist")
	assert(terrain_mesh.mesh.get_aabb().size.x >= 80.0 and terrain_mesh.mesh.get_aabb().size.x <= 88.0 and terrain_mesh.mesh.get_aabb().size.z >= 76.0 and terrain_mesh.mesh.get_aabb().size.z <= 86.0, "Irregular island bounds must measure approximately 84 m across")
	assert(world.get_node_or_null("SurroundingOcean") != null, "Surrounding ocean must exist")
	assert(world.get_node_or_null("DeepWaterRecovery") is Area3D, "Deep water must have a player recovery boundary")
	var ocean := world.get_node("SurroundingOcean") as MeshInstance3D
	assert(ocean.mesh.get_aabb().size.x >= 790.0, "Ocean must extend well beyond the island")
	assert(world.call("_coast_radius", 0.0) != world.call("_coast_radius", PI * 0.5), "Coastline must vary by direction")
	assert(absf(float(world.call("_coast_radius", 0.0)) - float(world.call("_coast_radius", PI * 0.5))) > 1.0, "Coastline variation must be visible")
	assert(float(world.call("_terrain_height", Vector2.ZERO)) > 0.8, "Central camp clearing must be above sea level")
	assert(float(world.call("_terrain_height", Vector2(0.0, -40.0))) < 0.5, "Coastal terrain must slope toward sea level")

	var player := world.get_node("Player") as CharacterBody3D
	assert(player != null and player.is_in_group("player"), "Player must exist")
	assert(player.up_direction.is_equal_approx(Vector3.UP), "Player must use world-up gravity")
	assert(player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") != null, "Third-person camera must exist")
	assert(player.camera.fov >= 60.0 and player.camera.fov <= 80.0, "Perspective FOV must remain natural")
	assert(player.camera_pivot.rotation.x < -0.1, "Opening camera must look down enough to frame the island and camp")
	assert(absf(absf(player.rotation.y) - PI) < 0.01, "Player must initially face the central camp")
	var spring_arm := player.get_node("CameraPivot/SpringArm3D") as SpringArm3D
	assert(player.interaction_ray.target_position.length() >= 3.5, "Interaction ray must cover the configured forward interaction reach from the player head")
	assert(spring_arm.spring_length >= 5.5 and spring_arm.spring_length <= 7.0, "Camera framing must show more of the expanded island while retaining third-person control")
	assert(player.camera.near <= 0.1 and player.camera.far >= 200.0, "Camera must see the expanded island")
	var player_collision := player.get_node("CollisionShape3D") as CollisionShape3D
	var capsule := player_collision.shape as CapsuleShape3D
	assert(is_equal_approx(capsule.height, 1.8), "Player remains the 1.8 m scale reference")
	assert(player.get_node("CharacterVisual").get_script().resource_path == "res://scripts/character_visual.gd", "Player must retain the original shared humanoid visual")
	var skeleton := player.get_node("CharacterVisual/HumanoidSkeleton") as Skeleton3D
	assert(skeleton != null and skeleton.get_bone_count() >= 18, "Reusable humanoid skeleton must exist")
	assert(skeleton.find_bone("head") >= 0 and skeleton.find_bone("upper_leg.L") >= 0 and skeleton.find_bone("hand.R") >= 0, "Humanoid bone names must be stable")
	var upper_arm_attachment := skeleton.get_node("Attach_upper_arm_L") as BoneAttachment3D
	var upper_arm_mesh := upper_arm_attachment.get_child(0) as MeshInstance3D
	assert(absf((upper_arm_mesh.quaternion * Vector3.DOWN).x) > 0.85, "Upper-arm capsule must align along the arm bone instead of pointing vertically")
	assert(get_nodes_in_group("grabbable").size() == 6, "All six grabbable props must remain")
	assert(get_nodes_in_group("interaction_reticle").size() == 1, "Interaction reticle must remain")

	var decorative_trees := get_nodes_in_group("decorative_tree")
	assert(decorative_trees.size() >= 12, "Island must have a meaningful population of correctly scaled trees")
	var first_tree := decorative_trees[0] as Node3D
	var tree_trunk_mesh := first_tree.get_child(0) as MeshInstance3D
	var tree_trunk := tree_trunk_mesh.mesh as CylinderMesh
	assert(tree_trunk.height >= 3.0, "Decorative trees must be substantially taller than the player torso")
	var harvest_tree := world.get_node("harvest_tree_oak_01")
	assert(harvest_tree.is_in_group("harvestable_tree"), "Harvestable trees must remain distinct interactables")
	var harvest_trunk := harvest_tree.get_node("HarvestTrunk") as MeshInstance3D
	assert((harvest_trunk.mesh as CylinderMesh).height >= 3.0, "Harvestable trees must use world scale")

	var camp := world.get_node_or_null("CentralBaseCamp") as Node3D
	assert(camp != null and camp.is_in_group("central_base_camp"), "Central base camp must exist")
	assert(camp.get_node_or_null("CampShelter") != null, "Camp must have a shelter")
	var shelter := camp.get_node("CampShelter")
	var shelter_collisions := shelter.find_children("*", "CollisionShape3D", true, false)
	assert(shelter_collisions.size() >= 7, "Shelter posts, roof panels and back wall must all have collision")
	assert(camp.get_node("CampBedroll") is StaticBody3D, "Bedroll must have matching physical collision")
	assert(camp.get_node("CampLogSeat") is StaticBody3D, "Camp seating must have matching physical collision")
	var clearing_height := float(world.call("_terrain_height", Vector2.ZERO))
	assert(absf(float(world.call("_terrain_height", Vector2(3.0, 3.0))) - clearing_height) < 0.05, "Central camp clearing must remain level and walkable")
	assert(camp.get_node_or_null("campfire_start") != null, "Campfire must remain interactive")
	assert(camp.get_node("campfire_start").get_child_count() >= 13, "Campfire must have a visible fire ring")
	assert(camp.get_node_or_null("CampBedroll") != null, "Camp must have a bedroll")
	assert(camp.get_node_or_null("CampStorage") != null, "Camp must have storage")
	assert(camp.get_node_or_null("CampWoodStack") != null, "Camp must have a wood supply stack")
	assert(get_nodes_in_group("grabbable").size() == 6, "Camp additions must not remove physics props")
	assert(get_nodes_in_group("interaction_reticle").size() == 1, "Interaction reticle must remain")
	assert(get_nodes_in_group("island").size() == 1, "There must be one island terrain body")
	assert(get_nodes_in_group("ocean").size() == 1, "There must be one surrounding ocean")
	assert(get_nodes_in_group("camp_trail_segment").size() >= 32, "Base camp must have four terrain-following paths leading toward the coast")
	for trail in get_nodes_in_group("camp_trail_segment"):
		assert(trail.has_meta("ground_start_height") and trail.has_meta("ground_end_height"), "Every trail segment must record its terrain-following endpoints")

	var resources := player.get_node_or_null("ActorResources")
	assert(resources != null, "Actor-owned resource ledger must be attached")
	assert(resources.call("has_tool", "fishing_rod"), "Player must start with a fishing rod")
	assert(resources.call("get_count", "fishing_rod") == 1, "Player must start with exactly one fishing rod")
	assert(resources.call("get_definition", "fruit").get("edible", false), "Fruit must be defined as edible")
	resources.call("add", "fruit", 2)
	assert(resources.call("get_count", "fruit") == 2, "Inventory must add and count fruit")
	assert(resources.call("consume", "fruit") and resources.call("get_count", "fruit") == 1, "Inventory must consume edible items")
	assert(not resources.call("consume", "wood"), "Non-edible materials must not be consumable")
	var fruit_tree := world.get_node_or_null("FruitTree")
	assert(fruit_tree != null and fruit_tree.is_in_group("food_source"), "A visible fruit source must exist")
	var initial_fruit_stock := int(fruit_tree.get("fruit_stock"))
	assert(fruit_tree.call("can_interact", player), "Fruit source must be collectable")
	assert(fruit_tree.call("get_observation", player).get("fruit_stock", 0) > 0, "Fruit stock must be observable")
	var pond := world.get_node_or_null("InlandPond")
	assert(pond != null and pond.is_in_group("inland_pond"), "Functional inland pond must exist")
	assert(pond.call("get_observation", player).get("fish_stock", 0) > 0, "Pond fish stock must be observable")
	var resident := world.get_node_or_null("FirstAutonomousResident") as CharacterBody3D
	assert(resident != null and resident.is_in_group("autonomous_ai") and get_nodes_in_group("autonomous_ai").size() == 1, "Exactly one autonomous resident must spawn")
	assert(resident.get_node_or_null("CameraPivot") == null and resident.get_node_or_null("TouchRoot") == null, "AI must not inherit player camera or touch HUD")
	assert(resident.get_node_or_null("ActorResources") != null, "AI must have its own actor inventory")
	var frank_resources := resident.get_node("ActorResources")
	assert(frank_resources.call("get_count", "fruit") == 0, "Frank must begin with an independent empty food inventory")
	assert(frank_resources.call("get_definition", "water").get("hydration_restore", 0.0) == 38.0, "Fresh water must be a defined consumable inventory resource")
	assert(resident.get("hydration") >= 0.0 and resident.get("hydration") <= 100.0, "Frank hydration must be bounded")
	assert(resident.get("hunger") >= 0.0 and resident.get("hunger") <= 100.0, "Frank hunger must be bounded")
	assert(resident.get("energy") >= 0.0 and resident.get("energy") <= 100.0, "Frank stamina must be bounded")
	assert(resident.get("survival_status") == "alive", "Frank must begin alive")
	assert(world.get_node("CentralBaseCamp/CampBedroll").is_in_group("frank_rest_spot"), "Frank must be able to discover the camp bedroll as a rest location")
	assert(world.get_node("InlandPond").is_in_group("inland_pond"), "Frank must be able to discover the inland freshwater pond")
	assert(resident.has_method("_pass_out") and resident.has_method("_die_from_deprivation") and resident.has_method("_best_food_item"), "Frank must expose testable survival state transitions and inventory selection")
	assert(resident.get_node_or_null("CharacterVisual") != null, "AI must reuse the shared character visual")
	assert(resident.get_node_or_null("ResidentStatus") is Label3D, "FRANKENSTEIN full nameplate must exist")
	assert((resident.get_node("ResidentStatus") as Label3D).text == "FRANKENSTEIN", "Top nameplate line must read exactly FRANKENSTEIN")
	assert((resident.get_node("ResidentNickname") as Label3D).text == "\"Frank\"", "Second nameplate line must include the exact quoted nickname")
	assert(resident.get_node_or_null("SpeechBubble") is Label3D, "Frank must have an in-world speech bubble")
	assert(resident.is_in_group("frankenstein_resident"), "The upgraded Gen 10 resident must retain a stable Frankenstein identity")
	var frank_visual := resident.get_node("CharacterVisual")
	assert(frank_visual.get_script().resource_path == "res://scripts/frankenstein_visual.gd", "Frank must use his isolated Frankenstein avatar visual")
	var frank_head := frank_visual.get_node("HumanoidSkeleton/Attach_head")
	assert(frank_head.get_child_count() >= 7, "Frankenstein avatar must include a face and visible bolt details")
	assert((frank_visual.get_node("HumanoidSkeleton/Attach_chest").get_child(0).mesh is BoxMesh), "Frank must have a defined torso rather than a narrow stick rig")
	assert(frank_visual.get_node_or_null("HumanoidSkeleton/Attach_hand_L") != null and frank_visual.get_node_or_null("HumanoidSkeleton/Attach_hand_R") != null, "Frank must have both hands")
	assert(frank_visual.get_node_or_null("HumanoidSkeleton/Attach_foot_L") != null and frank_visual.get_node_or_null("HumanoidSkeleton/Attach_foot_R") != null, "Frank must have both feet")
	assert((resident.get_node("ResidentStatus") as Label3D).position.y > (resident.get_node("ResidentNickname") as Label3D).position.y, "Full name must be directly above the quoted nickname")
	assert((resident.get_node("SpeechBubble") as Label3D).outline_size >= 6, "Speech output must have sufficient visual contrast")
	assert(resident.call("receive_player_message", "hello").to_lower().contains("hello"), "Frank must reply contextually to player text")
	assert(resident.call("receive_player_message", "what is in your inventory").contains("fruit"), "Frank must be able to describe his carried resources")
	assert((resident.get_node("SpeechBubble") as Label3D).visible, "Frank's reply must appear in his world speech bubble")
	assert(FileAccess.file_exists("user://frankenstein_memory.cfg"), "Frank's episodic memory must persist to local storage")
	var export_config := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert(export_config.contains("version/code=12") and export_config.contains("version/name=\"0.12.0\""), "Gen 12 Android package version must be incremented")
	assert(export_config.contains("architectures/armeabi-v7a=true") and export_config.contains("architectures/arm64-v8a=true"), "Both configured Android ARM ABIs must be preserved")
	assert(fruit_tree.call("interact", player), "Player must collect fruit through the shared interaction contract")
	assert(resources.call("get_count", "fruit") == 2, "Fruit collection must update actor inventory")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).size() == 4, "Collecting fruit must visibly deplete one fruit mesh")
	assert(resources.call("consume", "fruit"), "Collected fruit must be consumable")
	assert(pond.find_children("VisiblePondFish_*", "MeshInstance3D", true, false).size() >= 4, "Pond must display visible fish")
	assert(resident.get_node_or_null("ResidentStatus") is Label3D, "AI must expose a readable in-world status label")
	var fishing := world.get_node("shore_fishing_spot")
	var fishing_point := Vector2(fishing.global_position.x, fishing.global_position.z)
	var fishing_ratio := float(world.call("_normalized_coast_distance", fishing_point))
	assert(fishing_ratio >= 0.88 and fishing_ratio <= 0.92, "Fishing interaction must sit on accessible shore, not underwater")
	assert(float(world.call("_terrain_height", fishing_point)) > 0.0, "Fishing interaction point must remain above sea level")
	var ripple := fishing.get_node("FishingRipple") as MeshInstance3D
	assert(absf(ripple.global_position.y - 0.025) < 0.08, "Fishing ripple must sit at the water surface")
	assert(float(world.call("_normalized_coast_distance", Vector2(ripple.global_position.x, ripple.global_position.z))) > 1.0, "Fishing ripple must be placed just offshore")
	var tree := world.get_node("harvest_tree_oak_01")
	var campfire := camp.get_node("campfire_start")
	assert(fishing.has_method("get_observation") and tree.has_method("interact") and campfire.has_method("can_interact"), "World objects must expose shared actor interaction contract")
	assert(fishing.call("interact", player), "Fishing spot must yield raw fish")
	assert(resources.call("get_count", "raw_fish") == 1, "Fishing must add one raw fish")
	assert(not fishing.call("interact", player), "Fishing spot cooldown must prevent immediate repeat")
	# Exercise the actual camera ray from the player rather than calling interact directly.
	player.global_position = Vector3(fishing_point.x, float(world.call("_terrain_height", fishing_point)) + 0.06, fishing_point.y + 1.5)
	player.rotation.y = 0.0
	player.camera_pivot.rotation.x = deg_to_rad(-18.0)
	await physics_frame
	player.interaction_ray.force_raycast_update()
	assert(player.interaction_ray.is_colliding(), "Camera interaction ray must reach the shoreline object from normal player range")
	assert(player.interaction_ray.get_collider() == fishing, "Camera interaction ray must identify the fishing spot")
	# Verify that a physical prop can also be selected through the camera ray.
	var prop := get_nodes_in_group("grabbable")[0] as RigidBody3D
	var prop_ground := float(world.call("_terrain_height", Vector2(prop.global_position.x, prop.global_position.z)))
	player.global_position = Vector3(prop.global_position.x, prop_ground + 0.06, prop.global_position.z - 3.0)
	player.rotation.y = PI
	player.camera_pivot.rotation.x = deg_to_rad(-20.0)
	await physics_frame
	player.interaction_ray.force_raycast_update()
	assert(player.interaction_ray.is_colliding() and player.interaction_ray.get_collider() == prop, "Camera ray must target a real grabbable prop")
	player.touch_interact()
	assert(player.held_body == prop, "Player must be able to grab a prop through the camera ray")
	player.touch_throw()
	assert(player.held_body == null, "Player must be able to release and throw a grabbed prop")
	player.position = Vector3(3.5, float(world.call("_terrain_height", Vector2(3.5, -5.5))) + 0.06, -5.5)
	player.rotation.y = PI
	player.camera_pivot.rotation.x = deg_to_rad(-16.0)
	await physics_frame
	for _hit in range(3):
		assert(tree.call("interact", player), "Harvest tree must accept chop interaction")
	assert(resources.call("get_count", "wood") == 2, "Depleted tree must yield two wood")
	assert(not resources.call("remove", "wood", 999) and resources.call("get_count", "wood") == 2, "Inventory must reject underflow")
	assert(not tree.call("interact", player), "Depleted tree must not be harvestable again")
	assert(campfire.call("interact", player), "Ready-lit campsite fire must accept raw fish")
	assert(not campfire.call("interact", player), "Campfire must prevent overlapping cooking")
	await create_timer(3.2).timeout
	assert(resources.call("get_count", "cooked_fish") == 1, "Cooking timer must produce cooked fish")
	var transient_actor := Node3D.new()
	var transient_resources := Node.new()
	transient_resources.name = "ActorResources"
	transient_resources.set_script(load("res://scripts/actor_resources.gd"))
	transient_resources.call("add", "raw_fish", 1)
	transient_actor.add_child(transient_resources)
	root.add_child(transient_actor)
	assert(campfire.call("interact", transient_actor), "A second actor must be able to use the shared campfire")
	transient_actor.queue_free()
	await create_timer(3.2).timeout
	assert(not campfire.get("is_cooking") and resources.call("get_count", "cooked_fish") == 1, "Cooking timer must safely ignore an actor removed before completion")
	resources.call("remove", "fishing_rod", 1)
	assert(not pond.call("can_interact", player), "Pond fishing must require the fishing rod")
	assert(not pond.call("interact", player), "Pond must refuse catches without the rod")
	resources.call("add", "fishing_rod", 1)
	assert(pond.call("interact", player), "Rod-equipped player must catch fish from the inland pond")
	assert(pond.get("pond_fish_stock") == 5, "Pond stock must decrease after a successful catch")
	assert(pond.find_children("VisiblePondFish_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).size() == 5, "Catching fish must visibly deplete one fish mesh")
	assert(resources.call("get_count", "raw_fish") == 1, "Successful pond catch must add raw fish")
	for _catch in range(5):
		assert(pond.call("interact", player), "Pond must allow catches while stock remains")
	assert(pond.get("pond_fish_stock") == 0 and not pond.call("can_interact", player), "Pond must become unavailable when fish stock is empty")
	assert(pond.find_children("VisiblePondFish_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).is_empty(), "All fish visuals must deplete with pond stock")

	assert(player.control_mode == "joystick", "Virtual joystick must be the first-run movement mode")
	assert(resident != null and resident.is_in_group("autonomous_ai"), "First autonomous resident must be present as a separate actor")
	assert(resident.get_node_or_null("CharacterVisual/HumanoidSkeleton") != null, "Autonomous resident must reuse the humanoid rig")
	assert(resident.get_node_or_null("ResidentStatus") is Label3D, "Autonomous resident must expose a readable in-world status nameplate")
	player.set_control_mode("swipe")
	assert(player.control_mode == "swipe", "Swipe movement mode must remain selectable")
	player.set_control_mode("dpad")
	assert(player.control_mode == "dpad", "D-pad movement mode must remain selectable")
	player.set_control_mode("joystick")
	player.set_virtual_joystick_input(Vector2(0.0, -1.0))
	assert(player._movement_input().is_equal_approx(Vector2(0.0, -1.0)), "Virtual joystick input must reach the shared player movement path")
	player.set_virtual_joystick_input(Vector2.ZERO)
	assert(player._movement_input().is_zero_approx(), "Releasing the virtual joystick must stop its movement input")
	var hud := CanvasLayer.new()
	hud.set_script(load("res://scripts/touch_hud.gd"))
	root.add_child(hud)
	hud.call("setup", player)
	assert(hud.get_child_count() > 0, "Touch HUD must construct")
	var joystick := hud.get_node_or_null("TouchRoot/VirtualJoystick")
	assert(joystick != null and joystick.has_signal("vector_changed"), "Touch HUD must expose a working virtual joystick control")
	assert(hud.get_node_or_null("TouchRoot/ChatButton") is Button, "Touch HUD must provide a Chat button")
	assert(hud.get_node_or_null("TouchRoot/FrankChatPanel") is PanelContainer, "Touch HUD must provide a compact Frank chat panel")
	assert(not (hud.get_node("TouchRoot/FrankChatPanel") as PanelContainer).visible, "Frank chat must start closed so movement controls remain unobstructed")
	var movement_settings := hud.get_node("TouchRoot/MovementSettingsPanel") as PanelContainer
	movement_settings.visible = true
	hud.call("_toggle_chat")
	assert(not movement_settings.visible, "Opening Frank chat must close the movement settings panel")
	assert((hud.get_node("TouchRoot/FrankChatPanel") as PanelContainer).visible, "Chat button action must open the panel")
	hud.call("_close_chat")
	assert(not (hud.get_node("TouchRoot/FrankChatPanel") as PanelContainer).visible, "Chat close action must return to gameplay")
	hud.call("_toggle_chat")
	var frank_chat_input := hud.get("chat_input") as LineEdit
	frank_chat_input.text = "what is your name"
	hud.call("_send_chat")
	assert((hud.get("chat_history_label") as Label).text.contains("YOU: what is your name"), "Player chat must retain the submitted message")
	assert((hud.get("chat_history_label") as Label).text.contains("FRANK:"), "Player chat must show Frank's reply")
	var frank_save := ConfigFile.new()
	assert(frank_save.load("user://frankenstein_memory.cfg") == OK, "Frank's memory save must be readable")
	assert(int(frank_save.get_value("meta", "schema_version", 0)) == 2, "Frank's upgraded survival save must use schema version 2")
	var terrain_height: float = world.call("_terrain_height", Vector2(player.global_position.x, player.global_position.z))
	assert(player.global_position.y >= terrain_height - 0.1 and player.global_position.y < terrain_height + 0.5, "Player must spawn at island ground level")
	assert(player.is_on_floor(), "Player must establish physical ground contact after spawn")
	var safe_position := player.global_position
	player.global_position = Vector3(100.0, -4.0, 0.0)
	await physics_frame
	await physics_frame
	assert(player.global_position.distance_to(safe_position) < 0.5, "Deep-water recovery must return the player to the saved safe spawn")
	player.set_control_mode("dpad")
	var start_position := player.global_position
	Input.action_press("move_forward")
	for _frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	assert(player.global_position.distance_to(start_position) > 0.35, "D-pad fallback must move the grounded player")
	player.set_control_mode("joystick")
	player.set_virtual_joystick_input(Vector2(0.0, -1.0))
	var joystick_forward_start := player.global_position
	for _frame in range(30):
		await physics_frame
	player.set_virtual_joystick_input(Vector2.ZERO)
	assert(player.global_position.distance_to(joystick_forward_start) > 0.35, "Virtual joystick forward input must move the grounded player")
	player.set_virtual_joystick_input(Vector2(1.0, 0.0))
	var joystick_lateral_start := player.global_position
	for _frame in range(30):
		await physics_frame
	player.set_virtual_joystick_input(Vector2.ZERO)
	assert(player.global_position.distance_to(joystick_lateral_start) > 0.35, "Virtual joystick lateral input must move the grounded player")
	resident.set("hunger", 30.0)
	var ai_waited := 0.0
	while (int(fruit_tree.get("fruit_stock")) > initial_fruit_stock - 1 or resident.hunger <= 42.0) and ai_waited < 22.0:
		await create_timer(0.5).timeout
		ai_waited += 0.5
	assert(int(fruit_tree.get("fruit_stock")) <= initial_fruit_stock - 1, "Autonomous resident must collect fruit through the shared interaction contract")
	assert(resident.hunger > 60.0, "Autonomous resident must eat fruit and restore hunger")
	while int(fruit_tree.get("fruit_stock")) > 0:
		assert(fruit_tree.call("interact", player), "Fruit tree must allow collection while stock remains")
	assert(not fruit_tree.call("can_interact", player), "Fruit tree must become unavailable when fruit stock is empty")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).is_empty(), "All fruit visuals must deplete with fruit stock")
	fruit_tree.call("_process", 45.0)
	assert(int(fruit_tree.get("fruit_stock")) == 1, "Fruit stock must naturally regenerate over time")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).size() == 1, "Regenerated fruit must become visibly available again")
	var hydration_before_drinking := float(resident.get("hydration"))
	resident.set("state", "collect_water")
	resident.call("_process", 0.1)
	assert(frank_resources.call("get_count", "water") == 1, "Frank must collect and carry fresh water in his inventory before drinking")
	resident.call("_process", 1.1)
	assert(frank_resources.call("get_count", "water") == 0, "Frank must consume the carried water item when drinking")
	assert(float(resident.get("hydration")) > hydration_before_drinking, "Drinking carried fresh water must restore hydration")
	resident.set("energy", 14.0)
	resident.call("_choose_goal")
	assert(resident.get("state") == "seek_rest", "Before learning, Frank must seek sleep when stamina becomes critically low")
	resident.set("state", "sleep")
	var stamina_before_sleep := float(resident.get("energy"))
	resident.call("_process", 2.1)
	assert(float(resident.get("energy")) >= stamina_before_sleep + 4.7, "A sleep cycle must restore five percentage points of stamina")
	assert(resident.get("state") == "idle", "Frank must wake after one five-percent sleep recovery")
	assert(bool(resident.get("_knows_sleep_restores_stamina")), "Frank must learn and remember that sleep restores stamina")
	resident.set("energy", 30.0)
	resident.call("_choose_goal")
	assert(resident.get("state") == "seek_rest", "After learning, Frank must proactively seek sleep before stamina becomes critical")
	resident.set("energy", 92.0)
	resident.set("state", "idle")
	resident.call("_pass_out", "test severe hunger or thirst")
	assert(resident.get("survival_status") == "unconscious", "Severe hunger or thirst must make Frank pass out")
	resident.set("_passout_clock", 0.01)
	resident.call("_process", 0.1)
	assert(resident.get("survival_status") == "alive", "Frank must regain consciousness after a pass-out")
	resident.set("hunger", 0.0)
	resident.call("_process", 0.1)
	assert(resident.get("survival_status") == "dead", "Hunger reaching zero must permanently kill Frank")
	print("PASS: Gen 12 hunger, hydration, stamina sleep, pass-out/death, inventory persistence and Gen 11/10/9/8/7 regressions")
	quit(0)
