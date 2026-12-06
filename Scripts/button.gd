extends Node3D

signal button_pressed
signal button_released

@export var target_door: Node3D # Drag and drop the specific door here in the Inspector!
@export var press_depth: float = 0.05

@onready var red_cap: CSGMesh3D = $CSGMesh3D2

var bodies_on_button: Array[Node3D] = []
var initial_cap_y: float

func _ready() -> void:
	initial_cap_y = red_cap.position.y

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") or body.is_in_group("pushable"):
		if bodies_on_button.is_empty():
			_animate_button(true)
			emit_signal("button_pressed")
			if target_door and target_door.has_method("open"):
				target_door.open()
		if body not in bodies_on_button:
			bodies_on_button.append(body)

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body in bodies_on_button:
		bodies_on_button.erase(body)
		if bodies_on_button.is_empty():
			_animate_button(false)
			emit_signal("button_released")
			if target_door and target_door.has_method("close"):
				target_door.close()

func _animate_button(pressed: bool) -> void:
	var target_y := initial_cap_y + press_depth if pressed else initial_cap_y
	var tween := create_tween()
	tween.tween_property(red_cap, "position:y", target_y, 0.15)
