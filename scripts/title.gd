extends Control

@onready var single_player_button: Button = $Center/Menu/Buttons/SinglePlayerButton
@onready var versus_button: Button = $Center/Menu/Buttons/VersusButton
@onready var settings_button: Button = $Center/Menu/Buttons/SettingsButton
@onready var quit_button: Button = $Center/Menu/Buttons/QuitButton

func _ready() -> void:
	if not MenuMusic.playing:
		MenuMusic.play()
	$Center/Menu/Buttons/SinglePlayerButton.grab_focus()

# hover tween controls
func _hover_start(button: Button):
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
	get_tree().change_scene_to_file("res://scenes/match.tscn")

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
