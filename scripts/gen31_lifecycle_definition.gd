extends Resource
class_name Gen31LifecycleDefinition
## Small validated data contract for one deterministic environment lifecycle.

@export var stable_type_id: String = "fruit_tree"
@export_range(1, 32, 1) var maximum_stock: int = 5
@export_range(0.1, 86400.0, 0.1) var regrowth_interval_seconds: float = 45.0

func is_valid_definition() -> bool:
	return stable_type_id.strip_edges() == "fruit_tree" and maximum_stock > 0 and is_finite(regrowth_interval_seconds) and regrowth_interval_seconds > 0.0
