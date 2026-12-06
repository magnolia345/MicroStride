extends Node3D

@export var spin_speed: float = 90.0 # Degrees per second
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	rotate_y(deg_to_rad(spin_speed) * delta)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if body.has_method("reset"):
			body.reset(0)
		else:
			get_tree().reload_current_scene()
