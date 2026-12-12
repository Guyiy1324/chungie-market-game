extends Control

signal gotPressed(stats)

var theStats = []

func initiate(myStats):
	theStats = myStats

func _on_button_pressed() -> void:
	gotPressed.emit(theStats)
