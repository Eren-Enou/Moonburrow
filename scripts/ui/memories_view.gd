class_name MoonMemoriesView
extends RefCounted

# The Memories side of the Moon Journal: finished tales, what the friends
# have told you, the island as you have found it, and finished projects.
# It only ever reads. Opening a memory gives nothing, spends nothing and
# changes nothing about how it went; links lead from one to the next, and
# Back retraces them.

var app
var domain: MoonWandering

func _init(host, wandering: MoonWandering) -> void:
	app = host
	domain = wandering

func count() -> int:
	return app.tales.record().done.size() + app.journal.record().done.size() + app.state.value.wander.found.size() + app.state.value.wander.notes.size()

func render() -> void:
	adventures()
	friends()
	island()
	projects()

func section(text: String, node_name: String, about: String = "") -> void:
	var title := MoonUI.label(text, 26, MoonUI.GOLD)
	title.name = node_name
	app.content.add_child(title)
	if not about.is_empty(): app.content.add_child(MoonUI.label(about, 17, Color("bfb0cc")))

func adventures() -> void:
	var told: Array = app.tales.data.tales.filter(func(item: Dictionary) -> bool: return app.tales.done(item.id))
	section("Adventures together", "MemoryTales", "" if not told.is_empty() else "None yet. When a Familiar Tale ends, it is kept here the way you told it.")
	for item in told: app.tales_view.card(item)

func friends() -> void:
	var home: Array = app.state.value.familiars
	section("What you know of your friends", "MemoryFriends", "" if not home.is_empty() else "Nobody has moved in yet. Their stories will be kept here when they do.")
	if home.is_empty(): return
	var grid := GridContainer.new()
	grid.columns = 4
	app.content.add_child(grid)
	for familiar in app.catalog.section("familiars"):
		if familiar.id not in home: continue
		var heard: Vector2i = stories(familiar.id)
		tile(grid, "MemoryFriend_" + familiar.id, familiar.portrait, str(familiar.name), "%d of %d" % [heard.x, heard.y], 4, app.show_profile.bind(str(familiar.id)))

# Stories heard about this friend, of all there are.
func stories(familiar_id: String) -> Vector2i:
	var about: Array = domain.data.notes.filter(func(entry: Dictionary) -> bool: return entry.familiar == familiar_id)
	return Vector2i(about.filter(func(entry: Dictionary) -> bool: return entry.id in app.state.value.wander.notes).size(), about.size())

func island() -> void:
	var known: Array = domain.data.locations.filter(func(place: Dictionary) -> bool: return domain.progress(place.id).x > 0)
	section("The island, as you found it", "MemoryIsland", "" if not known.is_empty() else "Nothing found yet. Anything you notice while wandering is kept here, picture and all.")
	var pages: int = domain.story_pages().size()
	if pages > 0:
		var story := MoonUI.button("The island's story · %d of %d pages" % [pages, domain.story_total()], app.wander_view.show_story)
		story.name = "MemoryStory"
		app.content.add_child(story)
	if known.is_empty(): return
	var grid := GridContainer.new()
	grid.columns = 2
	app.content.add_child(grid)
	for place in known:
		var found: Vector2i = domain.progress(place.id)
		var made := tile(grid, "MemoryPlace_" + place.id, "", str(place.name), "%d of %d found" % [found.x, found.y], 2, album.bind(str(place.id)))
		var view: TextureRect = made.get_meta("picture")
		view.texture = app.wander_view.scene_texture(place)
		view.self_modulate = Color(place.tint)
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED

func projects() -> void:
	var finished: Array = app.journal.data.projects.filter(func(item: Dictionary) -> bool: return app.journal.done(item.id))
	section("Finished pages", "MemoryProjects", "" if not finished.is_empty() else "No projects finished yet. There is no hurry about it.")
	for item in finished: app.journal_view.card(item)

