extends CanvasLayer
## Always-visible touch controls with a virtual joystick, D-pad and swipe fallback.

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
var target_player: Node
var movement_buttons: Array[Button] = []
var joystick: Control
var mode_picker: OptionButton

func setup(player: Node) -> void:
	target_player = player
	var config := ConfigFile.new()
	config.load("user://settings.cfg")
	var mode := str(config.get_value("controls", "movement_mode", "joystick"))
	if mode not in ["joystick", "dpad", "swipe"]:
		mode = "joystick"
	target_player.call("set_control_mode", mode)

	var root := Control.new()
	root.name = "TouchRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	joystick = Control.new()
	joystick.name = "VirtualJoystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.offset_left = 22.0
	joystick.offset_top = -188.0
	joystick.offset_right = 188.0
	joystick.offset_bottom = -22.0
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick.set("deadzone", 0.12)
	joystick.set("radius", 70.0)
	joystick.set("knob_radius", 27.0)
	joystick.connect("vector_changed", Callable(target_player, "set_virtual_joystick_input"))
	root.add_child(joystick)

	_add_movement_button(root, "▲", "move_forward", 80.0, -194.0)
	_add_movement_button(root, "▼", "move_back", 80.0, -50.0)
	_add_movement_button(root, "◀", "move_left", 8.0, -122.0)
	_add_movement_button(root, "▶", "move_right", 152.0, -122.0)
	_add_action_button(root, "JUMP", -92.0, -112.0, "touch_jump")
	_add_action_button(root, "GRAB", -176.0, -112.0, "touch_interact")
	_add_action_button(root, "THROW", -92.0, -192.0, "touch_throw")
	var survival_status := Label.new()
	survival_status.name = "SurvivalStatus"
	survival_status.add_to_group("survival_status")
	survival_status.text = "WOOD 0   RAW FISH 0   COOKED 0"
	survival_status.set_anchors_preset(Control.PRESET_TOP_LEFT)
	survival_status.offset_left = 12.0
	survival_status.offset_top = 12.0
	survival_status.offset_right = 280.0
	survival_status.offset_bottom = 38.0
	survival_status.add_theme_font_size_override("font_size", 14)
	root.add_child(survival_status)

	var settings_button := Button.new()
	settings_button.text = "SETTINGS"
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_button.offset_left = -116.0
	settings_button.offset_top = 12.0
	settings_button.offset_right = -12.0
	settings_button.offset_bottom = 54.0
	root.add_child(settings_button)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -220.0
	panel.offset_top = 62.0
	panel.offset_right = -12.0
	panel.offset_bottom = 148.0
	panel.visible = false
	root.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "Movement controls"
	column.add_child(heading)
	mode_picker = OptionButton.new()
	mode_picker.add_item("Virtual joystick", 0)
	mode_picker.add_item("D-pad movement", 1)
	mode_picker.add_item("Swipe movement", 2)
	mode_picker.select({"joystick": 0, "dpad": 1, "swipe": 2}[mode])
	column.add_child(mode_picker)
	settings_button.pressed.connect(func() -> void: panel.visible = not panel.visible)
	mode_picker.item_selected.connect(_on_mode_selected)
	_apply_movement_mode(mode)

func _on_mode_selected(index: int) -> void:
	var mode: String = ["joystick", "dpad", "swipe"][index]
	target_player.call("set_control_mode", mode)
	var config := ConfigFile.new()
	config.set_value("controls", "movement_mode", mode)
	config.save("user://settings.cfg")
	_apply_movement_mode(mode)

func _apply_movement_mode(mode: String) -> void:
	joystick.visible = mode == "joystick"
	for button in movement_buttons:
		button.visible = mode == "dpad"
		button.mouse_filter = Control.MOUSE_FILTER_STOP

func _add_movement_button(root: Control, caption: String, action: String, x: float, y: float) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + 64.0
	button.offset_bottom = y + 64.0
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	movement_buttons.append(button)
	root.add_child(button)

func _add_action_button(root: Control, caption: String, x: float, y: float, method: String) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	if caption == "GRAB":
		button.add_to_group("context_action_button")
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + 76.0
	button.offset_bottom = y + 64.0
	button.pressed.connect(func() -> void: target_player.call(method))
	root.add_child(button)
