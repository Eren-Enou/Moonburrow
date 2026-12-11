class_name MoonSketchbookView
extends RefCounted

# Sketchbook pages, the ideas some of them begin with, and the other looks a
# Keeper keeps. All of it opens from the Atelier. Nothing here says how well
# anything was done.

var app
var domain: MoonSketchbook
# A Keeper made from a page joins that page once saved ("" heading: none).
var joining := -1

func _init(host, sketchbook: MoonSketchbook) -> void:
	app = host
	domain = sketchbook

func keeper_view() -> MoonKeeperView:
	return app.atelier_view.keeper_view

func small(text: String, node_name: String, action: Callable, enabled: bool = true) -> Button:
	return keeper_view().small_button(text, node_name, action, enabled)

func say(outcome: Dictionary) -> bool:
	return keeper_view().feedback(outcome)

# A shelf for a dialog: portraits drawn only where they can be seen.
func shelf_in(box: Control) -> MoonKeeperShelf:
	var scroller: Node = box
	while scroller != null and not scroller is ScrollContainer: scroller = scroller.get_parent()
	var shelf := MoonKeeperShelf.new(scroller)
	box.add_child(shelf)
	return shelf

# Keepers' faces, so many to a row. `press` is called with the Keeper's id.
func faces(parent: Control, shelf: MoonKeeperShelf, ids: Array, across: int, node_name: String, press: Callable, marked: Array = []) -> GridContainer:
	var grid := GridContainer.new()
	grid.name = node_name
	grid.columns = across
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	var width := floorf((app.get_viewport_rect().size.x - 92.0 - 8.0 * (across - 1)) / across)
	for id in ids:
		var record: Dictionary = app.atelier.keeper(str(id))
		if record.is_empty(): continue
		var tile := VBoxContainer.new()
		tile.add_theme_constant_override("separation", 2)
		grid.add_child(tile)
		var chosen: bool = id in marked
		var opener := MoonUI.button("", press.bind(str(id)))
		opener.name = "%s_%s" % [node_name, id]
		opener.tooltip_text = keeper_view().title(record)
		var frame := MoonUI.tile_style(Color("493b58") if chosen else Color.TRANSPARENT, MoonUI.GOLD if chosen else Color.TRANSPARENT)
		framed(tile, opener, frame)
		# A little less than the tile, so the page's edge does not cut the frame.
		var height := width * 1.25 - 14.0
		shelf.add(opener, height, keeper_view().miniature.bind(record.appearance, height, "PageFace_" + str(id)))
		tile.add_child(keeper_view().caption(("✓ " if chosen else "") + keeper_view().title(record), width, 15, MoonUI.GOLD if chosen else MoonUI.IVORY))
	return grid

# The frame goes around the picture; on the button itself it would be hidden.
func framed(tile: Control, opener: Button, frame: StyleBoxFlat) -> void:
	for state in ["normal", "hover", "pressed", "focus", "disabled"]: opener.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var edge := PanelContainer.new()
	var around: StyleBoxFlat = frame.duplicate()
	around.set_content_margin_all(4)
	edge.add_theme_stylebox_override("panel", around)
	edge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	edge.mouse_filter = Control.MOUSE_FILTER_PASS
	tile.add_child(edge)
	edge.add_child(opener)

# --- Pages ---------------------------------------------------------------

func show_pages() -> void:
	joining = -1
	var box: VBoxContainer = app.dialog("Sketchbook pages", "Back to the Atelier", back_to_atelier)
	box.name = "SketchbookPages"
	box.add_child(MoonUI.label("Gather Keepers under any heading you like. A page can begin with an idea, or with nothing at all.", 18, Color("d8cce4")))
	var starts := HBoxContainer.new()
	box.add_child(starts)
	var room: bool = app.store.writable and domain.pages().size() < MoonSketchbook.MAX_PAGES
	for button in [small("A page of your own", "NewPage", name_new_page, room), small("Find an idea", "FindIdea", show_ideas, room)]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		starts.add_child(button)
	if domain.pages().size() >= MoonSketchbook.MAX_PAGES: box.add_child(MoonUI.label("The sketchbook holds %d pages. Let one go to make room for another." % MoonSketchbook.MAX_PAGES, 16, Color("bfb0cc")))
	var shelf := shelf_in(box)
	# Open pages first; finished ones keep their order below.
	for finished in [false, true]:
		for index in domain.pages().size():
			if bool(domain.page(index).finished) == finished: page_card(box, shelf, index)

func back_to_atelier() -> void:
	app.close_overlay()
	app.show_page("Atelier", true)

func page_card(parent: Control, shelf: MoonKeeperShelf, index: int) -> void:
	var item := domain.page(index)
	var card := MoonUI.card(parent)
	card.get_parent().name = "Page_%d" % index
	card.add_child(MoonUI.label(str(item.name) + ("  ✦" if item.finished else ""), 23, MoonUI.GOLD))
	if item.keepers.is_empty(): card.add_child(MoonUI.label("Nobody here yet.", 16, Color("bfb0cc")))
	else:
		faces(card, shelf, item.keepers.slice(0, 4), 4, "PageFaces_%d" % index, func(_id: String) -> void: show_page(index))
		if item.keepers.size() > 4: card.add_child(MoonUI.label("and %d more" % (item.keepers.size() - 4), 16, Color("bfb0cc")))
	card.add_child(small("Open this page", "OpenPage_%d" % index, show_page.bind(index)))

