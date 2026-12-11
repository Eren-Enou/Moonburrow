class_name MoonKeeperView
extends RefCounted

# Primary Keeper portrait Sketchbook and editor. Animal designs keep their own
# view, draft file and records; this view only shares ownership and commits.

const CATEGORIES := ["Hair", "Colors", "Face", "Outfit", "Extras", "Backdrop", "Looks", "Name"]
const CATEGORY_SLOTS := {
	"Hair": ["rear_hair", "front_hair", "fringe"],
	"Outfit": ["clothing"],
	"Extras": ["head_feature", "hair_clip", "glasses", "earrings", "piercing", "choker", "necklace"],
	"Backdrop": ["background"]}
const SLOT_NAMES := {"rear_hair": "Back hair", "front_hair": "Side locks", "fringe": "Fringe",
	"eyes": "Eyes", "mouth": "Expression", "brows": "Brows", "nose": "Nose", "ears": "Ears",
	"markings": "Face markings", "facial_shading": "Soft shading", "clothing": "Outfit", "head_feature": "Fantasy features",
	"hair_clip": "Hair clip", "glasses": "Glasses", "earrings": "Earrings", "piercing": "Piercing",
	"choker": "Choker", "necklace": "Necklace", "background": "Backdrop"}
# The Face tab shows one feature at a time, so each choice gets a close look.
const FEATURES := {"shape": "Shape", "eyes": "Eyes", "mouth": "Mouth", "brows": "Brows", "nose": "Nose",
	"ears": "Ears", "markings": "Markings", "facial_shading": "Shading", "makeup": "Makeup"}
# The part of the portrait the pinned preview shows when it is close up.
const CLOSE_UP := Rect2(136, 170, 240, 300)
const CHANNELS := {"hair_primary": "Hair", "hair_secondary": "Hair 2", "skin": "Skin",
	"eye_left": "Left eye", "eye_right": "Right eye", "cloth_primary": "Outfit", "lip": "Lips"}
const PATTERN_NAMES := {"solid": "Solid", "split": "Split dye", "streaks": "Streaks", "gradient": "Ombré"}
const SKIN_SWATCHES := ["cream_skin", "tan_skin", "deep_skin", "violet_skin", "blue_skin", "ivory", "snow", "moss", "teal", "lilac", "rose", "cobalt"]

# Shared by every choice: a page may hold dozens.
static var TILE := MoonUI.tile_style(MoonUI.PLUM, Color("56465f"))
static var TILE_TOUCHED := MoonUI.tile_style(Color("493b58"), Color("8a6fa3"))
static var TILE_CHOSEN := MoonUI.tile_style(Color("493b58"), MoonUI.GOLD)

var app: Control
var domain: MoonAtelier
var draft: MoonAtelierDraft
var tab := "Hair"
var channel := "hair_primary"
var feature := "eyes"
var flipped := false
var thumbs: MoonKeeperThumbs
var makeup_kind := ""
const MAKEUP_AMOUNTS := [["Light", 0.35], ["Medium", 0.65], ["Full", 1.0]]
var write_timer: Timer
# How a larger sketchbook is shown: "pictures", "details", or "" for whichever
# suits how many Keepers there are.
var library_mode := ""
# Colours chosen lately, newest first, for this session.
var recent_colours: Array = []
var surprise_scope := "all"
var surprises: Array = []
# What each kind of surprise may touch. Everything else stays as it is.
const SURPRISES := {
	"all": {"name": "Everything"},
	"hair": {"name": "Hair", "slots": ["rear_hair", "front_hair", "fringe"], "colors": ["hair_primary", "hair_secondary"]},
	"face": {"name": "Face", "slots": ["eyes", "mouth", "brows", "nose", "ears", "markings", "facial_shading"], "colors": ["eye_left", "eye_right", "lip"]},
	"outfit": {"name": "Outfit", "slots": ["clothing", "head_feature", "hair_clip", "glasses", "earrings", "piercing", "choker", "necklace"], "colors": ["cloth_primary"]},
	"colors": {"name": "Colours", "slots": [], "colors": ["hair_primary", "hair_secondary", "eye_left", "eye_right", "cloth_primary", "lip"]}}

func _init(host: Control, rules: MoonAtelier) -> void:
	app = host
	domain = rules
	draft = MoonAtelierDraft.new(domain, app.save_path + ".keeper-draft", "keeper")
	write_timer = Timer.new()
	write_timer.one_shot = true
	write_timer.wait_time = 0.45
	write_timer.timeout.connect(flush)
	app.add_child(write_timer)
	thumbs = MoonKeeperThumbs.new()
	thumbs.name = "KeeperThumbs"
	thumbs.registry = domain.keepers
	app.add_child(thumbs)

func flush() -> void:
	write_timer.stop()
	if not draft.flush(): app.toast.text = "Your sketch recovery copy could not be saved. Keep the editor open or save your Keeper."

func editing() -> bool:
	return not draft.value.is_empty()

