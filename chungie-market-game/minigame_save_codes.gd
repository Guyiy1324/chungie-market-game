extends Control

const minigames = [
	'minigame1',
	'minigame2',
	'minigame3'
]

var art_stat: float
var code_stat: float
var music_stat: float
var design_stat: float
var max_for_all: float = 100

var text1: String = minigames[0].replace("minigame1", "A")
var text2: String = minigames[1].replace("minigame2", "B")
var text3: String = minigames[2].replace("minigame3", "C")
var possible_texts: Array[String] = [text1, text2, text3]
var chosen_text: String = ""

func _ready() -> void:
	chosen_text = possible_texts.pick_random()
	print(chosen_text)
	
	
