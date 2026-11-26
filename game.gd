extends CanvasLayer

## Run state + HUD overlay: current level number, run timer and death counter.
## Lives across scene changes as an autoload, so the counters persist between
## levels and death reloads. The timer starts when level 1 is entered.

const FONT_SIZE := 22
const LABEL_SPACING := 48.0
const TOP_MARGIN := 10.0

## 22x20 pixel skull drawn in code, based on the reference art the user picked:
## "k" = outline, "w" = bone, "g" = shading.
const SKULL_PIXELS: Array[String] = [
	"......kkkkkkkkkk......",
	"....kkkkkkkkkkkkkk....",
	"...kkgggggwwwwwwgkk...",
	"..kkggggggwwwwwwgkk...",
	".kkgggggggwwwwwwwgkk..",
	".kggggggggwwwwwwwwgk..",
	"kgggggggggwwwwwwwwwgk.",
	"kgggggggggwwwwwwwwwgk.",
	"kgggkkkkkwwwwkkkkkwwgk",
	"kgggkkkkkwwwwkkkkkwwgk",
	"kgggkkkkkwwwwkkkkkwwgk",
	"kgggkkkkkwwwwkkkkkwwgk",
	"kgggkkkkkwwwwkkkkkwwgk",
	"kggwwwwwwwkkwwwwwwwwgk",
	"kgwwwwwwwkkkkwwwwwwwgk",
	".kgwwwwwwwwwwwwwwwwgk.",
	"..kgwwwwwwwwwwwwwwgk..",
	"...kkkkkwwwkkwwwkkk...",
	".....kkkwwkkwwkkk.....",
	".......kkkkkkk........",
]
const SKULL_OUTLINE_COLOR := Color(0.07, 0.07, 0.09)
const SKULL_BONE_COLOR := Color(0.96, 0.96, 0.96)
const SKULL_SHADE_COLOR := Color(0.72, 0.72, 0.72)
const SKULL_SCALE := 1.0
const DEATH_ICON_SPACING := 6.0

var _level := 0
var _time := 0.0
var _deaths := 0
var _timing := false

var _level_label: Label
var _time_label: Label
var _death_label: Label


func _ready() -> void:
	layer = 10
	_build_ui()


func _process(delta: float) -> void:
	var level := _current_level()
	# Only react to actual level scenes; the transient null frame during a
	# death reload must not touch the clock.
	if level > 0 and level != _level:
		var previous := _level
		_level = level
		if level == 1 and previous > 1:
			# Looping back to level 1 from a later level starts a fresh run.
			_time = 0.0
		_timing = true

	if _timing:
		_time += delta

	_update_labels()


## Called by the player whenever it dies.
func add_death() -> void:
	_deaths += 1


func _current_level() -> int:
	var scene := get_tree().current_scene
	if scene == null:
		return 0

	# Derive the number from the scene file name: "level_2.tscn" -> 2.
	var scene_name := scene.scene_file_path.get_file().get_basename()
	if not scene_name.begins_with("level_"):
		return 0
	return scene_name.trim_prefix("level_").to_int()


func _build_ui() -> void:
	var settings := LabelSettings.new()
	settings.font_size = FONT_SIZE
	settings.outline_size = 6
	settings.outline_color = Color.BLACK

	var strip := MarginContainer.new()
	strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	strip.add_theme_constant_override("margin_top", int(TOP_MARGIN))
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(LABEL_SPACING))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_level_label = Label.new()
	_time_label = Label.new()
	_death_label = Label.new()
	for label: Label in [_level_label, _time_label]:
		label.label_settings = settings
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)

	# Skull icon + count for deaths, instead of a "Deaths" text prefix.
	var deaths := HBoxContainer.new()
	deaths.alignment = BoxContainer.ALIGNMENT_CENTER
	deaths.add_theme_constant_override("separation", int(DEATH_ICON_SPACING))
	deaths.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var skull := TextureRect.new()
	skull.texture = _make_skull_texture()
	skull.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	skull.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	skull.custom_minimum_size = Vector2(SKULL_PIXELS[0].length(), SKULL_PIXELS.size()) * SKULL_SCALE
	skull.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deaths.add_child(skull)

	_death_label.label_settings = settings
	_death_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deaths.add_child(_death_label)

	row.add_child(deaths)

	strip.add_child(row)
	add_child(strip)


func _make_skull_texture() -> ImageTexture:
	var image := Image.create(SKULL_PIXELS[0].length(), SKULL_PIXELS.size(), false, Image.FORMAT_RGBA8)
	for y in SKULL_PIXELS.size():
		for x in SKULL_PIXELS[y].length():
			var color := Color.TRANSPARENT
			match SKULL_PIXELS[y][x]:
				"k":
					color = SKULL_OUTLINE_COLOR
				"w":
					color = SKULL_BONE_COLOR
				"g":
					color = SKULL_SHADE_COLOR
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _update_labels() -> void:
	_level_label.text = "Level %d" % _level if _level > 0 else ""

	var total_seconds := int(_time)
	var minutes := total_seconds / 60
	var seconds := total_seconds % 60
	var tenths := int(_time * 10.0) % 10
	_time_label.text = "%d:%02d.%d" % [minutes, seconds, tenths]

	_death_label.text = str(_deaths)