func button(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	var result := MoonUI.button(text, action, enabled)
	result.name = node_name
	return result

func small_button(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	var result := button(text, node_name, action, enabled)
	result.custom_minimum_size.y = 62
	result.add_theme_font_size_override("font_size", 20)
	# Long option names wrap onto a second line instead of clipping.
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return result

func refresh() -> void:
	app.close_overlay()
	app.show_page("Atelier", true)

func title(record: Dictionary) -> String:
	return record.name if not str(record.get("name", "")).is_empty() else "Unnamed Keeper"

func portrait(appearance: Dictionary, height: float, node_name: String = "") -> MoonKeeperPortrait:
	var view := MoonKeeperPortrait.new()
	if not node_name.is_empty(): view.name = node_name
	view.custom_minimum_size = Vector2(height * 0.8, height)
	view.set_appearance(appearance)
	return view

# The same portrait, small: one picture, drawn once, however many layers the
# Keeper is made of. For anywhere that shows several Keepers.
func miniature(appearance: Dictionary, height: float, node_name: String) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = node_name
	picture.texture = thumbs.picture(appearance, "portrait")
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.custom_minimum_size = Vector2(height * 0.8, height)
	picture.size = picture.custom_minimum_size
	picture.set_meta("appearance", appearance)
	return picture

# --- Recovery -------------------------------------------------------------

func offer_recovery() -> bool:
	if not sketch_waiting(): return false
	var valid := draft.recover()
	var box: VBoxContainer = app.moment(app.dialog("A Keeper sketch was left open", "Keep it for later", defer_recovery))
	# Shown, not just described: the player recognises the sketch at a glance.
	if valid:
		var picture := CenterContainer.new()
		picture.add_child(portrait(draft.value.appearance, 320, "RecoveredKeeperPicture"))
		box.add_child(picture)
	box.add_child(MoonUI.label("Resume your unfinished Keeper. Your saved characters and materials have not changed." if valid else "This sketch no longer matches your sketchbook. Your saved Keepers are safe; you may discard this recovery copy."))
	if valid: box.add_child(button("Resume Keeper sketch", "ResumeKeeperSketch", refresh))
	box.add_child(button("Discard Keeper sketch", "DiscardKeeperSketch", discard_recovery))
	return true

# A sketch kept for later: on disk, and not open now.
# One that was opened and never changed is nothing to come back to.
func sketch_waiting() -> bool:
	if not draft.value.is_empty() or not FileAccess.file_exists(draft.path): return false
	if draft.recover() and not draft.dirty():
		draft.discard()
		return false
	draft.value = {}
	return true

func resume_sketch() -> void:
	if draft.recover(): refresh()
	else:
		draft.value = {}
		offer_recovery()

func waiting_card(parent: Node) -> void:
	var card := MoonUI.card(parent)
	card.get_parent().name = "WaitingSketch"
	card.add_child(MoonUI.label("An unfinished sketch", 26, MoonUI.GOLD))
	card.add_child(MoonUI.label("Kept just as you left it.", 18))
	var row := HBoxContainer.new()
	card.add_child(row)
	row.add_child(small_button("Carry on sketching", "ResumeWaitingSketch", resume_sketch))

func discard_recovery() -> void:
	draft.discard()
	refresh()

func defer_recovery() -> void:
	draft.value = {}
	app.close_overlay()
	app.show_page("Home")

# --- Sketchbook ------------------------------------------------------------

func library(parent: Node) -> void:
	thumbs.forget()
	if sketch_waiting(): waiting_card(parent)
	var records: Array = domain.state.value.atelier.keeper_designs
	# Said before anybody is drawn, not after.
	var full := records.size() >= MoonSaveStore.MAX_KEEPERS
	parent.add_child(button("Create a Keeper", "CreateKeeper", open_keeper.bind(""), not full))
	if full:
		var note := MoonUI.label("The sketchbook holds %d Keepers, and every place is taken. Let one go to draw someone new, or keep another look for somebody already here." % MoonSaveStore.MAX_KEEPERS, 17, Color("bfb0cc"))
		note.name = "SketchbookFull"
		parent.add_child(note)
	if records.is_empty():
		parent.add_child(MoonUI.label("Draw yourself, a friend or someone entirely new. Hair, faces, fashion and fantasy pieces are all free to try, as often as you like."))
	else:
		var pages: int = app.sketchbook.pages().size()
		if records.size() > 1: parent.add_child(button("View the gallery · %d Keepers" % records.size(), "KeeperGallery", view.bind(str(records[0].id))))
		parent.add_child(button("Pages & ideas" + (" · %d" % pages if pages > 0 else ""), "SketchbookPages", app.sketchbook_view.show_pages))
	var pictures: bool = library_mode == "pictures" or (library_mode.is_empty() and records.size() > 6)
	if records.size() > 2:
		var ways := HBoxContainer.new()
		parent.add_child(ways)
		ways.add_child(chip_button("Pictures", "LibraryPictures", show_library.bind("pictures"), pictures))
		ways.add_child(chip_button("Details", "LibraryDetails", show_library.bind("details"), not pictures))
	var shelf := MoonKeeperShelf.new(app.scroll)
	parent.add_child(shelf)
	if pictures:
		picture_library(parent, records, shelf)
		return
	for record in records:
		var card := MoonUI.card(parent)
		card.get_parent().name = "Keeper_" + record.id
		var row := HBoxContainer.new()
		card.add_child(row)
		# Tapping the portrait opens it full screen. A flat button, so a drag
		# that starts on it scrolls the page instead (MoonUI.button passes
		# touches to the scroller, which cancels the press).
		var opener := MoonUI.button("", view.bind(str(record.id)))
		opener.name = "KeeperThumbOpen_" + record.id
		opener.flat = true
		# As wide as the picture; the words have the rest of the row.
		opener.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		for state in ["normal", "hover", "pressed", "focus", "disabled"]: opener.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		shelf.add(opener, 160, miniature.bind(record.appearance, 160, "KeeperThumb_" + str(record.id)))
		row.add_child(opener)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		text.add_child(MoonUI.label(title(record), 26, MoonUI.GOLD))
		var details: Dictionary = record.get("identity", {})
		if details.has("title"): text.add_child(MoonUI.label(str(details.title), 18, Color("e7d6b0")))
		var notes: String = str(record.get("notes", ""))
		if not notes.is_empty(): text.add_child(MoonUI.label(notes.get_slice("\n", 0).left(90), 17, Color("bfb0cc")))
		if not domain.displayed_frame(record.id).is_empty(): text.add_child(MoonUI.label("Hanging in the sanctuary", 17, MoonUI.GOLD))
		var friend: String = domain.companion(record.id)
		if not friend.is_empty(): text.add_child(MoonUI.label("With " + str(app.catalog.find_entry("familiars", friend).name), 17, Color("e7a3c0")))
		var actions := HBoxContainer.new()
		card.add_child(actions)
		actions.add_child(small_button("View", "ViewKeeper_" + record.id, view.bind(record.id)))
		actions.add_child(small_button("Edit", "EditKeeper_" + record.id, open_keeper.bind(record.id)))
		actions.add_child(small_button("Duplicate", "DuplicateKeeper_" + record.id, duplicate_keeper.bind(record.id), app.store.writable))
		var more := HBoxContainer.new()
		card.add_child(more)
		if domain.displayed_frame(record.id).is_empty():
			more.add_child(small_button("Hang portrait", "HangKeeper_" + record.id, hang.bind(record.id), app.store.writable))
		else:
			more.add_child(small_button("Take down", "UnhangKeeper_" + record.id, unhang.bind(record.id), app.store.writable))
		if not app.state.value.familiars.is_empty():
			more.add_child(small_button("Companion", "KeeperCompanion_" + record.id, app.choose_companion.bind(record.id), app.store.writable))
		more.add_child(small_button("Remove…", "DeleteKeeper_" + record.id, confirm_delete.bind(record.id), app.store.writable))

func show_library(mode: String) -> void:
	library_mode = mode
	app.show_page("Atelier", true)

# Everyone at a glance, three to a row. A tap opens the Keeper, where
# everything that can be done with them is.
func picture_library(parent: Node, records: Array, shelf: MoonKeeperShelf) -> void:
	var grid := GridContainer.new()
	grid.name = "KeeperPictures"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 10)
	parent.add_child(grid)
	var width := floorf((app.get_viewport_rect().size.x - 77.0) / 3.0)
	for record in records:
		var tile := VBoxContainer.new()
		tile.name = "Keeper_" + record.id
		tile.add_theme_constant_override("separation", 2)
		grid.add_child(tile)
		var opener := MoonUI.button("", view.bind(str(record.id)))
		opener.name = "KeeperThumbOpen_" + record.id
		opener.flat = true
		opener.tooltip_text = title(record)
		for state in ["normal", "hover", "pressed", "focus", "disabled"]: opener.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		shelf.add(opener, width * 1.25, miniature.bind(record.appearance, width * 1.25, "KeeperThumb_" + str(record.id)))
		tile.add_child(opener)
		tile.add_child(caption(title(record), width, 16, MoonUI.GOLD))

# A name under a small picture, whole: a wrapping label that also trims with
# an ellipsis reports no height at all, and the name disappears.
func caption(text: String, width: float, size: int, colour: Color) -> Label:
	var line := MoonUI.label(text, size, colour)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.custom_minimum_size.x = width
	line.max_lines_visible = 3
	return line

# --- Gallery: one Keeper at a time, full screen ----------------------------

# `back` is where closing returns to, when it was opened from somewhere.
func view(id: String, back: Callable = Callable()) -> void:
	var records: Array = domain.state.value.atelier.keeper_designs
	var index := -1
	for i in records.size():
		if records[i].id == id: index = i
	if index == -1: return
	var record: Dictionary = records[index]
	# Centred as one piece: name, title, portrait and what is known of them.
	var box: VBoxContainer = app.moment(app.linked(title(record), back, "Close"))
	box.name = "KeeperViewer"
	box.set_meta("keeper", id)
	var details: Dictionary = record.get("identity", {})
	if details.has("title"):
		var epithet := MoonUI.label(str(details.title), 22, Color("e7d6b0"))
		epithet.name = "KeeperViewTitle"
		epithet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(epithet)
	# The portrait as large as the screen allows, in a candlelit mount.
	# Room: the dialog's margins (56), the mount's own padding and border, and
	# a scrollbar's width.
	var room: Vector2 = app.get_viewport_rect().size - Vector2(app.safe.left + app.safe.right, app.safe.top + app.safe.bottom)
	var height: float = minf((room.x - 104.0) / 0.8, room.y * 0.56)
	var mount := PanelContainer.new()
	mount.name = "KeeperViewMount"
	mount.mouse_filter = Control.MOUSE_FILTER_PASS
	mount.add_theme_stylebox_override("panel", MoonUI.style(Color("17131f"), MoonUI.GOLD, 18))
	mount.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var picture := portrait(record.appearance, height, "KeeperViewPortrait")
	picture.detailed = true
	mount.add_child(picture)
	box.add_child(mount)
	var facts: Array = []
	if details.has("pronouns"): facts.append(str(details.pronouns))
	var friend: String = domain.companion(id)
	if not friend.is_empty(): facts.append("with " + str(app.catalog.find_entry("familiars", friend).name))
	if not domain.displayed_frame(id).is_empty(): facts.append("hanging in the sanctuary")
	if not facts.is_empty():
		var line := MoonUI.label(" · ".join(facts), 18, Color("e7a3c0"))
		line.name = "KeeperViewFacts"
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(line)
	var notes := str(record.get("notes", ""))
	if not notes.is_empty():
		var written := MoonUI.label(notes, 19, Color("d8cce4"))
		written.name = "KeeperViewNotes"
		written.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(written)
	if records.size() > 1:
		var nav := HBoxContainer.new()
		nav.name = "KeeperViewNav"
		nav.add_theme_constant_override("separation", 10)
		box.add_child(nav)
		var previous := small_button("‹ Previous", "KeeperViewPrevious", view.bind(str(records[(index - 1 + records.size()) % records.size()].id), back))
		previous.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(previous)
		var place := MoonUI.label("%d of %d" % [index + 1, records.size()], 17, Color("bfb0cc"))
		place.name = "KeeperViewPlace"
		place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(place)
		var next := small_button("Next ›", "KeeperViewNext", view.bind(str(records[(index + 1) % records.size()].id), back))
		next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(next)
	app.sketchbook_view.looks_row(box, record, back)
	box.add_child(button("Edit this Keeper", "KeeperViewEdit", func() -> void:
		app.close_overlay()
		open_keeper(id)))
	var saved := MoonUI.label("", 18, Color("d8cce4"))
	saved.name = "KeeperViewSaved"
	saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	saved.hide()
	box.add_child(button("Save as a picture", "KeeperViewPicture", save_picture.bind(record.duplicate(true), box)))
	box.add_child(saved)
	var more := GridContainer.new()
	more.name = "KeeperViewMore"
	more.columns = 2
	box.add_child(more)
	if domain.displayed_frame(id).is_empty(): more.add_child(small_button("Hang portrait", "KeeperViewHang", hang.bind(id), app.store.writable))
	else: more.add_child(small_button("Take down", "KeeperViewUnhang", unhang.bind(id), app.store.writable))
	if not app.state.value.familiars.is_empty(): more.add_child(small_button("Companion", "KeeperViewCompanion", app.choose_companion.bind(id), app.store.writable))
	more.add_child(small_button("Pages", "KeeperViewPages", app.sketchbook_view.pages_of.bind(id, back)))
	more.add_child(small_button("Duplicate", "KeeperViewDuplicate", func() -> void:
		var outcome := domain.duplicate_keeper(id)
		if feedback(outcome):
			refresh()
			view(str(outcome.id)), app.store.writable))
	more.add_child(small_button("Remove…", "KeeperViewRemove", confirm_delete.bind(id), app.store.writable))

# A copy of the portrait in the phone's own pictures, only when asked.
func save_picture(record: Dictionary, box: Node) -> void:
	var keep: Button = box.get_node("KeeperViewPicture")
	if keep.disabled: return
	keep.disabled = true
	var picture: Image = await MoonPortraitExport.render(app, record.appearance)
	if not is_instance_valid(app): return
	var outcome := MoonPortraitExport.write(picture, MoonPortraitExport.file_name(str(record.get("name", "")), Time.get_datetime_dict_from_system()))
	if not is_instance_valid(box) or not is_instance_valid(keep): return
	var saved: Label = box.get_node("KeeperViewSaved")
	saved.text = outcome.message
	saved.show()
	# One picture per visit is enough; only a failure may be tried again.
	keep.disabled = outcome.ok
	# The line lands below the button, often past the screen's edge: bring it
	# into view once the dialog has made room, or the tap seems to do nothing.
	var tree: SceneTree = app.get_tree()
	for pass_index in 2: await tree.process_frame
	if not is_instance_valid(saved): return
	var scroller := box.get_parent() as ScrollContainer
	if scroller != null: scroller.ensure_control_visible(saved)

func open_keeper(id: String) -> void:
	# Opening another Keeper must never write over a sketch kept for later.
	if sketch_waiting() and draft.recover():
		if draft.dirty() and draft.value.id != id:
			var waiting := title(draft.value)
			draft.value = {}
			var box: VBoxContainer = app.moment(app.dialog("A sketch is still waiting", "Not now"))
			box.name = "SketchInTheWay"
			box.add_child(MoonUI.label("%s is unfinished. Carry on with that sketch first, or let it go and open this one." % waiting))
			box.add_child(button("Carry on sketching", "ResumeWaitingSketch", resume_sketch))
			box.add_child(button("Let the sketch go", "ReplaceWaitingSketch", func() -> void:
				draft.discard()
				app.close_overlay()
				open_keeper(id)))
			return
		if draft.dirty():
			# The same Keeper: carry on where the sketch was left.
			refresh()
			return
	draft.open(id)
	tab = "Hair"
	channel = "hair_primary"
	feature = "eyes"
	flipped = false
	flush()
	app.show_page("Atelier")

func feedback(outcome: Dictionary) -> bool:
	app.status = outcome.message
	if outcome.ok: app.audio.play_cue("tap")
	else: app.show_message("A note from the Atelier", outcome.message)
	return outcome.ok

func duplicate_keeper(id: String) -> void:
	if feedback(domain.duplicate_keeper(id)): refresh()

func confirm_delete(id: String) -> void:
	var box: VBoxContainer = app.moment(app.dialog("Remove this Keeper?", "Keep this Keeper"))
	var picture := CenterContainer.new()
	picture.add_child(portrait(domain.keeper(id).get("appearance", {}), 300, "KeeperLeaving"))
	box.add_child(picture)
	box.add_child(MoonUI.label("This removes " + title(domain.keeper(id)) + " from your sketchbook and empties any frame it hangs in. Your other Keepers, familiar designs and every unlocked piece stay yours."))
	box.add_child(button("Remove Keeper", "ConfirmDeleteKeeper", delete_keeper.bind(id)))

func delete_keeper(id: String) -> void:
	if feedback(domain.delete_keeper(id)): refresh()

func hang(id: String) -> void:
	var frames: Array = app.store.frames
	if frames.size() == 1:
		if feedback(domain.hang_portrait(id, frames[0].id)):
			app.close_overlay()
			app.show_page("Home")
		return
	var box: VBoxContainer = app.dialog("Choose a frame")
	for frame in frames:
		box.add_child(button(frame.name, "Frame_" + frame.id, func() -> void:
			if feedback(domain.hang_portrait(id, frame.id)):
				app.close_overlay()
				app.show_page("Home")))

func unhang(id: String) -> void:
	var frame := domain.displayed_frame(id)
	if not frame.is_empty() and feedback(domain.hang_portrait("", frame)): refresh()

# --- Editor ---------------------------------------------------------------

func editor() -> void:
	var appearance: Dictionary = draft.value.appearance
	# No friend or treasure is drawn here, and the Keepers' own layers need
	# the room: on the Moto G the editor had grown past 320 MiB.
	MoonUI.let_go()
	thumbs.begin()
	# The live preview is pinned in the action bar so it stays visible while
	# options scroll, like a portrait maker's fixed canvas.
	app.content.add_child(MoonUI.label(title(draft.value), 32, MoonUI.IVORY))
	# Three to a row: every name stays on one line, which leaves more of the
	# screen for the choices.
	var tabs := GridContainer.new()
	tabs.columns = 3
	app.content.add_child(tabs)
	for key in CATEGORIES:
		var tab_button := small_button(("• " if tab == key else "") + ("Colours" if key == "Colors" else key), "KeeperTab" + key, category.bind(key))
		tabs.add_child(tab_button)
	tabs.add_child(small_button("✦ Surprise me", "KeeperSurprise", offer_surprises))
	# Below the tabs, so that they stay where they are on every page.
	if tab == "Hair": app.content.add_child(MoonUI.label("Every piece is free to try and change.", 18, Color("bfb0cc")))
	match tab:
		"Colors": colors(appearance)
		"Name": notes_editor()
		"Looks": looks(appearance)
		"Face": face(appearance)
		_:
			for slot in CATEGORY_SLOTS[tab]: slot_choices(slot, appearance)
	if tab == "Extras" and not owns_everything(): app.atelier_view.project_card(app.content)
	action_bar(appearance)

func name_field() -> void:
	var field := LineEdit.new()
	field.name = "KeeperName"
	field.placeholder_text = "A name, if you like"
	field.max_length = MoonSaveStore.MAX_NAME
	field.text = draft.value.name
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 25)
	field.text_changed.connect(func(text: String) -> void:
		draft.value.name = text
		var heading := app.content.get_child(0) as Label
		if heading: heading.text = title(draft.value)
		write_timer.start())
	field.text_submitted.connect(func(_text: String) -> void:
		field.release_focus()
		DisplayServer.virtual_keyboard_hide()
		flush())
	app.content.add_child(field)

