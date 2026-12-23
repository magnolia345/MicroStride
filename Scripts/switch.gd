extends Node3D

@export var door: Node3D
@export var raycast: RayCast3D
@onready var lever: Node3D = $Node3D/Lever
var open = 0
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.keycode == KEY_E:
			open = 1
	else:
		open = 0
			


func _process(delta: float) -> void:
	if raycast.is_colliding() and is_ancestor_of(raycast.get_collider()) and open == 1:
		lever.global_rotation_degrees.x = 130.7
		door.open()
		set_process(false)
