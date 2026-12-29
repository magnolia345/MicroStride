class_name Player
extends CharacterBody3D

const JUMP_VELOCITY = 4.0
const SENSITIVITY = 0.003
const BOB_FREQ: float = 3.0
const BOB_AMP: float = 0.08

@export var loss: int = 0
@export var push_force: float = 40.0
@export var tools: Node3D
@export var gravity: float = 9.8
@export var fall_multiplier: float = 1.5
@export var start_clock: int = 0
@export var door: CSGBox3D
@export var pickup: Node3D
@export var box_drop_height: float = -0.269
@export var default_drop_height: float = 0.3
@export var box_floor_offset: float = 0.03 # Small clearance above the slope surface

var SPEED: float = 3.0
var crouch: int = 0
var t_bob: float = 0.0
var resistance: float = 1.0
var cam_height: float = 1.5
var current_bob: Vector3 = Vector3.ZERO
var is_third_person: bool = true
var third_person_distance: float = 1.2
var turn_timer: float = 0.0
var held_object: Node = null
var sync_position: Vector3 = Vector3.ZERO
var sync_rotation: float = 0.0
var spawn_point: Vector3
var clock: float = 0.0
var is_resetting: bool = false
var held: bool = false
var saved_layers: Dictionary = {}
var saved_masks: Dictionary = {}
var choco: float = 0.0

@onready var progress_bar: ProgressBar = $Node3D2/CanvasLayer/ProgressBar
@onready var label: Label = $Node3D2/CanvasLayer/Label
@onready var head: Node3D = $Head
@onready var spring_arm: SpringArm3D = $Head/SpringArm3D
@onready var camera: Camera3D = $Head/SpringArm3D/Camera3D
@onready var mesh: Node3D = $Node3D/Sketchfab_Scene
@onready var model_pivot: Node3D = $Node3D
@onready var animation: AnimationPlayer = $Node3D/Sketchfab_Scene/AnimationPlayer
@onready var raycast: RayCast3D = $Head/SpringArm3D/Camera3D/RayCast3D

func speed() -> void:
	choco += 1
	if progress_bar:
		progress_bar.max_value = ceili(choco)

func _ready() -> void:
	print("Player script loaded successfully!")
	spawn_point = position
	spring_arm.add_excluded_object(get_rid())
	spring_arm.margin = 0.3
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	update_camera_mode()
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		fix_hamster_material(self)

func on_scroll_up(factor: float) -> void:
	var scroll_amount: float = factor if factor > 0.0 else 1.0
	third_person_distance = clamp(third_person_distance + scroll_amount / 5.0, 0.5, 1.9)
	if is_third_person:
		spring_arm.spring_length = third_person_distance


func on_scroll_down(factor: float) -> void:
	var scroll_amount: float = factor if factor > 0.0 else 1.0
	third_person_distance = clamp(third_person_distance - scroll_amount / 5.0, 0.5, 1.9)
	if is_third_person:
		spring_arm.spring_length = third_person_distance


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.keycode == KEY_R:
			print("R key detected! Calling reset...")
			reset(1)
		elif event.keycode == KEY_V:
			is_third_person = not is_third_person
			update_camera_mode()
		elif event.keycode == KEY_E:
			if held_object != null:
				drop_item()
			else:
				try_pickup_item()


func try_pickup_item() -> void:
	var hit: Object = raycast.get_collider()
	if not (hit is Node):
		return

	var is_tool: bool = tools != null and tools.is_ancestor_of(hit)
	var is_target_pickup: bool = pickup != null and (hit == pickup or pickup.is_ancestor_of(hit))
	var is_pushable: bool = check_is_box(hit)

	# Only allow picking up valid tools, the specific pickup target, or pushable boxes
	if not (is_tool or is_target_pickup or is_pushable):
		held = false
		return

	held = is_tool
	var target_item: Node = pickup if is_target_pickup else hit

	saved_layers.clear()
	saved_masks.clear()
	disable_collisions(target_item)

	if target_item is Node3D:
		target_item.hide()

	held_object = target_item

	if is_target_pickup and door:
		if door.operation == CSGShape3D.OPERATION_SUBTRACTION:
			door.hide()
			door.operation = CSGShape3D.OPERATION_UNION
			disable_collisions(door)
		else:
			door.hide()
			disable_collisions(door)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			on_scroll_up(event.factor)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			on_scroll_down(event.factor)

	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		spring_arm.rotate_x(-event.relative.y * SENSITIVITY)
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(-40), deg_to_rad(20))