func owns_everything() -> bool:
	for part in domain.keepers.data.parts:
		if not domain.keepers.owned(part, domain.state.value.atelier.unlocked): return false
	return true

# One choice as a picture of this Keeper wearing it, with its name beneath.
func choice(text: String, node_name: String, action: Callable, selected: bool, wearing: Dictionary, close_up: String) -> Button:
	var result := small_button(("✓ " if selected else "") + text, node_name, action)
	result.icon = thumbs.picture(wearing, close_up)
	result.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	# Three to a row on any phone: the page's side margins, two gaps and each
	# button's own padding come off the screen's width.
	var width := minf(MoonKeeperThumbs.PICTURE.x, floorf((app.get_viewport_rect().size.x - 77.0) / 3.0) - 10.0)
	result.add_theme_constant_override("icon_max_width", int(width))
	result.add_theme_font_size_override("font_size", 18)
	result.custom_minimum_size = Vector2(width + 10.0, width * MoonKeeperThumbs.PICTURE.y / MoonKeeperThumbs.PICTURE.x + 66.0)
	result.add_theme_stylebox_override("normal", TILE_CHOSEN if selected else TILE)
	for state in ["hover", "pressed", "focus"]: result.add_theme_stylebox_override(state, TILE_CHOSEN if selected else TILE_TOUCHED)
	return result

