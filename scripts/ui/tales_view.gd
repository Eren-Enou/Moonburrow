class_name MoonTalesView
extends RefCounted

# Familiar Tales on the Moon Journal page, and the conversations they open
# when the player taps that familiar at Home. Every step says where to go
# next; nothing hurries the player, and "Not now" always changes nothing.

var app
var domain: MoonTales
# Familiars whose tale offer the player set aside this session, so tapping
# them again is ordinary conversation. Not saved: the offer stays in the
# journal for whenever they feel like it.
var declined: Array = []

func _init(host, tales: MoonTales) -> void:
	app = host
	domain = tales

func ready_count() -> int:
	return domain.data.tales.filter(func(item: Dictionary) -> bool: return domain.active(item.id) and domain.ready(item.id)).size()

# The journal section: tales begun, ready to begin or finished.
func section() -> void:
	var shown := domain.shown()
	if shown.is_empty() and domain.waiting_count() == 0: return
	var title := MoonUI.label("Familiar Tales", 26, MoonUI.GOLD)
	title.name = "FamiliarTales"
	app.content.add_child(title)
	app.content.add_child(MoonUI.label("Little stories with a friend, told in their own time. Wrong guesses cost nothing, and nothing expires.", 17, Color("bfb0cc")))
	shown.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank(a.id) < rank(b.id))
	for item in shown: card(item)
	var waiting := domain.waiting_count()
	if waiting > 0:
		var later := MoonUI.label("%d more %s begin as friends arrive." % [waiting, "tale" if waiting == 1 else "tales"], 18, Color("bfb0cc"))
		later.name = "TalesWaiting"
		app.content.add_child(later)

func rank(id: String) -> int:
	match domain.status(id):
		"active": return 0 if domain.ready(id) else 1
		"available": return 2
	return 3

func familiar(item: Dictionary) -> Dictionary:
	return app.catalog.find_entry("familiars", item.familiar)

func card(item: Dictionary) -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "Tale_" + item.id
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	row.add_child(MoonUI.image(familiar(item).portrait, Vector2(78, 84)))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var status := domain.status(item.id)
	text.add_child(MoonUI.label(item.name + ("  ✦" if status == "done" else ""), 24, MoonUI.GOLD))
	match status:
		"available":
			text.add_child(MoonUI.label(item.offer, 18, Color("d8cce4")))
			add_button(box, "Hear %s out" % familiar(item).name, open.bind(item.id), "TaleBegin_" + item.id)
		"done":
			text.add_child(MoonUI.label(str(item.ending.back()).format({"friends": domain.friends_phrase()}), 18, Color("d8cce4")))
			var kept := MoonUI.label("Yours to keep: " + kept_text(item), 17, Color("e7a3c0"))
			kept.name = "TaleKept_" + item.id
			box.add_child(kept)
		"active":
			var current := domain.stage(item.id)
			text.add_child(MoonUI.label("Part %d of %d · %s" % [domain.stage_number(item.id), item.stages.size(), current.title], 18, Color("d8cce4")))
			stage_body(box, item, current)

func stage_body(box: VBoxContainer, item: Dictionary, current: Dictionary) -> void:
	var progress: Dictionary = domain.record().active[item.id]
	match str(current.type):
		"gather":
			for index in current.conditions.size():
				var condition: Dictionary = current.conditions[index]
				var done := domain.met(condition, progress)
				var line := MoonUI.label(("✓ " if done else "○ ") + str(condition.text), 19, MoonUI.IVORY if done else Color("bfb0cc"))
				line.name = "TaleIdea_%s_%d" % [item.id, index]
				box.add_child(line)
			if domain.ready(item.id):
				add_button(box, "Tell %s" % familiar(item).name, advance.bind(item.id, ""), "TaleContinue_" + item.id)
			else:
				var need := int(current.need)
				box.add_child(MoonUI.label(("Any %d of these, in any way you like. " % need if need < current.conditions.size() else "") + str(current.get("hint", "")), 17, Color("bfb0cc")))
				guide(box, item, current)
		"give":
			var ready := domain.offerings_ready(item.id)
			for offering in ready:
				var recipe: Dictionary = app.catalog.find_entry("recipes", offering)
				add_button(box, "Give a %s (%d brewed)" % [recipe.name, int(app.state.value.offerings[offering])], advance.bind(item.id, offering), "TaleGive_%s_%s" % [item.id, offering])
			if ready.is_empty():
				box.add_child(MoonUI.label(str(current.get("hint", "")), 17, Color("bfb0cc")))
				guide(box, item, current)
		"choose", "talk":
			add_button(box, "Talk to %s" % familiar(item).name, open.bind(item.id), "TaleTalk_" + item.id)
			if current.has("hint"): box.add_child(MoonUI.label(str(current.hint), 17, Color("bfb0cc")))

func guide(box: VBoxContainer, item: Dictionary, current: Dictionary) -> void:
	if not current.has("go"): return
	var go := MoonUI.button("Go to %s" % current.go, app.go_to.bind(str(current.go), ""))
	go.name = "TaleGo_" + item.id
	go.add_theme_font_size_override("font_size", 18)
	box.add_child(go)

func add_button(box: VBoxContainer, text: String, action: Callable, node_name: String) -> void:
	var button := MoonUI.button(text, action, app.store.writable)
	button.name = node_name
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(button)

func kept_text(item: Dictionary) -> String:
	var parts: Array = []
	var reward: Dictionary = item.reward
	if reward.has("palette"): parts.append("the colour " + str(MoonWandering.shared_data().palettes[reward.palette].name))
	if reward.has("look"): parts.append("the look " + str(app.wardrobe.look(reward.look).name))
	if reward.has("light"): parts.append("the light " + str(app.sanctuary.atmosphere(reward.light).name))
	if reward.has("note"): parts.append("a story about " + str(familiar(item).name))
	if parts.size() <= 1: return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " and " + str(parts.back())

