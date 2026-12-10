class_name Match extends Node

@export var round_number: int
@export var score: Vector2i

var round: Round
const round_scene = preload("res://scenes/round.tscn")
var player_one_device: int = 0
var player_two_device: int = 1
var match_over := false

func _init(f1_human: bool = true, f2_human: bool = true) -> void:
#	round = Round.new(f1_human, f2_human)
#	round.end.connect(on_round_end)
	pass

func _ready() -> void:
	round_number = 1
	score = Vector2i(0,0)
	start_round(1)

func start_round(number: int) -> void:
	if number == 1:
		var next_round := round_scene.instantiate() as Round
		next_round.set_player_devices(player_one_device, player_two_device)
		next_round.end.connect(_on_round_end)
		add_child(next_round)
	else:
		$Round.reset()
	print("Round ", round_number, " START!")

func _on_round_end(defeated_player: int) -> void:
	print("something")
	if match_over:
		return
	print("something different")
	if defeated_player == 0:
		score.y += 1
	else:
		score.x += 1
	
	if score.x >= 3 or score.y >= 3:
		match_over = true
		victory.call_deferred()
	else:
		round_number += 1
		start_round(round_number)

func victory() -> void:
	var results = preload("res://scenes/results.tscn").instantiate()
	results.final_score = score
	results.player_one_device = player_one_device
	results.player_two_device = player_two_device
	BattleMusic.stop()
	get_tree().change_scene_to_node(results)
