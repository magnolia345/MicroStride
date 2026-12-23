extends Label

var player: Node = null

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return

	var current_loss = player.get("loss")
	if current_loss != null:
		text = "%01d" % current_loss
