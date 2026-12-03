extends Node3D
@onready var arm = $CSGBox3D2
@onready var spikes = $CSGCombiner3D
var timer = 0
var dir = 1
var timeout = 0
var store_dir
var ran = false
var ran2 = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	spikes.position.x +=  4*delta * dir
	arm.position.x += 4*delta*dir
	timer += delta
	if timer > 0.2:

		if not ran:
			store_dir = dir
		if timer >1:
			dir = -1 * store_dir
			ran = false
			timer = 0 
		else:
			dir = 0
			ran = true
