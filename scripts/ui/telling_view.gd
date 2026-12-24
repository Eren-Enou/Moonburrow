class_name MoonTellingView
extends MoonTalesView

# "Tell it again": a finished tale, from its beginning, for the pleasure of
# it. The story's own dialogs over a MoonTelling, so every choice can be made
# differently. The first memory stays unless the player prefers this one.

var first: MoonTales
var told := ""
var back := Callable()
# Told to its end: the next telling starts afresh. (The view itself is kept
# until then; a button does not keep alive what it calls.)
var ended := false

func _init(host, real: MoonTales, id: String, return_to: Callable) -> void:
	super(host, MoonTelling.new(real, id))
	first = real
	told = id
	back = return_to

# Nothing here is saved.
func keep() -> bool:
	return true

func settle_in(id: String, _result: Dictionary) -> void:
	arriving = str(domain.stage(id).get("id", ""))
	if domain.stage(id).has("grown"): quiet_until = Time.get_ticks_msec() + QUIET

func begin_telling() -> void:
	var item := domain.tale(told)
	var box := scene(item, "Leave it there")
	lines(box, domain.say(told, item.opening))
	var anew: bool = first.tale(told).has("edition")
	box.add_child(MoonUI.label("This is a newer story than the one you remember. “%s” stays as it is unless you choose otherwise at the end." % first.tale(told).name if anew else "The same story, told again for its own sake. Choose as you did, or don't.", 17, Color("bfb0cc")))
	add_button(box, str(item.accept), open.bind(told), "TellingBegin_" + told)

# Leaving keeps the place until the game is closed.
func scene(item: Dictionary, footer: String, footer_action: Callable = Callable(), portrait_height: float = 206, beat_pose: String = "") -> VBoxContainer:
	if footer == "Not now": footer = "Leave it there"
	var leave := footer_action if footer_action.is_valid() else back
	var box := super(item, footer, leave, portrait_height, beat_pose)
	app.overlay.set_meta("back", leave)
	return box

func open(id: String) -> void:
	var item := domain.tale(id)
	var current := domain.stage(id)
	match str(current.get("type", "")):
		"gather":
			var box := scene(item, "Leave it there")
			lines(box, [current.title])
			box.add_child(MoonUI.label("You know this part by heart. The story goes straight past it.", 18, Color("d8cce4")))
			add_button(box, "Carry on", advance.bind(id, ""), "TellingPast_" + id)
		"give":
			var box := scene(item, "Leave it there")
			lines(box, [current.title])
			for offering in domain.offerings_ready(id):
				add_button(box, "Give %s" % MoonCatalog.one(app.catalog.find_entry("recipes", offering).name), advance.bind(id, offering), "TellingGive_%s_%s" % [id, offering])
			pass_button(box, item, current)
		_: super(id)

func go_on(id: String, result: Dictionary) -> void:
	show_result(id, result)

func show_result(id: String, result: Dictionary) -> void:
	if not result.ok:
		app.toast.text = result.message
		return
	app.audio.play_cue(str(result.get("cue", "page")))
	var item := domain.tale(id)
	if not result.get("finished", false):
		# A part that ends without a word goes straight on to the next.
		settle_in(id, result)
		if result.lines.is_empty():
			open(id)
			return
		var box := scene(item, "Leave it there")
		lines(box, result.lines)
		add_button(box, "Carry on", open.bind(id), "TellingOnward_" + id)
		return
	ended = true
	var same := JSON.stringify(tidy((domain as MoonTelling).remembered())) == JSON.stringify(tidy(first.record().done.get(id, {})))
	# What the tale made goes on living from its first telling, so that one stays.
	if item.has("redesign"): same = true
	var painting := ending_painting(id)
	var box := scene(item, "Close the book" if same else "Keep the first telling", Callable(), 0 if not painting.is_empty() else 206)
	if not painting.is_empty(): box = painted(box, painting)
	lines(box, result.lines)
	if not painting.is_empty(): pass
	elif item.has("ending_scene"): box.add_child(picture(id, str(item.ending_scene), shown_height(str(item.ending_scene), 250)))
	elif item.has("ending_picture"): box.add_child(picture(id, "", 250, str(item.ending_picture)))
	elif item.has("ending_discovery"): box.add_child(illustration(item, 250))
	if item.has("ending_keeper"): show_guest(box, domain.guest(id, str(item.ending_keeper)), "")
	if same: return
	box.add_child(MoonUI.label("Which telling shall Memories keep? Only one fits on the page, and the other is forgotten.", 18, Color("d8cce4")))
	add_button(box, "Remember it this way", remember_this, "TellingKeep_" + id)

# The same memory however it was written down.
static func tidy(memory: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(memory, "", true)) if not memory.is_empty() else {}

func remember_this() -> void:
	var result := (domain as MoonTelling).replace_memory(first)
	app.close_overlay()
	app.act(result)
	back.call()
