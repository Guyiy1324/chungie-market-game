extends Node2D

## Code in this script so far humbly developed by idi0cy without AI. 
## Please let me have my prizes. I beg.
# anything for the drawing tablet eh, I guess bro. 

#region | initial variable declarations

@onready var devZone = get_node('devZone')
@onready var diseaseProgress = get_node('HUD/diseaseProgress')
@onready var popupZone = get_node('HUD/popupZone')
@onready var theDial = get_node('HUD/productivityDial/theDial')

@onready var developer = preload('res://Scenes/developer.tscn')
@onready var queuePopup = preload('res://Scenes/entry_popup.tscn')

const possibleDevs = [
	'art',
	'code',
	'sfx',
	'game'
]

const minigames = [
	'minigame1',
	'minigame2',
	'minigame3'
]

var queuedDevs := 0

var devCount := 0
var artDevCount := 0
var codeDevCount := 0
var sfxDevCount := 0
var gameDevCount := 0
var maxMusic: int = randi_range(1, 7)
var musicRolls: Array[int] = [3, 5, 4, 4, 5, 4, 1]
var diseaseLevel = 0
var display_time: float = 5.0
const maximus: float = 10.0
var productivityLevel = 50
var productivityMultiplier = 1

var moraleLevel = 100

var text1: String = minigames[0].replace("minigame1", "A")
var text2: String = minigames[1].replace("minigame2", "B")
var text3: String = minigames[2].replace("minigame3", "C")
var possible_texts: Array[String] = [text1, text2, text3]
var chosen_text: String = ""
const baseDevSpawnThreshold = 0.98
const baseDiseaseIncrementThreshold = 0.97

var highScore = []

#endregion

func _ready() -> void:
	if ThisSucks.savedBasementStats != []:
		loadWithSave()
		devSpawnRhythm(false)
	else:
		devSpawnRhythm(true)
	diseaseRhythm()
	diseaseConsquenceCheck()
	moraleRhythm(true)
	eventRhythm()
	releaseRhythm()
	$HUD/gameOver.visible = false

func devSpawnRhythm(first):
	var newDevChance = randf() * (1 - (diseaseLevel * 0.01))
	newDevChance *= (0.0003 * pow((devCount + queuedDevs), 2)) + 1
	
	if newDevChance > baseDevSpawnThreshold:
		queuedDevs += 1
		##code for instantiating a popup
		var newPopup = queuePopup.instantiate()
		popupZone.add_child(newPopup)
		newPopup.initiate(possibleDevs[randi_range(0,3)], findPopupPosition())
		newPopup.decided.connect(decisionMade)
	
	if first:
		for i in 5:
			queuedDevs += 1
			var newPopup = queuePopup.instantiate()
			popupZone.add_child(newPopup)
			newPopup.initiate(possibleDevs[randi_range(0,3)], findPopupPosition())
			newPopup.decided.connect(decisionMade)
	
	await get_tree().create_timer(1).timeout
	devSpawnRhythm(false)

var available = [
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true,
	true
]

func findPopupPosition():
	var index = 0
	var count = 0
	for spot in available:
		if spot:
			index = count
			break
		count += 1
	available[index] = false
	
	return Vector2(128, 68 * index)

func decisionMade(accepted, type, location):
	if accepted:
		var newDev = developer.instantiate()
		
		devZone.add_child(newDev)
		newDev.get_children()[0].initiate(0, type)
	else:
		moraleLevel -= 4
	
	var index = floor(location / 68.0)
	available[index] = true
	
	queuedDevs -= 1

func diseaseRhythm():
	var diseaseChance = randf()
	
	if diseaseChance > baseDiseaseIncrementThreshold:
		diseaseLevel += 1
	
	await get_tree().create_timer(1).timeout
	diseaseRhythm()

func diseaseConsquenceCheck():
	if diseaseLevel > 50:
		if devZone.get_child_count() > 0:
			var check = randf()
			if check > diseaseLevel * 0.01:
				var victim = devZone.get_child(randi_range(0, (devZone.get_child_count() - 1)))
				devZone.remove_child(victim)
				#victim.queue_free()
				victim.die(1)
				moraleLevel -= 3
	
	await get_tree().create_timer(0.75).timeout
	diseaseConsquenceCheck()

func moraleRhythm(first):
	if first:
		await get_tree().create_timer(240).timeout
	
	moraleLevel -= 1
	
	await get_tree().create_timer(2).timeout
	moraleRhythm(false)

#region | Event declarations