func choice_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	app.content.add_child(grid)
	return grid

func with_part(appearance: Dictionary, slot: String, id: String) -> Dictionary:
	var result: Dictionary = appearance.duplicate(true)
	if id.is_empty(): result.parts.erase(slot)
	else: result.parts[slot] = id
	return result

# One of a row of small headings; the chosen one is gold.
func chip_button(text: String, node_name: String, action: Callable, chosen: bool) -> Button:
	var result := small_button(text, node_name, action)
	result.add_theme_font_size_override("font_size", 18)
	for state in ["normal", "hover", "pressed", "focus"]: result.add_theme_stylebox_override(state, TILE_CHOSEN if chosen else TILE)
	if chosen: result.add_theme_color_override("font_color", MoonUI.GOLD)
	return result

# Only features this catalogue has choices for.
func features(appearance: Dictionary) -> Array:
	return FEATURES.keys().filter(func(key: String) -> bool:
		match key:
			"shape": return domain.keepers.data.bases.size() > 1 or not domain.keepers.sizes_for(appearance).is_empty()
			"makeup": return not domain.keepers.cosmetic_kinds().is_empty()
		return domain.keepers.data.slots.has(key) and not domain.keepers.offered_parts(key, appearance.base).is_empty())

func face(appearance: Dictionary) -> void:
	var available := features(appearance)
	if feature not in available: feature = "eyes"
	var picker := GridContainer.new()
	picker.name = "KeeperFeatures"
	picker.columns = 5
	app.content.add_child(picker)
	for key in available: picker.add_child(chip_button(FEATURES[key], "KeeperFeature_" + key, choose_feature.bind(key), feature == key))
	match feature:
		"shape": shapes(appearance)
		"makeup": makeup(appearance)
		_: slot_choices(feature, appearance)

func shapes(appearance: Dictionary) -> void:
	if domain.keepers.data.bases.size() > 1:
		app.content.add_child(MoonUI.label("Face shape", 24, MoonUI.GOLD))
		var grid := choice_grid()
		for base in domain.keepers.data.bases:
			grid.add_child(choice(base.name, "KeeperBase_" + base.id, choose_base.bind(base.id), appearance.base == base.id, domain.keepers.reshaped(appearance, base.id), "base"))
	var sizes: Array = domain.keepers.sizes_for(appearance)
	if sizes.is_empty(): return
	app.content.add_child(MoonUI.label("Proportions", 24, MoonUI.GOLD))
	app.content.add_child(MoonUI.label("The same features, drawn smaller or larger.", 17, Color("bfb0cc")))
	var row := choice_grid()
	for size in sizes:
		var sized: Dictionary = appearance.duplicate(true)
		sized.parts = size.parts
		row.add_child(choice(size.name, "KeeperSize_" + size.id, choose_size.bind(size.id), appearance.parts == size.parts, sized, "size"))

func choose_feature(key: String) -> void:
	feature = key
	app.show_page("Atelier", true)

func choose_base(id: String) -> void:
	edit(func(appearance: Dictionary) -> void: appearance.merge(domain.keepers.reshaped(appearance, id), true))

func choose_size(id: String) -> void:
	edit(func(appearance: Dictionary) -> void: appearance.parts = domain.keepers.resized(appearance, id).parts)

func slot_choices(slot: String, appearance: Dictionary) -> void:
	var parts: Array = domain.keepers.offered_parts(slot, appearance.base)
	if parts.is_empty(): return
	var whole: bool = parts.any(func(part: Dictionary) -> bool: return part.get("whole_hairstyle", false))
	app.content.add_child(MoonUI.label("Hairstyle" if whole else SLOT_NAMES.get(slot, slot.capitalize()), 24, MoonUI.GOLD))
	var grid := choice_grid()
	# A retired piece is shown as what it draws now.
	var worn: String = domain.keepers.drawn(appearance.parts[slot]) if appearance.parts.has(slot) else ""
	if not domain.keepers.data.slots[slot].required:
		grid.add_child(choice("None", "KeeperNone_" + slot, choose_part.bind(slot, ""), worn.is_empty(), with_part(appearance, slot, ""), slot))
	var locked_names: Array = []
	for part in parts:
		var owned := domain.keepers.owned(part, domain.state.value.atelier.unlocked)
		if not owned: locked_names.append(part.name)
		grid.add_child(choice(part.name + ("" if owned else " · locked"), "KeeperPart_" + part.id, choose_part.bind(slot, part.id), worn == part.id, with_part(appearance, slot, part.id), slot))
	for locked in locked_names:
		app.content.add_child(MoonUI.label(locked + " is free to preview. Craft its keepsake once below to keep it for every Keeper and familiar.", 17))

# Saved outfits and collection looks. Face and hair shape always stay the
# Keeper's own; Undo takes any look straight back off.
func looks(appearance: Dictionary) -> void:
	var wardrobe: MoonWardrobe = app.wardrobe
	app.content.add_child(MoonUI.label("A look changes the outfit, extras and backdrop. Your Keeper's face and hair shape stay their own, and Undo takes it straight back off.", 18, Color("d8cce4")))
	own_looks(appearance)
	app.content.add_child(MoonUI.label("Your outfit rail", 24, MoonUI.GOLD))
	var shelf := MoonKeeperShelf.new(app.scroll)
	app.content.add_child(shelf)
	var rail: Array = domain.outfits()
	var keep := small_button("Save this outfit to the rail", "KeeperSaveOutfit", save_outfit, app.store.writable and domain.keeper_owned(appearance) and rail.size() < MoonWardrobe.MAX_OUTFITS)
	app.content.add_child(keep)
	if rail.is_empty(): app.content.add_child(MoonUI.label("Outfits you save here can be worn by any Keeper.", 17, Color("bfb0cc")))
	for outfit in rail:
		# A small picture of this Keeper in the outfit, so a saved outfit is
		# recognised by sight rather than by its name alone.
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		app.content.add_child(row)
		var dressed: Dictionary = appearance.duplicate(true)
		var worn: Dictionary = app.wardrobe.dress(appearance, outfit.parts, outfit.colors)
		dressed.parts = worn.parts
		dressed.colors = worn.colors
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shelf.add(holder, 96, miniature.bind(dressed, 96, "OutfitPicture_" + outfit.id))
		row.add_child(holder)
		var wear := small_button("Wear · " + str(outfit.name), "WearOutfit_" + outfit.id, wear_outfit.bind(outfit.id))
		wear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(wear)
		# Rename and Remove stack beside the picture, so the row still fits
		# the narrowest phones.
		var tools := VBoxContainer.new()
		tools.size_flags_horizontal = Control.SIZE_SHRINK_END
		tools.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(tools)
		var rename := small_button("Rename", "RenameOutfit_" + outfit.id, rename_outfit.bind(outfit.id), app.store.writable)
		var remove := small_button("Remove", "RemoveOutfit_" + outfit.id, remove_outfit.bind(outfit.id), app.store.writable)
		for button in [rename, remove]:
			button.autowrap_mode = TextServer.AUTOWRAP_OFF
			button.custom_minimum_size.x = 120
			tools.add_child(button)
	# The collection being followed comes first; the rest keep their order.
	var followed: String = app.journal.following()
	var groups: Array = wardrobe.data.collections.duplicate()
	groups.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id == followed and b.id != followed)
	for group in groups:
		app.content.add_child(MoonUI.label(group.name + (" · following" if group.id == followed else ""), 24, MoonUI.GOLD))
		var grid := GridContainer.new()
		grid.columns = 2
		app.content.add_child(grid)
		var waiting: Array = []
		for item in wardrobe.looks_in(group.id):
			var kept := wardrobe.available(item)
			if not kept: waiting.append(item)
			var label: String = ("Wear · " if kept else "○ ") + str(item.name) + (" ✧ hair" if item.has("hair") else "")
			var choice := small_button(label, "Look_" + item.id, wear_look.bind(item.id), kept)
			choice.tooltip_text = wardrobe.source_text(item)
			if kept: grid.add_child(choice)
			else:
				# Still to find: try it on in a preview (nothing changes), and
				# see how it is earned. The disabled wear button stays hidden.
				choice.visible = false
				grid.add_child(choice)
				grid.add_child(small_button("Preview · " + str(item.name), "PreviewLook_" + item.id, preview_look.bind(item.id)))
		for item in waiting:
			var how := MoonUI.label("○ %s: %s." % [item.name, wardrobe.source_text(item)], 17, Color("bfb0cc"))
			how.name = "LookHow_" + item.id
			app.content.add_child(how)
	app.content.add_child(small_button("See every collection", "KeeperCollections", app.collections_view.show_dialog))

