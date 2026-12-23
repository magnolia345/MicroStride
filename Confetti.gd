extends CanvasLayer

var left_confetti: CPUParticles2D
var right_confetti: CPUParticles2D

func _ready() -> void:
	var screen_size := get_viewport().get_visible_rect().size
	left_confetti = _create_confetti(Vector2(50, screen_size.y), Vector2(0.5, -1.0))
	right_confetti = _create_confetti(Vector2(screen_size.x - 50, screen_size.y), Vector2(-0.5, -1.0))

func trigger_confetti() -> void:
	left_confetti.restart()
	right_confetti.restart()
	left_confetti.emitting = true
	right_confetti.emitting = true

# (Removed _unhandled_input so jumping doesn't fire confetti)

func _create_confetti(pos: Vector2, dir: Vector2) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	add_child(particles)
	
	particles.position = pos
	particles.emitting = false
	particles.one_shot = true
	particles.amount = 100
	particles.lifetime = 2.5
	particles.explosiveness = 0.9
	
	particles.direction = dir
	particles.spread = 35.0
	particles.gravity = Vector2(0, 500)
	particles.initial_velocity_min = 450.0
	particles.initial_velocity_max = 750.0
	particles.angular_velocity_min = -360.0
	particles.angular_velocity_max = 360.0
	particles.scale_amount_min = 6.0
	particles.scale_amount_max = 12.0
	
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color.RED, Color.YELLOW, Color.GREEN, Color.CYAN, Color.MAGENTA
	])
	particles.color_initial_ramp = gradient
	
	return particles
