extends Control

var final_score := Vector2i.ZERO
var player_one_device := -1
var player_two_device := -1

func _ready() -> void:
	var winner := 1 if final_score.x > final_score.y else 2
	%WinnerLabel.text = "PLAYER %d WINS" % winner
	%ScoreLabel.text = "P1   %d – %d   P2" % [final_score.x, final_score.y]

	%RematchButton.pressed.connect(_on_rematch_pressed)
	%MainMenuButton.pressed.connect(_on_main_menu_pressed)
	%RematchButton.grab_focus()

func _on_rematch_pressed() -> void:
	var next_match := load("res://scenes/match.tscn").instantiate() as Match
	next_match.player_one_device = player_one_device
	next_match.player_two_device = player_two_device
	get_tree().change_scene_to_node(next_match)

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title.tscn")
