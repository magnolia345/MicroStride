extends CharacterBody3D

@export var speed := 4.0
@export var wander_speed := 1.5
@export var turn_speed := 6.0
@export var reset_distance := 1.2     # how close the cat gets before resetting you
@export var min_fall_height := 0.5    # how far you must fall to alert it
@export var height_tolerance := 0.3   # how far above the cat still counts as ground level
@export var look_ahead := 2.0
@export var body_radius := 0.5

var chasing := false
var player_in_air := false
var highest_y := 0.0
var wander_direction := Vector3.ZERO
var wander_time := 0.0
var avoid_side := 1.0
var caught := false

@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var animation: AnimationPlayer = $Sketchfab_Scene/AnimationPlayer

func _ready():
	# Stop the player and cat from pushing each other
	add_collision_exception_with(player)
	player.add_collision_exception_with(self)

func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	check_for_fall()

	# Stop chasing if you're standing somewhere above ground level
	if player.is_on_floor() and player.global_position.y - global_position.y > height_tolerance:
		chasing = false

	check_catch()

	if chasing:
		chase()
		animation.speed_scale = 1.5
	else:
		wander(delta)
		animation.speed_scale = 1.0

	turn(delta)
	animation.play("GltfAnimation 0")
	move_and_slide()

func check_catch():
	var offset = player.global_position - global_position
	var near = Vector2(offset.x, offset.z).length() <= reset_distance and abs(offset.y) < 1.5

	if near and not caught:
		chasing = false
		player_in_air = false
		player.reset(0)

	caught = near  # stops it calling reset every frame

func check_for_fall():
	if not player.is_on_floor():
		if not player_in_air:
			player_in_air = true
			highest_y = player.global_position.y
		highest_y = max(highest_y, player.global_position.y)
	elif player_in_air:
		player_in_air = false
		if highest_y - player.global_position.y >= min_fall_height:
			chasing = true

func chase():
	var to_player = player.global_position - global_position
	to_player.y = 0

	if to_player.length() <= 0.1:
		move_towards(Vector3.ZERO, 0)
		return

	var forward = to_player.normalized()
	var distance = min(look_ahead, to_player.length())

	# Try straight ahead first, then wider and wider angles
	for angle in [0, 30, 60, 90, 120, 150]:
		for side in [avoid_side, -avoid_side]:
			var direction = forward.rotated(Vector3.UP, deg_to_rad(angle * side))
			if is_clear(direction, distance):
				if angle != 0:
					avoid_side = side
				move_towards(direction, speed)
				return

	# Every direction looks blocked, so head straight for the player
	move_towards(forward, speed)

func is_clear(direction: Vector3, distance: float) -> bool:
	var space = get_world_3d().direct_space_state
	var right = direction.cross(Vector3.UP) * body_radius

	for offset in [-right, Vector3.ZERO, right]:
		var from = global_position + Vector3.UP * 0.5 + offset
		var query = PhysicsRayQueryParameters3D.create(from, from + direction * distance)
		query.exclude = [get_rid(), player.get_rid()]
		if not space.intersect_ray(query).is_empty():
			return false
	return true

func wander(delta):
	wander_time -= delta
	if wander_time <= 0 or is_on_wall():
		wander_time = randf_range(1.5, 4.0)
		wander_direction = Vector3.FORWARD.rotated(Vector3.UP, randf_range(0, TAU))
	move_towards(wander_direction, wander_speed)

func move_towards(direction: Vector3, move_speed: float):
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

func turn(delta):
	var flat = Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		var target_angle = atan2(flat.x, flat.y)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
