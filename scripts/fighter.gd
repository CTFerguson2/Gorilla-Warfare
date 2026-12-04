class_name Fighter extends Node3D
signal dead

const WALK_SPEED: int = 8
const DASH_SPEED: int = 12

# var action_types = {
#	"DASH_FORWARD" : 1,
#	"DASH_BACKWARD" : 2,
#	"SIDESTEP_LEFT" : 3,
#	"SIDESTEP_RIGHT" : 4,
#	"PUNCH" : 5,
#	"KICK" : 6,
#	"GRAB" : 7,
#	"TAUNT" : 8,
#	"HITSTUN" : 9
# }

var fighter_number: int = 0
var life: int = 3
var actionable: bool = true
var current_action: String = "IDLE"

var active_hitboxes: bool = false
var active_animation: bool = false

func _ready() -> void:
	for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
		hb.body_entered.connect(_on_hit)
		hb.collision_layer = 0  # hurtboxes are not detected by anything
		hb.set_collision_mask(2 if fighter_number == 0 else 1)  # player 1's hurtboxes scan layer 2, player 2's scan layer 1

func _process(delta: float) -> void:
	if life <= 0:
		dead.emit()
	actionable = (not active_hitboxes) and (not active_animation)
	if not actionable:
		return
	current_action = "IDLE"

func play_cancellable_animation(animation: String):
	if actionable:
		$gorilla/AnimationPlayer.play(animation)

func initiate_action(action_type: String):
	current_action = action_type
	$HitboxSpawner.play(action_type)
	active_hitboxes = true
	$gorilla/AnimationPlayer.play(action_type)
	active_animation = true

func face_opponent():
	var opponent_position = get_parent().get_opponent_position(fighter_number)
	if opponent_position != global_position:
		look_at(opponent_position, Vector3.UP)

func _on_hitbox_spawner_complete() -> void:
	active_hitboxes = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	active_animation = false
	if anim_name == "HITSTUN":
		for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
			hb.monitoring = true

func _on_hit(other: Area3D) -> void:
	match(other.get_meta("type")):
		"grab":
			life = 0
			#TODO add grab handling
		"attack":
			life-=1
			initiate_action("HITSTUN")
	for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
		hb.monitoring = false