func update_camera_mode() -> void:
	if is_third_person:
		spring_arm.spring_length = third_person_distance
		mesh.show()
	else:
		spring_arm.spring_length = 0.0
		mesh.hide()


func _physics_process(delta: float) -> void:
	if progress_bar:
		progress_bar.value = choco

	if Input.is_key_pressed(KEY_SHIFT) and choco > 0.0:
		SPEED = 8.0
		if velocity.length() > 0.01:
			choco = clamp(choco - 0.1 * delta, 0.0, 100000000000.0)
	else:
		SPEED = 3.0

	if abs(velocity.x) > 0.1 or abs(velocity.z) > 0.1 or velocity.y > 0.1:
		start_clock = 1

	if position.y < -24.0:
		reset(0)

	# Apply gravity (uses exported gravity & fall_multiplier when falling)
	if not is_on_floor():
		var current_gravity: float = gravity * fall_multiplier if velocity.y < 0.0 else gravity
		velocity.y -= current_gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and crouch == 0:
		velocity.y = JUMP_VELOCITY

	crouching(delta)

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED * resistance
		velocity.z = direction.z * SPEED * resistance
		var target_angle := atan2(-direction.x, -direction.z)
		model_pivot.rotation.y = lerp_angle(model_pivot.rotation.y, target_angle, delta * 12.0)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

	for i in range(get_slide_collision_count()):
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody3D and collider.is_in_group("pushable"):
			var push_dir := -collision.get_normal()
			push_dir.y = 0.0
			collider.apply_central_force(push_dir.normalized() * push_force)

	if turn_timer > 0.0:
		turn_timer -= delta

	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.1 or turn_timer > 0.0:
		if animation.current_animation != "HamsterALL_Run" or not animation.is_playing():
			animation.play("HamsterALL_Run", 0.15)
	else:
		if animation.has_animation("HamsterALL_Idle"):
			if animation.current_animation != "HamsterALL_Idle":
				animation.play("HamsterALL_Idle", 0.2)
		elif animation.has_animation("HamsterALL_TPOSE"):
			if animation.current_animation != "HamsterALL_TPOSE":
				animation.play("HamsterALL_TPOSE", 0.2)
		elif animation.has_animation("RESET"):
			if animation.current_animation != "RESET":
				animation.play("RESET", 0.2)
		else:
			animation.pause()

	var bob := Vector3.ZERO
	if is_on_floor() and horizontal_speed > 0.1 and crouch == 0 and not is_third_person:
		t_bob += delta * horizontal_speed
		bob.y = sin(t_bob * BOB_FREQ) * BOB_AMP
		bob.x = cos(t_bob * BOB_FREQ / 2.0) * BOB_AMP
	else:
		t_bob = 0.0

	current_bob = current_bob.lerp(bob, delta * 10.0)
	head.position = Vector3(0, cam_height, 0) + current_bob


func crouching(delta: float) -> void:
	var target_height: float = 1.5
	if Input.is_key_pressed(KEY_C) and is_on_floor():
		crouch = 1
		resistance = 0.5
		target_height = 0.8
	else:
		crouch = 0
		resistance = 1.0
	cam_height = lerp(cam_height, target_height, delta * 10.0)


func reset(check: int) -> void:
	if is_resetting:
		return
	is_resetting = true

	if held_object != null:
		drop_item()

	set_deferred("position", spawn_point)
	velocity = Vector3.ZERO

	var boxes := get_tree().get_nodes_in_group("pushable")
	for box in boxes:
		if box.has_method("reset_box"):
			box.reset_box()

	if check == 0:
		loss += 1

	await get_tree().physics_frame
	is_resetting = false


func checkpoint() -> void:
	spawn_point = position
