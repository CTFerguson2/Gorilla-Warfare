extends Control

@onready var single_player_button: Button = $Center/Menu/Buttons/SinglePlayerButton
@onready var versus_button: Button = $Center/Menu/Buttons/VersusButton
@onready var settings_button: Button = $Center/Menu/Buttons/SettingsButton
@onready var quit_button: Button = $Center/Menu/Buttons/QuitButton
@onready var versus_setup: Control = $VersusSetup
@onready var title_buttons: Control = $Center/Menu/Buttons
@onready var mixed_button: Button = %MixedButton
@onready var tutorial_button: Button = $Center/Menu/Buttons/TutorialButton

enum JoinMode { NONE, MIXED, TWO_CONTROLLERS }

@onready var join_status: Label = %JoinStatus

var join_mode := JoinMode.NONE
var first_controller := -1

func _ready() -> void:
	if BattleMusic.playing:
		BattleMusic.stop()
	if not MenuMusic.playing:
		MenuMusic.play()
	$Center/Menu/Buttons/SinglePlayerButton.grab_focus()

# hover tween controls
func _hover_start(button: Button):
	$HoverSFX.play()
	button.pivot_offset = button.size / 2
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.05, 1.05), 0.05)
func _hover_end(button: Button):
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)
func _click_start(button: Button):
	button.pivot_offset = button.size / 2
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.1)
func _click_end(button: Button):
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)

# button connections
func _on_single_player_button_mouse_entered() -> void:
	_hover_start(single_player_button)
func _on_single_player_button_mouse_exited() -> void:
	_hover_end(single_player_button)
func _on_single_player_button_button_down() -> void:
	_click_start(single_player_button)
func _on_single_player_button_button_up() -> void:
	_click_end(single_player_button)
func _on_single_player_button_pressed() -> void:
	pass # Replace with function body.

func _on_versus_button_mouse_entered() -> void:
	_hover_start(versus_button)
func _on_versus_button_mouse_exited() -> void:
	_hover_end(versus_button)
func _on_versus_button_button_down() -> void:
	_click_start(versus_button)
func _on_versus_button_button_up() -> void:
	_click_end(versus_button)
func _on_versus_button_pressed() -> void:
	versus_setup.show()
	title_buttons.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	mixed_button.grab_focus()

func _on_settings_button_mouse_entered() -> void:
	_hover_start(settings_button)
func _on_settings_button_mouse_exited() -> void:
	_hover_end(settings_button)
func _on_settings_button_button_down() -> void:
	_click_start(settings_button)
func _on_settings_button_button_up() -> void:
	_click_end(settings_button)
func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_quit_button_mouse_entered() -> void:
	_hover_start(quit_button)
func _on_quit_button_mouse_exited() -> void:
	_hover_end(quit_button)
func _on_quit_button_button_down() -> void:
	_click_start(quit_button)
func _on_quit_button_button_up() -> void:
	_click_end(quit_button)
func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_tutorial_button_mouse_entered() -> void:
	_hover_start(tutorial_button)
func _on_tutorial_button_mouse_exited() -> void:
	_hover_end(tutorial_button)
func _on_tutorial_button_button_down() -> void:
	_click_start(tutorial_button)
func _on_tutorial_button_button_up() -> void:
	_click_end(tutorial_button)
func _on_tutorial_button_pressed() -> void:
	$TutorialPopup.popup_centered()

func _on_cancel_button_pressed() -> void:
	_reset_controller_join()
	versus_setup.hide()
	title_buttons.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	versus_button.grab_focus()

func _on_mixed_button_pressed() -> void:
	_reset_controller_join()
	if Input.get_connected_joypads().is_empty():
		join_status.text = "Connect a controller, then select this option again"
		return
	join_mode = JoinMode.MIXED
	join_status.text = "Player 2: press Start on your controller"

func _on_two_controllers_button_pressed() -> void:
	_reset_controller_join()
	if Input.get_connected_joypads().size() < 2:
		join_status.text = "Connect two controllers, then select this option again"
		return
	join_mode = JoinMode.TWO_CONTROLLERS
	join_status.text = "Player 1: press Start on your controller"

func _on_shared_keyboard_button_pressed() -> void:
	_start_versus(-1, -1)

func _input(event: InputEvent) -> void:
	if not versus_setup.visible or join_mode == JoinMode.NONE:
		return

	var button := event as InputEventJoypadButton
	if button == null or not button.pressed or button.button_index != JOY_BUTTON_START:
		return

	get_viewport().set_input_as_handled()

	if join_mode == JoinMode.MIXED:
		_start_versus(-1, button.device)
		return

	if first_controller == -1 or not Input.get_connected_joypads().has(first_controller):
		first_controller = button.device
		join_status.text = "Player 2: press Start on a different controller"
		return

	if button.device != first_controller:
		_start_versus(first_controller, button.device)

func _reset_controller_join() -> void:
	join_mode = JoinMode.NONE
	first_controller = -1
	join_status.text = ""

func _start_versus(player_one_device: int, player_two_device: int) -> void:
	_reset_controller_join()
	var next_match := preload("res://scenes/match.tscn").instantiate() as Match
	next_match.player_one_device = player_one_device
	next_match.player_two_device = player_two_device
	get_tree().change_scene_to_node(next_match)