func maxGreed(): # application surge
	var random = randi_range(5,10)
	showNotif(0)
	for i in random:
		queuedDevs += 1
		var newPopup = queuePopup.instantiate()
		popupZone.add_child(newPopup)
		newPopup.initiate(possibleDevs[randi_range(0,3)], findPopupPosition())
		newPopup.decided.connect(decisionMade)
		
		var random2 = randf() * 0.4
		if random2 < 0.1:
			random2 = 0.1
		await get_tree().create_timer(random2).timeout

func vivaLaRevolution(): # developers riot or just start dying off
	if devCount > 16:
		showNotif(1)
		for dev in devZone.get_children():
			if randf() < 0.1:
				dev.get_child(0).die(0)
				moraleLevel -= 1
			
			await get_tree().create_timer(0.1).timeout
	else:
		maxGreed()

func showNotif(event):
	if event == 0:
		$HUD/randomEventNotif/Label.text = "Application Surge!"
		$HUD/randomEventNotif/desc.text = "Devs are band wagonning onto your team, and will join rapidly!"
	elif event == 1:
		$HUD/randomEventNotif/Label.text = "Developer Riot!"
		$HUD/randomEventNotif/desc.text = "Devs are feeling kinda bored, and will leave rapidly!"
	
	$HUD/randomEventNotif.show()
	await get_tree().create_timer(5).timeout
	$HUD/randomEventNotif.hide()

func compoundFracture(): # dev team overpopulation, also a will wood reference :D
	print("This is happening")
	# literally just like trigger a game over menu or whatever
	ThisSucks.savedBasementStats = []
	var candidate
	var smallest = 0
	
	for item in yourGames:
		if item[-2] > smallest:
			smallest = item[-2]
			candidate = item
	
	$HUD/gameOver/Label3.text = "Your best overall game development score: " + str(candidate[-2])
	$HUD/gameOver.show()

#endregion

func eventRhythm():
	await get_tree().create_timer(32).timeout
	
	var random = randi_range(0,1)
	
	if random == 0:
		maxGreed()
	elif random == 1:
		vivaLaRevolution()
	
	eventRhythm()

func releaseRhythm():
	#await get_tree().create_timer(randi_range(200, 260)).timeout
	#await get_tree().create_timer(60).timeout
	
	pass
	
	#releaseRhythm()

func countDevsAndDisplay():
	$HUD/devCount/devCountLabel.text = "Developers: " + str(devCount)
	$HUD/devCount/devCountLabel2.text = "Art Developers: " + str(artDevCount)
	$HUD/devCount/devCountLabel3.text = "Code Developers: " + str(codeDevCount)
	$HUD/devCount/devCountLabel4.text = "Game Designers: " + str(gameDevCount)
	$HUD/devCount/devCountLabel5.text = "Musicians: " + str(sfxDevCount)

func _process(_delta: float) -> void:
	
	devCount = 0
	artDevCount = 0
	codeDevCount = 0
	sfxDevCount = 0
	gameDevCount = 0
	
	if queuedDevs > 10:
		for popup in popupZone.get_children():
			if popup.terminated == false:
				popup.terminate(true)
				break
	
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
	
	countDevsAndDisplay()
	
	handleDisgust()
	
	productivityLevel = (log(devCount + 1) * 19) - (diseaseLevel / 3.0) * productivityMultiplier * (moraleLevel * 0.01)
	
	if moraleLevel > 100:
		moraleLevel = 100
	if moraleLevel < 0:
		moraleLevel = 0
	$HUD/moraleLevel.value = moraleLevel
	
	if devCount > 300:
		compoundFracture()
	
	turnProductivityDial()
	
	$HUD/untilGameCreation.value = $releaseRhythm.time_left / 60.0 * 100

func handleDisgust():
	diseaseProgress.value = diseaseLevel


# call on video game
func increaseMorale(amount):
	moraleLevel += amount

func turnProductivityDial():
	var target_rotation = (productivityLevel * 0.01) * 180
	theDial.rotation_degrees = theDial.rotation_degrees + (target_rotation - theDial.rotation_degrees) * 0.1

const allMinigames = [
	"flappy bird",
	"platformer"
]

