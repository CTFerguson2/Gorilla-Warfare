class_name HitboxSpawner extends Node3D
signal complete

var time: float
var action_type: String
var hitboxes: Array[HitboxInfo] # sorted by start time
var hitbox_end_queue: Array[BoneAttachment3D] # will be sorted by soonest ending

func _ready() -> void:
	reset()

func reset() -> void:
	self.set_physics_process(false)
	time = 0.0
	# these failsafes are here for when an action is interrupted (e.g. hitstun)
	action_type = ""
	hitboxes.clear()
	while not hitbox_end_queue.is_empty():
		hitbox_end_queue.pop_front().queue_free()

func play(_action_type: String) -> void:
	action_type = _action_type
	hitboxes = get_hitboxes(action_type)
	self.set_physics_process(true)

func _physics_process(delta: float) -> void:
	if action_type == "IDLE":
		print("this code should not execute")
		return
	time += delta
# create new hitboxes on their start frame
	while true:
		if hitboxes.is_empty() or hitboxes[0].start_time > time:
			break
		var hitbox = hitboxes.pop_front()
		var bone_attachment = BoneAttachment3D.new()
		var area = Area3D.new()
		var collision = CollisionShape3D.new()
		var sphere = SphereShape3D.new()
		sphere.radius = hitbox.radius
		collision.shape = sphere
		collision.debug_color = Color.RED
		area.add_child(collision)
		#area.set_meta("end_time", hitbox.end_time)
		area.set_meta("attack_type", action_type)
		area.set_collision_layer(1 if get_parent().fighter_number == 0 else 2)
		bone_attachment.add_child(area)
		bone_attachment.bone_name = hitbox.bone_name
		bone_attachment.set_meta("end_time", hitbox.end_time)
		$"../gorilla/Armature/Skeleton3D".add_child(bone_attachment)
		
		var i: int = 0;
		while i < hitbox_end_queue.size():
			if hitbox.end_time < hitbox_end_queue[i].get_meta("end_time"):
				break
			i+=1
		hitbox_end_queue.insert(i, bone_attachment)
# destroy hitboxes on their end frame
	while true:
		if hitbox_end_queue.is_empty() and hitboxes.is_empty():
			reset()
			complete.emit()
			return
		if hitbox_end_queue.is_empty() or hitbox_end_queue[0].get_meta("end_time") > time:
			break
		var finished_bone_attachment = hitbox_end_queue.pop_front()
		finished_bone_attachment.queue_free()

func get_hitboxes(_action_type: String) -> Array[HitboxInfo]:
	var ret: Array[HitboxInfo] = []
	match _action_type:
		"PUNCH":
			ret = [
				HitboxInfo.new("hand.L", 1.0, 0.5, 0.8)
			]
		"KICK":
			ret = [
				HitboxInfo.new("foot.L", 1.0, 0.35, 0.7)
			]
		"GRAB":
			pass
		"TAUNT":
			pass
	return ret
