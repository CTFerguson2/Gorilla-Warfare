extends Node

const SAVE_PATH := "user://settings.cfg"
const UNBOUND := -1
const AUDIO_BUSES := ["Master", "Music", "Effects"]

var config := ConfigFile.new()
var save_timer := Timer.new()

func _ready() -> void:
	save_timer.one_shot = true
	save_timer.wait_time = 0.25
	add_child(save_timer)
	save_timer.timeout.connect(save)
	var error := config.load(SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not load settings: %s" % error_string(error))
		config.clear()
	for bus in AUDIO_BUSES:
		_apply_volume(bus, get_volume(bus))
	_load_bindings("keyboard")
	_load_bindings("controller")

func get_volume(bus: String) -> float:
	return clampf(float(config.get_value("audio", bus, 100.0)), 0.0, 100.0)

func set_volume(value: float, bus: String) -> void:
	value = clampf(value, 0.0, 100.0)
	config.set_value("audio", bus, value)
	_apply_volume(bus, value)
	save_timer.start()

func _apply_volume(bus: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index == -1:
		push_warning("Missing audio bus: %s" % bus)
		return
	AudioServer.set_bus_mute(index, value == 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_linear(index, value / 100.0)

func set_binding(action: StringName, binding: InputEvent) -> void:
	if binding is InputEventKey:
		config.set_value("keyboard", String(action), binding.keycode)
	elif binding is InputEventJoypadButton:
		config.set_value("controller", String(action), binding.button_index)
	else:
		return
	_claim_binding(action, binding)
	save()

func _load_bindings(section: String) -> void:
	if not config.has_section(section):
		return
	for action in config.get_section_keys(section):
		if not InputMap.has_action(action):
			continue
		var code: Variant = config.get_value(section, action)
		if not (code is int):
			continue
		if code == UNBOUND:
			_clear_layout_binding(action, section == "controller")
			continue
		if section == "keyboard":
			var key := InputEventKey.new()
			key.keycode = code
			_replace_binding(action, key)
		else:
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = code
			_replace_binding(action, button)

func _replace_binding(action: StringName, binding: InputEvent) -> void:
	_clear_layout_binding(action, binding is InputEventJoypadButton)
	InputMap.action_add_event(action, binding)

func reset_bindings(prefix: String, controller: bool) -> void:
	var section := "controller" if controller else "keyboard"
	if not config.has_section(section):
		return
	var defaults: Dictionary = {}
	for action in config.get_section_keys(section):
		if not action.begins_with(prefix) or not InputMap.has_action(action):
			continue
		var definition: Dictionary = ProjectSettings.get_setting("input/" + action)
		for event in definition.get("events", []):
			if controller and event is InputEventJoypadButton:
				defaults[action] = event
				break
			if not controller and event is InputEventKey:
				defaults[action] = event
				break
	for action in defaults:
		_claim_binding(action, defaults[action])
		config.erase_section_key(section, action)
	save()

func _claim_binding(action: StringName, binding: InputEvent) -> void:
	var controller := binding is InputEventJoypadButton
	var section := "controller" if controller else "keyboard"
	var prefix := "p1_" if String(action).begins_with("p1_") else "p2_"
	for other_action in InputMap.get_actions():
		if other_action == action:
			continue
		var other_name := String(other_action)
		if controller:
			if not other_name.begins_with(prefix):
				continue
		elif not other_name.begins_with("p1_") and not other_name.begins_with("p2_"):
			continue
		for event in InputMap.action_get_events(other_action):
			if _same_binding(event, binding):
				_clear_layout_binding(other_action, controller)
				config.set_value(section, other_name, UNBOUND)
				break
	_replace_binding(action, binding)

func _same_binding(first: InputEvent, second: InputEvent) -> bool:
	if first is InputEventKey and second is InputEventKey:
		return _logical_keycode(first) == _logical_keycode(second)
	if first is InputEventJoypadButton and second is InputEventJoypadButton:
		return first.button_index == second.button_index
	return false

func _clear_layout_binding(action: StringName, controller: bool) -> void:
	for event in InputMap.action_get_events(action):
		if controller and event is InputEventJoypadButton:
			InputMap.action_erase_event(action, event)
		elif not controller and event is InputEventKey:
			InputMap.action_erase_event(action, event)

func _logical_keycode(key: InputEventKey) -> Key:
	if key.physical_keycode != 0:
		return DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode)
	return key.keycode

func save() -> void:
	save_timer.stop()
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save settings: %s" % error_string(error))
