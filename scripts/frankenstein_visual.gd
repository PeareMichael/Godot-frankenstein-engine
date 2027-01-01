extends Node3D
## Lightweight animated humanoid rig with a friendly low-poly Frankenstein appearance.
var skeleton: Skeleton3D
var _bone_indices: Dictionary = {}
var _phase := 0.0
var _was_grounded := true
var _landing_time := 0.0
var _mouth: MeshInstance3D
var _brows: Array[MeshInstance3D] = []
var _last_activity := "idle"
var _expression := "curious"

func _ready() -> void:
	_build_rig()

func _process(delta: float) -> void:
	var actor := get_parent() as CharacterBody3D
	if actor == null or skeleton == null:
		return
	var speed := Vector2(actor.velocity.x, actor.velocity.z).length()
	var grounded := actor.is_on_floor()
	var carrying := is_instance_valid(actor.get("held_body"))
	_phase += delta * (6.0 if speed > 0.15 else 1.8)
	if _was_grounded and not grounded:
		_landing_time = 0.0
	elif not _was_grounded and grounded:
		_landing_time = 0.22
	if _landing_time > 0.0:
		_landing_time = maxf(0.0, _landing_time - delta)
	_was_grounded = grounded
	var swing := sin(_phase) * clampf(speed / 4.5, 0.0, 1.0) * 0.48
	var airborne := not grounded
	var activity := str(actor.get("state"))
	var low_needs := float(actor.get("hunger")) < 30.0 or float(actor.get("hydration")) < 30.0
	var tired := float(actor.get("energy")) < 28.0
	var expression := "curious"
	var head_tilt := 0.0
	var torso_lean := 0.0
	var left_arm := 0.0
	var right_arm := 0.0
	match activity:
		"explore":
			expression = "curious"
			head_tilt = sin(_phase * 0.7) * 0.12
		"approach_player", "approach_object":
			expression = "curious"
			head_tilt = -0.08
			torso_lean = -0.05
		"carry_object":
			expression = "focused"
			left_arm = -0.82
			right_arm = -0.82
		"collect_food", "collect_water":
			expression = "focused"
			torso_lean = 0.15
			left_arm = -0.95
		"eat":
			expression = "content"
			left_arm = -0.95 + sin(_phase * 2.0) * 0.05
			right_arm = -0.95 + sin(_phase * 2.0) * 0.05
		"drink":
			expression = "content"
			head_tilt = -0.22
			right_arm = -1.0
		"seek_food", "seek_water", "seek_rest":
			expression = "concerned" if low_needs or tired else "focused"
		"sleep", "rest":
			expression = "sleepy"
			head_tilt = 0.18 + sin(_phase * 0.5) * 0.03
			torso_lean = 0.10
			left_arm = -0.18
			right_arm = -0.18
		"idle":
			expression = "concerned" if low_needs else ("sleepy" if tired else "curious")
	skeleton.reset_bone_poses()
	_set_pose("upper_leg.L", Vector3.RIGHT, swing + (0.42 if airborne else 0.0))
	_set_pose("upper_leg.R", Vector3.RIGHT, -swing + (0.42 if airborne else 0.0))
	_set_pose("lower_leg.L", Vector3.RIGHT, -0.29 if airborne else 0.0)
	_set_pose("lower_leg.R", Vector3.RIGHT, -0.29 if airborne else 0.0)
	_set_pose("upper_arm.L", Vector3.RIGHT, (-0.85 if carrying else 0.0) - swing * 0.65)
	_set_pose("upper_arm.R", Vector3.RIGHT, (-0.85 if carrying else 0.0) + swing * 0.65)
	_set_pose("lower_arm.L", Vector3.RIGHT, 0.25 if carrying else 0.0)
	_set_pose("lower_arm.R", Vector3.RIGHT, 0.25 if carrying else 0.0)
	_set_pose("upper_arm.L", Vector3.RIGHT, left_arm - swing * 0.65)
	_set_pose("upper_arm.R", Vector3.RIGHT, right_arm + swing * 0.65)
	_set_pose("spine", Vector3.RIGHT, torso_lean - (_landing_time / 0.22) * 0.12)
	_set_pose("head", Vector3.RIGHT, head_tilt)
	_last_activity = activity
	_set_expression(expression)
	if speed > 0.12:
		var facing := atan2(actor.velocity.x, actor.velocity.z)
		rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 9.0))

