extends Node2D

@onready var player = $"."
@onready var AnimatedSprite = $AnimatedSprite2D

const FOLLOW_SPEED = 8

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event) -> void:
	if event.is_action_pressed("ui_click"):
		AnimatedSprite.play("Clicking")
	else:
		AnimatedSprite.play("Idle")
	if event.is_action_pressed("ui_scroll"):
#		create_tween().tween_property()
		pass

func _physics_process(delta):
	var MouseWhere = get_global_mouse_position()
	var MovementFollow: Tween = create_tween()
	MovementFollow.tween_property(player, "position", MouseWhere, 0.1)
	#$NoClick.position = player.position.lerp(get_global_mouse_position(), delta)

	$Area2D.position = get_global_mouse_position()
	var mouse_pos = get_local_mouse_position()
	player.position = player.position.lerp(mouse_pos, delta * FOLLOW_SPEED)
