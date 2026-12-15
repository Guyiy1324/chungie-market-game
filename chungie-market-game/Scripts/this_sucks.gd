extends Node

@export var listOfGames = []
var audio_multiplier = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var root = get_tree().root
	currentScene = root.get_child(root.get_child_count() - 1)

func _process(_delta: float) -> void:
	pass

var savedBasementStats = []

## first index is art, second is code, third is design, fourth is music, last is game type

var currentGameStats = [3, 4, 2, 5, 1, 1, "flappy bird"]

var mainMenu = load('res://Scenes/main_menu.tscn')

var basement = load('res://Scenes/basement.tscn')

var platformer = load('res://Scenes/minigame_1.tscn')
var flappyBird = load('res://Scenes/minigame_2.tscn')
var high_score = 0
var currentScene = null

func doMinigame(gameStats, basementStats):
	savedBasementStats = basementStats
	currentGameStats = gameStats
	
	print(gameStats[-1])
	
	if gameStats[-1] == "flappy bird":
		#call_deferred("switchScene", flappyBird)
		get_tree().change_scene_to_packed(flappyBird)
	elif gameStats[-1] == "platformer":
		#call_deferred("switchScene", dinoGame)
		high_score = 0
		get_tree().change_scene_to_packed(platformer)

func switchScene(thing):
	currentScene.free()
	var theOne = thing
	currentScene = theOne.instantiate()
	get_tree().root.add_child(currentScene)
	#get_tree().currentScene = currentScene

func backToTheBasement(score):
	savedBasementStats[-2] = score
	
	#if currentScene == "flappy bird":
	#	get_tree().get_root().remove_child(flappyBird)
	#	flappyBird.queue_free()
	#elif currentScene == "dino game":
	#	get_tree().get_root().remove_child(dinoGame)
	#	dinoGame.queue_free()
	
	#call_deferred("switchScene", basement)
	get_tree().change_scene_to_packed(basement)

func gameOverBackToMenu():
	savedBasementStats = []
	get_tree().change_scene_to_packed(mainMenu)

func backToMenu():
	get_tree().change_scene_to_packed(mainMenu)
