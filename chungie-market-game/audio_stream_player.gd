extends AudioStreamPlayer

var current_scene: String = ""

func _ready() -> void:
	await get_tree().process_frame
	play_music(load("res://Assets/Audio/Main_Menu.mp3"))

func _process(delta: float) -> void:
	var scene = get_tree().current_scene

	if scene == null:
		return

	var scene_path = scene.scene_file_path

	if scene_path == current_scene:
		return

	current_scene = scene_path
	update_music(scene_path)


func update_music(scene_path: String) -> void:

	await fade_out(1.0)

	if scene_path == "res://Scenes/basement.tscn":
		play_music(load("res://Assets/Audio/Main_Theme.ogg"))

	elif scene_path in [
		"res://Scenes/credits.tscn",
		"res://Scenes/loading_scene.tscn",
		"res://Scenes/main_menu.tscn",
		"res://Scenes/settings.tscn"
	]:
		play_music(load("res://Assets/Audio/Main_Menu.mp3"))


	
	
func play_music(track: AudioStream):
	if stream == track and playing:
		return
	stream = track
	play()

func stop_music() -> void:
	stop()

func fade_in(duration: float = 2.0) -> void:
	volume_db = -40.0
	var tween := create_tween()
	tween.tween_property(self, "volume_db", 0.0, duration)

func fade_out(duration: float = 2.0) -> void:
	var tween := create_tween()
	tween.tween_property(self, "volume_db", -40.0, duration)
	await tween.finished
