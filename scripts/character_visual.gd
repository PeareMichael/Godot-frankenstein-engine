extends Node3D
## Lightweight stick-person visual with a reusable humanoid Skeleton3D rest rig.

var skeleton: Skeleton3D
var _bone_indices: Dictionary = {}
var _phase := 0.0

func _ready() -> void:
	_build_rig()

var _was_grounded := true
var _landing_time := 0.0

func _process(delta: float) -> void:
	var actor := get_parent() as CharacterBody3D
	if actor == null or skeleton == null:
		return
	var speed := Vector2(actor.velocity.x, actor.velocity.z).length()
	var grounded := actor.is_on_floor()
	var carrying := is_instance_valid(actor.get("held_body"))
	if speed > 0.15:
		_phase += delta * (9.0 if speed > 3.0 else 6.0)
	else:
		_phase += delta * 1.8
	if _was_grounded and not grounded:
		_landing_time = 0.0
	elif not _was_grounded and grounded:
		_landing_time = 0.22
	if _landing_time > 0.0:
		_landing_time = maxf(0.0, _landing_time - delta)
	_was_grounded = grounded
	var moving := clampf(speed / 4.5, 0.0, 1.0)
	var swing := sin(_phase) * moving * (0.48 if speed < 3.0 else 0.62)
	var airborne := not grounded
	var rising := airborne and actor.velocity.y > 0.15
	var falling := airborne and actor.velocity.y <= 0.15
	var landing := _landing_time / 0.22
	var leg_tuck := 0.42 if airborne else 0.0
	var arm_air_pose := 0.62 if rising else (-0.22 if falling else 0.0)
	var carry_arm := -0.85 if carrying else 0.0
	skeleton.reset_bone_poses()
	_set_pose("upper_leg.L", Vector3.RIGHT, swing + leg_tuck + landing * 0.24)
	_set_pose("upper_leg.R", Vector3.RIGHT, -swing + leg_tuck + landing * 0.24)
	_set_pose("lower_leg.L", Vector3.RIGHT, -leg_tuck * 0.7)
	_set_pose("lower_leg.R", Vector3.RIGHT, -leg_tuck * 0.7)
	_set_pose("upper_arm.L", Vector3.RIGHT, carry_arm - swing * 0.65 + arm_air_pose)
	_set_pose("upper_arm.R", Vector3.RIGHT, carry_arm + swing * 0.65 + arm_air_pose)
	_set_pose("lower_arm.L", Vector3.RIGHT, 0.25 if carrying else 0.0)
	_set_pose("lower_arm.R", Vector3.RIGHT, 0.25 if carrying else 0.0)
	_set_pose("spine", Vector3.RIGHT, sin(_phase * 0.5) * (0.025 if speed < 0.15 else 0.0) - landing * 0.12)
	_set_pose("head", Vector3.RIGHT, -landing * 0.08)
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
	_add_segment("spine", 0.34, 0.085, Color(0.12, 0.16, 0.20))
	_add_segment("upper_arm.L", 0.29, 0.045, Color(0.16, 0.19, 0.23))
	_add_segment("upper_arm.R", 0.29, 0.045, Color(0.16, 0.19, 0.23))
	_add_segment("lower_arm.L", 0.26, 0.038, Color(0.16, 0.19, 0.23))
	_add_segment("lower_arm.R", 0.26, 0.038, Color(0.16, 0.19, 0.23))
	_add_segment("upper_leg.L", 0.40, 0.055, Color(0.10, 0.13, 0.17))
	_add_segment("upper_leg.R", 0.40, 0.055, Color(0.10, 0.13, 0.17))
	_add_segment("lower_leg.L", 0.38, 0.045, Color(0.10, 0.13, 0.17))
	_add_segment("lower_leg.R", 0.38, 0.045, Color(0.10, 0.13, 0.17))
	_add_joint("head", 0.22, Color(0.82, 0.68, 0.52))
	_add_joint("pelvis", 0.14, Color(0.12, 0.16, 0.20))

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
		direction = Vector3(-1.0, -0.15, 0.0) if bone_name.ends_with(".L") else Vector3(1.0, -0.15, 0.0)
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
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	mesh_instance.mesh = sphere
	mesh_instance.material_override = _material(color)
	attachment.add_child(mesh_instance)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _set_pose(bone_name: String, axis: Vector3, angle: float) -> void:
	if _bone_indices.has(bone_name):
		skeleton.set_bone_pose_rotation(_bone_indices[bone_name], Quaternion(axis, angle))
