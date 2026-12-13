extends SceneTree

# A Familiar Tale that brings a Keeper: the `keeper` stage, the remembered
# snapshot, {keeper:STAGE} in lines, the portrait in the ending and the
# memory, and what the memory does when that Keeper is later edited or
# removed. Velvet's masquerade is the reference (its guest stage is a
# provisional technical reference, not final narrative).

var checks := 0
var failures := 0
const ID := "velvet_masquerade"

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v4-original", ".keeper-draft", ".animal-draft", ".atelier-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	validator_checks()
	domain_checks()
	save_checks()
	await ui_checks()
	print("TALE KEEPER: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func world(path: String) -> Dictionary:
	clean(path)
	var catalog := MoonCatalog.new()
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	state.value.familiars = ["velvet"]
	return {"catalog": catalog, "store": store, "state": state, "atelier": MoonAtelier.new(state, store), "tales": MoonTales.new(state, catalog)}

func look(w: Dictionary, index: int) -> Dictionary:
	return w.atelier.keepers.data.review_looks[index].appearance

# Velvet's tale, begun and moved to the guest stage (the stages before it
# are covered by tales_test).
func at_guest(w: Dictionary) -> void:
	w.tales.record().active[ID] = {"stage": "guest", "picks": {}}

func validator_checks() -> void:
	var catalog := MoonCatalog.new()
	var tales := MoonTales.new(MoonState.new(), catalog)
	check(tales.validate(catalog, MoonWandering.new()).is_empty(), "Tales with a keeper stage validate: " + str(tales.validate(catalog, MoonWandering.new())))
	# The masquerade as first told, kept for the saves that hold it.
	var velvet: Dictionary = MoonTales.tellings(MoonTales.find(ID))[1]
	check(velvet.ending_keeper == "guest" and velvet.stages.any(func(entry: Dictionary) -> bool: return entry.type == "keeper"), "Velvet's masquerade has a guest stage shown in its ending")
	var broken := tales.data.duplicate(true)
	var item: Dictionary = broken.tales.filter(func(entry: Dictionary) -> bool: return entry.id == ID)[0].editions[0]
	item.ending_keeper = "mask"
	item.ending.append("Velvet remembers {keeper:nobody}.")
	for entry in item.stages:
		if entry.id == "guest": entry.erase("prompt")
	tales.data = broken
	var errors := " ".join(tales.validate(catalog, MoonWandering.new()))
	check(errors.contains("ending_keeper must name a keeper stage"), "ending_keeper must name a keeper stage")
	check(errors.contains("{keeper:nobody} names no keeper stage"), "{keeper:…} must name a keeper stage")
	check(errors.contains("a keeper stage needs a prompt"), "A keeper stage needs a prompt")

func domain_checks() -> void:
	var path := "user://test-tale-keeper-domain.json"
	var w := world(path)
	var tales: MoonTales = w.tales
	at_guest(w)
	check(not tales.ready(ID), "With no Keepers yet, the guest stage waits")
	var none := tales.advance(ID, "0123456789abcdef0123456789abcdef")
	check(not none.ok and tales.stage(ID).id == "guest", "An unknown Keeper is not accepted, and nothing moves")
	check(tales.talk_for("velvet") == ID, "Velvet has the guest question to ask")
	var wren: Dictionary = w.atelier.save_keeper("", "Wren", "", look(w, 0))
	var moss: Dictionary = w.atelier.save_keeper("", "", "", look(w, 1))
	check(wren.ok and moss.ok and tales.ready(ID), "Once a Keeper exists, the guest stage is ready")
	var brought := tales.advance(ID, wren.id)
	check(brought.ok and tales.stage(ID).id == "mask", "Choosing a Keeper moves the tale on")
	check(" ".join(brought.lines).contains("announces Wren to the empty ballroom"), "{keeper:guest} names the Keeper chosen")
	var snapshot := tales.guest(ID, "guest")
	check(snapshot == {"id": wren.id, "name": "Wren", "appearance": look(w, 0)}, "The tale remembers the Keeper as they are now")
	var finished := tales.advance(ID, "moth")
	check(finished.get("finished", false) and tales.done(ID), "The tale finishes")
	check(tales.record().done[ID].keepers.guest == snapshot, "The finished tale keeps the remembered Keeper")
	var memory := tales.memory(ID)
	check(memory.keeper == snapshot and memory.keeper_now == "same", "The memory shows them, unchanged")
	# Edited later: the memory keeps how they came.
	var edited: Dictionary = w.atelier.save_keeper(wren.id, "Wren the Bold", "", look(w, 2))
	memory = tales.memory(ID)
	check(edited.ok and memory.keeper == snapshot and memory.keeper_now == "changed", "After an edit the memory is unchanged and says they changed")
	# Removed later: the memory still keeps them.
	check(w.atelier.delete_keeper(wren.id).ok, "The Keeper can still be removed")
	memory = tales.memory(ID)
	check(memory.keeper == snapshot and memory.keeper_now == "gone", "After removal the memory keeps them and says so")
	var saved: bool = w.store.save(w.state)
	var reloaded: Dictionary = MoonSaveStore.new(w.catalog, path).load_state().value.tales.get("done", {}).get(ID, {})
	check(saved and JSON.stringify(reloaded.get("keepers", {}).get("guest")) == JSON.stringify(snapshot), "That memory saves and loads")
	# An unnamed Keeper is "your Keeper".
	var again := world("user://test-tale-keeper-unnamed.json")
	at_guest(again)
	var unnamed: Dictionary = again.atelier.save_keeper("", "", "", look(again, 0))
	check(" ".join(again.tales.advance(ID, unnamed.id).lines).contains("announces your Keeper"), "An unnamed Keeper is called your Keeper")
	clean("user://test-tale-keeper-unnamed.json")
	# A tale finished before the guest stage existed simply shows no portrait.
	var older := world("user://test-tale-keeper-old.json")
	older.tales.record().done[ID] = {"picks": {"mask": "rose"}}
	check(older.tales.memory(ID).keeper.is_empty() and older.tales.memory(ID).keeper_now == "", "An older finished masquerade remembers no Keeper, without error")
	older.tales.record().done.erase(ID)
	older.tales.record().active[ID] = {"stage": "mask", "picks": {}}
	check(older.tales.advance(ID, "stars").get("finished", false) and not older.tales.record().done[ID].has("keepers"), "A masquerade already past the guest stage finishes without one")
	clean("user://test-tale-keeper-old.json")
	# After a reload, an unchanged Keeper still reads as unchanged.
	var fresh := world("user://test-tale-keeper-reload.json")
	at_guest(fresh)
	var kept: Dictionary = fresh.atelier.save_keeper("", "Ink", "", look(fresh, 0))
	fresh.tales.advance(ID, kept.id)
	fresh.tales.advance(ID, "moth")
	fresh.store.save(fresh.state)
	var reread := MoonTales.new(MoonSaveStore.new(fresh.catalog, "user://test-tale-keeper-reload.json").load_state(), fresh.catalog)
	check(reread.memory(ID).keeper_now == "same", "After a reload an unchanged Keeper still reads as unchanged")
	clean("user://test-tale-keeper-reload.json")
	clean(path)

func save_checks() -> void:
	var path := "user://test-tale-keeper-save.json"
	var w := world(path)
	var keeper: Dictionary = w.atelier.save_keeper("", "Wren", "", look(w, 0))
	at_guest(w)
	w.tales.advance(ID, keeper.id)
	check(w.store.save(w.state), "A tale in progress with a remembered Keeper saves")
	var loaded := MoonSaveStore.new(w.catalog, path).load_state()
	check(MoonTales.new(loaded, w.catalog).guest(ID, "guest").name == "Wren", "…and loads")
	var good: Dictionary = w.state.value.tales.duplicate(true)
	var ok_check := func(appearance: Variant) -> bool: return w.store.keepers.valid_appearance(appearance, [])
	check(w.tales.valid_record(good, ok_check), "The record is valid with the appearance check")
	check(not w.tales.valid_record(good), "Without an appearance check, a remembered Keeper is refused, not trusted")
	var cases := {
		"a bad id": func(s: Dictionary) -> void: s.id = "not-an-id",
		"an extra key": func(s: Dictionary) -> void: s["notes"] = "",
		"a two-line name": func(s: Dictionary) -> void: s.name = "Wren\nBold",
		"an unknown part": func(s: Dictionary) -> void: s.appearance.parts["fringe"] = "no_such_fringe",
		"no appearance": func(s: Dictionary) -> void: s.erase("appearance"),
	}
	for label in cases:
		var bad: Dictionary = good.duplicate(true)
		cases[label].call(bad.active[ID].keepers.guest)
		check(not w.tales.valid_record(bad, ok_check), "A remembered Keeper with %s is refused" % label)
	var wrong_stage: Dictionary = good.duplicate(true)
	wrong_stage.active[ID].keepers["mask"] = wrong_stage.active[ID].keepers.guest
	check(not w.tales.valid_record(wrong_stage, ok_check), "A Keeper remembered for a stage that is not a keeper stage is refused")
	var empty: Dictionary = good.duplicate(true)
	empty.active[ID].keepers = {}
	check(not w.tales.valid_record(empty, ok_check), "An empty keepers record is refused")
	clean(path)

# --- On screen ---------------------------------------------------------------

func settle() -> void:
	for frame in 4:
		await process_frame

func press(app: Control, node_name: String) -> bool:
	var target: Node = app.overlay.find_child(node_name, true, false) if is_instance_valid(app.overlay) else null
	if target == null: target = app.content.find_child(node_name, true, false)
	if not target is Button or target.disabled: return false
	target.pressed.emit()
	return true

func overlay_text(app: Control) -> String:
	if not is_instance_valid(app.overlay): return ""
	return " ".join(app.overlay.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-tale-keeper-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["velvet"]
	app.tales.record().active[ID] = {"stage": "guest", "picks": {}}
	app.store.save(app.state)
	app.show_page("Journal", true)
	await settle()
	check(app.content.find_child("TaleGo_" + ID, true, false) != null and app.content.find_child("TaleTalk_" + ID, true, false) == null, "With no Keepers, the card points to the Atelier")
	var looks: Array = app.atelier.keepers.data.review_looks
	var first: Dictionary = app.atelier.save_keeper("", "Wren", "", looks[0].appearance)
	app.atelier.save_keeper("", "Moss", "", looks[1].appearance)
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleTalk_" + ID), "With Keepers, Velvet asks who is coming")
	await settle()
	check(app.overlay.find_children("TaleCastPortrait_*", "", true, false).size() == 2, "Every Keeper is offered, with a portrait")
	check(press(app, "TaleCast_%s_%s" % [ID, first.id]), "A Keeper is chosen with one tap")
	await settle()
	check(overlay_text(app).contains("announces Wren"), "Velvet announces them")
	app.close_overlay()
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleTalk_" + ID), "The mask question follows")
	await settle()
	check(press(app, "TaleOption_%s_rose" % ID), "A mask is chosen")
	await settle()
	check(app.overlay.find_child("TaleGuestPortrait", true, false) is MoonKeeperPortrait and overlay_text(app).contains("Wren, as they came."), "The ending shows the Keeper who came")
	app.close_overlay()
	app.atelier.save_keeper(first.id, "Wren", "", looks[2].appearance)
	app.show_page("Journal", true)
	await settle()
	check(press(app, "JournalMemories"), "Memories are one tap away")
	await settle()
	check(press(app, "TaleMemory_" + ID), "The finished masquerade can be remembered")
	await settle()
	var portrait := app.overlay.find_child("TaleGuestPortrait", true, false) as MoonKeeperPortrait
	check(portrait != null and overlay_text(app).contains("They have changed since"), "The memory shows them as they came, and says they have changed")
	var width: float = app.get_viewport().get_visible_rect().size.x
	check(portrait != null and portrait.get_global_rect().end.x <= width + 1, "The portrait fits the screen")
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	clean("user://test-tale-keeper-ui.json")
