extends Label

var time_elapsed: float = 0.0
@onready var main_parent = get_parent().get_parent()
func _process(delta: float) -> void:
	if main_parent.start_clock == 1:
		time_elapsed += delta
	
	var total_seconds: int = int(time_elapsed)
	@warning_ignore("integer_division")
	var hours: int = total_seconds / 3600
	@warning_ignore("integer_division")
	var minutes: int = (total_seconds % 3600) / 60
	var seconds: int = total_seconds % 60
	var milliseconds: int = int(fmod(time_elapsed, 1.0) * 1000)
	

	text = "%02d:%02d:%02d.%03d" % [hours, minutes, seconds, milliseconds]
	
