extends Control 

var dev_type: String = ""
var show_time: float = 5.0
var final_text
const possibleDevs = [
	'art',
	'code',
	'sfx',
	'game'
]

var template_text: String = "a PLACEHOLDER has shown up go hire him"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$ColorRect/Label.text = template_text.replace("PLACEHOLDER", dev_type)
	$Timer.one_shot = true
	$Timer.start(show_time)
	
	var final_text := template_text.replace("PLACEHOLDER", dev_type)




	var popup_timer := Timer.new()
	popup_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	popup_timer.one_shot = true
	popup_timer.wait_time = show_time
	popup_timer.timeout.connect(_close_popup)
	add_child(popup_timer)
	popup_timer.start()

	if has_node("Label"):
		$Label.text = final_text

func _close_popup() -> void:
	get_tree().paused = false
	queue_free()
