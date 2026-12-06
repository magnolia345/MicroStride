extends RigidBody3D

var start_transform: Transform3D
var should_reset: bool = false

func _ready() -> void:
	can_sleep = false
	await get_tree().physics_frame
	start_transform = global_transform

func reset_box() -> void:
	should_reset = true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if should_reset:
		state.transform = start_transform
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
		should_reset = false