func drop_item() -> void:
	if held_object == null:
		return

	var forward_dir := (-model_pivot.global_transform.basis.z if is_third_person else -head.global_transform.basis.z).normalized()

	if held_object is Node3D:
		var is_box: bool = check_is_box(held_object)
		var drop_height: float = box_drop_height if is_box else default_drop_height
		var max_drop_distance: float = 1.2
		var safe_distance: float = max_drop_distance

		# 1. Check for steep walls between player and drop spot (ignore walkable slopes)
		var space_state := get_world_3d().direct_space_state
		var ray_start := global_position + Vector3(0, 0.5, 0)
		var ray_end := ray_start + (forward_dir * max_drop_distance)
		var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
		query.exclude = [get_rid()]
		var result := space_state.intersect_ray(query)

		if result and abs(result.normal.y) < 0.5:
			safe_distance = max(0.5, ray_start.distance_to(result.position) - 0.4)

		var target_pos := global_position + (forward_dir * safe_distance) + Vector3(0, drop_height, 0)

		# 2. Sweep the box's exact CollisionShape3D downward to find the exact slope surface
		if is_box:
			var col_shape := find_collision_shape(held_object)
			if col_shape != null and col_shape.shape != null:
				var shape_offset_y: float = col_shape.global_position.y - held_object.global_position.y
				var start_y: float = global_position.y + 2.0
				var fall_dist: float = -4.5

				var shape_query := PhysicsShapeQueryParameters3D.new()
				shape_query.shape = col_shape.shape
				shape_query.transform = Transform3D(col_shape.global_transform.basis, Vector3(target_pos.x, start_y, target_pos.z))
				shape_query.motion = Vector3(0.0, fall_dist, 0.0)
				shape_query.exclude = [get_rid()]

				var cast_result := space_state.cast_motion(shape_query)
				if cast_result.size() == 2 and cast_result[0] < 1.0:
					var hit_shape_y: float = start_y + (fall_dist * cast_result[0]) + box_floor_offset
					target_pos.y = hit_shape_y - shape_offset_y

		held_object.global_position = target_pos
		held_object.show()

		var rb := find_rigid_body(held_object)
		if rb != null:
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
			rb.continuous_cd = true
			rb.can_sleep = false
			# Keep linear X/Z unlocked so the box can still be pushed after dropping
			rb.axis_lock_linear_x = false
			rb.axis_lock_linear_z = false
			rb.axis_lock_angular_x = true
			rb.axis_lock_angular_y = true
			rb.axis_lock_angular_z = true
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, rb.global_transform)
			PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)

	enable_collisions(held_object)

	var rb_unfreeze := find_rigid_body(held_object)
	if rb_unfreeze != null:
		rb_unfreeze.freeze = false
		rb_unfreeze.sleeping = false

	held_object = null
	held = false


func check_is_box(node: Node) -> bool:
	if "box" in node.name.to_lower() or node.is_in_group("pushable"):
		return true
	for child in node.get_children():
		if check_is_box(child):
			return true
	return false


func find_rigid_body(node: Node) -> RigidBody3D:
	if node is RigidBody3D:
		return node
	for child in node.get_children():
		var found := find_rigid_body(child)
		if found != null:
			return found
	return null


func find_collision_shape(node: Node) -> CollisionShape3D:
	if node is CollisionShape3D:
		return node
	for child in node.get_children():
		var found := find_collision_shape(child)
		if found != null:
			return found
	return null


func disable_collisions(node: Node) -> void:
	if node is CSGShape3D:
		node.use_collision = false
		return
	if node is CollisionObject3D:
		saved_layers[node] = node.collision_layer
		saved_masks[node] = node.collision_mask
		node.collision_layer = 0
		node.collision_mask = 0
		return
	for child in node.get_children():
		disable_collisions(child)


func enable_collisions(node: Node) -> void:
	if node is CSGShape3D:
		node.use_collision = true
		return
	if node is CollisionObject3D:
		node.collision_layer = saved_layers.get(node, 1)
		node.collision_mask = saved_masks.get(node, 1)
		return
	for child in node.get_children():
		enable_collisions(child)
func fix_hamster_material(node: Node) -> void:
	if node is MeshInstance3D:
		if node.material_override is BaseMaterial3D:
			var mat = node.material_override.duplicate()
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			node.material_override = mat

		elif node.mesh != null:
			for i in range(node.mesh.get_surface_count()):
				var original = node.get_active_material(i)

				if original is BaseMaterial3D:
					var mat = original.duplicate()
					mat.cull_mode = BaseMaterial3D.CULL_DISABLED
					mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
					node.set_surface_override_material(i, mat)

	for child in node.get_children():
		fix_hamster_material(child)
