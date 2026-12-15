
extends AudioStreamPlayer
var volume:float = 0
var current_scene: String = "res://Scenes/loading_scene.tscn"
var changing_music: bool = false
var menuNum = 0

func _ready() -> void:

	await get_tree().process_frame
	playMenu(1)
	fade_in(ThisSucks.audio_multiplier + volume, 1.0)


func _process(_delta: float) -> void:
	var scene = get_tree().current_scene
	
	if scene == null or changing_music:
		return

	var scene_path = scene.scene_file_path

	if scene_path == current_scene:
		return

	current_scene = scene_path
	update_music(scene_path)


func update_music(scene_path: String) -> void:
	changing_music = true

	if scene_path == "res://Scenes/basement.tscn":
		volume = 0
		play_music(load("res://Assets/Audio/Basement Main Theme.ogg"))

	elif scene_path in [
		"res://Scenes/loading_scene.tscn",
		"res://Scenes/main_menu.tscn",
		"res://Scenes/settings.tscn",
		"res://Scenes/kindatutorialthing.tscn"
	]:
		if not stream.resource_path in [
			"res://Assets/Audio/Main_Menu_1.mp3",
			"res://Assets/Audio/Main_Menu_2.mp3",
			"res://Assets/Audio/Main_Menu_3.mp3",
			"res://Assets/Audio/Main_Menu_End.mp3"
		]:
			
			volume = 0
			playMenu(1)
	elif scene_path == "res://Scenes/credits.tscn":
		volume = -4
		play_music(load("res://Assets/Audio/Credits.mp3"))
		
	else:
		volume = 0
		var tier = ThisSucks.currentGameStats[3]
		var track = ThisSucks.currentGameStats[4]
		play_music(load("res://Assets/Audio/Tier_%d_%d.mp3" % [tier, track]))

	changing_music = false


func play_music(track: AudioStream) -> void:
	if stream == track and playing:
		return
	await fade_out(1.0)
	stream = track
	fade_in(ThisSucks.audio_multiplier + volume, 1.0)
	play()


func stop_music() -> void:
	stop()


func fade_in(final: float, duration: float = 2.0) -> void:
	volume_db = -40.0
	
	var tween = create_tween()
	tween.tween_property(self, "volume_db", final, duration)


func fade_out(duration: float = 2.0) -> void:
	var tween = create_tween()
	tween.tween_property(self, "volume_db", -40.0, duration)

	await tween.finished
	
func update(new_volume: float) -> void:
	AudioServer.set_bus_volume_db(0, new_volume + volume)
	
func playMenu(type:int): #0 is default, 1 is entry (need fade)
	if type == 1:
		menuNum = 0
		await fade_out(1.0)
	var i = randi_range(0,3)
	while menuNum == i:
		i = randi_range(0,3)
	menuNum = i
	print (menuNum)
	if menuNum == 1:
		stream = load("res://Assets/Audio/Main_Menu_1.mp3")
	elif menuNum == 2:
		stream = load("res://Assets/Audio/Main_Menu_2.mp3")
	elif menuNum == 3:
		stream = load("res://Assets/Audio/Main_Menu_3.mp3")
	else:
		stream = load("res://Assets/Audio/Main_Menu_End.mp3")
	if type == 1:
		fade_in(ThisSucks.audio_multiplier + volume, 1.0)
	play()
#stream.resource_path.get_file()
func _on_track_finished():
	playMenu(0)
