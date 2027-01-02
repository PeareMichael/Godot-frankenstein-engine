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

	# Gen30: the live scene must expose bounded, read-only runtime telemetry.
	var gen30_telemetry := world.get_node_or_null("Gen30RuntimeTelemetry")
	assert(gen30_telemetry != null, "Main world must attach Gen30 runtime telemetry")
	var telemetry_snapshot: Dictionary = gen30_telemetry.call("capture_snapshot")
	for metric in ["fps", "frame_time_p50_ms", "frame_time_p95_ms", "frame_time_p99_ms", "process_time_ms", "physics_time_ms", "navigation_time_ms", "static_memory_bytes", "video_memory_bytes", "object_count", "node_count", "resource_count", "draw_calls", "render_objects", "render_primitives", "world_ready_ms"]:
		assert(telemetry_snapshot.has(metric), "Gen30 telemetry must expose %s" % metric)
	for _sample in range(350):
		gen30_telemetry.call("_process", 0.016)
	assert(int(gen30_telemetry.call("get_frame_sample_count")) == 300, "Gen30 frame history must remain bounded to 300 samples")
	var bounded_snapshot: Dictionary = gen30_telemetry.call("capture_snapshot")
	assert(float(bounded_snapshot.get("frame_time_p95_ms", 0.0)) >= 15.0, "Gen30 frame-time percentile must reflect deterministic synthetic samples")
	var gen26_persistence: Node = null
	var persistence_metrics: Dictionary = {}
	# World navigation is built asynchronously before persistence attaches, and
	# its first checkpoint is deferred once the resident is registered. Wait for
	# that real readiness condition instead of assuming six physics ticks are enough.
	for _frame in range(600):
		gen26_persistence = world.get_node_or_null("Gen26WorldPersistence")
		if gen26_persistence != null:
			persistence_metrics = gen26_persistence.call("get_runtime_metrics")
			if int(persistence_metrics.get("save_successes", 0)) >= 1:
				break
		await process_frame
		await physics_frame
	assert(gen26_persistence != null, "Gen26 persistence must attach after navigation becomes ready")
	persistence_metrics = gen26_persistence.call("get_runtime_metrics")
	for metric in ["save_attempts", "save_successes", "save_failures", "last_save_duration_ms", "last_save_size_bytes", "catch_up_chunks_processed", "pending_catch_up_seconds"]:
		assert(persistence_metrics.has(metric), "Gen30 persistence telemetry must expose %s" % metric)
	assert(int(persistence_metrics.get("save_successes", 0)) >= 1, "Initial world checkpoint must be measured as a successful save")
	assert(int(persistence_metrics.get("last_save_size_bytes", 0)) > 0, "Successful world checkpoint must report its file size")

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
	var terrain_material := terrain_mesh.material_override as StandardMaterial3D
	assert(terrain_material != null and terrain_material.albedo_texture is NoiseTexture2D, "Gen23 terrain must use procedural surface variation without external assets")
	var terrain_noise_texture := terrain_material.albedo_texture as NoiseTexture2D
	assert(terrain_noise_texture.noise is FastNoiseLite, "Gen23 terrain surface variation must use a seeded FastNoiseLite source")
	var gen23_cover := world.get_node_or_null("Gen23GraphicsFoundation/Gen23BatchedGroundCover") as MultiMeshInstance3D
	assert(gen23_cover != null and gen23_cover.multimesh != null, "Gen23 natural ground cover must be batched")
	assert(gen23_cover.multimesh.visible_instance_count >= 400, "Gen23 ground cover must populate the playable interior")
	assert(gen23_cover.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Decorative ground cover must not add shadow-map cost")
	assert(terrain_mesh.mesh.get_aabb().size.x >= 80.0 and terrain_mesh.mesh.get_aabb().size.x <= 88.0 and terrain_mesh.mesh.get_aabb().size.z >= 76.0 and terrain_mesh.mesh.get_aabb().size.z <= 86.0, "Irregular island bounds must measure approximately 84 m across")
	assert(world.get_node_or_null("SurroundingOcean") != null, "Surrounding ocean must exist")
	assert(world.get_node_or_null("DeepWaterRecovery") is Area3D, "Deep water must have a player recovery boundary")
	var ocean := world.get_node("SurroundingOcean") as MeshInstance3D
	assert(ocean.mesh.get_aabb().size.x >= 790.0, "Ocean must extend well beyond the island")
	assert(world.call("_coast_radius", 0.0) != world.call("_coast_radius", PI * 0.5), "Coastline must vary by direction")
	assert(absf(float(world.call("_coast_radius", 0.0)) - float(world.call("_coast_radius", PI * 0.5))) > 1.0, "Coastline variation must be visible")
	assert(float(world.call("_terrain_height", Vector2.ZERO)) > 0.8, "Natural island interior must remain above sea level")
	assert(float(world.call("_terrain_height", Vector2(0.0, -40.0))) < 0.5, "Coastal terrain must slope toward sea level")

	var player := world.get_node("Player") as CharacterBody3D
	var player_spawn_position := player.global_position
	assert(player != null and player.is_in_group("player"), "Player must exist")
	assert(player.up_direction.is_equal_approx(Vector3.UP), "Player must use world-up gravity")
	assert(player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") != null, "Third-person camera must exist")
	assert(player.camera.fov >= 60.0 and player.camera.fov <= 80.0, "Perspective FOV must remain natural")
	assert(player.camera_pivot.rotation.x < -0.1, "Opening camera must look down enough to frame the natural island")
	assert(absf(absf(player.rotation.y) - PI) < 0.01, "Player must retain a deterministic initial heading")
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
	assert(get_nodes_in_group("gen19_natural_resources").size() == 18, "New starts must distribute 18 natural resources")
	assert(get_nodes_in_group("interaction_reticle").size() == 1, "Interaction reticle must remain")

	var decorative_trees := get_nodes_in_group("decorative_tree")
	assert(decorative_trees.size() >= 12, "Island must have a meaningful population of correctly scaled trees")
	var batched_canopies := world.get_node_or_null("Gen23BatchedTreeCanopies") as MultiMeshInstance3D
	assert(batched_canopies != null and batched_canopies.multimesh.visible_instance_count == decorative_trees.size(), "Decorative tree canopies must be batched without losing tree population")
	var gen24_mobile_decorations := world.find_children("*", "MeshInstance3D", true, false).filter(func(item): return item.is_in_group("gen24_mobile_decorations"))
	assert(gen24_mobile_decorations.size() >= 70, "Gen24 must apply the mobile decoration policy to the natural-world decorative meshes")
	for decorative_mesh in gen24_mobile_decorations:
		assert((decorative_mesh as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Gen24 decorative meshes must not each submit real-time shadows")
	var first_tree := decorative_trees[0] as Node3D
	assert(first_tree.get_child_count() == 1, "Tree trunk remains addressable while the canopy is shared in a separate batch")
	var tree_trunk_mesh := first_tree.get_child(0) as MeshInstance3D
	var tree_trunk := tree_trunk_mesh.mesh as CylinderMesh
	assert(tree_trunk.height >= 3.0, "Decorative trees must be substantially taller than the player torso")
	var harvest_tree := world.get_node("harvest_tree_oak_01")
	assert(harvest_tree.is_in_group("harvestable_tree"), "Harvestable trees must remain distinct interactables")
	var harvest_trunk := harvest_tree.get_node("HarvestTrunk") as MeshInstance3D
	assert((harvest_trunk.mesh as CylinderMesh).height >= 3.0, "Harvestable trees must use world scale")

	assert(world.get_node_or_null("CentralBaseCamp") == null, "New worlds must not create a central base camp")
	assert(get_nodes_in_group("central_base_camp").is_empty(), "No central camp group may be present")
	assert(get_nodes_in_group("frank_rest_spot").is_empty(), "New worlds must not contain a prebuilt bedroll")
	assert(get_nodes_in_group("camp_trail_segment").is_empty(), "New worlds must not contain camp paths")
	assert(get_nodes_in_group("grabbable").size() == 18, "Only the 18 natural resource objects should be physically grabbable")
	for natural_object in get_nodes_in_group("grabbable"):
		assert(natural_object.is_in_group("gen19_natural_resources"), "Grabbable starting objects must all be natural resources")
	assert(world.get_node_or_null("campfire_start") == null, "New worlds must not contain a prebuilt campfire")
	assert(world.get_node_or_null("CampStorage") == null, "New worlds must not contain starter storage")

	var resources := player.get_node_or_null("ActorResources")
	assert(resources != null, "Actor-owned resource ledger must be attached")
	assert(not resources.call("has_tool", "fishing_rod"), "Player must not start with a fishing rod")
	assert(resources.call("get_count", "fishing_rod") == 0, "Player must start with no fishing equipment")
	# Add equipment only inside this isolated interaction test, never in the new-start inventory.
	resources.call("add", "fishing_rod", 1)
	assert(resources.call("get_definition", "fruit").get("edible", false), "Fruit must be defined as edible")
	resources.call("add", "fruit", 2)
	assert(resources.call("get_count", "fruit") == 2, "Inventory must add and count fruit")
	assert(not resources.call("add", "fruit", 100), "Inventory must reject additions that exceed the stack limit")
	assert(resources.call("get_count", "fruit") == 2, "Rejected inventory additions must not change the stack")
	assert(resources.call("consume", "fruit") and resources.call("get_count", "fruit") == 1, "Inventory must consume edible items")
	assert(not resources.call("consume", "wood"), "Non-edible materials must not be consumable")
	var fruit_tree := world.get_node_or_null("FruitTree")
	assert(fruit_tree != null and fruit_tree.is_in_group("food_source"), "A visible fruit source must exist")
	var initial_fruit_stock := int(fruit_tree.get("fruit_stock"))
	assert(fruit_tree.call("can_interact", player), "Fruit source must be collectable")
	assert(fruit_tree.call("get_observation", player).get("fruit_stock", 0) > 0, "Fruit stock must be observable")
	var pond := world.get_node_or_null("InlandPond")
	assert(pond != null and pond.is_in_group("inland_pond"), "Functional inland pond must exist")
	assert(get_nodes_in_group("inland_pond").size() == 1, "World startup must create exactly one functional inland pond")
	assert(pond.call("get_observation", player).get("fish_stock", 0) > 0, "Pond fish stock must be observable")
	var resident := world.get_node_or_null("FirstAutonomousResident") as CharacterBody3D
	assert(resident != null and resident.is_in_group("autonomous_ai") and get_nodes_in_group("autonomous_ai").size() == 1, "Exactly one autonomous resident must spawn")
	var resident_navigation := resident.get("_navigation_agent") as NavigationAgent3D
	assert(resident_navigation != null and resident_navigation.target_desired_distance <= 0.25, "Native navigation arrival tolerance must be tighter than the interaction approach margin")
	assert(resident.get_node_or_null("CameraPivot") == null and resident.get_node_or_null("TouchRoot") == null, "AI must not inherit player camera or touch HUD")
	assert(resident.get_node_or_null("ActorResources") != null, "AI must have its own actor inventory")
	var frank_resources := resident.get_node("ActorResources")
	assert(frank_resources.call("get_count", "fruit") == 0, "Frank must begin with an independent empty food inventory")
	assert(frank_resources.call("get_definition", "water").get("hydration_restore", 0.0) == 38.0, "Fresh water must be a defined consumable inventory resource")
	assert(resident.get("hydration") >= 0.0 and resident.get("hydration") <= 100.0, "Frank hydration must be bounded")
	assert(resident.get("hunger") >= 0.0 and resident.get("hunger") <= 100.0, "Frank hunger must be bounded")
	assert(resident.get("energy") >= 0.0 and resident.get("energy") <= 100.0, "Frank stamina must be bounded")
	assert(resident.get("survival_status") == "alive", "Frank must begin alive")
	assert(get_nodes_in_group("frank_rest_spot").is_empty(), "Frank must not start with a prebuilt rest spot")
	assert(world.get_node("InlandPond").is_in_group("inland_pond"), "Frank must be able to discover the inland freshwater pond")
	assert(resident.has_method("_pass_out") and resident.has_method("_die_from_deprivation") and resident.has_method("_best_food_item"), "Frank must expose testable survival state transitions and inventory selection")
	assert(resident.get_node_or_null("CharacterVisual") != null, "AI must reuse the shared character visual")
	assert(resident.get_node_or_null("ResidentStatus") is Label3D, "FRANKENSTEIN full nameplate must exist")
	assert((resident.get_node("ResidentStatus") as Label3D).text == "FRANKENSTEIN", "Top nameplate line must read exactly FRANKENSTEIN")
	assert((resident.get_node("ResidentNickname") as Label3D).text == "\"Frank\"", "Second nameplate line must include the exact quoted nickname")
	assert(resident.get_node_or_null("SpeechBubble") is Label3D, "Frank must have an in-world speech bubble")
	assert(resident.is_in_group("frankenstein_resident"), "The upgraded Gen 10 resident must retain a stable Frankenstein identity")
	assert(resident.has_method("build_local_ai_context"), "Frank must expose bounded read-only context for the optional local AI provider")
	var gen18_context: Dictionary = resident.call("build_local_ai_context")
	assert(gen18_context.get("current_state", {}).get("survival_status", "") == "alive", "Gen 18 provider context must reflect Frank without changing his survival state")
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
	assert(FileAccess.file_exists("user://frankenstein_memory_gen19.cfg"), "Frank's Gen19 episodic memory must persist to local storage")
	var export_config := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert(export_config.contains("version/code=32") and export_config.contains("version/name=\"0.31.0\""), "Gen 31 Android package metadata must match the new installable build")
	assert(export_config.contains("export_path=\"build/android/Gen31-Godot-Frankenstein-Engine.apk\""), "Gen 31 export path must use the current generation artifact name")
	assert(export_config.contains("keystore/debug=\"res://.github/keys/gen31-debug.keystore\""), "Gen 31 export must use the temporary debug keystore created by its APK workflow")
	assert(export_config.contains("architectures/armeabi-v7a=true") and export_config.contains("architectures/arm64-v8a=true"), "Both configured Android ARM ABIs must be preserved")
	# The Gen27 interaction boundary now enforces physical reach. Position the test actor
	# beside the fruit tree so this legacy gameplay regression exercises a valid interaction.
	var player_test_position := player.global_position
	player.global_position = fruit_tree.global_position + Vector3(0.0, 0.0, 1.5)
	assert(fruit_tree.call("interact", player), "Player must collect fruit through the shared interaction contract when within reach")
	assert(resources.call("get_count", "fruit") == 2, "Fruit collection must update actor inventory")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).size() == 4, "Collecting fruit must visibly deplete one fruit mesh")
	player.global_position = player_test_position
	assert(resources.call("consume", "fruit"), "Collected fruit must be consumable")
	assert(pond.find_children("VisiblePondFish_*", "MeshInstance3D", true, false).size() >= 4, "Pond must display visible fish")
	assert(resident.get_node_or_null("ResidentStatus") is Label3D, "AI must expose a readable in-world status label")
	var fishing_coast := float(world.call("_coast_radius", -PI * 0.5))
	var fishing_point := Vector2(0.0, -fishing_coast * 0.90)
	var fishing := world.call("_new_interactable", "fishing_spot", "test_shore_fishing_spot", fishing_point) as StaticBody3D
	var fishing_ratio := float(world.call("_normalized_coast_distance", fishing_point))
	assert(fishing_ratio >= 0.88 and fishing_ratio <= 0.92, "Test fishing fixture must sit on accessible shore")
	assert(float(world.call("_terrain_height", fishing_point)) > 0.0, "Test fishing fixture must remain above sea level")
	var tree := world.get_node("harvest_tree_oak_01")
	# Cooking capability is tested with an isolated fixture; no campfire is spawned in the actual world.
	var campfire := StaticBody3D.new()
	campfire.name = "TestOnlyCampfire"
	campfire.set_script(load("res://scripts/survival_interactable.gd"))
	campfire.set("stable_id", "test_only_campfire")
	campfire.set("interaction_kind", "campfire")
	root.add_child(campfire)
	assert(fishing.has_method("get_observation") and tree.has_method("interact") and campfire.has_method("can_interact"), "World resources and isolated interaction fixtures must expose the shared actor contract")
	# Keep the direct fishing contract test physically inside the Gen27 interaction radius.
	player.global_position = Vector3(fishing.global_position.x, float(world.call("_terrain_height", fishing_point)) + 0.06, fishing.global_position.z + 1.5)
	assert(fishing.call("interact", player), "Fishing spot must yield raw fish when the player is within reach")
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
	var prop: RigidBody3D = null
	for candidate in get_nodes_in_group("natural_resources"):
		if candidate.name in ["gen19_natural_wood_001", "gen19_natural_stone_002"]:
			continue
		if candidate is RigidBody3D:
			prop = candidate
			break
	assert(prop != null, "Player pickup regression must use a natural resource outside Frank's early experiment cluster")
	var prop_ground := float(world.call("_terrain_height", Vector2(prop.global_position.x, prop.global_position.z)))
	player.global_position = Vector3(prop.global_position.x, prop_ground + 0.06, prop.global_position.z - 2.0)
	player.rotation.y = PI
	var resource_ray_origin_y: float = float(player.global_position.y + player.camera_pivot.position.y)
	player.camera_pivot.rotation.x = -atan((resource_ray_origin_y - prop.global_position.y) / 2.0)
	await physics_frame
	player.interaction_ray.force_raycast_update()
	assert(player.interaction_ray.is_colliding() and player.interaction_ray.get_collider() == prop, "Camera ray must target a real natural resource")
	player.touch_interact()
	assert(player.held_body == prop, "Player must be able to grab a prop through the camera ray")
	player.touch_throw()
	assert(player.held_body == null, "Player must be able to release and throw a grabbed prop")
	# The resource-only Gen19 world moved the harvest trees away from the old Gen10 fixture coordinates.
	# Stand beside the actual first oak so the legacy harvest regression tests the interaction, not stale placement.
	player.global_position = tree.global_position + Vector3(0.0, 0.06, 1.5)
	player.rotation.y = PI
	player.camera_pivot.rotation.x = deg_to_rad(-16.0)
	await physics_frame
	for _hit in range(3):
		assert(tree.call("interact", player), "Harvest tree must accept chop interaction")
	assert(resources.call("get_count", "wood") == 2, "Depleted tree must yield two wood")
	assert(not resources.call("remove", "wood", 999) and resources.call("get_count", "wood") == 2, "Inventory must reject underflow")
	assert(not tree.call("interact", player), "Depleted tree must not be harvestable again")
	# Keep the isolated cooking fixture within the same enforced actor reach boundary.
	campfire.global_position = player.global_position + Vector3(0.0, 0.0, 1.5)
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
	transient_actor.global_position = campfire.global_position + Vector3(0.0, 0.0, 1.0)
	assert(campfire.call("interact", transient_actor), "A second actor must be able to use the shared campfire")
	transient_actor.queue_free()
	await create_timer(3.2).timeout
	assert(not campfire.get("is_cooking") and resources.call("get_count", "cooked_fish") == 1, "Cooking timer must safely ignore an actor removed before completion")
	# The pond is a distant natural resource; isolate fishing-rod gating from its separate freshwater action.
	player.global_position = pond.global_position + Vector3(0.0, 0.06, 1.5)
	pond.set("fresh_water_stock", 0)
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
	assert(frank_save.load("user://frankenstein_memory_gen19.cfg") == OK, "Frank's Gen19 memory save must be readable")
	assert(int(frank_save.get_value("meta", "schema_version", 0)) == 6, "Frank's Gen22 cognitive, survival and social-learning save must use schema version 6")
	# Earlier interaction regressions move the player between distant resources; restore the original spawn before spawn/ground-contact assertions.
	player.global_position = player_spawn_position
	# Earlier teleport-based interaction fixtures can leave residual velocity; restore a stable spawn state before checking ground contact.
	player.velocity = Vector3.ZERO
	await physics_frame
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
	var food_target := resident.get("target") as Node3D
	var food_agent := resident.get("_navigation_agent") as NavigationAgent3D
	var food_path: PackedVector3Array = food_agent.get_current_navigation_path() if is_instance_valid(food_agent) else PackedVector3Array()
	print("GEN28 FOOD DIAGNOSTIC: state=%s hunger=%.2f fruit_stock=%d/%d resident_pos=%s target_valid=%s target_pos=%s target_distance=%.2f velocity=%s nav_active=%s nav_finished=%s nav_direction=%s nav_target=%s nav_next=%s nav_path_index=%d nav_path=%s" % [
		str(resident.get("state")), float(resident.get("hunger")), int(fruit_tree.get("fruit_stock")), initial_fruit_stock,
		str(resident.global_position), str(is_instance_valid(food_target)), str(food_target.global_position) if is_instance_valid(food_target) else "none",
		resident.global_position.distance_to(food_target.global_position) if is_instance_valid(food_target) else -1.0,
		str(resident.velocity), str(bool(resident.get("_navigation_goal_active"))),
		str(food_agent.is_navigation_finished()) if is_instance_valid(food_agent) else "no_agent",
		str(resident.get("_navigation_direction")),
		str(food_agent.target_position) if is_instance_valid(food_agent) else "none",
		str(food_agent.get_next_path_position()) if is_instance_valid(food_agent) and not food_agent.is_navigation_finished() else "none",
		food_agent.get_current_navigation_path_index() if is_instance_valid(food_agent) else -1,
		str(food_path)
	])
	assert(int(fruit_tree.get("fruit_stock")) <= initial_fruit_stock - 1, "Autonomous resident must collect fruit through the shared interaction contract")
	assert(resident.hunger > 42.0, "Autonomous resident must eat fruit and restore hunger above the survival warning threshold")
	var fruit_collection_player_position := player.global_position
	player.global_position = fruit_tree.global_position + Vector3(0.0, 0.06, 1.5)
	while int(fruit_tree.get("fruit_stock")) > 0:
		assert(fruit_tree.call("interact", player), "Fruit tree must allow collection while stock remains")
	assert(not fruit_tree.call("can_interact", player), "Fruit tree must become unavailable when fruit stock is empty")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).is_empty(), "All fruit visuals must deplete with fruit stock")
	player.global_position = fruit_collection_player_position
	var fruit_regrowth_deadline := float(fruit_tree.get("fruit_next_regrow_time"))
	assert(fruit_regrowth_deadline > 0.0, "Harvest must establish an authoritative Gen26 simulation-time regrowth deadline")
	assert(bool(fruit_tree.call("advance_fruit_lifecycle", fruit_regrowth_deadline, 5, 45.0)), "The Gen31 lifecycle must regrow fruit at its authoritative deadline")
	assert(int(fruit_tree.get("fruit_stock")) == 1, "Fruit stock must naturally regenerate over time")
	assert(fruit_tree.find_children("VisibleFruit_*", "MeshInstance3D", true, false).filter(func(item): return item.visible).size() == 1, "Regenerated fruit must become visibly available again")
	var hydration_before_drinking := float(resident.get("hydration"))
	# Earlier fishing tests intentionally exhaust the pond’s separate fish stock;
	# restore freshwater for this independent Frank collection scenario.
	pond.set("fresh_water_stock", 24)
	resident.global_position = pond.global_position + Vector3(0.0, 0.0, 1.0)
	assert(pond.call("can_collect_fresh_water", resident), "Frank must be able to collect fresh water at the pond without a fishing rod")
	var pond_observation: Dictionary = pond.call("get_observation", resident)
	assert(bool(pond_observation.get("available", false)) and pond_observation.get("actions", []).has("collect_water"), "Frank must perceive freshwater collection as an available pond action without fishing equipment")
	resident.global_position = pond.global_position + Vector3(0.0, 0.0, 5.0)
	assert(not pond.call("can_collect_fresh_water", resident), "Fresh water collection must reject actors outside interaction range")
	resident.global_position = pond.global_position + Vector3(0.0, 0.0, 1.0)
	resident.set("_think_clock", 0.0)
	resident.set("target", pond)
	resident.set("state", "collect_water")
	resident.call("_process", 0.1)
	assert(resident.get("state") == "drink", "Frank must transition to drinking only after a valid pond collection")
	assert(frank_resources.call("get_count", "water") == 1, "Frank must collect and carry fresh water in his inventory before drinking")
	resident.call("_process", 1.1)
	assert(frank_resources.call("get_count", "water") == 0, "Frank must consume the carried water item when drinking")
	assert(float(resident.get("hydration")) > hydration_before_drinking, "Drinking carried fresh water must restore hydration")
	resident.set("energy", 14.0)
	resident.call("_choose_goal")
	assert(resident.get("state") == "seek_rest", "Before learning, Frank must seek sleep when stamina becomes critically low")
	resident.set("state", "sleep")
	var stamina_before_sleep := float(resident.get("energy"))
	resident.set("_sleep_gain_target", stamina_before_sleep)
	resident.call("_process", 2.1)
	assert(is_equal_approx(float(resident.get("energy")), stamina_before_sleep + 5.0), "A sleep cycle must restore exactly five percentage points of stamina without passive sleep depletion")
	assert(resident.get("state") == "idle", "Frank must wake after one five-percent sleep recovery")
	assert(bool(resident.get("_knows_sleep_restores_stamina")), "Frank must learn and remember that sleep restores stamina")
	assert(resident.call("_save_memory"), "Frank memory save must report success")
	frank_resources.call("add", "fruit", 3)
	assert(resident.call("_save_memory"), "Inventory snapshot must save successfully")
	frank_resources.call("remove", "fruit", 3)
	resident.call("_load_memory")
	assert(frank_resources.call("get_count", "fruit") == 3, "Frank inventory contents must restore from the saved snapshot")
	var legacy_save := ConfigFile.new()
	legacy_save.set_value("meta", "schema_version", 1)
	legacy_save.set_value("identity", "actor_id", "legacy_frank_test")
	legacy_save.set_value("state", "hunger", 61.0)
	legacy_save.set_value("state", "hydration", 72.0)
	legacy_save.set_value("state", "energy", 83.0)
	legacy_save.set_value("persona", "traits", {"curiosity": 0.9, "caution": 0.4, "sociability": 0.7})
	legacy_save.set_value("memory", "episodes", [{"event": "Gen 11 legacy memory"}])
	assert(legacy_save.save("user://frankenstein_memory_gen19.cfg") == OK, "Test must create a genuine Gen 11 schema-v1 save")
	resident.call("_load_memory")
	assert(resident.get("stable_actor_id") == "legacy_frank_test", "Gen 11 migration must preserve the stable actor identity")
	assert(is_equal_approx(float(resident.get("hunger")), 61.0) and is_equal_approx(float(resident.get("hydration")), 72.0), "Gen 11 migration must preserve existing needs")
	assert(is_equal_approx(float(resident.get("energy")), 83.0), "Gen 11 migration must map legacy energy into stamina")
	assert(float(resident.get("traits").get("curiosity", 0.0)) == 0.9, "Gen 11 migration must preserve personality traits")
	frank_resources.call("restore_inventory_snapshot", {"fruit": 1000, "fishing_rod": 12})
	assert(frank_resources.call("get_count", "fruit") == 99 and frank_resources.call("get_count", "fishing_rod") == 1, "Restored inventory data must be clamped to valid stack limits")
	assert(resident.call("_save_memory"), "Migrated Gen 11 memory must save in the current schema")
	var migrated_save := ConfigFile.new()
	assert(migrated_save.load("user://frankenstein_memory_gen19.cfg") == OK and int(migrated_save.get_value("meta", "schema_version", 0)) == 6, "Legacy saves must be upgraded to schema version 6 on save")
	resident.set("state", "seek_water")
	resident.set("_last_travel_position", resident.global_position)
	resident.set("_travel_watch_clock", 0.0)
	resident.set("_travel_stuck_clock", 0.0)
	resident.call("_update_travel_watchdog", 2.1)
	resident.call("_update_travel_watchdog", 2.1)
	assert(resident.get("state") == "seek_water" and int(resident.get("_travel_recovery_attempts")) == 1, "First stuck detection must perform one bounded re-path while preserving the active water action")
	resident.call("_update_travel_watchdog", 2.1)
	resident.call("_update_travel_watchdog", 2.1)
	assert(resident.get("state") == "idle" and float(resident.get("_water_retry_clock")) >= 8.0, "Frank must abandon a still-stalled journey after its bounded re-path, reset its target and retry after a cooldown")
	resident.set("energy", 90.0)
	resident.set("hunger", 30.0)
	resident.set("hydration", 20.0)
	resident.set("state", "idle")
	resident.set("_water_retry_clock", 0.0)
	resident.set("_food_retry_clock", 0.0)
	resident.call("_choose_goal")
	assert(resident.get("state") == "seek_water", "Autonomous priority must favour the faster-deteriorating hydration need over hunger")
	frank_resources.call("add", "water", 1)
	resident.call("_choose_goal")
	assert(resident.get("state") == "drink", "Frank must consume carried water instead of making an unnecessary pond trip")
	frank_resources.call("remove", "water", 1)
	resident.set("state", "idle")
	resident.set("hunger", 90.0)
	resident.set("hydration", 90.0)
	resident.set("energy", 30.0)
	resident.set("_knows_sleep_restores_stamina", true)
	resident.set("_rest_retry_clock", 0.0)
	resident.call("_choose_goal")
	assert(resident.get("state") == "seek_rest", "After learning, Frank must proactively seek sleep before stamina becomes critical")
	resident.set("energy", 92.0)
	resident.set("state", "idle")
	resident.call("_pass_out", "test severe hunger or thirst")
	assert(resident.get("survival_status") == "unconscious", "Severe hunger or thirst must make Frank pass out")
	resident.set("_passout_clock", 0.01)
	resident.call("_process", 0.1)
	assert(resident.get("survival_status") == "alive", "Frank must regain consciousness after a pass-out")
	# Gen 14: curiosity, player-name learning, durable teaching and extensible item transfer.
	assert(resident.has_method("receive_teaching") and resident.has_method("receive_item_from_player") and resident.has_method("get_player_name"), "Frank must expose reusable social learning and item-transfer interfaces")
	resident.set("player_name", "")
	resident.set("_asked_player_name", false)
	resident.set("_social_intro_clock", 0.0)
	resident.set("state", "idle")
	player.global_position = resident.global_position + Vector3(0.0, 0.0, 5.0)
	resident.call("_update_social_curiosity", 0.1)
	assert(resident.get("state") == "approach_player", "Frank must autonomously approach a nearby newly arrived player")
	player.global_position = resident.global_position + Vector3(0.0, 0.0, 1.0)
	resident.call("_update_social_curiosity", 0.1)
	assert(bool(resident.get("_asked_player_name")) and (resident.get_node("SpeechBubble") as Label3D).text.to_lower().contains("name"), "Frank must proactively ask the player their name when they meet")
	var name_reply := str(resident.call("receive_player_message", "My name is Alex"))
	assert(resident.call("get_player_name") == "Alex" and name_reply.contains("Alex"), "Frank must learn and acknowledge the player's name")
	assert(resident.call("_save_memory"), "Frank must save the learned player identity")
	resident.set("player_name", "")
	resident.call("_load_memory")
	assert(resident.call("get_player_name") == "Alex", "Frank must remember the player's name after reloading persistent memory")
	resident.set("state", "approach_player")
	player.global_position = resident.global_position + Vector3(30.0, 0.0, 0.0)
	resident.call("_move_toward_player")
	assert(resident.get("state") == "idle", "Frank must abandon a curiosity approach if the player moves outside his local social range")
	var lesson_reply := str(resident.call("receive_teaching", "campfire_safety", "A campfire is hot and can burn you."))
	assert(lesson_reply.to_lower().contains("remember") and resident.get("_learned_facts").has("campfire_safety"), "Frank must accept and retain a reusable player-taught fact")
	assert(resident.call("_save_memory"), "Frank must save taught knowledge")
	resident.set("_learned_facts", {})
	resident.call("_load_memory")
	assert(resident.get("_learned_facts").get("campfire_safety", "") == "A campfire is hot and can burn you.", "Frank must recall taught knowledge after reload")
	player.global_position = resident.global_position + Vector3(0.0, 0.0, 1.0)
	var player_wood_before := int(resources.call("get_count", "wood"))
	resources.call("add", "wood", 1)
	var gift_reply := str(player.call("give_item_to_frank", "wood", 1))
	assert(gift_reply.contains("gave Frank") and frank_resources.call("get_count", "wood") == 1, "Player must be able to transfer a generic item to Frank")
	assert(resources.call("get_count", "wood") == player_wood_before, "A successful item transfer must remove exactly the gifted amount from the player's inventory")
	assert(not player.call("give_item_to_frank", "wood", 99).contains("gave Frank"), "Player must not give items they do not own")
	# Gen 15: reusable physical affordances and autonomous object manipulation.
	var manipulable_objects: Array = world.get_tree().get_nodes_in_group("world_manipulable")
	assert(not manipulable_objects.is_empty(), "World must expose physical objects through the reusable manipulation group")
	var test_object: RigidBody3D = null
	var nearest_resource_distance := INF
	for candidate in manipulable_objects:
		if candidate is RigidBody3D and candidate.is_in_group("natural_resources"):
			if candidate.name in ["gen19_natural_wood_001", "gen19_natural_stone_002"]:
				continue
			var candidate_distance := resident.global_position.distance_to(candidate.global_position)
			if candidate_distance < nearest_resource_distance:
				nearest_resource_distance = candidate_distance
				test_object = candidate
	assert(test_object != null and nearest_resource_distance <= 24.0, "Frank must have a natural resource within his observation range")
	resident.call("_scan_world")
	var object_affordances: Dictionary = test_object.call("get_world_affordances", resident)
	assert(bool(object_affordances.get("can_pick_up", false)) and object_affordances.get("actions", []).has("move"), "Natural resources must describe their material and supported physical actions")
	resident.global_position = test_object.global_position + Vector3(0.0, 0.0, 5.0)
	resident.set("state", "idle")
	assert(resident.call("find_nearest_manipulable_object", 8.0) == test_object, "Frank must be able to perceive and select a manipulatable object before he reaches it")
	resident.set("target", test_object)
	resident.set("state", "approach_object")
	resident.call("_move_to_manipulable_object")
	# Native NavigationAgent3D publishes its first route direction from the
	# physics-step path update; allow the queued goal to synchronise before
	# asserting movement rather than expecting synchronous local-steering output.
	await physics_frame
	await physics_frame
	resident.call("_move_to_manipulable_object")
	print("GEN28 OBJECT DIAGNOSTIC: state=%s distance=%.2f velocity=%s nav_active=%s nav_finished=%s nav_direction=%s nav_target=%s nav_path=%s" % [
		str(resident.get("state")), resident.global_position.distance_to(test_object.global_position), str(resident.velocity),
		str(bool(resident.get("_navigation_goal_active"))),
		str((resident.get("_navigation_agent") as NavigationAgent3D).is_navigation_finished()),
		str(resident.get("_navigation_direction")),
		str((resident.get("_navigation_agent") as NavigationAgent3D).target_position),
		str((resident.get("_navigation_agent") as NavigationAgent3D).get_current_navigation_path())
	])
	assert(resident.get("state") == "approach_object" and Vector2(resident.velocity.x, resident.velocity.z).length() > 0.0, "Frank must independently approach a selected object from outside pickup range after the native path update")
	resident.global_position = test_object.global_position + Vector3(0.0, 0.0, 1.0)
	assert(resident.call("_begin_object_carry", test_object), "Frank must be able to pick up a valid nearby physical object")
	assert(resident.get("held_body") == test_object and test_object.freeze, "Picking up an object must attach it to Frank's physical carry state")
	resident.call("_update_held_object_transform")
	assert(test_object.global_position.distance_to(resident.global_position) < 2.0, "A carried object must follow Frank rather than remain at its original location")
	assert(resident.call("release_held_object", true), "Frank must be able to release a carried object")
	assert(resident.get("held_body") == null and not test_object.freeze and resident.get("state") == "idle", "Released objects must return to the physics simulation and Frank must return to idle")
	assert(resident.call("_save_memory"), "Frank's physical interaction memory must be persistable")
	var saved_object_position := test_object.position
	test_object.position = saved_object_position + Vector3(3.0, 0.0, 0.0)
	var reloaded_world_state := Node.new()
	reloaded_world_state.set_script(load("res://scripts/world_state_manager.gd"))
	world.add_child(reloaded_world_state)
	assert(reloaded_world_state.call("restore_object", test_object), "World state must restore a moved object's saved position after loading a fresh manager")
	assert(test_object.position.distance_to(saved_object_position) < 0.01, "Moved physical objects must retain their positions across world-state reload")
	# Gen 16: Frank must observe nearby natural materials before attempting a transformation.
	var natural_materials := get_nodes_in_group("natural_resources")
	assert(natural_materials.size() >= 4, "The world must provide natural sticks and stones")
	resident.global_position = Vector3(-4.0, 1.05, 3.3)
	# Stabilise the first wood/stone pair so this physics-backed regression is
	# deterministic even when earlier smoke-test actions have disturbed props.
	var nearby_stick: RigidBody3D = null
	var nearby_stone: RigidBody3D = null
	for material_candidate in natural_materials:
		if str(material_candidate.get_meta("material_kind", "")) == "wood" and nearby_stick == null:
			nearby_stick = material_candidate as RigidBody3D
		elif str(material_candidate.get_meta("material_kind", "")) == "stone" and nearby_stone == null:
			nearby_stone = material_candidate as RigidBody3D
	assert(nearby_stick != null and nearby_stone != null, "A deterministic wood and stone pair must be available")
	nearby_stick.global_position = resident.global_position + Vector3(0.6, 0.0, 0.0)
	nearby_stone.global_position = resident.global_position + Vector3(1.2, 0.0, 0.0)
	nearby_stick.linear_velocity = Vector3.ZERO
	nearby_stone.linear_velocity = Vector3.ZERO
	nearby_stick.angular_velocity = Vector3.ZERO
	nearby_stone.angular_velocity = Vector3.ZERO
	nearby_stick.sleeping = true
	nearby_stone.sleeping = true
	resident.call("_scan_world")
	for material_candidate in world.get_tree().get_nodes_in_group("natural_resources"):
		var candidate_observation: Dictionary = material_candidate.call("get_observation", resident)
		var candidate_id := str(candidate_observation.get("id", ""))
		var candidate_distance: float = float(resident.global_position.distance_to(material_candidate.global_position))
		var candidate_observed := bool(resident.call("_has_observed_available_resource", material_candidate))
	var material_experiment_succeeded := bool(resident.call("_try_autonomous_material_experiment"))
	assert(material_experiment_succeeded, "Frank must independently experiment when observed wood and stone are within reach")
	assert(frank_resources.call("has_tool", "sharpened_stick"), "Frank's successful experiment must create a usable inventory tool")
	var condition_reply := str(resident.call("receive_player_message", "How do you feel?"))
	assert(condition_reply.to_lower().contains("feel"), "Frank must communicate his current physical condition")
	resident.set("hunger", 0.0)
	resident.call("_process", 0.1)
	assert(resident.get("survival_status") == "dead", "Hunger reaching zero must permanently kill Frank")
	print("PASS: Gen 14 social learning, player identity, teaching, item transfer plus Gen 13/12/11/10/9/8/7 regressions")
	quit(0)
