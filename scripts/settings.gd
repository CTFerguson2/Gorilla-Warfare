extends Control

const BINDING_ROWS := {
	"punch": "PunchButton",
	"kick": "KickButton",
	"left": "LeftButton",
	"right": "RightButton",
	"up": "UpButton",
	"down": "DownButton",
	"grab": "GrabButton",
	"taunt": "TauntButton",
}

@onready var back_button: Button = $Page/Layout/Header/BackButton
@onready var p1_grid: GridContainer = %Player1Panel.get_node("BindingsGrid")
@onready var p2_grid: GridContainer = %Player2Panel.get_node("BindingsGrid")
@onready var p1_input_type: OptionButton = p1_grid.get_node("InputType")
@onready var p2_input_type: OptionButton = p2_grid.get_node("InputType")
@onready var binding_status: Label = %BindingStatus

var active_button: Button
var active_action: StringName

func _ready() -> void:
	_wire_player_rows(p1_grid, "p1_")
	_wire_player_rows(p2_grid, "p2_")
	_refresh_player_bindings(p1_grid, "p1_")
	_refresh_player_bindings(p2_grid, "p2_")
	var audio_grid := $Page/Layout/ContentMargin/Content/AudioGrid
	_wire_volume_slider(audio_grid.get_node("MasterSlider") as HSlider, "Master")
	_wire_volume_slider(audio_grid.get_node("MusicSlider") as HSlider, "Music")
	_wire_volume_slider(audio_grid.get_node("EffectsSlider") as HSlider, "Effects")

func _wire_volume_slider(slider: HSlider, bus: String) -> void:
	slider.set_value_no_signal(GameSettings.get_volume(bus))
	slider.value_changed.connect(GameSettings.set_volume.bind(bus))

func _wire_player_rows(grid: GridContainer, prefix: String) -> void:
	for suffix in BINDING_ROWS:
		var button := grid.get_node(NodePath(BINDING_ROWS[suffix])) as Button
		var action := StringName(prefix + String(suffix))
		button.pressed.connect(_start_binding_capture.bind(button, action))

func _input(event: InputEvent) -> void:
	if active_button == null:
		return
	
	if _shows_controller(active_action):
		_capture_controller_button(event)
		return
	
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return

	get_viewport().set_input_as_handled()

	if key.keycode == KEY_ESCAPE:
		_finish_binding_capture()
		return

	var new_binding := InputEventKey.new()
	new_binding.keycode = key.keycode
	_commit_binding(new_binding)

func _capture_controller_button(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and key.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_finish_binding_capture()
		return
	var joy := event as InputEventJoypadButton
	if joy == null or not joy.pressed:
		return
	get_viewport().set_input_as_handled()
	if joy.button_index == JOY_BUTTON_START:
		_finish_binding_capture()
		return
	var new_binding := InputEventJoypadButton.new()
	new_binding.device = -1
	new_binding.button_index = joy.button_index
	_commit_binding(new_binding)

func _commit_binding(binding: InputEvent) -> void:
	GameSettings.set_binding(active_action, binding)
	_finish_binding_capture()
	_refresh_player_bindings(p1_grid, "p1_")
	_refresh_player_bindings(p2_grid, "p2_")

func _start_binding_capture(button: Button, action: StringName) -> void:
	_finish_binding_capture()
	active_button = button
	active_action = action
	active_button.text = "…"
	if _shows_controller(action):
		binding_status.text = "Press a controller button (start or esc to cancel)"
	else:
		binding_status.text = "Press a key (esc to cancel)"

func _finish_binding_capture() -> void:
	if active_button != null:
		_refresh_binding_text(active_button, active_action)
		active_button = null
	binding_status.text = ""

func _shows_controller(action: StringName) -> bool:
	var selector := p1_input_type if String(action).begins_with("p1_") else p2_input_type
	return selector.selected == 1

func _refresh_player_bindings(grid: GridContainer, prefix: String) -> void:
	for suffix in BINDING_ROWS:
		var button := grid.get_node(NodePath(BINDING_ROWS[suffix])) as Button
		_refresh_binding_text(button, StringName(prefix + String(suffix)))

func _refresh_binding_text(button: Button, action: StringName) -> void:
	var show_controller := _shows_controller(action)

	for binding in InputMap.action_get_events(action):
		if not show_controller and binding is InputEventKey:
			button.text = _keyboard_binding_text(binding)
			return

		var joy_button := binding as InputEventJoypadButton
		if show_controller and joy_button != null:
			button.text = _controller_button_text(joy_button.button_index)
			return

	button.text = "Unbound"

func _keyboard_binding_text(binding: InputEventKey) -> String:
	var key_label := binding.keycode
	if binding.physical_keycode != 0:
		key_label = DisplayServer.keyboard_get_label_from_physical(binding.physical_keycode)

	return OS.get_keycode_string(key_label)


func _controller_button_text(button_index: int) -> String:
	match button_index:
		JOY_BUTTON_X:
			return "X / Square"
		JOY_BUTTON_A:
			return "A / Cross"
		JOY_BUTTON_DPAD_LEFT:
			return "D-pad Left"
		JOY_BUTTON_DPAD_RIGHT:
			return "D-pad Right"
		JOY_BUTTON_DPAD_UP:
			return "D-pad Up"
		JOY_BUTTON_DPAD_DOWN:
			return "D-pad Down"
		JOY_BUTTON_Y:
			return "Y / Triangle"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB / L1"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB / R1"
		_:
			return "Button %d" % button_index

func _on_p1_input_type_selected(_index: int) -> void:
	_finish_binding_capture()
	_refresh_player_bindings(p1_grid, "p1_")
func _on_p2_input_type_selected(_index: int) -> void:
	_finish_binding_capture()
	_refresh_player_bindings(p2_grid, "p2_")

func _on_p1_reset_pressed() -> void:
	_reset_player_layout(p1_grid, "p1_", p1_input_type.selected == 1)
func _on_p2_reset_pressed() -> void:
	_reset_player_layout(p2_grid, "p2_", p2_input_type.selected == 1)

func _reset_player_layout(grid: GridContainer, prefix: String, controller: bool) -> void:
	_finish_binding_capture()
	GameSettings.reset_bindings(prefix, controller)
	_refresh_player_bindings(grid, prefix)
	if prefix == "p1_":
		_refresh_player_bindings(p2_grid, "p2_")
	else:
		_refresh_player_bindings(p1_grid, "p1_")
	binding_status.text = "Defaults restored"

func _hover_start(button: Button) -> void:
	$HoverSFX.play()
	button.pivot_offset = button.size / 2
	var tween := get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.05)
func _hover_end(button: Button) -> void:
	var tween := get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2.ONE, 0.1)
func _click_start(button: Button) -> void:
	button.pivot_offset = button.size / 2
	var tween := get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.1)
func _click_end(button: Button) -> void:
	var tween := get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2.ONE, 0.1)

# back button wiring
func _on_back_button_mouse_entered() -> void:
	_hover_start(back_button)
func _on_back_button_mouse_exited() -> void:
	_hover_end(back_button)
func _on_back_button_button_down() -> void:
	_click_start(back_button)
func _on_back_button_button_up() -> void:
	_click_end(back_button)
func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title.tscn")
