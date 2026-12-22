class_name MoonJournalView
extends RefCounted

# The Moon Journal page: optional projects with flexible ideas. It shows what
# is already true, never what is wrong, and finishing is always the player's
# choice.

var app
var domain: MoonJournal
# "now" for what is open, "memories" for what is finished.
var tab := "now"
# A card to bring into view once the page is drawn.
var wanted := ""

func _init(host, journal: MoonJournal) -> void:
	app = host
	domain = journal

func entry_text() -> String:
	var ready := domain.ready_count()
	var tales: int = 0 if app.tales_view == null else app.tales_view.ready_count() + app.tales.data.tales.filter(func(item: Dictionary) -> bool: return app.tales.available(item.id)).size()
	# Beneath the journal's name, in half the width of the screen.
	var noun := "tale" if tales == 1 else "tales"
	if ready > 0 and tales > 0: return "%d ready, %d %s" % [ready, tales, noun]
	if ready > 0: return "%d ready to finish" % ready
	if tales > 0: return "%d %s to tell" % [tales, noun]
	return "creative projects"

func render() -> void:
	var shown := domain.visible_projects()
	var remembering := tab == "memories"
	app.heading("Moon Journal", "Everything here already happened, just as you did it." if remembering else "Tales and little projects, whenever you feel like one. Nothing here expires.")
	var tabs := HBoxContainer.new()
	app.content.add_child(tabs)
	var remembered: int = app.memories_view.count()
	tabs.add_child(app.atelier_view.keeper_view.chip_button("Now", "JournalNow", switch_to.bind("now"), not remembering))
	tabs.add_child(app.atelier_view.keeper_view.chip_button("Memories" + (" · %d" % remembered if remembered > 0 else ""), "JournalMemories", switch_to.bind("memories"), remembering))
	if not wanted.is_empty(): bring_into_view.call_deferred()
	if remembering:
		app.memories_view.render()
		return
	var shelf := MoonUI.button("Collections · looks, colours & more", app.show_page.bind("Collections"))
	shelf.name = "OpenCollections"
	app.content.add_child(shelf)
	app.tales_view.section()
	if not domain.data.projects.is_empty():
		var projects := MoonUI.label("Projects", 26, MoonUI.GOLD)
		projects.name = "JournalProjects"
		app.content.add_child(projects)
	# Ready first, then in progress; finished ones are in Memories.
	# Little projects first, then the longer dreams, each ready-first.
	for dreams in [false, true]:
		var order: Array = shown.filter(func(item: Dictionary) -> bool: return item.get("aspiration", false) == dreams)
		if order.is_empty(): continue
		order = order.filter(func(item: Dictionary) -> bool: return not domain.done(item.id))
		if order.is_empty():
			if not dreams: app.content.add_child(MoonUI.label("Every page so far is finished. They are all in Memories.", 18, Color("d8cce4")))
			continue
		order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank(a) < rank(b))
		if dreams:
			var title := MoonUI.label("Longer dreams", 26, MoonUI.GOLD)
			title.name = "LongerDreams"
			app.content.add_child(title)
			app.content.add_child(MoonUI.label("Bigger things to work toward over many visits, if you feel like it. Any two ideas still do.", 17, Color("bfb0cc")))
		for item in order: card(item)
	var waiting: int = domain.data.projects.size() - shown.size()
	if waiting > 0:
		app.content.add_child(MoonUI.label("%d more pages fill in as friends arrive." % waiting, 18, Color("bfb0cc")))

func switch_to(side: String) -> void:
	tab = side
	app.show_page("Journal")

func open_memories() -> void:
	wanted = "Top"
	tab = "memories"
	app.show_page("Journal")

# The card for a project or a tale, on whichever side of the journal it is.
func open_at(id: String) -> void:
	wanted = "Journal"
	if not domain.project(id).is_empty():
		wanted = "Project_" + id
		tab = "memories" if domain.done(id) else "now"
	elif not app.tales.tale(id).is_empty():
		wanted = "Tale_" + id
		tab = "memories" if app.tales.done(id) else "now"
	else: tab = "now"
	app.show_page("Journal")

func bring_into_view() -> void:
	var target := wanted
	wanted = ""
	await app.get_tree().process_frame
	await app.get_tree().process_frame
	if app.page != "Journal": return
	var card := app.content.find_child(target, true, false) as Control
	if card != null: app.scroll.scroll_vertical += int(card.get_global_rect().position.y - app.scroll.get_global_rect().position.y) - 8

func rank(item: Dictionary) -> int:
	return 0 if domain.progress(item).ready else 1