# Whole looks this one Keeper keeps: hair, face and clothes together. Only a
# saved Keeper can keep them; wearing one here is an edit like any other.
func own_looks(appearance: Dictionary) -> void:
	var id := str(draft.value.id)
	if id.is_empty(): return
	var kept: Array = app.sketchbook.looks(id)
	app.content.add_child(MoonUI.label("Their own looks", 24, MoonUI.GOLD))
	app.content.add_child(MoonUI.label("Everything about them at once, hair and face too, to change between whenever you like." if kept.is_empty() else "Everything at once, hair and face too. Saving your Keeper still decides what they wear.", 17, Color("bfb0cc")))
	if not kept.is_empty():
		var grid := choice_grid()
		for index in kept.size():
			var tile := choice(str(kept[index].name), "WearKeptLook_%d" % index, wear.bind(kept[index].appearance), MoonSketchbook.same(kept[index].appearance, appearance), kept[index].appearance, "look")
			grid.add_child(tile)
	var already: int = app.sketchbook.kept_as(id, appearance)
	app.content.add_child(small_button("Keep this look for them" if already == -1 else "This look is kept, as “%s”" % kept[already].name, "KeepDraftLook", func() -> void:
		if feedback(app.sketchbook.keep_look(id, draft.value.appearance)): app.show_page("Atelier", true), app.store.writable and already == -1 and domain.keeper_owned(appearance) and app.sketchbook.room_for_look(id)))

func save_outfit() -> void:
	var title := "Outfit %d" % (domain.outfits().size() + 1)
	if not str(draft.value.name).strip_edges().is_empty(): title = (str(draft.value.name).strip_edges().left(30) + "’s outfit")
	if feedback(domain.save_outfit(title, draft.value.appearance)): app.show_page("Atelier", true)

func wear_outfit(id: String) -> void:
	for outfit in domain.outfits():
		if outfit.id == id:
			edit(func(appearance: Dictionary) -> void:
				var dressed: Dictionary = app.wardrobe.dress(appearance, outfit.parts, outfit.colors)
				appearance.parts = dressed.parts
				appearance.colors = dressed.colors)

func rename_outfit(id: String) -> void:
	var current := ""
	for outfit in domain.outfits():
		if outfit.id == id: current = str(outfit.name)
	var box: VBoxContainer = app.dialog("Rename this outfit", "Keep the old name")
	box.name = "OutfitRename"
	var field := LineEdit.new()
	field.name = "OutfitNameField"
	field.max_length = MoonSaveStore.MAX_NAME
	field.text = current
	field.select_all_on_focus = true
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 25)
	box.add_child(field)
	var save := MoonUI.button("Save the name", confirm_rename.bind(id, field), app.store.writable)
	save.name = "OutfitRenameSave"
	box.add_child(save)
	field.text_submitted.connect(func(_text: String) -> void: confirm_rename(id, field))

func confirm_rename(id: String, field: LineEdit) -> void:
	DisplayServer.virtual_keyboard_hide()
	var outcome: Dictionary = domain.rename_outfit(id, field.text)
	if not outcome.ok:
		app.status = outcome.message
		app.toast.text = outcome.message
		return
	app.close_overlay()
	if feedback(outcome): app.show_page("Atelier", true)

func remove_outfit(id: String) -> void:
	if feedback(domain.delete_outfit(id)): app.show_page("Atelier", true)

# A look not yet earned, on this Keeper, in a dialog. Nothing is applied or
# saved; the editor and its draft are untouched.
func preview_look(id: String) -> void:
	var item: Dictionary = app.wardrobe.look(id)
	if item.is_empty(): return
	var group: Dictionary = app.wardrobe.collection(item.collection)
	var box: VBoxContainer = app.moment(app.dialog(str(item.name), "Back to your Keeper"))
	box.name = "LookPreview"
	var holder := CenterContainer.new()
	box.add_child(holder)
	holder.add_child(portrait(app.wardrobe.apply(draft.value.appearance, item), 340, "LookPreviewPortrait"))
	box.add_child(MoonUI.label("A preview on %s. Part of %s." % [title(draft.value), group.name], 19, Color("d8cce4")))
	var how := MoonUI.label("○ " + app.wardrobe.source_text(item), 20, MoonUI.GOLD)
	how.name = "LookPreviewHow"
	box.add_child(how)
	if app.journal.following() != group.id:
		var follow := MoonUI.button("Follow " + str(group.name), follow_from_preview.bind(group.id, id), app.store.writable)
		follow.name = "LookPreviewFollow"
		box.add_child(follow)
	else:
		box.add_child(MoonUI.label("You are following this collection; Home will point the way.", 17, Color("bfb0cc")))

func follow_from_preview(collection_id: String, look_id: String) -> void:
	app.journal.follow(collection_id)
	if not app.store.save(app.state): app.status = "Saving is paused; check Settings."
	else: app.status = "Following %s. Home will suggest where to look next." % app.wardrobe.collection(collection_id).name
	preview_look(look_id)

func wear_look(id: String) -> void:
	var item: Dictionary = app.wardrobe.look(id)
	if item.is_empty() or not app.wardrobe.available(item): return
	edit(func(appearance: Dictionary) -> void:
		var dressed: Dictionary = app.wardrobe.apply(appearance, item)
		appearance.parts = dressed.parts
		appearance.colors = dressed.colors
		appearance.hair_pattern = dressed.hair_pattern)

func colors(appearance: Dictionary) -> void:
	app.content.add_child(MoonUI.label("What to colour", 24, MoonUI.GOLD))
	var picker := GridContainer.new()
	picker.columns = 4
	app.content.add_child(picker)
	for key in CHANNELS:
		var chip_button := small_button(("• " if channel == key else "") + CHANNELS[key], "KeeperChannel_" + key, choose_channel.bind(key))
		picker.add_child(chip_button)
	if channel in ["hair_primary", "hair_secondary"]:
		app.content.add_child(MoonUI.label("Hair dye", 24, MoonUI.GOLD))
		var patterns := GridContainer.new()
		patterns.columns = 2
		app.content.add_child(patterns)
		for pattern in domain.keepers.data.hair_patterns:
			patterns.add_child(small_button(("✓ " if appearance.hair_pattern == pattern else "") + PATTERN_NAMES.get(pattern, pattern.capitalize()), "KeeperPattern_" + pattern, choose_pattern.bind(pattern)))
		if appearance.hair_pattern == "solid": app.content.add_child(MoonUI.label("Choose split dye, streaks or ombré to show the second hair colour.", 17))
	app.content.add_child(MoonUI.label(("Second hair" if channel == "hair_secondary" else CHANNELS[channel]) + " colour", 24, MoonUI.GOLD))
	if channel != "skin": handy_colours(appearance)
	var swatches := GridContainer.new()
	swatches.columns = 3
	app.content.add_child(swatches)
	for id in swatch_ids(channel):
		var rgba: Array = swatch_color(id)
		var selected: bool = JSON.stringify(appearance.colors[channel]) == JSON.stringify(rgba)
		var swatch := small_button(("✓ " if selected else "    ") + swatch_name(id), "KeeperSwatch_" + channel + "_" + id, choose_color.bind(channel, rgba))
		swatch.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var chip := ColorRect.new()
		chip.color = Color(rgba[0], rgba[1], rgba[2])
		chip.position = Vector2(10, 21)
		chip.size = Vector2(20, 20)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.add_child(chip)
		swatches.add_child(swatch)
	var unfound: int = app.wandering.data.palettes.size() - app.state.value.wander.palettes.size()
	if unfound > 0:
		var hint := MoonUI.label("✧ %d more %s to discover by wandering the island and finishing Moon Journal projects." % [unfound, "colour" if unfound == 1 else "colours"], 17, Color("bfb0cc"))
		hint.name = "KeeperPaletteHint"
		app.content.add_child(hint)
	if channel in ["eye_left", "eye_right"]:
		var other := "eye_right" if channel == "eye_left" else "eye_left"
		app.content.add_child(small_button("Match " + CHANNELS[other].to_lower() + " to this", "KeeperMatchEyes", choose_color.bind(other, appearance.colors[channel])))

