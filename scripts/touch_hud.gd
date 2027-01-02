extends CanvasLayer
## Always-visible touch controls with virtual joystick, D-pad, swipe and Frank chat.
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const FALLBACK_PROVIDER_SCRIPT = preload("res://scripts/frank_fallback_language_provider.gd")
var target_player: Node
var movement_buttons: Array[Button] = []
var joystick: Control
var mode_picker: OptionButton
var settings_panel: PanelContainer
var chat_panel: PanelContainer
var chat_history_label: Label
var chat_input: LineEdit
var chat_history := ""
var _language_provider: RefCounted
var _chat_request_id := 0
var _active_chat_request := -1
var activity_label: Label
var activity_detail_label: Label
var needs_label: Label
var _hud_refresh_clock := 0.0

func setup(player: Node) -> void:
	target_player = player
	_language_provider = FALLBACK_PROVIDER_SCRIPT.new()
	_language_provider.connect("response_ready", Callable(self, "_on_provider_response"))
	_language_provider.connect("generation_failed", Callable(self, "_on_provider_error"))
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
	var compact_mobile := get_viewport().get_visible_rect().size.x < 600.0
	joystick.offset_right = 178.0 if compact_mobile else 188.0
	joystick.offset_bottom = -22.0
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick.set("deadzone", 0.12)
	joystick.set("radius", 62.0 if compact_mobile else 70.0)
	joystick.set("knob_radius", 25.0 if compact_mobile else 27.0)
	joystick.connect("vector_changed", Callable(target_player, "set_virtual_joystick_input"))
	root.add_child(joystick)
	var dpad_size := 56.0 if compact_mobile else 64.0
	var dpad_center_x := 68.0 if compact_mobile else 80.0
	var dpad_right_x := 128.0 if compact_mobile else 152.0
	_add_movement_button(root, "▲", "move_forward", dpad_center_x, -194.0, dpad_size)
	_add_movement_button(root, "▼", "move_back", dpad_center_x, -64.0, dpad_size)
	_add_movement_button(root, "◀", "move_left", 8.0, -122.0, dpad_size)
	_add_movement_button(root, "▶", "move_right", dpad_right_x, -122.0, dpad_size)
	_add_action_button(root, "JUMP", -92.0, -112.0, "touch_jump")
	_add_action_button(root, "GRAB", -176.0, -112.0, "touch_interact")
	_add_action_button(root, "THROW", -92.0, -192.0, "touch_throw")
	var activity_panel := PanelContainer.new()
	activity_panel.name = "FrankActivityPanel"
	activity_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	activity_panel.offset_left = 12.0
	activity_panel.offset_top = 12.0
	activity_panel.offset_right = 222.0
	activity_panel.offset_bottom = 100.0
	root.add_child(activity_panel)
	var activity_column := VBoxContainer.new()
	activity_column.name = "ActivityColumn"
	activity_panel.add_child(activity_column)
	activity_label = Label.new()
	activity_label.name = "FrankActivityLabel"
	activity_label.text = "Loading…"
	activity_label.add_theme_font_size_override("font_size", 14)
	activity_column.add_child(activity_label)
	activity_detail_label = Label.new()
	activity_detail_label.name = "FrankActionDetailLabel"
	activity_detail_label.text = ""
	activity_detail_label.add_theme_font_size_override("font_size", 10)
	activity_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	activity_column.add_child(activity_detail_label)
	needs_label = Label.new()
	needs_label.name = "FrankNeedsLabel"
	needs_label.text = "Needs: loading"
	needs_label.add_theme_font_size_override("font_size", 13)
	needs_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	activity_column.add_child(needs_label)
	var survival_status := Label.new()
	survival_status.name = "SurvivalStatus"
	survival_status.add_to_group("survival_status")
	survival_status.text = "WOOD 0   RAW FISH 0   COOKED 0"
	survival_status.set_anchors_preset(Control.PRESET_TOP_LEFT)
	survival_status.offset_left = 12.0
	survival_status.offset_top = 106.0
	survival_status.offset_right = 222.0
	survival_status.offset_bottom = 114.0
	survival_status.add_theme_font_size_override("font_size", 12)
	root.add_child(survival_status)
	var settings_button := Button.new()
	settings_button.name = "SettingsButton"
	settings_button.text = "SETTINGS"
	settings_button.focus_mode = Control.FOCUS_NONE
	settings_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_button.offset_left = -116.0
	settings_button.offset_top = 12.0
	settings_button.offset_right = -12.0
	settings_button.offset_bottom = 54.0
	root.add_child(settings_button)
	settings_panel = PanelContainer.new()
	settings_panel.name = "MovementSettingsPanel"
	settings_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_panel.offset_left = -220.0
	settings_panel.offset_top = 62.0
	settings_panel.offset_right = -12.0
	settings_panel.offset_bottom = 148.0
	settings_panel.visible = false
	root.add_child(settings_panel)
	var settings_column := VBoxContainer.new()
	settings_panel.add_child(settings_column)
	var heading := Label.new()
	heading.text = "Movement controls"
	settings_column.add_child(heading)
	mode_picker = OptionButton.new()
	mode_picker.add_item("Virtual joystick", 0)
	mode_picker.add_item("D-pad movement", 1)
	mode_picker.add_item("Swipe movement", 2)
	mode_picker.select({"joystick": 0, "dpad": 1, "swipe": 2}[mode])
	settings_column.add_child(mode_picker)
	settings_button.pressed.connect(func() -> void:
		settings_panel.visible = not settings_panel.visible
		if settings_panel.visible and chat_panel != null:
			chat_panel.visible = false
	)
	mode_picker.item_selected.connect(_on_mode_selected)
	_apply_movement_mode(mode)
	_add_chat_ui(root)
	_update_frank_status()

