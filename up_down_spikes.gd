extends Node3D
@onready var body = $Body
var timer = 0
var dir = 1
var timeout = 0
var store_dir
var ran = false
var ran2 = false

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	body.position.y +=  4.528*delta * dir
	timer += delta
	if timer > 1:

		if not ran:
			store_dir = dir
		if timer > 1.5:
			dir = -1 * store_dir
			ran = false
			timer = 0 
		else:
			dir = 0
			ran = true
