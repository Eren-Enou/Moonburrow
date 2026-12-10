class_name MoonUI
extends RefCounted

const INK := Color("201c2c")
const PLUM := Color("362c44")
const GOLD := Color("d6ba85")
const IVORY := Color("e9dfd0")
const LILAC := Color("927bbf")

static func style(color: Color, border: Color = Color.TRANSPARENT, radius: int = 16) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font_size = 19
	var body_font := FontVariation.new()
	body_font.base_font = load("res://assets/fonts/nunitosans.ttf")
	body_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 550.0}
	result.default_font = body_font
	result.set_color("font_color", "Label", IVORY)
	result.set_color("font_color", "Button", IVORY)
	result.set_color("font_hover_color", "Button", GOLD)
	result.set_color("font_disabled_color", "Button", Color("a39aaa"))
	result.set_stylebox("normal", "Button", style(PLUM, Color("56465f")))
	result.set_stylebox("hover", "Button", style(Color("493b58"), LILAC))
	result.set_stylebox("pressed", "Button", style(Color("635173"), GOLD))
	result.set_stylebox("disabled", "Button", style(Color("292433"), Color("42384e")))
	result.set_stylebox("focus", "Button", style(Color.TRANSPARENT, GOLD))
	result.set_stylebox("panel", "PanelContainer", style(PLUM))
	# A slim bar in the game's own colours, with a gap between it and whatever
	# it stands beside. The same eight units wide as before in all.
	var track := StyleBoxEmpty.new()
	track.content_margin_left = 8
	result.set_stylebox("scroll", "VScrollBar", track)
	result.set_stylebox("scroll_focus", "VScrollBar", StyleBoxEmpty.new())
	for grabber in [["grabber", Color(LILAC, 0.55)], ["grabber_highlight", LILAC], ["grabber_pressed", GOLD]]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = grabber[1]
		bar.set_corner_radius_all(2)
		bar.expand_margin_left = -4.0
		result.set_stylebox(grabber[0], "VScrollBar", bar)
	result.set_constant("separation", "VBoxContainer", 12)
	result.set_constant("separation", "HBoxContainer", 10)
	return result

# "Wisp", "Wisp and Nyx", "Wisp, Selene and Nyx".
static func names(items: Array) -> String:
	var words: Array = items.map(func(item: Variant) -> String: return str(item))
	if words.size() <= 1: return "".join(words)
	return ", ".join(words.slice(0, -1)) + " and " + str(words[-1])

static func label(text: String, size: int = 19, color: Color = IVORY) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", roundi(size * 1.2))
	if size >= 24:
		var heading_font := FontVariation.new()
		heading_font.base_font = load("res://assets/fonts/cormorantgaramond.ttf")
		heading_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 600.0}
		node.add_theme_font_override("font", heading_font)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node

# Something to read rather than glance at: a little more air between lines.
static func passage(text: String, size: int = 20, color: Color = IVORY) -> Label:
	var node := label(text, size, color)
	node.add_theme_constant_override("line_spacing", 7)
	return node

# A small pink heart. Drawn rather than typed: no bundled font has one, and
# Android fills in a bright red emoji.
static func heart(across: float) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture("res://assets/ui/heart.svg")
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(across, across)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

# A line of text that begins with a heart.
static func heart_line(text: String, size: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var mark := heart(size)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mark.custom_minimum_size.y = roundi(size * 1.6)
	row.add_child(mark)
	row.add_child(label(text, size, Color("e7a3c0")))
	return row

# Set by the app: how a button answers being pressed (button, is it down).
static var answer_press: Callable

static func button(text: String, action: Callable, enabled: bool = true) -> Button:
	var node := Button.new()
	# Let an ancestor ScrollContainer observe touch presses/drags. Godot
	# cancels the button press when scrolling crosses its deadzone.
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	node.text = text
	node.custom_minimum_size.y = 72
	node.add_theme_font_size_override("font_size", 24)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.disabled = not enabled
	node.pressed.connect(action)
	if answer_press.is_valid():
		node.button_down.connect(func() -> void: if answer_press.is_valid(): answer_press.call(node, true))
		node.button_up.connect(func() -> void: if answer_press.is_valid(): answer_press.call(node, false))
	return node

static func text_backing() -> StyleBoxFlat:
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(INK, 0.92)
	return backing

static func backed_label(text: String, size: int = 19, color: Color = GOLD) -> Label:
	var node := label(text, size, color)
	node.add_theme_stylebox_override("normal", text_backing())
	return node

static func image(path: String, dimensions: Vector2, silhouette: bool = false) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = dimensions
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if silhouette:
		var material := ShaderMaterial.new()
		material.shader = preload("res://scripts/ui/silhouette.gdshader")
		node.material = material
	return node

# Friends, treasures and ingredients are on nearly every page, and a picture
# nobody holds is decoded again for the next one: turning a page took twice as
# long as it needed to. These small ones (about 30 MB together) are held once
# met, and the room with them. Whole places are not. Let go of when the game
# is put away.
const KEPT_SIZE := 512
static var kept: Dictionary = {}
static var kept_too := ""

static func let_go() -> void:
	kept.clear()

static func texture(path: String) -> Texture2D:
	if kept.has(path): return kept[path]
	if ResourceLoader.exists(path):
		var found := load(path) as Texture2D
		if found != null and not path.contains("/keepers/") and (path == kept_too or maxi(found.get_width(), found.get_height()) <= KEPT_SIZE): kept[path] = found
		return found
	push_warning("Missing artwork; using fallback emblem: " + path)
	return load("res://assets/ui/icon-main-v2.svg") as Texture2D

static func tile_style(color: Color, border: Color) -> StyleBoxFlat:
	var result := style(color, border)
	result.content_margin_left = 4
	result.content_margin_right = 4
	result.content_margin_top = 4
	result.content_margin_bottom = 4
	return result

static func card(parent: Node) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	parent.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	return box
