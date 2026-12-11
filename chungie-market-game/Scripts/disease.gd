extends TextureRect
const IMAGE_PATH = "res://assets/motivation_bar/%d%s.png"
const TOTAL_LEVELS = 11
const SECONDS_PER_FRAME = 0.08
var unlit_images: Array[Texture2D] = []
var lit_images: Array[Texture2D] = []
var current_level = 1
var target_level = 1
var animation_id = 0
func _ready() -> void:
	for level in range(1, TOTAL_LEVELS + 1):
		unlit_images.append(load(IMAGE_PATH % [level, ""]))
		lit_images.append(load(IMAGE_PATH % [level, "_lit"]))
	show_frame(current_level, true)
func _process(_delta: float) -> void:
	var newest_level = productivity_to_level(productivity)
	if newest_level != target_level:
		animate_to_level(newest_level)
static func productivity_to_level(productivity: int) -> int:
	return clampi(floori(productivity * TOTAL_LEVELS / 101.0) + 1, 1, TOTAL_LEVELS)
func set_productivity(productivity: int) -> void:
	animate_to_level(productivity_to_level(productivity))
static func build_frames(start_level: int, end_level: int) -> Array[Dictionary]:
	var frames: Array[Dictionary] = []
	frames.append({"level": start_level, "is_lit": true})
	var direction = 1 if end_level >= start_level else -1
	var level_on_way = start_level
	while true:
		frames.append({"level": level_on_way, "is_lit": false})
		if level_on_way == end_level:
			break
		level_on_way += direction
	frames.append({"level": end_level, "is_lit": true})
	return frames
func animate_to_level(new_target_level: int) -> void:
	target_level = new_target_level
	animation_id += 1 
	var this_animation_id = animation_id
	for frame in build_frames(current_level, target_level):
		if this_animation_id != animation_id:
			return
		show_frame(frame.level, frame.is_lit)
		await get_tree().create_timer(SECONDS_PER_FRAME).timeout
func show_frame(level: int, is_lit: bool) -> void:
	current_level = level
	texture = lit_images[level - 1] if is_lit else unlit_images[level - 1]
