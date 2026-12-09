extends Node2D

## Code humbly developed by idi0cy without AI. Please let me have my drawing tablet.

#region | initial variable declarations

@onready var devZone = get_node('devZone')
@onready var popUpScene = load("res://Scenes/entry_popup.tscn")
@onready var developer = preload('res://Scenes/developer.tscn')

const possibleDevs = [
	'art',
	'code',
	'sfx',
	'game'
]

var devCount := 0
var artDevCount := 0
var codeDevCount := 0
var sfxDevCount := 0
var gameDevCount := 0

var diseaseLevel = 0
var display_time: float = 5.0
const baseDevSpawnThreshold = 0.9


#endregion

func _ready() -> void:
	devSpawnRhythm()

func devSpawnRhythm():
	var newDevChance = randf() * (1 + (devCount / 10.0)) * (1 - diseaseLevel)
	
	if newDevChance > baseDevSpawnThreshold:
		var newDev = developer.instantiate()
		newDev.get_children()[0].initiate(Vector2(500,500))
		newDev.get_children()[0].devType = possibleDevs[randi_range(0,3)]
		devZone.add_child(newDev)
		
	
	await get_tree().create_timer(1).timeout
	devSpawnRhythm()



func _process(_delta: float) -> void:
	devCount = 0
	artDevCount = 0
	codeDevCount = 0
	sfxDevCount = 0
	gameDevCount = 0
	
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
