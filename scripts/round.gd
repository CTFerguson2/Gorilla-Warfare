class_name Round extends Node
signal end

const human_scene = preload("res://scenes/human_fighter.tscn")
# const ai_scene = preload("res://scenes/ai_fighter.tscn")

# seconds from throw start to the body hitting the ground for sound effect
const THROW_SLAM_DELAY: float = 0.6

# spawn location and arena size, for limiting
const ARENA_CENTER := Vector3(0, 0, -10)
const ARENA_HALF: float = 20.0

var f1: Fighter
var f2: Fighter
var number: int
var throw_attacker: Fighter = null
var throw_victim: Fighter = null
var throw_in_progress: bool = false
var throw_impact_done: bool = false

func _init(f1_human: bool = true, f2_human: bool = true) -> void:
	f1 = human_scene.instantiate()
	f1.fighter_number = 0
	f1.controller_id = 0
	f1.dead.connect(f1_dead)
	self.add_child(f1)
	if f2_human:
		f2 = human_scene.instantiate()
		f2.fighter_number = 1
		f2.controller_id = -1
	else:
		pass #f2 = ai_scene.instantiate()
	f2.dead.connect(f2_dead)
	self.add_child(f2)

func _ready() -> void:
	$SlamSFX.process_mode = Node.PROCESS_MODE_ALWAYS
	if MenuMusic.playing:
		MenuMusic.stop()
	if not BattleMusic.playing:
		BattleMusic.play()
	reset()

func reset() -> void:
	f1.position = Vector3(-5,0,-10)
	f1.rotation = Vector3(0,PI/2,0)
	f1.reset()
	f2.position = Vector3(5,0,-10)
	f2.rotation = Vector3(0,-PI/2,0)
	f2.reset()

func _process(delta: float) -> void:
	$HUD/P1Health.value = f1.life
	$HUD/P2Health.value = f2.life
	update_throw()
	# limit position
	for f in [f1, f2]:
		f.position.x = clampf(f.position.x, ARENA_CENTER.x - ARENA_HALF, ARENA_CENTER.x + ARENA_HALF)
		f.position.z = clampf(f.position.z, ARENA_CENTER.z - ARENA_HALF, ARENA_CENTER.z + ARENA_HALF)
	var center = (f1.position + f2.position) * 0.5
	center.y = 2
	var f1_to_f2 = f2.position - f1.position
	var normal = Vector3(-f1_to_f2.z, 3, f1_to_f2.x)  # y coord determines the angle from which the camera looks at the match

	var weight = 1.0 - exp(-6.0 * delta)

	$Pivot.position = $Pivot.position.lerp(center, weight)

	var target_distance = maxf(f1_to_f2.length(), 8.0)
	$Pivot/Camera3D.position.z = lerpf(
		$Pivot/Camera3D.position.z,
		target_distance,
		weight
	)

func set_player_devices(player_one_device: int, player_two_device: int) -> void:
	var player_one := f1 as HumanFighter
	var player_two := f2 as HumanFighter
	if player_one != null:
		player_one.controller_id = player_one_device
	if player_two != null:
		player_two.controller_id = player_two_device

func get_opponent_position(player: int) -> Vector3:
	return f1.position if player == 1 else f2.position

func f1_dead() -> void:
	print("fighter 1 dead")
	ko(0)

func f2_dead() -> void:
	print("fighter 2 dead")
	ko(1)

func ko(loser: int) -> void:
	get_tree().paused = true
	$HUD/KO.visible = true
	$KO_SFX.play()
	await $KO_SFX.finished
	get_tree().paused = false
	$HUD/KO.visible = false
	end.emit(loser)
	
func start_throw(attacker: Fighter, victim: Fighter):
	if throw_in_progress:
		return
	if attacker == victim:
		return
	if attacker.life <= 0 or victim.life <= 0:
		return
	
	throw_in_progress = true
	throw_impact_done = false
	throw_attacker = attacker
	throw_victim = victim
	
	attacker.get_node("GrabSFX").play()
	
	for fighter in [attacker, victim]:
		fighter.throw_locked = true
		fighter.actionable = false

		fighter.get_node("HitboxSpawner").reset()
		fighter.active_hitboxes = false
		fighter.active_animation = true

	attacker.current_action = "THROW"
	victim.current_action = "THROWN"

	var victim_start: Marker3D = attacker.get_node("ThrowVictimStart")
	victim.global_transform = victim_start.global_transform

	var attacker_animation: AnimationPlayer = attacker.get_node(
		"gorilla/AnimationPlayer"
	)
	var victim_animation: AnimationPlayer = victim.get_node(
		"gorilla/AnimationPlayer"
	)
	attacker_animation.play("THROW")
	victim_animation.clear_queue()
	victim_animation.play("THROWN")
#	victim_animation.queue("THROWN_RECOVER")
	
	# play sound when player hits ground

	get_tree().create_timer(THROW_SLAM_DELAY).timeout.connect(
		func():
			$SlamSFX.play(0.2)
			throw_victim.life = 0
	)

func update_throw() -> void:
	if not throw_in_progress:
		return

	if throw_attacker.active_animation:
		return
	if throw_victim.active_animation:
		return

	finish_throw()
	
func finish_throw() -> void:
#	var landing: Marker3D = throw_attacker.get_node("ThrowVictimEnd")
#	throw_victim.global_transform = landing.global_transform
#	for fighter in [throw_attacker, throw_victim]:
#		var animation: AnimationPlayer = fighter.get_node(
#			"gorilla/AnimationPlayer"
#		)

#		animation.play("IDLE")
#		animation.advance(0.0)

#		fighter.current_action = "IDLE"
#		fighter.active_hitboxes = false
#		fighter.active_animation = false

#		if fighter is HumanFighter:
#			fighter.stick_buffer.fill(Vector2.ZERO)
#			fighter.input_buffer.fill("")
#			fighter.forward_vector_at_action_start = Vector3.ZERO
#			fighter.left_vector_at_action_start = Vector3.ZERO

#		fighter.throw_locked = false
#		fighter.actionable = true

	throw_in_progress = false
	throw_attacker = null
	throw_victim = null
	
func get_opponent(fighter: Fighter) -> Fighter:
	return f2 if fighter == f1 else f1