# The colours already on this Keeper, then those chosen lately: the two
# palettes someone matching an outfit keeps going back to.
func handy_colours(appearance: Dictionary) -> void:
	var handy: Array = []
	var seen: Array = [JSON.stringify(appearance.colors[channel])]
	for key in CHANNELS:
		if key == "skin": continue
		var written := JSON.stringify(appearance.colors[key])
		if written in seen: continue
		seen.append(written)
		handy.append(appearance.colors[key])
	for rgba in recent_colours:
		var written := JSON.stringify(rgba)
		if written in seen: continue
		seen.append(written)
		handy.append(rgba)
	if handy.is_empty(): return
	app.content.add_child(MoonUI.label("On this Keeper, or chosen lately", 17, Color("bfb0cc")))
	var row := HFlowContainer.new()
	row.name = "KeeperHandyColours"
	app.content.add_child(row)
	for index in mini(handy.size(), 8):
		var rgba: Array = handy[index]
		var chip := small_button("", "KeeperHandy_%d" % index, choose_color.bind(channel, rgba))
		chip.custom_minimum_size = Vector2(56, 56)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		for state in ["normal", "hover", "pressed"]: chip.add_theme_stylebox_override(state, MoonUI.tile_style(Color(rgba[0], rgba[1], rgba[2]), MoonUI.GOLD if state == "pressed" else Color("8a7a96")))
		row.add_child(chip)

func remember_colour(rgba: Array) -> void:
	var written := JSON.stringify(rgba)
	recent_colours = recent_colours.filter(func(kept: Array) -> bool: return JSON.stringify(kept) != written)
	recent_colours.push_front(rgba.duplicate())
	if recent_colours.size() > 8: recent_colours.pop_back()

# Starter swatches from the portrait catalog, then colours found while
# wandering (permanent, shared by every Keeper). Saves store the colour values
# themselves, so a swatch list never invalidates an existing Keeper.
func swatch_ids(key: String) -> Array:
	var earned: Array = app.wander_view.palettes(key == "skin")
	if key == "skin": return SKIN_SWATCHES.filter(func(id: String) -> bool: return domain.keepers.data.palettes.has(id)) + earned
	return domain.keepers.data.palettes.keys().filter(func(id: String) -> bool: return not id.ends_with("_skin")) + earned

func swatch_color(id: String) -> Array:
	if domain.keepers.data.palettes.has(id): return domain.keepers.data.palettes[id]
	return app.wandering.data.palettes[id].rgba

func swatch_name(id: String) -> String:
	if domain.keepers.data.palettes.has(id): return id.trim_suffix("_skin").capitalize()
	return "✧ " + app.wandering.data.palettes[id].name

func identity_field(key: String, label_text: String, hint: String) -> void:
	app.content.add_child(MoonUI.label(label_text, 20, Color("d8cce4")))
	var field := LineEdit.new()
	field.name = "KeeperIdentity_" + key
	field.placeholder_text = hint
	field.max_length = int(MoonSaveStore.IDENTITY_LIMITS[key])
	if not draft.value.has("identity"): draft.value.identity = {}
	field.text = str(draft.value.identity.get(key, ""))
	field.custom_minimum_size.y = 60
	field.add_theme_font_size_override("font_size", 22)
	field.text_changed.connect(func(text: String) -> void:
		draft.value.identity[key] = text
		write_timer.start())
	field.text_submitted.connect(func(_text: String) -> void:
		field.release_focus()
		DisplayServer.virtual_keyboard_hide()
		flush())
	app.content.add_child(field)

func notes_editor() -> void:
	app.content.add_child(MoonUI.label("Name", 24, MoonUI.GOLD))
	name_field()
	app.content.add_child(MoonUI.label("About them", 24, MoonUI.GOLD))
	app.content.add_child(MoonUI.label("Optional, and only for you. Shown beneath their portrait in the gallery.", 17))
	identity_field("title", "Title", "Keeper of the moon window")
	identity_field("pronouns", "Pronouns", "she/her, they/them, any…")
	app.content.add_child(MoonUI.label("Notes", 24, MoonUI.GOLD))
	app.content.add_child(MoonUI.label("Optional. A story, a mood or who inspired them. Only you see these.", 17))
	var notes := TextEdit.new()
	notes.name = "KeeperNotes"
	notes.placeholder_text = "Write anything, or nothing at all."
	notes.text = draft.value.notes
	notes.custom_minimum_size.y = 220
	notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notes.add_theme_font_size_override("font_size", 22)
	app.content.add_child(notes)
	var counter := MoonUI.label("%d / %d" % [notes.text.length(), MoonSaveStore.MAX_NOTES], 16, Color("bfb0cc"))
	counter.name = "KeeperNotesCount"
	app.content.add_child(counter)
	if not str(draft.value.id).is_empty():
		app.content.add_child(small_button("Save as a new Keeper", "SaveKeeperAsNew", save_as_new, domain.keeper_owned(draft.value.appearance) and app.store.writable))
		app.content.add_child(MoonUI.label("Keeps the one you opened exactly as it was, and tucks this in beside it.", 16, Color("bfb0cc")))
	notes.text_changed.connect(func() -> void:
		if not app.store.valid_notes(notes.text):
			# Refuse the overflowing edit instead of silently truncating saved words.
			var caret := mini(notes.get_caret_column(), draft.value.notes.length())
			notes.text = draft.value.notes
			notes.set_caret_column(caret)
			return
		draft.value.notes = notes.text
		counter.text = "%d / %d" % [notes.text.length(), MoonSaveStore.MAX_NOTES]
		write_timer.start())

func action_bar(appearance: Dictionary) -> void:
	var row := HBoxContainer.new()
	app.action_bar.add_child(row)
	row.add_child(preview(appearance))
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 6)
	row.add_child(controls)
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	var first := HBoxContainer.new()
	controls.add_child(first)
	first.add_child(small_button("Undo", "KeeperUndo", undo, not draft.history.is_empty()))
	first.add_child(small_button("Redo", "KeeperRedo", redo, not draft.undone.is_empty()))
	var between := HBoxContainer.new()
	controls.add_child(between)
	between.add_child(small_button("Compare", "KeeperCompare", compare))
	between.add_child(small_button("Start over", "KeeperReset", reset_appearance))
	var second := HBoxContainer.new()
	controls.add_child(second)
	var owned := domain.keeper_owned(appearance)
	second.add_child(small_button("Save Keeper", "SaveKeeper", save, owned and app.store.writable))
	second.add_child(small_button("Cancel", "CancelKeeper", request_leave.bind("Atelier")))
	# Three rows beside the portrait take no more height than the portrait.
	for line in controls.get_children():
		for control in line.get_children(): control.custom_minimum_size.y = 56
	if not owned: app.content.add_child(MoonUI.label("This preview includes a locked piece. Craft it or remove it before saving.", 20, MoonUI.GOLD))

# The pinned preview: the whole portrait, or the face while the face is being
# changed. A tap switches between the two.
func close_preview() -> bool:
	return flipped != (tab == "Face" or (tab == "Colors" and channel in ["skin", "eye_left", "eye_right", "lip"]))