func name_new_page() -> void:
	app.ask_name("What is this page for?", "", func(text: String) -> Dictionary: return domain.new_page(text), func(outcome: Dictionary) -> void:
		if say(outcome): show_page(int(outcome.index)), "Never mind")

func show_page(index: int) -> void:
	var item := domain.page(index)
	if item.is_empty():
		show_pages()
		return
	var box: VBoxContainer = app.linked(str(item.name), show_pages)
	box.name = "SketchbookPage"
	var idea := MoonSketchbook.prompt(str(item.prompt))
	if not idea.is_empty():
		var line := MoonUI.passage(str(idea.idea), 20, Color("e4d9ee"))
		line.name = "PageIdea"
		box.add_child(line)
	if item.keepers.is_empty():
		box.add_child(MoonUI.label("Nobody here yet. Bring in Keepers you have, or draw someone new.", 18, Color("bfb0cc")))
	else:
		faces(box, shelf_in(box), item.keepers, 2 if item.keepers.size() <= 4 else 3, "PageKeeper", func(id: String) -> void: keeper_view().view(id, show_page.bind(index)))
	var writable: bool = app.store.writable
	var add := HBoxContainer.new()
	box.add_child(add)
	for button in [small("Who is here", "PageChoose", choose_keepers.bind(index), writable and not app.state.value.atelier.keeper_designs.is_empty()), small("Draw someone for it", "PageDraw", draw_for.bind(index), writable and app.state.value.atelier.keeper_designs.size() < MoonSaveStore.MAX_KEEPERS)]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add.add_child(button)
	var tools := GridContainer.new()
	tools.columns = 2
	box.add_child(tools)
	tools.add_child(small("Open it again" if item.finished else "It is finished", "PageFinish", func() -> void:
		if say(domain.set_finished(index, not item.finished)): show_page(index), writable))
	tools.add_child(small("Change the heading", "PageRename", func() -> void:
		app.ask_name("Change the heading", str(item.name), func(text: String) -> Dictionary: return domain.rename_page(index, text), func(outcome: Dictionary) -> void:
			if say(outcome): show_page(index)), writable))
	tools.add_child(small("Let this page go", "PageRemove", confirm_remove.bind(index), writable))
	box.add_child(MoonUI.label("A page is finished when you say so, or never. Either is fine.", 16, Color("bfb0cc")))

func confirm_remove(index: int) -> void:
	var box: VBoxContainer = app.moment(app.linked("Let this page go?", show_page.bind(index)))
	box.add_child(MoonUI.label("“%s” will be gone. Everyone on it stays in your sketchbook, just as they are." % domain.page(index).name))
	box.add_child(small("Let it go", "PageRemoveSure", func() -> void:
		if say(domain.remove_page(index)): show_pages()))

func choose_keepers(index: int) -> void:
	var at := 0
	if is_instance_valid(app.overlay) and app.overlay.has_meta("choosing"): at = (app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer).scroll_vertical
	var item := domain.page(index)
	var box: VBoxContainer = app.linked("Who is on this page?", show_page.bind(index))
	box.name = "PageChooser"
	app.overlay.set_meta("choosing", true)
	box.add_child(MoonUI.label("Tap to bring someone in, or to let them step off. They can be on as many pages as you like.", 18, Color("d8cce4")))
	faces(box, shelf_in(box), app.state.value.atelier.keeper_designs.map(func(record: Dictionary) -> String: return str(record.id)), 3, "PageChoice", func(id: String) -> void:
		var outcome := domain.toggle(index, id)
		app.status = outcome.message
		if outcome.ok:
			app.audio.play_cue("select")
			choose_keepers(index)
		else: app.toast.text = outcome.message, item.keepers)
	if at > 0: box.get_parent().set_deferred("scroll_vertical", at)

# A new Keeper for this page. The page waits; it takes them in when they are
# saved, and minds nothing if they are not.
func draw_for(index: int) -> void:
	app.close_overlay()
	joining = index
	keeper_view().open_keeper("")
	if not keeper_view().editing(): joining = -1

func joined(keeper_id: String) -> void:
	var index := joining
	joining = -1
	if index == -1 or domain.page(index).is_empty() or keeper_id in domain.page(index).keepers: return
	app.status = domain.toggle(index, keeper_id).message
	app.toast.text = app.status

# --- Ideas ---------------------------------------------------------------

