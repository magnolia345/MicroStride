extends Node3D

func _ready() -> void:
	pass # Replace with function body.


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if body.has_method("speed"):
			body.speed()
			queue_free()
		else:
			get_tree().reload_current_scene()
