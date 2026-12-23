extends RigidBody3D

var spawn_transform: Transform3D

func _ready() -> void:
	spawn_transform = global_transform
	can_sleep = false
	axis_lock_linear_x = true
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	continuous_cd = true

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	state.linear_velocity.x = 0.0
	state.linear_velocity.z = 0.0
	state.angular_velocity = Vector3.ZERO

func reset_box() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = spawn_transform
