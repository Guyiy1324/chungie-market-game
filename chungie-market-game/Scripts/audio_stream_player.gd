
extends AudioStreamPlayer
var volume:float = -4.0
var current_scene: String = ""
var changing_music: bool = false

func _ready() -> void:

	await get_tree().process_frame
	play_music(load("res://Assets/Audio/Main_Menu.mp3"))
	fade_in(ThisSucks.audio_multiplier + volume, 1.0)


func _process(delta: float) -> void:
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
		"res://Scenes/credits.tscn",
		"res://Scenes/loading_scene.tscn",
		"res://Scenes/main_menu.tscn",
		"res://Scenes/settings.tscn",
		"res://Scenes/kindatutorialthing.tscn"
	]:
		volume = -4
		play_music(load("res://Assets/Audio/Credits.mp3"))
		
	else:
		volume = 0
		if ThisSucks.currentGameStats[3] == 1:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_1_1.mp3"))
			elif ThisSucks.currentGameStats[4] == 2:
				play_music(load("res://Assets/Audio/Tier_1_2.mp3"))
			elif ThisSucks.currentGameStats[4] == 3:
				play_music(load("res://Assets/Audio/Tier_1_3.mp3"))
			elif ThisSucks.currentGameStats[4] == 4:
				play_music(load("res://Assets/Audio/Tier_1_4.mp3"))
		elif ThisSucks.currentGameStats[3] == 2:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_2_1.mp3"))
			elif ThisSucks.currentGameStats[4] == 2:
				play_music(load("res://Assets/Audio/Tier_2_2.mp3"))
			elif ThisSucks.currentGameStats[4] == 3:
				play_music(load("res://Assets/Audio/Tier_2_3.mp3"))
			elif ThisSucks.currentGameStats[4] == 4:
				play_music(load("res://Assets/Audio/Tier_2_4.mp3"))
		elif ThisSucks.currentGameStats[3] == 3:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_3_1.mp3"))
			elif ThisSucks.currentGameStats[4] == 2:
				play_music(load("res://Assets/Audio/Tier_3_2.mp3"))
		elif ThisSucks.currentGameStats[3] == 4:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_4_1.mp3"))
			elif ThisSucks.currentGameStats[4] == 2:
				play_music(load("res://Assets/Audio/Tier_4_2.mp3"))
			elif ThisSucks.currentGameStats[4] == 3:
				play_music(load("res://Assets/Audio/Tier_4_3.mp3"))
		elif ThisSucks.currentGameStats[3] == 5:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_5_1.mp3"))
			elif ThisSucks.currentGameStats[4] == 2:
				play_music(load("res://Assets/Audio/Tier_5_2.mp3"))
		elif ThisSucks.currentGameStats[3] == 6:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_6_1.mp3"))
		elif ThisSucks.currentGameStats[3] == 7:
			if ThisSucks.currentGameStats[4] == 1:
				play_music(load("res://Assets/Audio/Tier_7_1.mp3"))
			#elif ThisSucks.currentGameStats[4] == 2:
			#	play_music(load("res://Assets/Audio/Tier_7_2.mp3"))
		else: # for music that doesn't exist
			play_music(load("res://Assets/Audio/Tier7_1.mp3"))

	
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
	
