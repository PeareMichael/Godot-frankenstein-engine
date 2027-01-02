extends SceneTree
## Portrait HUD geometry and live activity/needs contract.

class FakePlayer extends Node:
	var control_mode := "joystick"
	func set_control_mode(mode: String) -> void:
		control_mode = mode
	func set_virtual_joystick_input(_value: Vector2) -> void:
		pass
	func touch_jump() -> void:
		pass
	func touch_interact() -> void:
		pass
	func touch_throw() -> void:
		pass

class FakeResident extends Node3D:
	var state := "explore"
	var is_thinking := false
	var hunger := 10.0
	var hydration := 12.0
	var energy := 90.0
	var health := 80.0
	var action_record: Dictionary = {}
	func get_action_record() -> Dictionary:
		return action_record.duplicate(true)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var test_viewport := SubViewport.new()
	test_viewport.size = Vector2i(360, 720)
	test_viewport.disable_3d = true
	test_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(test_viewport)
	var settings := ConfigFile.new()
	settings.set_value("controls", "movement_mode", "dpad")
	assert(settings.save("user://settings.cfg") == OK, "Portrait HUD test must configure D-pad controls")
	var frank := FakeResident.new()
	frank.add_to_group("frankenstein_resident")
	test_viewport.add_child(frank)
	var player := FakePlayer.new()
	test_viewport.add_child(player)
	var hud_script = load("res://scripts/touch_hud.gd")
	var hud: CanvasLayer = hud_script.new()
	test_viewport.add_child(hud)
	hud.call("setup", player)
	await process_frame
	var ui_root: Control = hud.get_node("TouchRoot")
	var activity_panel: Control = ui_root.get_node("FrankActivityPanel")
	var settings_button: Control = ui_root.get_node("SettingsButton")
	var chat_button: Control = ui_root.get_node("ChatButton")
	assert(activity_panel.get_global_rect().end.x <= settings_button.get_global_rect().position.x, "Activity panel must not overlap settings on a narrow portrait screen")
	assert(activity_panel.get_global_rect().end.x <= chat_button.get_global_rect().position.x, "Activity panel must not overlap chat on a narrow portrait screen")
	var dpad_right: Control = ui_root.get_node("Movement_move_right")
	var grab_button: Control = ui_root.get_node("Action_GRAB")
	assert(dpad_right.get_global_rect().end.x <= grab_button.get_global_rect().position.x, "Right D-pad must not overlap the GRAB action target")
	print("HUD_TEST viewport=", test_viewport.get_visible_rect())
	for button in get_nodes_in_group("touch_movement_button") + get_nodes_in_group("touch_action_button"):
		var rect := (button as Control).get_global_rect()
		print("HUD_TEST button=", button.name, " rect=", rect)
		assert(rect.position.x >= 0.0 and rect.end.x <= 360.0 and rect.position.y >= 0.0 and rect.end.y <= 720.0, "Every touch target must remain inside the portrait viewport")
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActivityLabel").text) == "Exploring", "Main heading must display Frank's actual activity, not his static name")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankNeedsLabel").text).contains("URGENT"), "Urgent survival needs must be visible without opening a panel")
	frank.is_thinking = true
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActivityLabel").text) == "Thinking…", "Thinking heading must follow the actual asynchronous thinking flag")
	frank.is_thinking = false
	frank.state = "eat"
	frank.action_record = {"action_id": "frank:4", "goal": "food", "phase": "eat", "status": "active", "result": "pending", "target_name": "BerryBush"}
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActivityLabel").text) == "Eating", "Activity heading must update when Frank changes actions")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActionDetailLabel").text).contains("eat") and str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActionDetailLabel").text).contains("BerryBush") and str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActionDetailLabel").text).contains("pending"), "HUD must expose canonical action phase, target and result independently of the activity heading")
	frank.action_record = {"action_id": "frank:4", "goal": "food", "phase": "eat", "status": "success", "result": "success", "target_name": "BerryBush", "outcome_reason": "Food consumed"}
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActionDetailLabel").text).contains("success"), "HUD must show the authoritative successful action outcome")
	frank.action_record = {"action_id": "frank:5", "goal": "food", "phase": "collect_food", "status": "cancelled", "result": "cancelled", "target_name": "BerryBush", "cancel_reason": "Target disappeared"}
	hud.call("_update_frank_status")
	var cancelled_action_detail := str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActionDetailLabel").text)
	assert(cancelled_action_detail.contains("cancelled") and cancelled_action_detail.contains("Target disappeared"), "HUD must show cancellation status and its recorded reason")
	frank.is_thinking = true
	frank.state = "dead"
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActivityLabel").text) == "Dead", "A terminal death state must not be hidden by a transient Thinking flag")
	frank.state = "unconscious"
	hud.call("_update_frank_status")
	assert(str(ui_root.get_node("FrankActivityPanel/ActivityColumn/FrankActivityLabel").text) == "Unconscious", "An unconscious state must remain visible while dialogue is pending")
	print("PASS: Gen26 portrait HUD fit, non-overlapping touch targets, live activity and urgent needs")
	quit()
