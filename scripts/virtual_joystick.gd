extends Control
## Lightweight multitouch virtual joystick. Emits a normalized movement vector.

signal vector_changed(value: Vector2)

@export var radius: float = 70.0
@export var knob_radius: float = 27.0
@export_range(0.0, 0.5, 0.01) var deadzone: float = 0.12

var _active_touch := -1
var _knob_offset := Vector2.ZERO
var _mouse_active := false

func _ready() -> void:
	custom_minimum_size = Vector2(166.0, 166.0)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _active_touch == -1 and _mouse_active == false:
			_active_touch = event.index
			_update_from_position(event.position)
			accept_event()
		elif not event.pressed and event.index == _active_touch:
			_active_touch = -1
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _active_touch:
		_update_from_position(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_mouse_active = true
			_update_from_position(event.position)
		else:
			_mouse_active = false
			_reset_stick()
		accept_event()
	elif event is InputEventMouseMotion and _mouse_active:
		_update_from_position(event.position)
		accept_event()

func _update_from_position(position: Vector2) -> void:
	var centre := size * 0.5
	var offset := position - centre
	_knob_offset = offset.limit_length(radius)
	var strength := _knob_offset.length() / maxf(radius, 1.0)
	var output := Vector2.ZERO
	if strength > deadzone:
		var scaled := (strength - deadzone) / (1.0 - deadzone)
		output = _knob_offset.normalized() * clampf(scaled, 0.0, 1.0)
	emit_signal("vector_changed", output)
	queue_redraw()

func _reset_stick() -> void:
	_knob_offset = Vector2.ZERO
	emit_signal("vector_changed", Vector2.ZERO)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_active_touch = -1
		_mouse_active = false
		_reset_stick()

func _draw() -> void:
	var centre := size * 0.5
	draw_circle(centre, radius + 5.0, Color(0.02, 0.04, 0.06, 0.42))
	draw_circle(centre, radius, Color(0.18, 0.23, 0.27, 0.72))
	draw_arc(centre, radius, 0.0, TAU, 48, Color(0.72, 0.82, 0.88, 0.78), 3.0, true)
	draw_circle(centre + _knob_offset, knob_radius + 3.0, Color(0.02, 0.04, 0.06, 0.48))
	draw_circle(centre + _knob_offset, knob_radius, Color(0.72, 0.86, 0.92, 0.92))
	draw_arc(centre + _knob_offset, knob_radius, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.9), 2.0, true)