func _build_rig() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "HumanoidSkeleton"
	add_child(skeleton)
	var definitions := [
		["root", -1, Vector3.ZERO], ["pelvis", 0, Vector3(0, 0.88, 0)],
		["spine", 1, Vector3(0, 0.16, 0)], ["chest", 2, Vector3(0, 0.24, 0)],
		["neck", 3, Vector3(0, 0.22, 0)], ["head", 4, Vector3(0, 0.13, 0)],
		["upper_arm.L", 3, Vector3(-0.19, 0.12, 0)], ["lower_arm.L", 6, Vector3(-0.27, -0.04, 0)],
		["hand.L", 7, Vector3(-0.25, -0.02, 0)], ["upper_arm.R", 3, Vector3(0.19, 0.12, 0)],
		["lower_arm.R", 9, Vector3(0.27, -0.04, 0)], ["hand.R", 10, Vector3(0.25, -0.02, 0)],
		["upper_leg.L", 1, Vector3(-0.12, -0.12, 0)], ["lower_leg.L", 12, Vector3(0, -0.40, 0)],
		["foot.L", 13, Vector3(0, -0.38, 0.10)], ["upper_leg.R", 1, Vector3(0.12, -0.12, 0)],
		["lower_leg.R", 15, Vector3(0, -0.40, 0)], ["foot.R", 16, Vector3(0, -0.38, 0.10)]
	]
	for definition in definitions:
		var index := skeleton.get_bone_count()
		skeleton.add_bone(definition[0])
		if definition[1] >= 0:
			skeleton.set_bone_parent(index, definition[1])
		skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, definition[2]))
		_bone_indices[definition[0]] = index
	_add_segment("spine", 0.34, 0.085, Color(0.16, 0.20, 0.27))
	_add_joint("chest", 0.25, Color(0.16, 0.20, 0.27))
	for limb in ["upper_arm.L", "upper_arm.R", "lower_arm.L", "lower_arm.R"]:
		_add_segment(limb, 0.28, 0.068, Color(0.30, 0.67, 0.32))
	for limb in ["upper_leg.L", "upper_leg.R", "lower_leg.L", "lower_leg.R"]:
		_add_segment(limb, 0.39, 0.052, Color(0.10, 0.13, 0.17))
	_add_joint("head", 0.22, Color(0.30, 0.67, 0.32))
	_add_joint("neck", 0.09, Color(0.30, 0.67, 0.32))
	_add_joint("hand.L", 0.075, Color(0.30, 0.67, 0.32))
	_add_joint("hand.R", 0.075, Color(0.30, 0.67, 0.32))
	_add_joint("foot.L", 0.08, Color(0.10, 0.13, 0.17))
	_add_joint("foot.R", 0.08, Color(0.10, 0.13, 0.17))
	_add_joint("pelvis", 0.14, Color(0.16, 0.20, 0.27))
	_add_clothing_details()

func _add_segment(bone_name: String, length: float, radius: float, color: Color) -> void:
	var attachment := BoneAttachment3D.new()
	attachment.name = "Attach_" + bone_name.replace(".", "_")
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	var mesh_instance := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = length
	mesh_instance.mesh = capsule
	var direction := Vector3.DOWN
	if bone_name.begins_with("upper_arm") or bone_name.begins_with("lower_arm"):
		direction = (Vector3.LEFT if bone_name.ends_with(".L") else Vector3.RIGHT) + Vector3.DOWN * 0.15
		direction = direction.normalized()
	mesh_instance.position = direction * (length * 0.5)
	mesh_instance.quaternion = Quaternion(Vector3.DOWN, direction)
	mesh_instance.material_override = _material(color)
	attachment.add_child(mesh_instance)

func _add_joint(bone_name: String, radius: float, color: Color) -> void:
	var attachment := BoneAttachment3D.new()
	attachment.name = "Attach_" + bone_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	var mesh_instance := MeshInstance3D.new()
	if bone_name in ["head", "chest", "pelvis", "foot.L", "foot.R"]:
		var body_mesh := BoxMesh.new()
		if bone_name == "head":
			body_mesh.size = Vector3(0.42, 0.46, 0.36)
			mesh_instance.position.y = 0.015
		elif bone_name == "chest":
			body_mesh.size = Vector3(0.50, 0.48, 0.30)
		elif bone_name == "pelvis":
			body_mesh.size = Vector3(0.34, 0.25, 0.25)
		else:
			body_mesh.size = Vector3(0.15, 0.09, 0.25)
			mesh_instance.position.z = -0.045
		mesh_instance.mesh = body_mesh
	else:
		var sphere := SphereMesh.new()
		sphere.radius = radius
		sphere.height = radius * 2.0
		mesh_instance.mesh = sphere
	mesh_instance.material_override = _material(color)
	attachment.add_child(mesh_instance)
	if bone_name == "head":
		_add_face_details(attachment)

