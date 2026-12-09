extends Node2D

## Code humbly developed by idi0cy without AI. Please let me have my drawing tablet. I beg.

#region | initial variable declarations

@onready var devZone = get_node('devZone')
@onready var popUpScene = load("res://Scenes/entry_popup.tscn")
@onready var diseaseProgress = get_node('HUD/diseaseProgress')
@onready var devsQueuedLabel = get_node('HUD/devsQueued')

@onready var developer = preload('res://Scenes/developer.tscn')

const possibleDevs = [
	'art',
	'code',
	'sfx',
	'game'
]

var queuedDevs := 5

var devCount := 0
var artDevCount := 0
var codeDevCount := 0
var sfxDevCount := 0
var gameDevCount := 0

var diseaseLevel = 0
var display_time: float = 5.0
const baseDevSpawnThreshold = 0.9

var motivationLevel = 0

const baseDevSpawnThreshold = 0.98
const baseDiseaseIncrementThreshold = 0.95


#endregion

func _ready() -> void:
	devSpawnRhythm()
	diseaseRhythm()

func devSpawnRhythm():
	var newDevChance = randf() * (1 - (diseaseLevel * 0.01))
	newDevChance *= (0.0008 * pow((devCount + queuedDevs), 2)) + 1
	
	print(newDevChance)
	
	if newDevChance > baseDevSpawnThreshold:
		queuedDevs += 1
	
	await get_tree().create_timer(1).timeout
	devSpawnRhythm()

func diseaseRhythm():
	var diseaseChance = randf()
	
	if diseaseChance > baseDiseaseIncrementThreshold:
		diseaseLevel += 1
	
	await get_tree().create_timer(1).timeout
	diseaseRhythm()


func _process(_delta: float) -> void:
	devsQueuedLabel.text = "Devs Applying: " + str(queuedDevs)
	
	devCount = 0
	artDevCount = 0
	codeDevCount = 0
	sfxDevCount = 0
	gameDevCount = 0
	
	if queuedDevs > 15:
		queuedDevs -= 1
		var newDev = developer.instantiate()
		newDev.get_children()[0].initiate(Vector2(500,500))
		newDev.get_children()[0].devType = possibleDevs[randi_range(0,3)]
		devZone.add_child(newDev)
	
	for dev in devZone.get_children():
		var type = dev.get_children()[0].devType
		if type == 'art':
			artDevCount += 1
		elif type == 'code':
			codeDevCount += 1
		elif type == 'sfx':
			sfxDevCount += 1
		elif type == 'game':
			gameDevCount += 1
		
		devCount += 1
	
	handleDisgust()

func handleDisgust():
	diseaseProgress.value = diseaseLevel
