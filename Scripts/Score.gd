extends Label

var time_elapsed: float = 0.0
var player: Node = null

func _ready() -> void:
	# Finds the player anywhere in the scene tree safely
	player = get_tree().get_first_node_in_group("player")

func _process(delta: float) -> void:
	# Retry finding the player if it spawned after this Label
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return

	if player.get("start_clock") == 1:
		time_elapsed += delta
	
	var total_seconds: int = int(time_elapsed)
	@warning_ignore("integer_division")
	var hours: int = total_seconds / 3600
	@warning_ignore("integer_division")
	var minutes: int = (total_seconds % 3600) / 60
	var seconds: int = total_seconds % 60
	var milliseconds: int = int(fmod(time_elapsed, 1.0) * 1000)

	text = "%02d:%02d:%02d.%03d" % [hours, minutes, seconds, milliseconds]
