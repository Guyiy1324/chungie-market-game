extends CharacterBody2D

enum {
	IDLE,
	WANDER
}

@onready var start_position = global_position
@onready var target_position = global_position

const ACCELERATION = 300
const MAX_SPEED = 50
const TOLERANCE = 4.0

var speed = 300.0
var target = position
var state = IDLE

#func _input(event):
	# Use is_action_pressed to only accept single taps as input instead of mouse drags.
	#if event.is_action_pressed("ui_click"):
	#	target = get_global_mouse_position()

func update_target_position():
	var target_vector = Vector2(randf_range(-32, 32), randf_range(-32, 32))
	print(target_vector)
	target_position = start_position + target_vector

func is_at_target_position(): 
	# Stop moving when at target +/- tolerance
	return (target_position - global_position).length() < TOLERANCE

func _physics_process(delta):
	match state:
		IDLE:
			state = WANDER
			# Maybe wait for X seconds with a timer before moving on
			
			update_target_position()
	
		WANDER:
			accelerate_to_point(target_position, ACCELERATION * delta)
			
			if is_at_target_position():
				state = IDLE

#	velocity = move_and_slide()

func accelerate_to_point(point, acceleration_scalar):
	var direction = (point - global_position).normalized()
	var acceleration_vector = direction * acceleration_scalar
	accelerate(acceleration_vector)

func accelerate(acceleration_vector):
	velocity += acceleration_vector
	velocity = velocity.limit_length(MAX_SPEED)
	
	velocity = position.direction_to(target) * speed
	# look_at(target)
	if position.distance_to(target) > 10:
		move_and_slide()


func _on_timer_timeout() -> void:
	state = WANDER
