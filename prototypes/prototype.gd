extends RefCounted

# One exploratory activity. A prototype knows how to begin, what its controls
# are, how to draw itself and whether a kept record makes sense. The workshop
# (workshop.gd) does everything else: the page, keeping, naming, saving.
# `state` holds only what JSON holds, because a kept piece is exactly `state`.

const Picture := preload("res://prototypes/picture.gd")

var shop: Control
var id := ""
var friend := ""
var title := ""
var intro := ""
# What keeping one is called here.
var keep_text := "Keep this one"
var state := {}
var picture: Control
# What the friend says about the last thing that happened.
var said := ""
# Artwork in use. A picture only names a texture when it draws one, and one
# that nobody else holds is gone again before it reaches the screen.
var held := {}

func art(path: String) -> Texture2D:
	if not held.has(path): held[path] = MoonUI.texture(path)
	return held[path]

func fresh() -> Dictionary:
	return {}

# The controls under the picture.
func build(_box: VBoxContainer) -> void:
	pass

func paint(_canvas: Control, _t: float) -> void:
	pass

func touched(_point: Vector2) -> void:
	pass

# Whether a finger put down here draws instead of scrolling the page.
func grabs(_point: Vector2) -> bool:
	return false

func drawn(_from: Vector2, _to: Vector2) -> void:
	pass

func lifted() -> void:
	pass

# Whether there is anything to keep yet.
func something() -> bool:
	return true

# A plain name for a piece nobody named.
func plain_name(_value: Dictionary) -> String:
	return title

func valid(_value: Dictionary) -> bool:
	return false

# After a choice: draw it again, and the page with it.
func changed(line: String = "", restart: bool = true) -> void:
	said = line
	if picture != null:
		if restart: picture.begin()
		else: picture.queue_redraw()
	shop.refresh()

# A row of choices; `chosen` says which are on.
func choices(box: VBoxContainer, heading: String, options: Array, node_name: String, chosen: Callable, press: Callable) -> void:
	if not heading.is_empty(): box.add_child(MoonUI.label(heading, 20, MoonUI.GOLD))
	var row := HFlowContainer.new()
	box.add_child(row)
	for option in options:
		var on: bool = chosen.call(str(option.id))
		var made := MoonUI.button(("✓ " if on else "") + str(option.name), press.bind(str(option.id)))
		made.name = "%s_%s" % [node_name, option.id]
		made.add_theme_font_size_override("font_size", 18)
		made.custom_minimum_size.y = 52
		if on: made.add_theme_color_override("font_color", MoonUI.GOLD)
		if option.has("colour"):
			var chip := ColorRect.new()
			chip.color = Color(str(option.colour))
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			chip.offset_top = -9
			chip.offset_bottom = -5
			chip.offset_left = 14
			chip.offset_right = -14
			made.add_child(chip)
		row.add_child(made)

func tool(box: VBoxContainer, entries: Array) -> void:
	var row := HBoxContainer.new()
	box.add_child(row)
	for entry in entries:
		var made := MoonUI.button(str(entry[0]), entry[2], entry[3] if entry.size() > 3 else true)
		made.name = str(entry[1])
		made.add_theme_font_size_override("font_size", 18)
		made.custom_minimum_size.y = 52
		made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(made)

static func find(options: Array, option_id: String) -> Dictionary:
	for option in options:
		if option.id == option_id: return option
	return {}

static func within(value: Variant, low: float, high: float) -> bool:
	return (value is float or value is int) and is_finite(value) and value >= low and value <= high

# A whole number, as JSON may hand it back (3.0).
static func whole(value: Variant, low: int, high: int) -> bool:
	return within(value, low, high) and float(value) == floorf(float(value))
