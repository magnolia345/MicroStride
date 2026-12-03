extends Label

@onready var main_parent = get_parent().get_parent()

func _process(delta: float) -> void:

	text = "%01d" % main_parent.loss
