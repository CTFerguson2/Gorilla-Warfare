class_name Fighter extends Node3D
signal dead

const WALK_SPEED: int = 8
const DASH_SPEED: int = 16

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
var already_hit: bool = false
var throw_locked: bool = false

func _ready() -> void:
	for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
		if $gorilla.is_ancestor_of(hb):
			hb.area_entered.connect(_on_hit)
			hb.collision_layer = 0  # hurtboxes are not detected by anything
			hb.set_collision_mask(2 if fighter_number == 0 else 1)  # player 1's hurtboxes scan layer 2, player 2's scan layer 1
	# tint per player
	var tint_mat := ShaderMaterial.new()
	tint_mat.shader = preload("res://shaders/player_color.gdshader")
	# player 1 is red, player 2 is blue
	tint_mat.set_shader_parameter("tint", Color(1, 0.1, 0.1, 0.15) if fighter_number == 0 else Color(0.1, 0.4, 1, 0.15))
	# material overlay uses shader to tint
	for mesh: MeshInstance3D in $gorilla.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = tint_mat
	reset()

func reset() -> void:
	life = 3
	current_action = "IDLE"
	active_animation = false
	active_hitboxes = false
	already_hit = false
	throw_locked = false
	for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
		hb.monitoring = true
	$HitboxSpawner.reset()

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

func face_opponent():
	var target = get_parent().get_opponent_position(fighter_number)
	target.y = global_position.y
	if global_position.distance_squared_to(target) > 0.01:
		look_at(target, Vector3.UP)

func _on_hitbox_spawner_complete() -> void:
	active_hitboxes = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
#	if throw_locked and anim_name == &"THROWN":
#		current_action = "THROWN_RECOVER"
#		return
	active_animation = false
	if anim_name == "HITSTUN":
		already_hit = false
		for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
			hb.monitoring = true

func _on_hit(other: Area3D) -> void:
	#print(life)
	if not already_hit:
		initiate_action("HITSTUN")
		life -= 1
		already_hit = true
		$PunchSFX.play()
		$HurtSFX.play(0.17) # (skip silence in beginning)
	else:
		return
	
	for hb: Area3D in get_tree().get_nodes_in_group("hurtboxes"):
		hb.set_deferred("monitoring", false)
	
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