func card(item: Dictionary) -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "Project_" + item.id
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	row.add_child(MoonUI.image(item.icon, Vector2(78, 78)))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var finished := domain.done(item.id)
	text.add_child(MoonUI.label(item.name + ("  ✦" if finished else ""), 24, MoonUI.GOLD))
	text.add_child(MoonUI.label(domain.done_text(item) if finished else item.blurb, 18, Color("d8cce4")))
	var palette: Dictionary = MoonWandering.shared_data().palettes[item.reward.palette]
	if finished:
		var light := MoonSanctuary.atmosphere_for(item.id)
		var kept := MoonUI.label("Yours to keep: the Keeper colour " + str(palette.name) + ("" if light.is_empty() else " and the atmosphere " + str(light.name)), 17, Color("e7a3c0"))
		kept.name = "ProjectKept_" + item.id
		box.add_child(kept)
		return
	for idea in item.ideas:
		var met := domain.met(idea)
		var line := MoonUI.label(("✓ " if met else "○ ") + str(idea.text), 19, MoonUI.IVORY if met else Color("bfb0cc"))
		line.name = "Idea_%s_%d" % [item.id, item.ideas.find(idea)]
		box.add_child(line)
	var state := domain.progress(item)
	if state.ready:
		var finish := MoonUI.button("Finish · earn the colour " + str(palette.name), finish_project.bind(item.id), app.store.writable)
		finish.name = "FinishProject_" + item.id
		box.add_child(finish)
	else:
		var waiting := "A colour and a new light for the burrow wait" if not MoonSanctuary.atmosphere_for(item.id).is_empty() else "A colour waits"
		box.add_child(MoonUI.label("Any %d of these, in any way you like. %s at the end." % [int(item.need), waiting], 17, Color("bfb0cc")))

func finish_project(id: String) -> void:
	var result := domain.finish(id)
	if not result.ok:
		app.status = result.message
		app.toast.text = result.message
		return
	result["cue"] = "discovery"
	app.act(result)
	var item := domain.project(id)
	var box: VBoxContainer = app.moment(app.dialog(item.name, "Back to the journal"))
	app.memories_view.link(box, "See it in your memories", "ProjectToMemories", func() -> void:
		app.close_overlay()
		open_at(id))
	box.name = "ProjectDialog"
	var art := MoonUI.image(item.icon, Vector2(0, 150))
	box.add_child(art)
	if not str(result.text).is_empty(): box.add_child(MoonUI.label(str(result.text), 21))
	for line in result.rewards:
		var reward := MoonUI.label("✦ " + line, 19, MoonUI.GOLD)
		reward.name = "ProjectReward"
		box.add_child(reward)
	reward_preview(box, str(item.reward.get("palette", "")))
	box.add_child(MoonUI.label("Try the colour on any Keeper in the Atelier" + ("; choose the light in Decor." if not MoonSanctuary.atmosphere_for(id).is_empty() else "."), 17, Color("bfb0cc")))
	app.effects.reveal(art)

# The new colour, shown rather than named: a swatch, and the player's first
# Keeper wearing it (a preview only; nothing on the Keeper changes).
func reward_preview(box: VBoxContainer, palette: String) -> void:
	if palette.is_empty() or not app.wandering.data.palettes.has(palette): return
	var rgba: Array = app.wandering.data.palettes[palette].rgba
	# A small sample with its name: a bare band of colour looked like a mistake.
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(row)
	var swatch := Panel.new()
	swatch.name = "ProjectSwatch"
	swatch.mouse_filter = Control.MOUSE_FILTER_PASS
	swatch.add_theme_stylebox_override("panel", MoonUI.style(Color(rgba[0], rgba[1], rgba[2], 1.0), MoonUI.GOLD))
	swatch.custom_minimum_size = Vector2(72, 40)
	row.add_child(swatch)
	var its_name := MoonUI.label(str(app.wandering.data.palettes[palette].name), 19)
	its_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	its_name.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_child(its_name)
	var keepers: Array = app.state.value.atelier.keeper_designs
	if keepers.is_empty() or app.wandering.data.palettes[palette].get("skin", false): return
	var record: Dictionary = keepers[0]
	var look: Dictionary = record.appearance.duplicate(true)
	look.colors["cloth_primary"] = rgba.duplicate()
	var holder := CenterContainer.new()
	box.add_child(holder)
	holder.add_child(app.atelier_view.keeper_view.portrait(look, 260, "ProjectPortrait"))
	box.add_child(MoonUI.label("%s, in %s (a preview)" % [app.atelier_view.keeper_view.title(record), app.wandering.data.palettes[palette].name], 17, Color("d8cce4")))
