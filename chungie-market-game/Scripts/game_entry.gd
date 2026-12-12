extends Control

signal gotPressed(stats)

var theStats = []

func initiate(myStats, index):
	theStats = myStats
	
	$artLevel.text = "Art: " + str(theStats[0])
	$codeLevel.text = "Code: " + str(theStats[1])
	$designLevel.text = "Design: " + str(theStats[2])
	$musicLevel.text = "SFX: " + str(theStats[3])
	$gameType.text = "Game: " + str(theStats[-1])
	$average.text = "Avg Score: " + str(theStats[-2])
	$Label.text = "#" + str(index)

func _on_button_pressed() -> void:
	gotPressed.emit(theStats)
