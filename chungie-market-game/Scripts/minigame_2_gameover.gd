extends CanvasLayer

signal restart

func _on_restart_pressed() -> void:
	restart.emit()

func _on_button_pressed() -> void:
	ThisSucks.backToTheBasement(get_parent().highscore)
