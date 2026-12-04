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
var throw_locked: bool = false	

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if life <= 0:
		dead.emit()
	actionable = (
	not throw_locked
	and not active_hitboxes
	and not active_animation
)
	if not actionable:
		return
	current_action = "IDLE"

func play_cancellable_animation(animation: String):
	if actionable:
		$gorilla/AnimationPlayer.play(animation)

func initiate_action(action_type: String):
	actionable = false
	current_action = action_type
	$HitboxSpawner.play(action_type)
	active_hitboxes = true
	$gorilla/AnimationPlayer.play(action_type)
	active_animation = true

func _on_hitbox_spawner_complete() -> void:
	active_hitboxes = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if throw_locked and anim_name == &"THROWN":
		current_action = "THROWN_RECOVER"
		return
	active_animation = false
	
const GRAB_RANGE: float = 2.5
const GRAB_FORWARD_DOT: float = 0.7

func try_grab() -> void:
	if throw_locked or current_action != "GRAB":
		return

	var round_node = get_parent()
	var opponent: Fighter = round_node.get_opponent(self)

	if opponent.throw_locked or opponent.life <= 0:
		return

	var offset = opponent.global_position - global_position
	offset.y = 0.0

	if offset.length() > GRAB_RANGE:
		return

	if offset.length_squared() > 0.0001:
		var forward = -global_basis.z
		forward.y = 0.0
		forward = forward.normalized()

		if forward.dot(offset.normalized()) < GRAB_FORWARD_DOT:
			return

	round_node.start_throw.call_deferred(self, opponent)