# One picture to tap, with a name and a small line under it.
func tile(grid: GridContainer, node_name: String, art: String, name_text: String, small: String, across: int, action: Callable) -> Button:
	var width := floorf((app.get_viewport_rect().size.x - 60.0 - 8.0 * (across - 1)) / across)
	var result := MoonUI.button("", action)
	result.name = node_name
	result.tooltip_text = name_text
	result.clip_contents = true
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(result)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	column.add_theme_constant_override("separation", 0)
	result.add_child(column)
	var height := width * (0.62 if across == 2 else 0.78)
	var picture := MoonUI.image(art, Vector2(0, height)) if not art.is_empty() else TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.custom_minimum_size = Vector2(0, height)
	picture.clip_contents = true
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture)
	result.set_meta("picture", picture)
	var lines := 12.0 + height
	for part in [[name_text, 17, MoonUI.IVORY], [small, 14, Color("bfb0cc")]]:
		if str(part[0]).is_empty(): continue
		var text := MoonUI.label(part[0], part[1], part[2])
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Three across, a find's name often needs a second line; every tile
		# in that grid keeps room for it, so the rows stay level.
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if across == 3 else TextServer.AUTOWRAP_OFF
		if across == 3:
			text.max_lines_visible = 2
			# The few names that would need a third line are set smaller, so
			# no name is ever cut short.
			var size := text.get_theme_font_size("font_size")
			var font := text.get_theme_font("font")
			while size > 13 and font.get_multiline_string_size(name_text, HORIZONTAL_ALIGNMENT_CENTER, width - 14.0, size).y > font.get_height(size) * 2.5: size -= 1
			text.add_theme_font_size_override("font_size", size)
			text.custom_minimum_size = Vector2(width - 14.0, 60)
			text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if across != 3: text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(text)
		lines += text.get_combined_minimum_size().y
	result.custom_minimum_size.y = maxf(lines + 4.0, 56.0)
	return result

# --- Discoveries -----------------------------------------------------------

# Everything found at one place. What is still out there is a number, never
# a name: the place keeps its secrets.
func album(place_id: String, back: Callable = Callable()) -> void:
	var place := domain.location(place_id)
	var found: Array = place.points.filter(func(entry: Dictionary) -> bool: return domain.found(entry.id))
	var box: VBoxContainer = app.linked(place.name, back, "Close the album")
	box.name = "PlaceAlbum"
	box.add_child(MoonUI.label(place.blurb, 18, Color("d8cce4")))
	var grid := GridContainer.new()
	grid.columns = 3
	box.add_child(grid)
	for entry in found:
		tile(grid, "MemoryFind_" + entry.id, str(entry.icon), str(entry.name), "", 3, look_back.bind(str(entry.id), album.bind(place_id, back)))
	var left: int = place.points.size() - found.size()
	if left > 0: box.add_child(MoonUI.label("%d more still out there, for whenever you wander by." % left, 17, Color("bfb0cc")))
	link(box, "Wander there", "AlbumVisit", func() -> void:
		app.close_overlay()
		app.wander_view.visit(place_id))

# One discovery again, with the one before and the one after.
func look_back(point_id: String, back: Callable = Callable()) -> void:
	var entry := domain.point(point_id)
	var place := domain.location_of(point_id)
	if entry.is_empty() or not domain.found(point_id): return
	app.audio.play_cue("page")
	var box: VBoxContainer = app.moment(app.linked(entry.name, back, "Close"))
	box.name = "FindMemory"
	app.wander_view.find_stage(box, entry)
	box.add_child(MoonUI.passage(entry.text, 21))
	var reward: Dictionary = entry.get("reward", {})
	var links := row_of(box)
	if reward.has("note"):
		var told := domain.note(str(reward.note))
		if not told.is_empty() and told.familiar in app.state.value.familiars:
			link(links, "About " + str(app.catalog.find_entry("familiars", told.familiar).name), "MemoryToFriend", app.show_profile.bind(str(told.familiar), look_back.bind(point_id, back)))
	if reward.has("palette"):
		link(links, "Wear %s" % domain.data.palettes[reward.palette].name, "MemoryToAtelier", func() -> void:
			app.close_overlay()
			app.go_to("Atelier"))
	var others: Array = place.points.filter(func(other: Dictionary) -> bool: return domain.found(other.id))
	if others.size() < 2: return
	var at := others.find(entry)
	var steps := HBoxContainer.new()
	box.add_child(steps)
	link(steps, "‹ Before", "FindBefore", look_back.bind(str(others[(at - 1 + others.size()) % others.size()].id), back))
	var where := MoonUI.label("%d of %d" % [at + 1, others.size()], 18, Color("bfb0cc"))
	where.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	where.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	where.size_flags_vertical = Control.SIZE_EXPAND_FILL
	steps.add_child(where)
	link(steps, "After ›", "FindAfter", look_back.bind(str(others[(at + 1) % others.size()].id), back))

# --- Links -----------------------------------------------------------------

func row_of(box: Control) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	box.add_child(row)
	return row

func link(parent: Control, text: String, node_name: String, action: Callable) -> Button:
	var result := MoonUI.button(text, action)
	result.name = node_name
	result.custom_minimum_size = Vector2(0, 56)
	result.add_theme_font_size_override("font_size", 18)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(result)
	return result
