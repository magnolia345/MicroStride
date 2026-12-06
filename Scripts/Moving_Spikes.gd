extends Node3D

@onready var arm = $CSGBox3D2
@onready var spikes = $CSGCombiner3D

@export var move_distance: float = 0.8
@export var move_duration: float = 0.2
@export var pause_duration: float = 0.8

func _ready() -> void:
	var arm_start_x: float = arm.position.x
	var spikes_start_x: float = spikes.position.x
	
	var tween := create_tween().set_loops()
	
	# 1. Move out (both move together for 0.2s)
	tween.tween_property(arm, "position:x", arm_start_x + move_distance, move_duration)
	tween.parallel().tween_property(spikes, "position:x", spikes_start_x + move_distance, move_duration)
	
	# 2. Pause after first movement (0.8s)
	tween.tween_interval(pause_duration)
	
	# 3. Move back (both move together for 0.2s)
	tween.tween_property(arm, "position:x", arm_start_x, move_duration)
	tween.parallel().tween_property(spikes, "position:x", spikes_start_x, move_duration)
	
	# 4. Pause after second movement (0.8s)
	tween.tween_interval(pause_duration)
