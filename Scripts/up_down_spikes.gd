extends Node3D

@onready var body = $Body

@export var move_distance: float = 4.528 # Speed 4.528 * 1.0s = 4.528 meters
@export var move_duration: float = 1.0   # Matches timer > 1
@export var pause_duration: float = 0.5  # Matches 1.5 - 1.0 = 0.5s pause

func _ready() -> void:
	var start_y: float = body.position.y
	
	var tween := create_tween().set_loops()
	
	# 1. Move up (1.0s)
	tween.tween_property(body, "position:y", start_y + move_distance, move_duration)
	
	# 2. Pause after first movement (0.5s)
	tween.tween_interval(pause_duration)
	
	# 3. Move back down (1.0s)
	tween.tween_property(body, "position:y", start_y, move_duration)
	
	# 4. Pause after second movement (0.5s)
	tween.tween_interval(pause_duration)
