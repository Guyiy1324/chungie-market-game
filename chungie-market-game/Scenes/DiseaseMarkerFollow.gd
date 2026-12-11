extends ProgressBar

@onready var disease_marker = $"../DiseaseMarker"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	value_changed.connect(_move_marker)
	_update_disease_marker()

func _move_marker():
	pass
#	_update_disease_marker()

func _update_disease_marker():
	var idk := inverse_lerp(min_value, max_value, value)
	var x_thing = (size.x * 0.5) - (disease_marker.size.x * 0.5)
	var y_thing = (size.y * idk) - (disease_marker.size.y * 0.5)
	clampf(idk, 0, 100)

	disease_marker.position = Vector2(x_thing, y_thing)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