func _on_release_rhythm_timeout() -> void:
	
	var generatedArtLevel = int((productivityLevel * 0.04) * ((10/25.0) * (artDevCount / 10.0)) * (moraleLevel * 0.01) * (6/10.0))
	var generatedCodeLevel = int((productivityLevel * 0.04) * ((10/25.0) * (codeDevCount / 10.0)) * (moraleLevel * 0.01) * (7/10.0))
	var generatedDesignLevel = int((productivityLevel * 0.04) * ((10/25.0) * (gameDevCount / 10.0)) * (moraleLevel * 0.01) * (3/10.0))
	var generatedMusicLevel = int((productivityLevel * 0.04) * ((10/25.0) * (sfxDevCount / 10.0)) * (moraleLevel * 0.01) * (7/10.0))
	
	#region | this stuff
	
	if generatedArtLevel > 10:
		generatedArtLevel = 10
	if generatedCodeLevel > 10:
		generatedCodeLevel = 10
	if generatedDesignLevel > 10:
		generatedDesignLevel = 10
	if generatedMusicLevel > 10:
		generatedMusicLevel = 10
	var savedArtLevel = (generatedArtLevel/maximus)*7
	var savedCodeLevel = (generatedCodeLevel/maximus)*7
	var savedMusicLevel = (generatedMusicLevel/maximus)*7
	var savedDesignLevel = (generatedDesignLevel/maximus)*3
	var probabilityArt = int(savedArtLevel)%1
	savedArtLevel = clampi(savedArtLevel, 1, 7)
	var probabilityCode = int(savedCodeLevel)%1
	savedCodeLevel = clampi(savedCodeLevel, 1, 7)
	var probabilityMusic = int(savedMusicLevel)%1
	savedMusicLevel = clampi(savedMusicLevel, 1, 7)
	var probabilityDesign = int(savedDesignLevel)%1
	savedDesignLevel = clampi(savedDesignLevel, 1, 7)
	var finalArtLevel: int
	if randf() < probabilityArt:
		finalArtLevel = int(ceil(savedArtLevel))
	else: 
		finalArtLevel = int(floor(savedArtLevel))
	var finalCodeLevel: int
	if randf() < probabilityCode:
		finalCodeLevel = int(ceil(savedCodeLevel))
	else:
		finalCodeLevel = int(floor(savedCodeLevel))
	var finalMusicLevel: int
	for i in range(1, maxMusic):
			var rolledMusic: int
			if randf() < probabilityMusic:
				rolledMusic = int(ceil(savedMusicLevel))
			else:
				rolledMusic = int(floor(savedMusicLevel))
			musicRolls.append(rolledMusic)
	var musicCount: int = musicRolls[finalMusicLevel]
	var finalMusicSublevel: int = randi_range(1, musicCount)
	var finalDesignLevel: int
	if randf() < probabilityDesign:
		finalDesignLevel = int(ceil(savedDesignLevel))
	else:
		finalDesignLevel = int(floor(savedDesignLevel))
	chosen_text = possible_texts.pick_random()
	#var storedStuff: Array = [
	#	chosen_text,
	#	finalArtLevel,
	#	finalCodeLevel,
	#	finalMusicLevel,
	#	finalMusicSublevel,
	#	finalDesignLevel
	#]
	var finalArtLevel2: int
	if randf() < probabilityArt:
		finalArtLevel2 = int(ceil(savedArtLevel))
	else: 
		finalArtLevel2 = int(floor(savedArtLevel))
	var finalArtLevel3: int
	if randf() < probabilityArt:
		finalArtLevel3 = int(ceil(savedArtLevel))
	else: 
		finalArtLevel3 = int(floor(savedArtLevel))
	#print(storedStuff)
	
	var keycard: String = chosen_text + str(finalArtLevel) + str(finalArtLevel2) + str(finalArtLevel3) + str(finalCodeLevel) + str(finalDesignLevel) + str(finalMusicSublevel)
	if chosen_text == "A":
		keycard = chosen_text + str(finalArtLevel) + str(finalArtLevel2) + str(finalCodeLevel) + str(finalDesignLevel) + str(finalMusicSublevel)
	
	ThisSucks.listOfGames.append(keycard)
	#print(keycard)
	
	#endregion
	
	if generatedArtLevel <= 0:
		generatedArtLevel = 1
	if generatedCodeLevel <= 0:
		generatedCodeLevel = 1
	if generatedDesignLevel <= 0:
		generatedDesignLevel = 1
	if generatedMusicLevel <= 0:
		generatedMusicLevel = 1
	
	if generatedArtLevel > 6:
		generatedArtLevel = 6
	if generatedCodeLevel > 7:
		generatedCodeLevel = 7
	if generatedDesignLevel > 3:
		generatedDesignLevel = 3
	if generatedMusicLevel > 7:
		generatedMusicLevel = 7
	
	var average = (generatedArtLevel + generatedCodeLevel + generatedDesignLevel + generatedMusicLevel) / 4.0
	var gameType = allMinigames[randi_range(0,1)]
	
	highScore = [
		generatedArtLevel,
		generatedCodeLevel,
		generatedDesignLevel,
		generatedMusicLevel,
		finalMusicSublevel,
		average,
		gameType
	]
	
	yourGames.append(highScore)
	
	for game in $HUD/gamesMenu/ScrollContainer/listContainer.get_children():
		$HUD/gamesMenu/ScrollContainer/listContainer.remove_child(game)
		game.queue_free()
	
	var count = 0
	for game in yourGames:
		count += 1
		var newGameEntry = game_entry.instantiate()
		$HUD/gamesMenu/ScrollContainer/listContainer.add_child(newGameEntry)
		newGameEntry.initiate(game, count)
		newGameEntry.gotPressed.connect(loadMinigame)
	
	$releaseRhythm.start(60)

