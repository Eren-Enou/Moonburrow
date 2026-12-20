class_name MoonWorkbenchView
extends Node

# The player and Hex at the workbench: two places beside the stone, three
# ways to ask, and something every time. Used by the tale itself, by "Tell it
# again" and by a visit afterwards; what may be remembered is the domain's to
# say (MoonTales, "Experiments"). The page is built once and changes in place,
# so the picture goes on moving and nothing jumps under a finger. It lives in
# the dialog it fills, and goes with it.

# A whisper is answered quietly. Both are well within the player's own level.
const SHADES := {"whisper": -5.0, "hum": -1.5, "call": 0.0}

var host: MoonTalesView
var app
var id := ""
var experiment: Dictionary
var picture: MoonWorkbenchPicture
var words: VBoxContainer
var specimens := {}
var methods := {}
var observe_button: Button
var after: HBoxContainer
var remember_button: Button
var chosen: VBoxContainer
var chosen_line: Label

func _init(view: MoonTalesView) -> void:
	host = view
	app = view.app

func domain() -> MoonTales:
	return host.domain

func visiting() -> bool:
	return not domain().active(id)

func open(tale_id: String) -> void:
	id = tale_id
	experiment = MoonExperiments.def(domain().experimenting(id))
	if experiment.is_empty():
		queue_free()
		return
	var item := domain().tale(id)
	var box: VBoxContainer = host.scene(item, "Done" if visiting() else "Not now", Callable(), 0)
	box.name = "Workbench"
	box.add_child(self)
	picture = MoonWorkbenchPicture.new(experiment, bool(app.state.value.settings.reduced_motion))
	picture.name = "WorkbenchPicture"
	picture.placing = true
	box.add_child(picture)
	words = VBoxContainer.new()
	words.name = "WorkbenchWords"
	words.add_theme_constant_override("separation", 6)
	box.add_child(words)
	var here: bool = app.store.writable or visiting()
	var things := row(box, 4, "WorkbenchSpecimens")
	specimens.clear()
	for specimen in experiment.specimens:
		var put := small(str(specimen.short), place.bind(str(specimen.id)), "Specimen_" + specimen.id, here)
		put.tooltip_text = str(specimen.name)
		put.set_meta("toggles", true)
		put.icon = MoonUI.texture(str(specimen.art))
		put.expand_icon = true
		put.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		put.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		put.custom_minimum_size.y = 108
		put.add_theme_font_size_override("font_size", 17)
		things.add_child(put)
		specimens[str(specimen.id)] = put
	var ways := row(box, 3, "WorkbenchMethods")
	methods.clear()
	for method in experiment.methods:
		var ask := small(str(method.name), encourage.bind(str(method.id)), "Method_" + method.id, here)
		ways.add_child(ask)
		methods[str(method.id)] = ask
	observe_button = MoonUI.button("Observe the stone", observe)
	observe_button.name = "ObserveStone"
	box.add_child(observe_button)
	after = HBoxContainer.new()
	after.name = "WorkbenchAfter"
	box.add_child(after)
	if not visiting():
		remember_button = small("Remember this discovery", remember, "RememberDiscovery", here)
		remember_button.custom_minimum_size.y = 62
		after.add_child(remember_button)
	var again := small("Try again", try_again, "TryAgain", here)
	again.custom_minimum_size.y = 62
	after.add_child(again)
	chosen = VBoxContainer.new()
	chosen.name = "WorkbenchChosen"
	box.add_child(chosen)
	chosen_line = MoonUI.label("", 18, MoonUI.GOLD)
	chosen_line.name = "WorkbenchChosenLine"
	chosen_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chosen.add_child(chosen_line)
	var onward := MoonUI.button("Open the notebook", open_notebook, here)
	onward.name = "OpenNotebook"
	onward.add_theme_color_override("font_color", MoonUI.GOLD)
	chosen.add_child(onward)
	var bench := domain().bench(id)
	picture.set_out(bench.beside)
	if bench.seen: show_answer({})
	elif visiting(): say([domain().format_line(id, str(item.practice.prompt))])
	elif int(bench.times) == 0: say(domain().say(id, MoonTales.as_lines(domain().stage(id).prompt)))
	refresh()

func row(box: VBoxContainer, columns: int, node_name: String) -> GridContainer:
	var made := GridContainer.new()
	made.name = node_name
	made.columns = columns
	made.add_theme_constant_override("h_separation", 8)
	box.add_child(made)
	return made

func small(text: String, action: Callable, node_name: String, enabled: bool) -> Button:
	var made := MoonUI.button(text, action, enabled)
	made.name = node_name
	made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	made.add_theme_font_size_override("font_size", 18)
	made.custom_minimum_size.y = 60
	made.add_theme_stylebox_override("normal", tight(MoonUI.PLUM, Color("56465f")))
	made.add_theme_stylebox_override("hover", tight(Color("493b58"), Color("d4bce7")))
	made.add_theme_stylebox_override("pressed", tight(Color("5b4563"), MoonUI.GOLD))
	made.add_theme_stylebox_override("disabled", tight(Color("231e2c"), Color.TRANSPARENT))
	var tick := MoonUI.label("✓", 17, MoonUI.GOLD)
	tick.name = "Tick"
	tick.autowrap_mode = TextServer.AUTOWRAP_OFF
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tick.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	tick.position = Vector2(5, 1)
	tick.hide()
	made.add_child(tick)
	return made

