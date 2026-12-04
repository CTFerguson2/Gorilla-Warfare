class_name HitboxInfo extends Node
var bone_name: String
var radius: float
var start_time: float
var end_time: float
func _init(_bone_name: String, _radius: float, _start_time: float, _end_time: float):
	bone_name = _bone_name
	radius = _radius
	start_time = _start_time
	end_time = _end_time
