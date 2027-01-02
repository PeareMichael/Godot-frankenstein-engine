extends Node
## Low-overhead, project-local runtime telemetry for Gen30.
## Samples existing engine monitors; it does not alter simulation state or scheduling.

const SAMPLE_INTERVAL_SECONDS := 5.0
const REPORT_INTERVAL_SECONDS := 30.0
const MAX_FRAME_SAMPLES := 300

var _started_usec := 0
var _world_ready_usec := 0
var _sample_clock := 0.0
var _report_clock := 0.0
var _frame_samples: Array[float] = []
var _frame_sample_cursor := 0
var _sample_count := 0
var _lifecycle_counts := {
	"paused": 0,
	"resumed": 0,
	"close_requested": 0
}
var _last_snapshot: Dictionary = {}

func _ready() -> void:
	_started_usec = Time.get_ticks_usec()
	set_process(true)
	print("GEN30 TELEMETRY: monitor_started godot=%s renderer=%s" % [Engine.get_version_info().get("string", "unknown"), str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "unknown"))])

func mark_world_ready() -> void:
	if _world_ready_usec != 0:
		return
	_world_ready_usec = Time.get_ticks_usec()
	var elapsed_ms := float(_world_ready_usec - _started_usec) / 1000.0
	print("GEN30 TELEMETRY: world_ready_ms=%.2f" % elapsed_ms)

func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if _frame_samples.size() < MAX_FRAME_SAMPLES:
		_frame_samples.append(delta * 1000.0)
	else:
		_frame_samples[_frame_sample_cursor] = delta * 1000.0
		_frame_sample_cursor = (_frame_sample_cursor + 1) % MAX_FRAME_SAMPLES
	_sample_clock += delta
	_report_clock += delta
	if _sample_clock >= SAMPLE_INTERVAL_SECONDS:
		_sample_clock = fmod(_sample_clock, SAMPLE_INTERVAL_SECONDS)
		_last_snapshot = capture_snapshot()
		_sample_count += 1
	if _report_clock >= REPORT_INTERVAL_SECONDS:
		_report_clock = fmod(_report_clock, REPORT_INTERVAL_SECONDS)
		if _last_snapshot.is_empty():
			_last_snapshot = capture_snapshot()
		print("GEN30 TELEMETRY: %s" % JSON.stringify(_last_snapshot))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_lifecycle_counts["paused"] = int(_lifecycle_counts["paused"]) + 1
		print("GEN30 LIFECYCLE: application_paused")
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_lifecycle_counts["resumed"] = int(_lifecycle_counts["resumed"]) + 1
		print("GEN30 LIFECYCLE: application_resumed")
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_lifecycle_counts["close_requested"] = int(_lifecycle_counts["close_requested"]) + 1
		print("GEN30 LIFECYCLE: close_requested")

func capture_snapshot() -> Dictionary:
	var elapsed_seconds := 0.0
	if _started_usec > 0:
		elapsed_seconds = float(Time.get_ticks_usec() - _started_usec) / 1000000.0
	var world_ready_ms := -1.0
	if _world_ready_usec > 0:
		world_ready_ms = float(_world_ready_usec - _started_usec) / 1000.0
	return {
		"elapsed_seconds": snappedf(elapsed_seconds, 0.01),
		"world_ready_ms": snappedf(world_ready_ms, 0.1),
		"fps": Engine.get_frames_per_second(),
		"frame_time_p50_ms": _percentile_frame_ms(0.50),
		"frame_time_p95_ms": _percentile_frame_ms(0.95),
		"frame_time_p99_ms": _percentile_frame_ms(0.99),
		"process_time_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01),
		"physics_time_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.01),
		"navigation_time_ms": snappedf(Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0, 0.01),
		"static_memory_bytes": int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"video_memory_bytes": int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
		"object_count": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"node_count": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"resource_count": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"render_objects": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"render_primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"sample_count": _sample_count,
		"lifecycle": _lifecycle_counts.duplicate(true),
		"persistence": _get_persistence_metrics()
	}

func _get_persistence_metrics() -> Dictionary:
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if is_instance_valid(persistence) and persistence.has_method("get_runtime_metrics"):
		return persistence.call("get_runtime_metrics")
	return {}

func get_frame_sample_count() -> int:
	return _frame_samples.size()

func get_lifecycle_counts() -> Dictionary:
	return _lifecycle_counts.duplicate(true)

func _percentile_frame_ms(percentile: float) -> float:
	if _frame_samples.is_empty():
		return 0.0
	var ordered: Array = _frame_samples.duplicate()
	ordered.sort()
	var index := clampi(int(ceil(float(ordered.size() - 1) * clampf(percentile, 0.0, 1.0))), 0, ordered.size() - 1)
	return snappedf(float(ordered[index]), 0.01)
