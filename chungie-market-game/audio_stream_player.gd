extends AudioStreamPlayer


func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass
	
	
func play_music(track: AudioStream):
	if stream == track and playing:
		return

	stream = track
	play()

func stop_music():
	stop()
