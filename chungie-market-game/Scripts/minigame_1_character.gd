extends CharacterBody2D

@onready var parent = get_parent()
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var SPEED = 400.0
var gravity = 1980.0
const ACCELERATION = 1500.0
var FRICTION = 2000.0
var JUMP_VELOCITY = -860.0

func _ready() -> void:
	position.x = 1100
	position.y = 900
	if parent.code_tier < 5:
		gravity = 990
		JUMP_VELOCITY = -620
	if parent.code_tier < 3:
		SPEED = 300
	if parent.code_tier < 2:
		FRICTION = 0
	animated_sprite.play("idle")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var direction := Input.get_axis("Left", "Right")
	if direction != 0:
		animated_sprite.play("default")
		velocity.x = move_toward(
			velocity.x,
			(direction * SPEED) - get_parent().speed,
			ACCELERATION * delta
		)
	else:
		animated_sprite.play("idle")
		velocity.x = move_toward(
			velocity.x,
			0 - get_parent().speed,
			FRICTION * delta
		)
	move_and_slide()
	if position.x < 0 or position.y > 1080:
		print("doing this part")
		get_parent().takeHighScore()
		get_tree().reload_current_scene()
	if position.x > 1920:
		position.x = 1920
	if position.y < 0:
		position.y = 0
