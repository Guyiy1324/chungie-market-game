extends CanvasLayer

signal restart

func _on_restart_pressed() -> void:
	restart.emit()

func _on_button_pressed() -> void:
	Global.backToTheBasement(get_parent().highscore)
