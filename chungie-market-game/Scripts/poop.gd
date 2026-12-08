extends Control

var text_show: String = "A NEW DEVELOPER HAS APPEARED!!!"
var show_time: float = 5.0



func _ready() -> void:
	$ColorRect/Label.text = text_show
	$Timer.one_shot = true
	$Timer.start(show_time)
	
	

func _on_timer_timeout() -> void:
	queue_free()
