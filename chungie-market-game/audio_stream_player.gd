extends AudioStreamPlayer
var current_scene:String = ""

func _ready() -> void:
	await get_tree().process_frame
	play_music(load("res://Assets/Audio/Main_Menu.mp3"))
	pass

func _process(delta: float) -> void:
	if str(get_tree().current_scene.scene_file_path) != current_scene:
		current_scene = str(get_tree().current_scene.scene_file_path)
		fade_out(1.0)
		if current_scene == ("res://Scenes/basement.tscn"):
			play_music(load("res://Assets/Audio/Main_Theme.ogg"))
	
	
func play_music(track: AudioStream):
	if stream == track and playing:
		return

	stream = track
	play()

func stop_music():
	stop()
	
func fade_in(duration: float = 2.0):
	volume_db = -40.0

	var tween = create_tween()
	tween.tween_property(self, "volume_db", 0.0, duration)
	
func fade_out(duration: float = 2.0):
	var tween = create_tween()
	tween.tween_property(self, "volume_db", -40.0, duration)

	await tween.finished
