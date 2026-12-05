extends CanvasLayer

func _ready() -> void:
	hide()

func _input(event: InputEvent) -> void:
	if $QuitConfirm.visible or not event.is_action_pressed("pause_match"):
		return
	
	get_viewport().set_input_as_handled()
	if visible:
		_resume_match()
	else:
		get_tree().paused = true
		show()
		%ResumeButton.grab_focus()

func _resume_match() -> void:
	hide()
	get_tree().paused = false

func _on_main_menu_button_pressed() -> void:
	$QuitConfirm.popup_centered()

func _on_quit_confirm_confirmed() -> void:
	get_tree().paused = false
	BattleMusic.stop()
	get_tree().change_scene_to_file("res://scenes/title.tscn")
