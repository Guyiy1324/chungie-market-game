extends Node

@export var listOfGames = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

var savedBasementStats = []

## first index is art, second is code, third is design, fourth is music, last is game type

var currentGameStats = [3, 4, 2, 5, 1, 1, "flappy bird"]

var mainMenu = load('res://Scenes/main_menu.tscn')

var basement = load('res://Scenes/basement.tscn')

var dinoGame = load('res://Scenes/minigame_1.tscn')
var flappyBird = load('res://Scenes/minigame_2.tscn')

func doMinigame(gameStats, basementStats):
	savedBasementStats = basementStats
	
	currentGameStats = gameStats
	
	if gameStats[-1] == "flappy bird":
		get_tree().change_scene_to_packed(flappyBird)
	elif gameStats[-1] == "dino game":
		get_tree().change_scene_to_packed(dinoGame)

func backToTheBasement(score):
	savedBasementStats[-2] = score
	get_tree().change_scene_to_packed(basement)

func gameOverBackToMenu():
	savedBasementStats = []
	get_tree().change_scene_to_packed(mainMenu)
