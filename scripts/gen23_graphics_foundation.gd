extends Node3D
## Gen23 graphics foundation: deterministic, batched ground cover.
## Decorative instances are presentation-only: no collision, interaction or simulation state.
## A single MultiMesh batches repeated blades to reduce per-object scene and draw overhead.

const DEFAULT_INSTANCE_COUNT := 520
const MIN_RADIUS_RATIO := 0.16
const MAX_RADIUS_RATIO := 0.77

var _terrain_height: Callable
var _coast_radius: Callable
var _island_radius := 39.0
var _seed := 2301

func configure(terrain_height: Callable, coast_radius: Callable, island_radius: float, world_seed: int) -> void:
	_terrain_height = terrain_height
	_coast_radius = coast_radius
	_island_radius = island_radius
	_seed = world_seed

func build_ground_cover(instance_count: int = DEFAULT_INSTANCE_COUNT) -> int:
	if not _terrain_height.is_valid() or not _coast_radius.is_valid():
		push_warning("Gen23 graphics foundation: terrain callbacks are not configured.")
		return 0
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var blade_mesh := PrismMesh.new()
	blade_mesh.size = Vector3(0.13, 0.34, 0.10)
	blade_mesh.left_to_right = 0.55
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.30, 0.49, 0.19)
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = blade_mesh
	multimesh.instance_count = instance_count
	var accepted := 0
	var attempts := 0
	while accepted < instance_count and attempts < instance_count * 5:
		attempts += 1
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(MIN_RADIUS_RATIO * MIN_RADIUS_RATIO, MAX_RADIUS_RATIO * MAX_RADIUS_RATIO)) * _island_radius
		var point := Vector2(cos(angle), sin(angle)) * radius
		var coast := float(_coast_radius.call(angle))
		if radius / maxf(coast, 0.01) > 0.80:
			continue
		var height := float(_terrain_height.call(point))
		if height < 0.18:
			continue
		var scale_factor := rng.randf_range(0.65, 1.35)
		var transform := Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale_factor, scale_factor, scale_factor)), Vector3(point.x, height + 0.13, point.y))
		multimesh.set_instance_transform(accepted, transform)
		accepted += 1
	multimesh.visible_instance_count = accepted
	var cover := MultiMeshInstance3D.new()
	cover.name = "Gen23BatchedGroundCover"
	cover.multimesh = multimesh
	cover.material_override = material
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cover.add_to_group("gen23_decorative_ground_cover")
	add_child(cover)
	return accepted
