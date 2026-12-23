extends Node3D

@onready var confetti_layer: CanvasLayer = $Player/Node3D2/CanvasLayer
var ran = 0
func _on_area_3d_body_entered(body: Node3D) -> void:
	if ran == 1:
		return
	if body.is_in_group("player"):
		confetti_layer.trigger_confetti()
		ran = 1
		