# --- Conversations -------------------------------------------------------

# Opens whatever this tale has to say now: the offer, a conversation or a
# choice. Gather and give stages are continued from their card.
func open(id: String) -> void:
	var item := domain.tale(id)
	match domain.status(id):
		"available": offer(item)
		"active":
			var current := domain.stage(id)
			if current.type == "choose": choose(item, current)
			elif current.type == "talk": talk(item, current)
			else: app.show_page("Journal")

func scene(item: Dictionary, footer: String, footer_action: Callable = Callable()) -> VBoxContainer:
	var box: VBoxContainer = app.moment(app.dialog(item.name, footer, footer_action))
	box.name = "TaleDialog"
	var holder := CenterContainer.new()
	box.add_child(holder)
	holder.add_child(MoonUI.image(familiar(item).portrait, Vector2(190, 206)))
	return box

func lines(box: VBoxContainer, text: Array) -> void:
	for line in text:
		var label := MoonUI.label(str(line), 21)
		label.name = "TaleLine"
		box.add_child(label)

func offer(item: Dictionary) -> void:
	var box := scene(item, "Not now", decline.bind(item.familiar))
	lines(box, item.opening)
	add_button(box, str(item.accept), begin.bind(item.id), "TaleAccept_" + item.id)

func decline(familiar_id: String) -> void:
	if familiar_id not in declined: declined.append(familiar_id)
	app.close_overlay()

func begin(id: String) -> void:
	var result := domain.start(id)
	if not result.ok:
		app.close_overlay()
		app.status = result.message
		app.toast.text = result.message
		return
	result["cue"] = "discovery"
	app.close_overlay()
	app.act(result)
	var item := domain.tale(id)
	var box := scene(item, "Back to the journal", back_to_journal)
	lines(box, ["%s begins." % item.name])
	var first := MoonUI.label("First: " + str(domain.stage(id).title), 21, MoonUI.GOLD)
	first.name = "TaleFirstStep"
	box.add_child(first)
	if domain.stage(id).has("hint"): box.add_child(MoonUI.label(str(domain.stage(id).hint), 18, Color("d8cce4")))

func back_to_journal() -> void:
	app.close_overlay()
	app.show_page("Journal")

func talk(item: Dictionary, current: Dictionary) -> void:
	var box := scene(item, "Not now")
	lines(box, [current.title])
	add_button(box, "Listen", advance.bind(item.id, ""), "TaleListen_" + item.id)

func choose(item: Dictionary, current: Dictionary, reply: String = "") -> void:
	var box := scene(item, "Not now")
	lines(box, [current.prompt])
	if not reply.is_empty():
		var answer := MoonUI.label(reply, 20, Color("e7a3c0"))
		answer.name = "TaleReply"
		box.add_child(answer)
	for option in current.options:
		add_button(box, str(option.text), pick.bind(item.id, str(option.id)), "TaleOption_%s_%s" % [item.id, option.id])

func pick(id: String, option_id: String) -> void:
	var result := domain.advance(id, option_id)
	if result.ok and not result.get("changed", false):
		# A gentle miss: say why, keep every option open, spend nothing.
		app.audio.play_cue("tap")
		choose(domain.tale(id), domain.stage(id), str(result.message))
		return
	app.close_overlay()
	show_result(id, result)

func advance(id: String, choice: String) -> void:
	app.close_overlay()
	show_result(id, domain.advance(id, choice))

func show_result(id: String, result: Dictionary) -> void:
	if not result.ok:
		app.status = result.message
		app.toast.text = result.message
		return
	app.act(result)
	var item := domain.tale(id)
	var finished: bool = result.get("finished", false)
	var box := scene(item, "Back to the journal" if app.page == "Journal" else "Carry on", back_to_journal if app.page == "Journal" else Callable())
	lines(box, result.lines)
	if finished:
		for line in result.rewards:
			var reward := MoonUI.label("✦ " + line, 19, MoonUI.GOLD)
			reward.name = "TaleReward"
			box.add_child(reward)
		app.journal_view.reward_preview(box, str(item.reward.get("palette", "")))
		var where: Array = []
		if item.reward.has("palette") or item.reward.has("look"): where.append("try it on any Keeper in the Atelier")
		if item.reward.has("light"): where.append("choose the light in Decor")
		if item.reward.has("note"): where.append("read the story in the Grimoire")
		if not where.is_empty():
			var sentence: String = "; ".join(where)
			box.add_child(MoonUI.label(sentence.substr(0, 1).to_upper() + sentence.substr(1) + ".", 17, Color("bfb0cc")))
		return
	var next := domain.stage(id)
	if not next.is_empty():
		var step := MoonUI.label("Next: " + str(next.title), 21, MoonUI.GOLD)
		step.name = "TaleNextStep"
		box.add_child(step)
		if next.type in ["choose", "talk"]:
			add_button(box, "Carry on talking", open.bind(id), "TaleOnward_" + id)
		elif next.has("hint"):
			box.add_child(MoonUI.label(str(next.hint), 18, Color("d8cce4")))

# Home: tapping a familiar with something to tell opens it, unless the
# player already said "Not now" to that familiar this session.
func wants_to_talk(familiar_id: String) -> bool:
	var id := domain.talk_for(familiar_id)
	if id.is_empty(): return false
	# A friend about to reveal what they love says that first; the tale
	# waits for the next tap.
	if app.companions.content(familiar_id) and not app.companions.note_known(familiar_id): return false
	return not (domain.status(id) == "available" and familiar_id in declined)