func _process(delta: float) -> void:
	_hud_refresh_clock += delta
	if _hud_refresh_clock >= 0.5:
		_hud_refresh_clock = 0.0
		_update_frank_status()

func _update_frank_status() -> void:
	if activity_label == null or needs_label == null:
		return
	var frank := get_tree().get_first_node_in_group("frankenstein_resident")
	if frank == null:
		activity_label.text = "Loading…"
		needs_label.text = "Needs: unavailable"
		return
	var manager := get_tree().get_first_node_in_group("gen26_world_persistence")
	var activity := ""
	var current_state := str(frank.get("state"))
	if current_state == "dead":
		activity = "Dead"
	elif current_state == "unconscious":
		activity = "Unconscious"
	elif bool(frank.get("is_thinking")):
		activity = "Thinking…"
	elif manager != null and manager.has_method("get_activity_label"):
		activity = str(manager.call("get_activity_label"))
	else:
		var fallback_labels := {"explore": "Exploring", "eat": "Eating", "drink": "Drinking", "sleep": "Sleeping", "rest": "Resting", "collect_food": "Gathering food", "collect_water": "Collecting water", "approach_object": "Inspecting a resource", "approach_player": "Approaching you", "carry_object": "Moving an object", "seek_food": "Searching for food", "seek_water": "Searching for water", "seek_rest": "Finding a place to rest"}
		activity = str(fallback_labels.get(current_state, "Activity unavailable"))
	activity_label.text = activity
	if activity_detail_label != null:
		if frank.has_method("get_action_record"):
			var action_record: Dictionary = frank.call("get_action_record")
			if not action_record.is_empty():
				var phase := str(action_record.get("phase", current_state))
				var target_name := str(action_record.get("target_name", ""))
				var result := str(action_record.get("result", "pending"))
				var cancel_reason := str(action_record.get("cancel_reason", ""))
				activity_detail_label.text = "Phase: %s%s · %s%s" % [phase, " · " + target_name if not target_name.is_empty() else "", result, " · " + cancel_reason if not cancel_reason.is_empty() else ""]
			else:
				activity_detail_label.text = "Action: idle"
		else:
			activity_detail_label.text = ""
	var hunger := int(round(float(frank.get("hunger"))))
	var thirst := int(round(float(frank.get("hydration"))))
	var energy := int(round(float(frank.get("energy"))))
	var health := int(round(float(frank.get("health"))))
	var warning := "  ! NEEDS URGENT" if minf(float(hunger), minf(float(thirst), float(energy))) <= 20.0 or health <= 30 else ""
	needs_label.text = "Food %d Water %d\nEnergy %d Health %d%s" % [hunger, thirst, energy, health, " ! URGENT" if not warning.is_empty() else ""]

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

func _add_movement_button(root: Control, caption: String, action: String, x: float, y: float, button_size: float = 64.0) -> void:
	var button := Button.new()
	button.text = caption
	button.name = "Movement_" + action
	button.add_to_group("touch_movement_button")
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + button_size
	button.offset_bottom = y + button_size
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	movement_buttons.append(button)
	root.add_child(button)

func _add_action_button(root: Control, caption: String, x: float, y: float, method: String) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.name = "Action_" + caption
	button.add_to_group("touch_action_button")
	if caption == "GRAB":
		button.add_to_group("context_action_button")
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.offset_left = x
	button.offset_top = y
	button.offset_right = x + 76.0
	button.offset_bottom = y + 64.0
	button.pressed.connect(func() -> void: target_player.call(method))
	root.add_child(button)

