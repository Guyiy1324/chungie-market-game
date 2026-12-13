extends CharacterBody2D

#enum {
#	IDLE,
#	WANDER
#}

#@onready var start_position = global_position
#@onready var target_position = global_position
#
#const ACCELERATION = 10
#const MAX_SPEED = 50
#const TOLERANCE = 4.0
#
#var speed = 300.0
#var target = position
#var state = IDLE

#func _input(event):
#	# Use is_action_pressed to only accept single taps as input instead of mouse drags.
#	if event.is_action_pressed("ui_click") and IDLE:
#		target = get_global_mouse_position()
#
#func update_target_position():
#	var target_vector = Vector2(randf_range(-64, 64), randf_range(-64, 64))
#	print(target_vector)
#	target_position = start_position + target_vector
#
#func is_at_target_position(): 
#	# Stop moving when at target +/- tolerance
#	return (target_position - global_position).length() < TOLERANCE
#
#func _physics_process(delta):
#	match state:
#		IDLE:
#			_on_timer_timeout()
#			update_target_position()
#	
#		WANDER:
#			$Sprite2D.position = $"..".position.lerp(get_global_mouse_position(), delta)
#
#			#$Area2D.position = get_global_mouse_position()
#			$"..".position = $"..".position.lerp(target_position, delta * ACCELERATION)
#			#accelerate_to_point(target_position, ACCELERATION * delta)
#			
#			if is_at_target_position():
#				state = IDLE
#
##	velocity = move_and_slide()
#
#func accelerate_to_point(point, acceleration_scalar):
#	var direction = (point - global_position).normalized()
#	var acceleration_vector = direction * acceleration_scalar
#	accelerate(acceleration_vector)
#
#func accelerate(acceleration_vector):
#	velocity += acceleration_vector
#	velocity = velocity.limit_length(MAX_SPEED)
#	
#	velocity = position.direction_to(target) * speed
#	# look_at(target)
#	if position.distance_to(target) > 10:
#		move_and_slide()
#
#
#func _on_timer_timeout() -> void:
#	print("timer done type shyt")
#	emit_signal("Hi")
#	state = WANDER

#region | Experimental code for idle movement (Code written by idi0cy) [no ai used :p]

var targetPosition = Vector2(0,0)
var moving = false
var dragging = false
var initiated = false
var isDead = false

var devType = "null"

func initiate(dev:int, type):
	var location = Vector2(0,0)
	if dev == 0:
		location = Vector2(randi_range(800,900), 220)
	else:
		location = Vector2(randi_range(100,1800), randi_range(250,650))
	global_position = location
	targetPosition = location
	initiated = true
	devType = type
	
	if devType == "art":
		$Sprite2D.texture = load('res://Assets/dev_art_sprite.png')
	elif devType == "code":
		$Sprite2D.texture = load('res://Assets/dev_code_sprite.png')
	elif devType == "game":
		$Sprite2D.texture = load('res://Assets/dev_game_sprite.png')
	elif devType == "sfx":
		$Sprite2D.texture = load('res://Assets/dev_music_sprite.png')
	
	startIdling()

func _process(_delta):
	if isDead == false:
		if inRange() && !dragging && initiated:
			startIdling()
		
		if moving && !dragging && initiated:
			global_position = global_position.lerp(targetPosition, 0.01)
		
		if dragging:
			global_position = get_global_mouse_position()
	
	#stayInBounds()

func stayInBounds(place):
	var newThing = place
	
	if newThing[0] < 100:
		newThing[0] = 100
	if newThing[0] > 1800:
		newThing[0] = 1800
	if newThing[1] < 270:
		newThing[1] = 270
	if newThing[1] > 650:
		newThing[1]  = 650
	
	return newThing

func inRange():
	if targetPosition.distance_to(global_position) < 15:
		return true
	else:
		return false

func die(type:int):
	isDead = true
	if type == 0: #leaving
		var leaveDoor = create_tween()
		leaveDoor.tween_property(self, "global_position", Vector2(randi_range(800,900), 220), 1.5)
		await leaveDoor.finished
	elif type == 1: #dying
		rotation = deg_to_rad(90)
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 3.0)
	tween.tween_property(self, "scale", Vector2.ZERO, 3.0)
	await tween.finished
	get_parent().get_parent().remove_child(get_parent())
	queue_free()

func startIdling():
	if initiated:
		moving = false
		#var searching = true
		#var candidatePosition
		#
		#while searching:
		#	candidatePosition = Vector2(randi_range(-250, 250), randi_range(-250, 250))
		#	get_node('../RayCast2D').target_position = Vector2(randi_range(-250, 250), randi_range(-250, 250))
		#	#get_node('../RayCast2D').force_raycast_update()
		#	print(get_node('../RayCast2D').get_collider())
		#	if get_node('../RayCast2D').get_collider() == null:
		#		searching = false
		#		targetPosition = global_position + candidatePosition
		
		targetPosition = global_position + Vector2(randi_range(-250, 250), randi_range(-250, 250))
		targetPosition = stayInBounds(targetPosition)
		await get_tree().create_timer(5 * randf()).timeout
		moving = true

#endregion
