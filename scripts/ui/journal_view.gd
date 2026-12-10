class_name MoonJournalView
extends RefCounted

# The Moon Journal page: optional projects with flexible ideas. It shows what
# is already true, never what is wrong, and finishing is always the player's
# choice.

var app
var domain: MoonJournal

func _init(host, journal: MoonJournal) -> void:
	app = host
	domain = journal

func entry_text() -> String:
	var ready := domain.ready_count()
	var tales: int = 0 if app.tales_view == null else app.tales_view.ready_count() + app.tales.data.tales.filter(func(item: Dictionary) -> bool: return app.tales.available(item.id)).size()
	# Short enough for the narrowest phones (page_width_test, 540 px).
	var noun := "tale" if tales == 1 else "tales"
	if ready > 0 and tales > 0: return "Moon Journal · %d ready, %d %s" % [ready, tales, noun]
	if ready > 0: return "Moon Journal · %d ready to finish" % ready
	if tales > 0: return "Moon Journal · %d %s to tell" % [tales, noun]
	return "Moon Journal · creative projects"

func render() -> void:
	var shown := domain.visible_projects()
	var finished: int = domain.record().done.size()
	app.heading("Moon Journal", "Little projects, whenever you feel like one. Finish any of them in your own way; nothing expires. %d finished." % finished)
	var shelf := MoonUI.button("Collections · looks, colours & more", app.show_page.bind("Collections"))
	shelf.name = "OpenCollections"
	app.content.add_child(shelf)
	app.tales_view.section()
	if not domain.data.projects.is_empty():
		var projects := MoonUI.label("Projects", 26, MoonUI.GOLD)
		projects.name = "JournalProjects"
		app.content.add_child(projects)
	# Ready first, then in progress, then finished.
	# Little projects first, then the longer dreams, each ready-first.
	for dreams in [false, true]:
		var order: Array = shown.filter(func(item: Dictionary) -> bool: return item.get("aspiration", false) == dreams)
		if order.is_empty(): continue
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

func rank(item: Dictionary) -> int:
	if domain.done(item.id): return 2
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
	text.add_child(MoonUI.label(item.done_text if finished else item.blurb, 18, Color("d8cce4")))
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
	box.name = "ProjectDialog"
	var art := MoonUI.image(item.icon, Vector2(0, 150))
	box.add_child(art)
	box.add_child(MoonUI.label(item.done_text, 21))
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
	var swatch := ColorRect.new()
	swatch.name = "ProjectSwatch"
	swatch.mouse_filter = Control.MOUSE_FILTER_PASS
	swatch.color = Color(rgba[0], rgba[1], rgba[2], 1.0)
	swatch.custom_minimum_size = Vector2(0, 40)
	box.add_child(swatch)
	var keepers: Array = app.state.value.atelier.keeper_designs
	if keepers.is_empty() or app.wandering.data.palettes[palette].get("skin", false): return
	var record: Dictionary = keepers[0]
	var look: Dictionary = record.appearance.duplicate(true)
	look.colors["cloth_primary"] = rgba.duplicate()
	var holder := CenterContainer.new()
	box.add_child(holder)
	holder.add_child(app.atelier_view.keeper_view.portrait(look, 260, "ProjectPortrait"))
	box.add_child(MoonUI.label("%s, in %s (a preview)" % [app.atelier_view.keeper_view.title(record), app.wandering.data.palettes[palette].name], 17, Color("d8cce4")))
