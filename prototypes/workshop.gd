extends Control

# The workshop: a page per prototype, outside the game. It shares the game's
# own controls, artwork, catalogue and atmospheres, and has its own small file
# for what is kept. It never opens, reads or writes a Moonburrow save, and it
# is excluded from every export. Start it with tools/workshop.py.

const Picture := preload("res://prototypes/picture.gd")
const MAKERS := [
	preload("res://prototypes/hex_experiments.gd"), preload("res://prototypes/morel_garden.gd"),
	preload("res://prototypes/wisp_reflections.gd"), preload("res://prototypes/selene_moon.gd"),
	preload("res://prototypes/cinder_nook.gd"), preload("res://prototypes/nyx_constellation.gd"),
	preload("res://prototypes/nyx_starfall.gd"),
]
const MOST_KEPT := 24   # of each kind

var save_path := "user://workshop.json"
var reduced_motion := false
var prototypes: Array = []
# [{"of": prototype id, "name": "", "piece": its state}], oldest first.
var kept: Array = []
var scroll: ScrollContainer
var content: VBoxContainer
var current: RefCounted
var line: Label
var controls: VBoxContainer

func _ready() -> void:
	theme = MoonUI.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.color = MoonUI.INK
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	scroll = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 18
	scroll.offset_right = -10
	scroll.offset_top = 40
	scroll.offset_bottom = -12
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 12
	add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	for maker in MAKERS:
		var made: RefCounted = maker.new()
		made.shop = self
		made.state = made.fresh()
		prototypes.append(made)
	load_kept()
	front()

func prototype(id: String) -> RefCounted:
	for made in prototypes:
		if made.id == id: return made
	return null

# --- What is kept ----------------------------------------------------------

func load_kept() -> void:
	kept = []
	if not FileAccess.file_exists(save_path): return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not parsed is Dictionary or not parsed.get("kept") is Array: return
	for item in parsed.kept:
		if usable(item): kept.append(item)

func usable(item: Variant) -> bool:
	if not item is Dictionary or not item.get("of") is String or not item.get("name") is String or not item.get("piece") is Dictionary: return false
	var owner := prototype(item.of)
	return owner != null and item.name == MoonSanctuary.tidy_name(item.name) and owner.valid(item.piece)

func save_kept() -> bool:
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if file == null: return false
	file.store_string(JSON.stringify({"version": 1, "kept": kept}))
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path)) == OK

func kept_of(id: String) -> Array:
	return kept.filter(func(item: Dictionary) -> bool: return item.of == id)

func name_of(item: Dictionary) -> String:
	return item.name if not str(item.name).is_empty() else prototype(item.of).plain_name(item.piece)

func keep(given: String) -> bool:
	if not current.something() or not current.valid(current.state) or kept_of(current.id).size() >= MOST_KEPT: return false
	kept.append({"of": current.id, "name": MoonSanctuary.tidy_name(given), "piece": current.state.duplicate(true)})
	if save_kept(): return true
	kept.pop_back()
	return false

# --- Pages -----------------------------------------------------------------

func clear() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	line = null
	controls = null
	scroll.scroll_vertical = 0

func small(parent: Node, text: String, node_name: String, action: Callable) -> Button:
	var made := MoonUI.button(text, action)
	made.name = node_name
	made.custom_minimum_size.y = 56
	made.add_theme_font_size_override("font_size", 20)
	parent.add_child(made)
	return made

func front() -> void:
	clear()
	current = null
	content.add_child(MoonUI.label("The workshop", 34, MoonUI.GOLD))
	content.add_child(MoonUI.label("Things being tried out. None of this is in the game, and none of it is anybody's story yet.", 18, Color("bfb0cc")))
	for made in prototypes:
		var card := MoonUI.card(content)
		var row := HBoxContainer.new()
		card.add_child(row)
		row.add_child(MoonUI.image("res://assets/familiars/%s-painted-v1.png" % made.friend, Vector2(76, 76)))
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		small(words, made.title, "Open_" + made.id, open.bind(made.id))
		var many := kept_of(made.id).size()
		if many > 0: small(words, "Kept · %d" % many, "Kept_" + made.id, shelf.bind(made.id))

func add_picture(owner: RefCounted, held: bool = false) -> Control:
	var picture: Control = Picture.new(owner.paint, held or reduced_motion)
	picture.name = "Picture"
	content.add_child(picture)
	owner.picture = picture
	return picture

func open(id: String) -> void:
	clear()
	current = prototype(id)
	content.add_child(MoonUI.label(current.title, 28, MoonUI.GOLD))
	var picture := add_picture(current)
	picture.touched.connect(current.touched)
	picture.grabs = current.grabs
	picture.drawn.connect(current.drawn)
	picture.lifted.connect(current.lifted)
	line = MoonUI.passage("", 19)
	line.name = "Line"
	line.custom_minimum_size.y = 84   # the controls do not jump about
	content.add_child(line)
	controls = VBoxContainer.new()
	controls.name = "Controls"
	content.add_child(controls)
	refresh()

# Only the words and the controls: the picture is never made again, so
# nothing on it begins anew when a button changes.
func refresh() -> void:
	if controls == null: return
	line.text = current.said if not current.said.is_empty() else current.intro
	for child in controls.get_children():
		controls.remove_child(child)
		child.queue_free()
	current.build(controls)
	var full := kept_of(current.id).size() >= MOST_KEPT
	small(controls, current.keep_text if not full else "There are %d kept already" % MOST_KEPT, "Keep", ask_name).disabled = full or not current.something()
	var row := HBoxContainer.new()
	controls.add_child(row)
	small(row, "Begin again", "Again", func() -> void:
		current.state = current.fresh()
		current.changed(""))
	small(row, "The workshop", "Back", front)

# Naming is offered, never asked for.
func ask_name() -> void:
	clear()
	content.add_child(MoonUI.label("Does it have a name?", 28, MoonUI.GOLD))
	add_picture(current)
	var field := LineEdit.new()
	field.name = "NameField"
	field.max_length = MoonSaveStore.MAX_NAME
	field.placeholder_text = current.plain_name(current.state)
	field.custom_minimum_size.y = 64
	content.add_child(field)
	content.add_child(MoonUI.label("It doesn't need one.", 17, Color("bfb0cc")))
	small(content, "Keep it", "KeepIt", func() -> void:
		if keep(field.text): shelf(current.id)
		else: field.placeholder_text = "It could not be written down. Try once more?")
	small(content, "Not yet", "NotYet", open.bind(current.id))

func shelf(id: String) -> void:
	clear()
	var owner := prototype(id)
	current = owner
	content.add_child(MoonUI.label(owner.title + ", kept", 28, MoonUI.GOLD))
	for item in kept:
		if item.of != id: continue
		var card := MoonUI.card(content)
		# Each kept piece is drawn by a prototype of its own, so looking at
		# one never disturbs what is on the table.
		var twin: RefCounted = owner.get_script().new()
		twin.shop = self
		twin.state = item.piece.duplicate(true)
		var picture: Control = Picture.new(twin.paint, true)
		picture.set_meta("drawn_by", twin)
		card.add_child(picture)
		card.add_child(MoonUI.label(name_of(item), 22))
		var row := HBoxContainer.new()
		card.add_child(row)
		small(row, "Go on from here", "From", func() -> void:
			owner.state = item.piece.duplicate(true)
			owner.said = ""
			open(id))
		small(row, "Let it go", "Remove", func() -> void:
			kept.erase(item)
			save_kept()
			shelf(id))
	small(content, "Back to " + owner.title, "Return", open.bind(id))
	small(content, "The workshop", "Back", front)