func _add_chat_ui(root: Control) -> void:
	var chat_button := Button.new()
	chat_button.name = "ChatButton"
	chat_button.text = "CHAT"
	chat_button.focus_mode = Control.FOCUS_NONE
	chat_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	chat_button.offset_left = -116.0
	chat_button.offset_top = 62.0
	chat_button.offset_right = -12.0
	chat_button.offset_bottom = 104.0
	root.add_child(chat_button)
	chat_panel = PanelContainer.new()
	chat_panel.name = "FrankChatPanel"
	chat_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	chat_panel.offset_left = -320.0
	chat_panel.offset_top = 112.0
	chat_panel.offset_right = -12.0
	chat_panel.offset_bottom = 360.0
	chat_panel.visible = false
	root.add_child(chat_panel)
	var column := VBoxContainer.new()
	chat_panel.add_child(column)
	var title := Label.new()
	title.text = "FRANKENSTEIN  •  PROFILE & CHAT"
	column.add_child(title)
	chat_history_label = Label.new()
	chat_history_label.text = "FRANK: Hello. You can talk to me here."
	chat_history_label.custom_minimum_size = Vector2(0.0, 112.0)
	chat_history_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(chat_history_label)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Your name, give fishing_rod, or teach topic: fact..."
	chat_input.max_length = 180
	column.add_child(chat_input)
	var actions := HBoxContainer.new()
	column.add_child(actions)
	var send_button := Button.new()
	send_button.text = "SEND"
	send_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(send_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	actions.add_child(close_button)
	chat_button.pressed.connect(_toggle_chat)
	send_button.pressed.connect(_send_chat)
	chat_input.text_submitted.connect(func(_value: String) -> void: _send_chat())
	close_button.pressed.connect(_close_chat)

func _toggle_chat() -> void:
	if chat_panel == null:
		return
	chat_panel.visible = not chat_panel.visible
	if chat_panel.visible:
		if settings_panel != null:
			settings_panel.visible = false
		if chat_input != null:
			chat_input.grab_focus()

func _close_chat() -> void:
	if chat_panel != null:
		chat_panel.visible = false
	if chat_input != null:
		chat_input.release_focus()

func _send_chat() -> void:
	if chat_input == null:
		return
	var message := chat_input.text.strip_edges()
	if message.is_empty():
		return
	chat_input.clear()
	var reply := ""
	var resident := get_tree().get_first_node_in_group("frankenstein_resident")
	var lower := message.to_lower()
	if lower.begins_with("give ") and target_player != null and target_player.has_method("give_item_to_frank"):
		var parts := message.substr(5).strip_edges().split(" ", false)
		var item_id := str(parts[0]).to_lower() if not parts.is_empty() else ""
		var amount := int(parts[1]) if parts.size() > 1 and str(parts[1]).is_valid_int() else 1
		reply = str(target_player.call("give_item_to_frank", item_id, amount))
	elif lower.begins_with("teach ") and resident != null and resident.has_method("receive_teaching"):
		var lesson := message.substr(6).strip_edges()
		var separator := lesson.find(":")
		if separator > 0:
			reply = str(resident.call("receive_teaching", lesson.left(separator), lesson.substr(separator + 1)))
		else:
			reply = "Use: teach topic: what you want me to learn."
	else:
		if resident == null or _language_provider == null:
			_append_chat("YOU: %s\nFRANK: I can't respond just now." % message)
			return
		if _active_chat_request >= 0:
			_language_provider.call("cancel", _active_chat_request)
		_chat_request_id += 1
		_active_chat_request = _chat_request_id
		if resident != null and resident.get("is_thinking") != null:
			resident.set("is_thinking", true)
		var context: Dictionary = resident.call("build_local_ai_context") if resident.has_method("build_local_ai_context") else {}
		_append_chat("YOU: %s\nFRANK: Thinking..." % message)
		_language_provider.call("generate_async", _active_chat_request, message, context, resident)
		return
	_append_chat("YOU: %s\nFRANK: %s" % [message, reply])

func _on_provider_response(request_id: int, response: String, provider_id: String) -> void:
	if request_id != _active_chat_request:
		return
	_active_chat_request = -1
	var resident := get_tree().get_first_node_in_group("frankenstein_resident")
	if resident != null and resident.get("is_thinking") != null:
		resident.set("is_thinking", false)
	_append_chat("FRANK (%s): %s" % [provider_id, response])

func _on_provider_error(request_id: int, reason: String) -> void:
	if request_id != _active_chat_request:
		return
	_active_chat_request = -1
	var resident := get_tree().get_first_node_in_group("frankenstein_resident")
	if resident != null and resident.get("is_thinking") != null:
		resident.set("is_thinking", false)
	_append_chat("FRANK: I couldn't respond: %s" % reason)

func _append_chat(entry: String) -> void:
	chat_history += entry + "\n"
	var lines := chat_history.split("\n")
	while lines.size() > 10:
		lines.remove_at(0)
	chat_history = "\n".join(lines)
	if chat_history_label != null:
		chat_history_label.text = chat_history