# Chosen things wear a gold edge and a tick, so it never rests on colour.
func mark(button: Button, on: bool) -> void:
	button.get_node("Tick").visible = on
	button.add_theme_color_override("font_color", MoonUI.GOLD if on else MoonUI.IVORY)
	button.add_theme_stylebox_override("normal", tight(Color("493b58"), MoonUI.GOLD) if on else tight(MoonUI.PLUM, Color("56465f")))

static func tight(color: Color, edge: Color) -> StyleBoxFlat:
	var made := MoonUI.style(color, edge)
	made.content_margin_left = 6
	made.content_margin_right = 6
	made.content_margin_top = 8
	made.content_margin_bottom = 8
	return made

func refresh() -> void:
	var bench := domain().bench(id)
	for specimen in experiment.specimens: mark(specimens[str(specimen.id)], str(specimen.id) in bench.beside)
	for method in experiment.methods: mark(methods[str(method.id)], str(method.id) == bench.method)
	observe_button.visible = not bench.seen
	observe_button.disabled = not domain().can_observe(id)
	after.visible = bench.seen
	var kept := domain().discovery(id, str(experiment.id)) if not visiting() else {}
	if remember_button != null and is_instance_valid(remember_button) and not visiting():
		remember_button.disabled = not app.store.writable or domain().is_kept(id)
		remember_button.text = "✓ Remembered" if domain().is_kept(id) else "Remember this discovery"
	chosen.visible = not kept.is_empty()
	# Said only while something else is on the bench.
	chosen_line.visible = not kept.is_empty() and not (bench.seen and domain().is_kept(id))
	if chosen_line.visible: chosen_line.text = "For the notebook: %s. %s" % [MoonExperiments.word(experiment, kept, "phenomenon"), MoonExperiments.word(experiment, kept, "method")]

# --- What is said --------------------------------------------------------------

func say(lines: Array, tint: Color = MoonUI.IVORY) -> void:
	clear_words()
	for line in lines: word("WorkbenchLine", str(line), 20, tint)

func clear_words() -> void:
	for child in words.get_children():
		words.remove_child(child)
		child.queue_free()

func word(node_name: String, text: String, size_of: int, tint: Color) -> void:
	if text.is_empty(): return
	var line := MoonUI.label(text, size_of, tint)
	line.name = node_name
	words.add_child(line)

func show_answer(remarks: Dictionary) -> void:
	var bench := domain().bench(id)
	var phenomenon := MoonExperiments.together(experiment, bench.beside)
	picture.answer(str(bench.method))
	clear_words()
	word("WorkbenchRemark", str(remarks.get("before", "")), 19, Color("e7a3c0"))
	word("WorkbenchPhenomenon", str(phenomenon.name), 25, MoonUI.GOLD)
	word("WorkbenchDescription", str(phenomenon.description), 19, MoonUI.IVORY)
	word("WorkbenchReaction", str(phenomenon.reaction), 19, Color("e7a3c0"))
	word("WorkbenchRemarkAfter", str(remarks.get("after", "")), 19, Color("e7a3c0"))

# --- What is done ----------------------------------------------------------------

func settle(result: Dictionary, cue: String) -> bool:
	if not result.ok:
		app.toast.text = str(result.message)
		return false
	if result.get("changed", false): host.keep()
	app.audio.play_cue(cue)
	return true

func place(specimen_id: String) -> void:
	if not settle(domain().set_beside(id, specimen_id), "place"): return
	picture.set_out(domain().bench(id).beside)
	clear_words()
	refresh()

func encourage(method_id: String) -> void:
	if not settle(domain().encourage(id, method_id), "select"): return
	picture.quiet()
	clear_words()
	refresh()

func observe() -> void:
	var result := domain().observe(id)
	if not result.ok:
		app.toast.text = str(result.message)
		return
	if result.get("changed", false): host.keep()
	var manner := str(MoonExperiments.method(experiment, str(domain().bench(id).method)).manner)
	app.audio.play_cue(str(result.phenomenon.sound), float(SHADES.get(manner, 0.0)))
	show_answer(result.remarks)
	refresh()
	in_sight(words)

func try_again() -> void:
	var result := domain().try_again(id)
	if not settle(result, "select"): return
	picture.quiet()
	say([result.remark], Color("e7a3c0"))
	refresh()

func remember() -> void:
	var result := domain().keep_discovery(id)
	if not settle(result, "page"): return
	var line := words.find_child("WorkbenchRemarkAfter", false, false)
	if line != null:
		words.remove_child(line)
		line.queue_free()
	word("WorkbenchRemarkAfter", str(result.remark), 19, Color("e7a3c0"))
	refresh()
	in_sight(chosen)

func open_notebook() -> void:
	host.go_on(id, domain().advance(id))

# Small screens: what has just changed is brought into view.
func in_sight(part: Control) -> void:
	await app.get_tree().process_frame
	await app.get_tree().process_frame
	if not is_instance_valid(part) or not part.is_inside_tree(): return
	var above: Node = part.get_parent()
	while above != null and not above is ScrollContainer: above = above.get_parent()
	if above != null: above.ensure_control_visible(part)