func preview(appearance: Dictionary) -> Button:
	var opener := button("", "KeeperPreviewZoom", func() -> void:
		flipped = not flipped
		app.show_page("Atelier", true))
	opener.tooltip_text = "Show the whole portrait" if close_preview() else "Look closer"
	opener.flat = true
	opener.clip_contents = true
	opener.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	for state in ["normal", "hover", "pressed", "focus", "disabled"]: opener.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var view := portrait(appearance, 176, "KeeperPreview")
	opener.custom_minimum_size = view.custom_minimum_size
	if close_preview():
		var factor: float = opener.custom_minimum_size.y / CLOSE_UP.size.y
		view.custom_minimum_size = MoonKeeperThumbs.FRAME * factor
		view.position = -CLOSE_UP.position * factor
	view.size = view.custom_minimum_size
	opener.add_child(view)
	return opener

func category(key: String) -> void:
	tab = key
	flipped = false
	app.show_page("Atelier", true)

func choose_channel(key: String) -> void:
	channel = key
	flipped = false
	app.show_page("Atelier", true)

# Optional makeup: one kind at a time (its style, strength and colour), so
# the page stays short. None is the default, and None takes it off entirely.
func makeup(appearance: Dictionary) -> void:
	var kinds: Array = domain.keepers.cosmetic_kinds()
	if makeup_kind not in kinds: makeup_kind = kinds[0]
	var definitions: Dictionary = domain.keepers.data.cosmetics
	var worn: Dictionary = appearance.get("cosmetics", {})
	var heading := MoonUI.label("Makeup", 24, MoonUI.GOLD)
	heading.name = "KeeperMakeup"
	app.content.add_child(heading)
	app.content.add_child(MoonUI.label("Optional. Each kind has its own colour and strength.", 17, Color("bfb0cc")))
	var picker := GridContainer.new()
	picker.columns = 3
	app.content.add_child(picker)
	for kind in kinds:
		picker.add_child(chip_button(("✓ " if worn.has(kind) else "") + str(definitions[kind].name), "KeeperMakeupKind_" + kind, choose_makeup_kind.bind(kind), kind == makeup_kind))
	var current: Dictionary = worn.get(makeup_kind, {})
	var styles := choice_grid()
	styles.add_child(choice("None", "KeeperMakeupStyle_%s_none" % makeup_kind, choose_makeup.bind(makeup_kind, ""), current.is_empty(), with_makeup(appearance, makeup_kind, ""), makeup_kind))
	for style in definitions[makeup_kind].styles:
		styles.add_child(choice(str(style.name), "KeeperMakeupStyle_%s_%s" % [makeup_kind, style.id], choose_makeup.bind(makeup_kind, str(style.id)), current.get("style", "") == style.id, with_makeup(appearance, makeup_kind, str(style.id)), makeup_kind))
	if current.is_empty(): return
	if domain.keepers.cosmetic_art(makeup_kind, domain.keepers.cosmetic_style(makeup_kind, current.style), appearance).is_empty():
		var unfit := MoonUI.label("This style has no shape for the chosen %s yet. It stays chosen, and shows again with one that fits." % ("mouth" if makeup_kind == "lipstick" else "eyes"), 17, Color("e7a3c0"))
		unfit.name = "KeeperMakeupUnfit"
		app.content.add_child(unfit)
	var amounts := GridContainer.new()
	amounts.columns = 3
	app.content.add_child(amounts)
	for entry in MAKEUP_AMOUNTS:
		amounts.add_child(small_button(("✓ " if is_equal_approx(float(current.amount), entry[1]) else "") + entry[0], "KeeperMakeupAmount_%s_%s" % [makeup_kind, entry[0]], choose_makeup_amount.bind(makeup_kind, entry[1])))
	var swatches := GridContainer.new()
	swatches.columns = 3
	app.content.add_child(swatches)
	for id in swatch_ids("lip"):
		var rgba: Array = swatch_color(id)
		var selected: bool = JSON.stringify(current.color) == JSON.stringify(rgba)
		var swatch := small_button(("✓ " if selected else "    ") + swatch_name(id), "KeeperMakeupColour_%s_%s" % [makeup_kind, id], choose_makeup_color.bind(makeup_kind, rgba))
		swatch.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var chip := ColorRect.new()
		chip.color = Color(rgba[0], rgba[1], rgba[2])
		chip.position = Vector2(10, 21)
		chip.size = Vector2(20, 20)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.add_child(chip)
		swatches.add_child(swatch)

func choose_makeup_kind(kind: String) -> void:
	makeup_kind = kind
	app.show_page("Atelier", true)

func choose_makeup(kind: String, style_id: String) -> void:
	edit(func(appearance: Dictionary) -> void:
		var made_up := with_makeup(appearance, kind, style_id)
		appearance.erase("cosmetics")
		appearance.merge(made_up, true))

func with_makeup(appearance: Dictionary, kind: String, style_id: String) -> Dictionary:
	var result: Dictionary = appearance.duplicate(true)
	var worn: Dictionary = result.get("cosmetics", {})
	if style_id.is_empty(): worn.erase(kind)
	else:
		var before: Dictionary = worn.get(kind, {})
		worn[kind] = {"style": style_id, "color": before.get("color", domain.keepers.data.cosmetics[kind].default_color).duplicate(), "amount": before.get("amount", 0.65)}
	# No makeup at all leaves no trace in the recipe: the legacy appearance.
	if worn.is_empty(): result.erase("cosmetics")
	else: result["cosmetics"] = worn
	return result

func choose_makeup_amount(kind: String, amount: float) -> void:
	edit(func(appearance: Dictionary) -> void:
		if appearance.get("cosmetics", {}).has(kind): appearance.cosmetics[kind].amount = amount)

func choose_makeup_color(kind: String, rgba: Array) -> void:
	remember_colour(rgba)
	edit(func(appearance: Dictionary) -> void:
		if appearance.get("cosmetics", {}).has(kind): appearance.cosmetics[kind].color = rgba.duplicate())

func edit(mutate: Callable) -> void:
	var appearance: Dictionary = draft.value.appearance.duplicate(true)
	mutate.call(appearance)
	draft.change(appearance)
	flush()
	app.audio.play_cue("select")
	app.show_page("Atelier", true)

func choose_part(slot: String, id: String) -> void:
	edit(func(appearance: Dictionary) -> void:
		if id.is_empty(): appearance.parts.erase(slot)
		else: appearance.parts[slot] = id)

func choose_color(key: String, rgba: Array) -> void:
	remember_colour(rgba)
	edit(func(appearance: Dictionary) -> void: appearance.colors[key] = rgba.duplicate())

func choose_pattern(pattern: String) -> void:
	edit(func(appearance: Dictionary) -> void: appearance.hair_pattern = pattern)

# A handful of looks to choose from, rather than one to take or undo.
# Nothing changes until one is tapped, and Undo takes it back off.
func offer_surprises() -> void:
	surprises.clear()
	for index in 4: surprises.append(surprised(draft.value.appearance, surprise_scope))
	show_surprises()

func show_surprises() -> void:
	var box: VBoxContainer = app.dialog("Surprise me", "Keep it as it is")
	box.name = "SurpriseDialog"
	var scopes := GridContainer.new()
	scopes.columns = 3
	box.add_child(scopes)
	for key in SURPRISES:
		scopes.add_child(chip_button(SURPRISES[key].name, "SurpriseScope_" + key, func() -> void:
			surprise_scope = key
			offer_surprises(), key == surprise_scope))
	scopes.add_child(small_button("✦ Others", "SurpriseAgain", offer_surprises))
	var room: Vector2 = app.get_viewport_rect().size - Vector2(app.safe.left + app.safe.right, app.safe.top + app.safe.bottom)
	var height: float = minf((room.x - 70.0) * 0.5 / 0.8, (room.y - 420.0) * 0.5)
	var grid := GridContainer.new()
	grid.columns = 2
	box.add_child(grid)
	for index in surprises.size():
		var pick := MoonUI.button("", func() -> void:
			app.close_overlay()
			wear(surprises[index]))
		pick.name = "SurprisePick_%d" % index
		var picture := portrait(surprises[index], height, "SurprisePicture_%d" % index)
		var middle := CenterContainer.new()
		middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		middle.add_child(picture)
		pick.custom_minimum_size = Vector2(0, height + 12.0)
		pick.add_child(middle)
		grid.add_child(pick)

# One surprise of everything, put straight on.
func surprise() -> void:
	wear(surprised(draft.value.appearance, "all"))

# A random look from owned, compatible pieces and the palette, touching only
# what the scope names. Never grants or spends anything.
func surprised(from: Dictionary, scope: String = "all", rng: RandomNumberGenerator = null) -> Dictionary:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	for attempt in 12:
		var result := roll(from, scope, rng)
		if domain.keeper_owned(result) and JSON.stringify(result) != JSON.stringify(from): return result
	return from.duplicate(true)