var yourGames = []

var game_entry = preload('res://Scenes/game_entry.tscn')

@onready var gameMenu = get_node('HUD/gamesMenu')

func _on_my_games_access_pressed() -> void:
	if gameMenu.visible == true:
		gameMenu.hide()
	else:
		gameMenu.show()
	
	for game in $HUD/gamesMenu/ScrollContainer/listContainer.get_children():
		$HUD/gamesMenu/ScrollContainer/listContainer.remove_child(game)
		game.queue_free()
	var count = 0
	for game in yourGames:
		count += 1
		var newGameEntry = game_entry.instantiate()
		$HUD/gamesMenu/ScrollContainer/listContainer.add_child(newGameEntry)
		newGameEntry.initiate(game, count)
		newGameEntry.gotPressed.connect(loadMinigame, count)

var minigame1 = load('res://Scenes/minigame_1.tscn')
var minigame2 = load('res://Scenes/minigame_2.tscn')

func loadMinigame(gameStats):
	var basementStats = [
		productivityLevel,
		productivityMultiplier,
		diseaseLevel,
		moraleLevel,
		artDevCount,
		codeDevCount,
		sfxDevCount,
		gameDevCount,
		queuedDevs,
		$releaseRhythm.time_left,
		"placeholder1",
		yourGames
	]
	
	if gameStats[-1] == "platformer":
		ThisSucks.doMinigame(gameStats, basementStats)
	elif gameStats[-1] == "flappy bird":
		ThisSucks.doMinigame(gameStats, basementStats)

func loadWithSave():
	productivityLevel = ThisSucks.savedBasementStats[0]
	productivityMultiplier = ThisSucks.savedBasementStats[1]
	diseaseLevel = ThisSucks.savedBasementStats[2]
	moraleLevel = ThisSucks.savedBasementStats[3]
	yourGames = ThisSucks.savedBasementStats[-1]
	
	for i in ThisSucks.savedBasementStats[4]:
		var newDev = developer.instantiate()
		
		devZone.add_child(newDev)
		newDev.get_children()[0].initiate(1, 'art')
	for i in ThisSucks.savedBasementStats[5]:
		var newDev = developer.instantiate()
		
		devZone.add_child(newDev)
		newDev.get_children()[0].initiate(1, 'code')
	for i in ThisSucks.savedBasementStats[6]:
		var newDev = developer.instantiate()
		
		devZone.add_child(newDev)
		newDev.get_children()[0].initiate(1, 'sfx')
	for i in ThisSucks.savedBasementStats[7]:
		var newDev = developer.instantiate()
		
		devZone.add_child(newDev)
		newDev.get_children()[0].initiate(1, 'game')
	
	queuedDevs = ThisSucks.savedBasementStats[8]
	for i in queuedDevs:
		var newPopup = queuePopup.instantiate()
		popupZone.add_child(newPopup)
		newPopup.initiate(possibleDevs[randi_range(0,3)], findPopupPosition())
		newPopup.decided.connect(decisionMade)
	
	
	if ThisSucks.savedBasementStats[-2] is not String:
		moraleLevel += ThisSucks.savedBasementStats[-2]
	
	$releaseRhythm.start(ThisSucks.savedBasementStats[9])

func _on_back_to_main_menu_pressed() -> void:
	ThisSucks.gameOverBackToMenu()

func _on_main_menu_pressed() -> void:
	var basementStats = [
		productivityLevel,
		productivityMultiplier,
		diseaseLevel,
		moraleLevel,
		artDevCount,
		codeDevCount,
		sfxDevCount,
		gameDevCount,
		queuedDevs,
		$releaseRhythm.time_left,
		"placeholder1",
		yourGames
	]
	
	ThisSucks.savedBasementStats = basementStats
	
	ThisSucks.backToMenu()
