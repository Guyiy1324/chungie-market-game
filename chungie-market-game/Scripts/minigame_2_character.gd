extends CharacterBody2D

const GRAVITY: float = 1000.0
const MAX_VEL: float = 600.0
const FLAP_SPEED: float = -500.0

const START_POS := Vector2(100.0, 400.0)

const MAX_UP_ROTATION: float = -25.0
const MAX_DOWN_ROTATION: float = 35.0
const ROTATION_SPEED: float = 3.0

var flying: bool = false
var falling: bool = false


func _ready() -> void:
	reset()


func reset() -> void:
	flying = false
	falling = false

	position = START_POS
	velocity = Vector2.ZERO
	rotation = 0.0


func _physics_process(delta: float) -> void:
	if flying or falling:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL
		velocity.x = 0.0
		if flying:
			var target_rotation: float = clamp(velocity.y * 0.05, deg_to_rad(MAX_UP_ROTATION), deg_to_rad(MAX_DOWN_ROTATION))
			rotation = lerp_angle(
				rotation,
				target_rotation,
				ROTATION_SPEED * delta
			)

			$AnimatedSprite2D.play()
		elif falling:
			rotation = lerp_angle(
				rotation,
				deg_to_rad(MAX_DOWN_ROTATION),
				ROTATION_SPEED * delta
			)
			$AnimatedSprite2D.stop()
		var collision := move_and_collide(
			Vector2(0.0, velocity.y * delta)
		)
		position.x = START_POS.x
		if collision:
			var game_controller := get_parent()
			if game_controller.has_method("end_game"):
				game_controller.end_game()

	else:
		velocity = Vector2.ZERO
		$AnimatedSprite2D.stop()


func flap() -> void:
	if falling:
		return
	velocity.y = FLAP_SPEED
	velocity.x = 0.0
