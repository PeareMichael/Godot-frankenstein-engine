extends CanvasLayer
## On-screen controls for Android/touch devices. Desktop keeps keyboard and mouse.

var target_player: Node

func setup(player: Node) -> void:
	target_player = player
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	_add_movement_button(root, "▲", "move_forward", 80, -194)
	_add_movement_button(root, "▼", "move_back", 80, -50)
	_add_movement_button(root, "◀", "move_left", 8, -122)
	_add_movement_button(root, "▶", "move_right", 152, -122)

	_add_action_button(root, "JUMP", -92, -112, "touch_jump")
	_add_action_button(root, "GRAB", -176, -112, "touch_interact")
	_add_action_button(root, "THROW", -92, -192, "touch_throw")

func _add_movement_button(root: Control, caption: String, action: String, x: float, y: float) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + 64
	button.offset_bottom = y + 64
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	root.add_child(button)

func _add_action_button(root: Control, caption: String, x: float, y: float, method: String) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + 76
	button.offset_bottom = y + 64
	button.pressed.connect(func() -> void: target_player.call(method))
	root.add_child(button)
