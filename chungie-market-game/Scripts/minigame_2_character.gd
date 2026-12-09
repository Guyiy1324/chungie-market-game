extends CharacterBody2D

const GRAVITY: float = 1000.0
const MAX_VEL: float = 600.0
const FLAP_SPEED: float = -500.0

const START_POS := Vector2(300.0, 400.0)

const MAX_UP_ROTATION: float = -25.0
const MAX_DOWN_ROTATION: float = 35.0
const ROTATION_SPEED: float = 3.0

var flying: bool = false
var falling: bool = false


func _ready() -> void:
	add_to_group("player")
	reset()


func reset():
	falling = false
	flying = false
	position = START_POS
	velocity = Vector2.ZERO
	rotation = 0.0
	set_rotation(0)

func _physics_process(delta):
	if flying or falling:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL
		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
		elif falling:
			set_rotation(PI/2)
			$AnimatedSprite2D.stop()
		move_and_collide(velocity * delta)
	else:
		$AnimatedSprite2D.stop()
		
func flap():
	velocity.y = FLAP_SPEED
