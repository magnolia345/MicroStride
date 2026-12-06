extends Node3D # Change to CSGBox3D or AnimatableBody3D if that is your Door's root node

@export var open_offset: Vector3 = Vector3(0, 1.5, 0)
@export var move_duration: float = 0.4

var closed_pos: Vector3
var tween: Tween
var is_closing: bool = false

func _ready() -> void:
	closed_pos = position

func open() -> void:
	is_closing = false
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "position", closed_pos + open_offset, move_duration)

func close() -> void:
	is_closing = true
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "position", closed_pos, move_duration)
	tween.finished.connect(func(): is_closing = false)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if is_closing and body.is_in_group("player"):
		if body.has_method("reset"):
			body.reset(0)
		else:
			get_tree().reload_current_scene()
