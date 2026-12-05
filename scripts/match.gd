class_name Match extends Node

@export var round_number: int
@export var score: Vector2i

var round: Round
const round_scene = preload("res://scenes/round.tscn")
var player_one_device: int = 0
var player_two_device: int = 1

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
		add_child(next_round)
		$Round.end.connect(_on_round_end)
	else:
		$Round.reset()
	print("Round ", round_number, " START!")

func _on_round_end(winner: bool) -> void:
	score[int(winner)]+=1
	if score.x >= 3 or score.y >= 3:
		victory(winner)
		$Round.queue_free()
	else:
		round_number+=1
		start_round(round_number)

func victory(winner: bool) -> void:
	print("player " + ("1" if winner else "2") + " wins!")
	get_tree().change_scene_to_file("res://scenes/title.tscn")