func show_ideas() -> void:
	var box: VBoxContainer = app.linked("An idea, if you like", show_pages)
	box.name = "SketchbookIdeas"
	box.add_child(MoonUI.label("Take one, bend it, or ignore it entirely. Nobody checks.", 18, Color("d8cce4")))
	var offered := domain.ideas(3)
	for item in offered:
		var card := MoonUI.card(box)
		card.add_child(MoonUI.label(str(MoonSketchbook.shared_data().kinds.get(item.kind, "")), 16, Color("e7a3c0")))
		card.add_child(MoonUI.label(str(item.name), 24, MoonUI.GOLD))
		card.add_child(MoonUI.passage(str(item.idea), 19, Color("e4d9ee")))
		card.add_child(small("Begin this page", "BeginIdea_" + str(item.id), func() -> void:
			var outcome := domain.new_page(str(item.name), str(item.id))
			if say(outcome): show_page(int(outcome.index)), app.store.writable))
	if offered.is_empty(): box.add_child(MoonUI.label("You have a page for every idea here. The next one is yours to think of.", 19))
	else: box.add_child(small("Others", "OtherIdeas", show_ideas))

# --- A Keeper's other looks ----------------------------------------------

# In the portrait view: the looks this Keeper keeps, a tap from being worn.
func looks_row(box: Control, record: Dictionary, back: Callable) -> void:
	var id := str(record.id)
	var kept := domain.looks(id)
	var worn := domain.kept_as(id, record.appearance)
	if not kept.is_empty():
		var title := MoonUI.label("Their looks", 20, MoonUI.GOLD)
		title.name = "KeeperLooksTitle"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(title)
		var row := HFlowContainer.new()
		row.name = "KeeperLooks"
		row.alignment = FlowContainer.ALIGNMENT_CENTER
		box.add_child(row)
		var shelf := shelf_in(box)
		for index in kept.size():
			var tile := VBoxContainer.new()
			tile.add_theme_constant_override("separation", 2)
			row.add_child(tile)
			var opener := MoonUI.button("", show_look.bind(id, index, back))
			opener.name = "KeeperLook_%d" % index
			framed(tile, opener, MoonUI.tile_style(Color.TRANSPARENT, MoonUI.GOLD if index == worn else Color.TRANSPARENT))
			shelf.add(opener, 150, keeper_view().miniature.bind(kept[index].appearance, 150, "KeeperLookPicture_%d" % index))
			tile.add_child(keeper_view().caption(("✓ " if index == worn else "") + str(kept[index].name), 124, 15, MoonUI.GOLD if index == worn else MoonUI.IVORY))
	if worn == -1:
		box.add_child(small("Keep this look for them", "KeeperKeepLook", func() -> void:
			if say(domain.keep_look(id, app.atelier.keeper(id).appearance)): keeper_view().view(id, back), app.store.writable and domain.room_for_look(id)))

func show_look(id: String, index: int, back: Callable) -> void:
	var kept := domain.looks(id)
	var here := func() -> void: keeper_view().view(id, back)
	if index >= kept.size():
		here.call()
		return
	var look: Dictionary = kept[index]
	var record: Dictionary = app.atelier.keeper(id)
	var worn := MoonSketchbook.same(look.appearance, record.appearance)
	var box: VBoxContainer = app.moment(app.linked(str(look.name), here))
	box.name = "KeeperLookView"
	var holder := CenterContainer.new()
	box.add_child(holder)
	holder.add_child(keeper_view().portrait(look.appearance, 420, "KeeperLookLarge"))
	var wear := small("They are wearing it" if worn else "Change into this", "LookWear", func() -> void:
		if say(domain.change_into(id, index)):
			app.show_page("Atelier", true)
			keeper_view().view(id, back), app.store.writable and not worn and app.atelier.keeper_owned(look.appearance))
	box.add_child(wear)
	var tools := GridContainer.new()
	tools.columns = 2
	box.add_child(tools)
	tools.add_child(small("Rename", "LookRename", func() -> void:
		app.ask_name("Name this look", str(look.name), func(text: String) -> Dictionary: return domain.rename_look(id, index, text), func(outcome: Dictionary) -> void:
			if say(outcome): show_look(id, index, back)), app.store.writable))
	tools.add_child(small("Let it go", "LookRemove", func() -> void:
		if say(domain.remove_look(id, index)): here.call(), app.store.writable))
	if not worn: box.add_child(MoonUI.label("What they wear now is kept too, so changing back is just as easy.", 16, Color("bfb0cc")))

# Which pages a Keeper is on, from their portrait.
func pages_of(id: String, back: Callable) -> void:
	var box: VBoxContainer = app.linked("Pages for " + keeper_view().title(app.atelier.keeper(id)), func() -> void: keeper_view().view(id, back))
	box.name = "KeeperPages"
	for index in domain.pages().size():
		var there: bool = id in domain.page(index).keepers
		box.add_child(small(("✓ " if there else "") + str(domain.page(index).name), "KeeperPage_%d" % index, func() -> void:
			if say(domain.toggle(index, id)): pages_of(id, back), app.store.writable))
	box.add_child(small("A new page for them", "KeeperPageNew", func() -> void:
		app.ask_name("What is this page for?", "", func(text: String) -> Dictionary: return domain.new_page(text), func(outcome: Dictionary) -> void:
			if say(outcome) and say(domain.toggle(int(outcome.index), id)): pages_of(id, back), "Never mind"), app.store.writable and domain.pages().size() < MoonSketchbook.MAX_PAGES))