func roll(from: Dictionary, scope: String, rng: RandomNumberGenerator) -> Dictionary:
	var data: Dictionary = domain.keepers.data
	var unlocked: Array = domain.state.value.atelier.unlocked
	var all := scope == "all"
	var slots: Array = data.slots.keys() if all else SURPRISES[scope].slots
	var appearance: Dictionary = from.duplicate(true)
	if all: appearance.base = data.bases[rng.randi_range(0, data.bases.size() - 1)].id
	var parts: Dictionary = {} if all else appearance.parts.duplicate()
	for slot in slots: parts.erase(slot)
	for slot in data.slots:
		if slot not in slots: continue
		# A hairstyle painted whole needs no side locks or fringe over it.
		if slot in ["front_hair", "fringe"] and domain.keepers.entry("parts", str(parts.get("rear_hair", ""))).get("whole_hairstyle", false): continue
		var choices: Array = domain.keepers.offered_parts(slot, appearance.base).filter(func(part: Dictionary) -> bool: return domain.keepers.owned(part, unlocked))
		if choices.is_empty(): continue
		# Optional extras appear sometimes, so results stay readable.
		var chance: float = 1.0 if data.slots[slot].required or slot in ["rear_hair", "front_hair", "facial_shading"] else (0.6 if slot == "fringe" else 0.3)
		if rng.randf() < chance: parts[slot] = choices[rng.randi_range(0, choices.size() - 1)].id
	for slot in parts.keys():
		for excluded in domain.keepers.entry("parts", str(parts.get(slot, ""))).get("excludes", []):
			for other in parts.keys():
				if parts[other] == excluded and (all or other in slots): parts.erase(other)
	appearance.parts = parts
	if all or scope in ["hair", "colors"]: appearance.hair_pattern = data.hair_patterns[rng.randi_range(0, data.hair_patterns.size() - 1)]
	for key in CHANNELS if all else SURPRISES[scope].colors:
		var ids := swatch_ids(key)
		appearance.colors[key] = swatch_color(ids[rng.randi_range(0, ids.size() - 1)]).duplicate()
	if (all or "eye_left" in SURPRISES[scope].colors) and rng.randf() < 0.7: appearance.colors.eye_right = appearance.colors.eye_left.duplicate()
	if all or scope == "face": surprise_makeup(rng, appearance)
	return appearance

# Makeup sometimes, never all of it every time, and only styles that fit.
func surprise_makeup(rng: RandomNumberGenerator, appearance: Dictionary) -> void:
	appearance.erase("cosmetics")
	if rng.randf() < 0.5: return
	var worn := {}
	var tints := swatch_ids("lip")
	for kind in domain.keepers.cosmetic_kinds():
		if rng.randf() < 0.5: continue
		var styles: Array = domain.keepers.data.cosmetics[kind].styles.filter(func(style: Dictionary) -> bool: return not domain.keepers.cosmetic_art(kind, style, appearance).is_empty())
		if styles.is_empty(): continue
		# Liner and lashes keep their own dark colour; the rest may be playful.
		var colour: Array = domain.keepers.data.cosmetics[kind].default_color if kind in ["liner", "lashes"] else swatch_color(tints[rng.randi_range(0, tints.size() - 1)])
		worn[kind] = {"style": styles[rng.randi_range(0, styles.size() - 1)].id, "color": colour.duplicate(), "amount": MAKEUP_AMOUNTS[rng.randi_range(0, 1)][1]}
	if not worn.is_empty(): appearance["cosmetics"] = worn

func undo() -> void:
	# Undo appearance only; typed names/notes stay as written.
	if draft.history.is_empty(): return
	draft.undone.append({"appearance": draft.value.appearance.duplicate(true)})
	draft.value.appearance = draft.history.pop_back().appearance
	flush()
	app.show_page("Atelier", true)

func redo() -> void:
	if draft.undone.is_empty(): return
	draft.history.append(draft.value.duplicate(true))
	draft.value.appearance = draft.undone.pop_back().appearance
	flush()
	app.show_page("Atelier", true)

# --- Two looks side by side --------------------------------------------------

# What the sketch is measured against: a look set aside, or else the Keeper
# as last saved, or the plain Keeper a new one starts from.
func other_look() -> Dictionary:
	if not draft.aside.is_empty(): return draft.aside
	var kept: Dictionary = domain.keeper(str(draft.value.id)).get("appearance", {})
	return kept if not kept.is_empty() else domain.keepers.default_appearance()

func compare() -> void:
	var box: VBoxContainer = app.moment(app.dialog("Which do you like?", "Keep sketching"))
	box.name = "CompareLooks"
	var row := HBoxContainer.new()
	box.add_child(row)
	var other := other_look()
	var height: float = minf((app.get_viewport_rect().size.x - 70.0) * 0.5 / 0.8, 420.0)
	var beside := "Set aside" if not draft.aside.is_empty() else ("Last saved" if not str(draft.value.id).is_empty() else "Where you began")
	for side in [[beside, other, "CompareOther"], ["Now", draft.value.appearance, "CompareSketch"]]:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(column)
		var heading := MoonUI.label(side[0], 20, MoonUI.GOLD)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(heading)
		var holder := CenterContainer.new()
		column.add_child(holder)
		holder.add_child(portrait(side[1], height, side[2]))
	var same: bool = JSON.stringify(other) == JSON.stringify(draft.value.appearance)
	var choices := HBoxContainer.new()
	box.add_child(choices)
	choices.add_child(small_button("Go back to this", "CompareBack", func() -> void:
		app.close_overlay()
		wear(other), not same))
	choices.add_child(small_button("Set this aside", "CompareAside", func() -> void:
		draft.aside = draft.value.appearance.duplicate(true)
		app.status = "Set aside. Carry on, and Compare will show the two together."
		app.close_overlay()
		app.show_page("Atelier", true)))
	box.add_child(MoonUI.label("Going back is a change like any other: Undo returns to now.", 17, Color("bfb0cc")))

# Puts a whole look on the sketch, as one change.
func wear(look: Dictionary) -> void:
	edit(func(appearance: Dictionary) -> void:
		appearance.clear()
		appearance.merge(look.duplicate(true)))

func reset_appearance() -> void:
	draft.change(domain.keepers.default_appearance())
	flush()
	app.show_page("Atelier", true)

# The sketch as a Keeper of its own; the one that was opened is untouched.
func save_as_new() -> void:
	var source := str(draft.value.id)
	draft.value.id = ""
	if str(draft.value.name) == str(domain.keeper(source).get("name", "")) and not str(draft.value.name).is_empty(): draft.value.name = str(draft.value.name).left(33) + " (new)"
	save()
	# Refused (a full sketchbook, for one): still the same Keeper's sketch.
	if not draft.value.is_empty(): draft.value.id = source

func save(destination: String = "Atelier") -> void:
	var first_time: bool = str(draft.value.id).is_empty()
	var outcome := domain.save_keeper(draft.value.id, draft.value.name, draft.value.notes, draft.value.appearance, int(draft.value.revision) if not draft.value.id.is_empty() else -1, draft.value.get("identity", {}))
	if feedback(outcome):
		draft.discard()
		app.close_overlay()
		app.show_page(destination)
		# Someone new: meet them properly, with what can be done next.
		if first_time and destination == "Atelier":
			var page: int = app.sketchbook_view.joining
			app.sketchbook_view.joined(str(outcome.id))
			view(str(outcome.id), app.sketchbook_view.show_page.bind(page) if page != -1 else Callable())
		app.sketchbook_view.joining = -1

func request_leave(destination: String) -> void:
	flush()
	if not draft.dirty():
		leave(destination)
		return
	var box: VBoxContainer = app.moment(app.dialog("Keep this Keeper?", "Keep editing"))
	box.add_child(MoonUI.label("These changes are not saved yet. Your last saved Keeper stays as it was unless you save."))
	box.add_child(button("Save and leave", "SaveKeeperAndLeave", save.bind(destination), domain.keeper_owned(draft.value.appearance) and app.store.writable))
	box.add_child(button("Discard these edits", "DiscardKeeperEdits", leave.bind(destination)))

func leave(destination: String) -> void:
	app.sketchbook_view.joining = -1
	draft.discard()
	app.close_overlay()
	app.show_page(destination)
