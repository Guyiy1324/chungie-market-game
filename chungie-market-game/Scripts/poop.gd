extends Control 

@onready var label = get_node('ColorRect/Label')
@onready var box = get_node("ColorRect")

var dev_type: String = ""
var show_time: float = 5.0
var final_text

var thisDevType

var terminated = false

var green = false
var red = false

signal decided(accepted, type, location)

const possibleDevs = [
	'art',
	'code',
	'sfx',
	'game'
]

var template_text: String = "a PLACEHOLDER has shown up go hire them"

func initiate(type, location):
	global_position = location
	thisDevType = str(type)
	label.text = "A " + type + " devloper is queued"
	if str(type) == 'art':
		label.text = "An art developer is queued"

func _process(_delta):
	if red:
		modulate = modulate.lerp(Color(1.0, 0.0, 0.0, 0.49), 0.1)
	elif green:
		modulate = modulate.lerp(Color(0.0, 1.0, 0.0, 0.49), 0.1)
	
	if red || green:
		position = position.lerp(Vector2(-512, position.y), 0.02)

func _ready() -> void:
	#process_mode = Node.PROCESS_MODE_ALWAYS
	#$ColorRect/Label.text = template_text.replace("PLACEHOLDER", dev_type)
	#$Timer.one_shot = true
	#$Timer.start(show_time)
	
	#var final_text := template_text.replace("PLACEHOLDER", dev_type)
	#var popup_timer := Timer.new()
	#popup_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	#popup_timer.one_shot = true
	#popup_timer.wait_time = show_time
	#popup_timer.timeout.connect(_close_popup)
	#add_child(popup_timer)
	#popup_timer.start()

	#if has_node("Label"):
	#	$Label.text = final_text
	pass

func terminate(accepted):
	if !terminated:
		terminated = true
		if accepted:
			green = true
		else:
			red = true
		decided.emit(accepted, thisDevType, global_position.y)
		
		await get_tree().create_timer(2).timeout
		queue_free()

func _close_popup() -> void:
	#get_tree().paused = false
	#queue_free()
	pass


func _on_accept_pressed() -> void:
	terminate(true)

func _on_deny_pressed() -> void:
	terminate(false)