func _add_face_details(parent: Node3D) -> void:
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.045
		eye_mesh.height = 0.07
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.095, 0.045, -0.185)
		eye.material_override = _material(Color(0.94, 0.96, 0.82))
		parent.add_child(eye)
		var pupil := MeshInstance3D.new()
		var pupil_mesh := SphereMesh.new()
		pupil_mesh.radius = 0.018
		pupil.mesh = pupil_mesh
		pupil.position = Vector3(side * 0.095, 0.04, -0.224)
		pupil.material_override = _material(Color(0.08, 0.12, 0.10))
		parent.add_child(pupil)
		var bolt := MeshInstance3D.new()
		var bolt_mesh := CylinderMesh.new()
		bolt_mesh.top_radius = 0.045
		bolt_mesh.bottom_radius = 0.045
		bolt_mesh.height = 0.16
		bolt.mesh = bolt_mesh
		bolt.position = Vector3(side * 0.245, -0.03, 0.0)
		bolt.rotation.z = deg_to_rad(90.0)
		bolt.material_override = _material(Color(0.55, 0.58, 0.60))
		parent.add_child(bolt)
		var cap := MeshInstance3D.new()
		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.055
		cap.mesh = cap_mesh
		cap.position = Vector3(side * 0.30, -0.03, 0.0)
		cap.material_override = _material(Color(0.68, 0.70, 0.72))
		parent.add_child(cap)
	var left_brow := MeshInstance3D.new()
	var brow_mesh := BoxMesh.new()
	brow_mesh.size = Vector3(0.105, 0.022, 0.025)
	left_brow.mesh = brow_mesh
	left_brow.position = Vector3(-0.095, 0.115, -0.19)
	left_brow.material_override = _material(Color(0.16, 0.22, 0.16))
	parent.add_child(left_brow)
	_brows.append(left_brow)
	var right_brow := MeshInstance3D.new()
	right_brow.mesh = brow_mesh
	right_brow.position = Vector3(0.095, 0.115, -0.19)
	right_brow.material_override = _material(Color(0.16, 0.22, 0.16))
	parent.add_child(right_brow)
	_brows.append(right_brow)
	var nose := MeshInstance3D.new()
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.075, 0.075, 0.09)
	nose.mesh = nose_mesh
	nose.position = Vector3(0.0, -0.015, -0.19)
	nose.material_override = _material(Color(0.24, 0.54, 0.27))
	parent.add_child(nose)
	var mouth := MeshInstance3D.new()
	var mouth_mesh := BoxMesh.new()
	mouth_mesh.size = Vector3(0.12, 0.018, 0.018)
	mouth.mesh = mouth_mesh
	_mouth = mouth
	mouth.position = Vector3(0.0, -0.105, -0.19)
	mouth.material_override = _material(Color(0.16, 0.20, 0.16))
	parent.add_child(mouth)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _set_pose(bone_name: String, axis: Vector3, angle: float) -> void:
	if _bone_indices.has(bone_name):
		skeleton.set_bone_pose_rotation(_bone_indices[bone_name], Quaternion(axis, angle))

func _add_clothing_details() -> void:
	var chest := skeleton.get_node_or_null("Attach_chest") as Node3D
	if chest != null:
		_add_box_detail(chest, "CoatLeftLap", Vector3(0.12, 0.34, 0.035), Vector3(-0.13, -0.015, -0.17), Color(0.20, 0.25, 0.31))
		_add_box_detail(chest, "CoatRightLap", Vector3(0.12, 0.34, 0.035), Vector3(0.13, -0.015, -0.17), Color(0.20, 0.25, 0.31))
		_add_box_detail(chest, "Vest", Vector3(0.17, 0.35, 0.035), Vector3(0.0, -0.015, -0.185), Color(0.48, 0.40, 0.25))
		for y in [-0.10, -0.18]:
			_add_box_detail(chest, "VestButton", Vector3(0.025, 0.025, 0.018), Vector3(0.0, y, -0.211), Color(0.78, 0.68, 0.43))
	var pelvis := skeleton.get_node_or_null("Attach_pelvis") as Node3D
	if pelvis != null:
		_add_box_detail(pelvis, "Belt", Vector3(0.35, 0.055, 0.27), Vector3(0.0, 0.0, -0.005), Color(0.12, 0.12, 0.13))
		_add_box_detail(pelvis, "Buckle", Vector3(0.07, 0.065, 0.025), Vector3(0.0, 0.0, -0.15), Color(0.72, 0.62, 0.36))

func _add_box_detail(parent: Node3D, node_name: String, dimensions: Vector3, offset: Vector3, color: Color) -> void:
	var detail := MeshInstance3D.new()
	detail.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = offset
	detail.material_override = _material(color)
	parent.add_child(detail)

func _set_expression(expression: String) -> void:
	_expression = expression
	if _mouth != null:
		match expression:
			"content": _mouth.scale.y = 1.8
			"concerned": _mouth.scale.y = 0.65
			"sleepy": _mouth.scale.y = 0.45
			_: _mouth.scale.y = 1.0
	for index in range(_brows.size()):
		var brow := _brows[index]
		if not is_instance_valid(brow):
			continue
		match expression:
			"concerned": brow.rotation.z = 0.16 if index == 0 else -0.16
			"curious": brow.rotation.z = -0.12 if index == 0 else 0.12
			"sleepy": brow.rotation.z = 0.08 if index == 0 else -0.08
			_: brow.rotation.z = 0.0

func get_visual_state() -> Dictionary:
	return {"activity": _last_activity, "expression": _expression, "bone_count": skeleton.get_bone_count() if skeleton != null else 0}
