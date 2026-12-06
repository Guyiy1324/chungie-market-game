extends Node2D

const FOLLOW_SPEED = 5.5
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float):
	$Area2D.position = get_global_mouse_position()
	var mouse_pos = get_local_mouse_position()
	$".".position = $".".position.lerp(mouse_pos, delta * FOLLOW_SPEED)

func _physics_process(delta):
	pass
