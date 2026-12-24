extends SceneTree

# Familiar Tales: content validation, each shipped tale played through the
# domain, wrong guesses that cost nothing, one-time rewards, the v5 save
# record and its migration from v4, and the journal/Home presentation.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".v3-original", ".v4-original", ".keeper-draft", ".animal-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	content_checks()
	validator_checks()
	button_checks()
	grown_checks()
	hex_checks()
	velvet_checks()
	save_checks()
	await ui_checks()
	print("FAMILIAR TALES: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func fresh(familiars: Array) -> Dictionary:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	state.value.familiars = familiars.duplicate()
	return {"catalog": catalog, "state": state, "tales": MoonTales.new(state, catalog)}

func content_checks() -> void:
	var world := fresh([])
	var tales: MoonTales = world.tales
	var errors := tales.validate(world.catalog, MoonWandering.new())
	check(errors.is_empty(), "Shipped tales are valid: " + str(errors))
	check(tales.data.tales.size() >= 3, "At least three tales ship")
	var kinds: Array = []
	for item in tales.data.tales:
		# Older tellings still run for the saves that hold them.
		for telling in MoonTales.tellings(item):
			for entry in telling.stages:
				if entry.type not in kinds: kinds.append(entry.type)
		check(item.stages.size() >= 3, "%s has several stages" % item.name)
	check(kinds.has("gather") and kinds.has("give") and kinds.has("choose"), "The tales use gathering, giving and choosing: " + str(kinds))
	check(tales.shown().is_empty() and tales.waiting_count() == tales.data.tales.size(), "No tale is offered before its familiar arrives")
	var wardrobe := MoonWardrobe.new(MoonState.new(), world.catalog)
	check(wardrobe.validate().is_empty(), "Wardrobe stays valid with a tale look: " + str(wardrobe.validate()))
	var journal := MoonJournal.new(MoonState.new(), world.catalog, MoonCompanions.new(MoonState.new(), world.catalog))
	check(journal.validate(world.catalog, MoonWandering.new()).is_empty(), "Every colour still has exactly one source: " + str(journal.validate(world.catalog, MoonWandering.new())))
	check(MoonSanctuary.new(MoonState.new()).validate(journal).is_empty(), "Tale lights are valid")
	check(not MoonSanctuary.new(MoonState.new()).available("spellspark"), "A tale light is not yours before the tale ends")

func broken(change: Callable) -> PackedStringArray:
	var world := fresh([])
	var tales: MoonTales = world.tales
	var copy: Dictionary = MoonTales.shared_data().duplicate(true)
	change.call(copy)
	tales.data = copy
	return tales.validate(world.catalog, MoonWandering.new())

func mentions(errors: PackedStringArray, text: String) -> bool:
	return Array(errors).any(func(line: String) -> bool: return line.contains(text))

func validator_checks() -> void:
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].id = d.tales[0].id), "Duplicate tale"), "Duplicate tale ids are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].need = 9), "can never finish"), "A gather stage asking for more than it lists is caught")
	check(mentions(broken(func(d: Dictionary) -> void:
		for option in d.tales[1].editions[0].stages[1].options: option.advance = false), "can never finish"), "A choice with no way forward is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].stages[2].offerings = ["moon_cake"]), "unknown offering"), "Unknown offerings are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].conditions[0].ids = ["nowhere"]), "unknown find"), "Unknown finds are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].conditions[0].kind = "dance"), "unknown condition kind"), "Unknown condition kinds are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].stages[2].id = d.tales[0].stages[0].id), "duplicate stage id"), "Duplicate stage ids are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].reward.palette = d.tales[2].reward.palette), "already another tale"), "The same reward from two tales is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].reward.note = "button_sweeping"), "another source"), "A note that a find already gives is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].familiar = "dragon"), "unknown familiar"), "Unknown familiars are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].requires = [{"kind": "friends", "count": 2}]), "require its own familiar"), "A tale must wait for its own familiar")
	check(mentions(broken(func(d: Dictionary) -> void:
		d.tales[0].requires.append({"kind": "tale", "id": d.tales[1].id})
		d.tales[1].requires.append({"kind": "tale", "id": d.tales[0].id})), "requires itself"), "Requirement cycles are caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].stages[0].go = "Moon"), "unknown go destination"), "Unknown guidance destinations are caught")

# Morel's brief: something grown on the Forage board (or kept) counts.
func grown_checks() -> void:
	var world := fresh(["morel"])
	var tales: MoonTales = world.tales
	var state: MoonState = world.state
	var fungal_3 := {"kind": "grown", "family": "fungal", "tier": 3}
	check(not tales.met(fungal_3), "Nothing grown yet")
	state.value.board = ["fungal_2", "botanical_4", ""]
	check(not tales.met(fungal_3), "A lower tier, or another family, does not count")
	state.value.board = ["", "fungal_3"]
	check(tales.met(fungal_3), "A tier 3 mushroom growing on the board counts")
	state.value.board = []
	state.value.inventory = {"fungal_4": 1}
	check(tales.met(fungal_3), "A higher tier kept in the basket counts too")
	state.value.inventory = {"fungal_4": 0}
	check(not tales.met(fungal_3), "An empty basket entry does not")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].conditions[0] = {"kind": "grown", "family": "crystal", "text": "x"}), "unknown ingredient family"), "An unknown family is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].conditions[0] = {"kind": "grown", "family": "fungal", "tier": 9, "text": "x"}), "reaches tier 9"), "An unreachable tier is caught")
	authoring_checks()

# Words the player reads: placeholders work wherever they are filled in, and
# are refused wherever they would be shown as written.
func authoring_checks() -> void:
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].title = "About {choice:x}"), "title is shown as written"), "A placeholder in a title is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].conditions[0].text = "Find {friends}"), "text is shown as written"), "A placeholder in an idea is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[0].offer = "{friends}"), "offer is shown as written"), "A placeholder in an offer is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].stages[0].hint = {"text": "x"}), "a hint must be text"), "A hint that is not text is caught")
	check(mentions(broken(func(d: Dictionary) -> void: d.tales[1].editions[0].practice.prompt = "Like {choice:nothing}"), "{choice:nothing} names no choice"), "A wrong placeholder in a practice prompt is caught")
	check(mentions(broken(func(d: Dictionary) -> void:
		for entry in d.tales[2].editions[0].stages:
			if entry.type == "keeper": entry.prompt = "Like {choice:nothing}"), "{choice:nothing} names no choice"), "…and in a keeper prompt")
	check(mentions(broken(func(d: Dictionary) -> void:
		for entry in d.tales[0].stages:
			for beat in entry.get("beats", []):
				if beat.has("ask"): beat.ask = "Like {choice:nothing}"), "{choice:nothing} names no choice"), "…and in a conversation's question")
	var option: Dictionary = MoonTales.scene_def("button_table_setting").categories[0].options[0]
	var reaction: String = option.reaction
	option.reaction = "Like {choice:nothing}"
	check(mentions(broken(func(_d: Dictionary) -> void: pass), "Scene button_table_setting reaction"), "…and in what is said while arranging")
	option.reaction = reaction
	# A gather hint fills its placeholders in on the card, like any other line.
	var world := fresh(["hex"])
	var tales: MoonTales = world.tales
	check(tales.hint("hex_spell", {"type": "gather", "hint": "Ask {friends}."}) == "Ask Hex.", "A hint's placeholders are filled in")

func button_checks() -> void:
	var world := fresh([])
	var state: MoonState = world.state
	var tales: MoonTales = world.tales
	check(tales.status("button_table") == "waiting", "Button's tale waits for Button")
	state.value.familiars.append("button")
	check(tales.status("button_table") == "available" and tales.talk_for("button") == "button_table", "Button alone is enough: no second friend is required")
	check(not tales.advance("button_table").ok, "Nothing continues before the tale begins")
	var begun := tales.start("button_table")
	check(begun.ok and tales.active("button_table") and tales.stage("button_table").id == "invitation", "Beginning the tale opens Button's conversation")
	check(not tales.start("button_table").ok, "A tale begins once")
	check(tales.answer("button_table", "join", "love").ok and tales.advance("button_table").ok and tales.stage("button_table").id == "treat", "Answering and carrying on reaches the choice of treat")
	check(tales.stage("button_table").type == "choose" and tales.talk_for("button") == "button_table", "Choosing a treat is a conversation with Button")
	check(tales.advance("button_table", "clover_biscuit").ok and tales.stage("button_table").id == "on_the_table", "Choosing a treat spends nothing and moves on")
	check(not tales.ready("button_table") and tales.suggestion().is_empty(), "With nothing brewed, there is nothing to share yet")
	state.value.offerings["ember_truffle"] = 2
	check(tales.offerings_ready("button_table") == ["ember_truffle"], "Changing your mind is fine: any of the four treats will do")
	check(not tales.advance("button_table", "rose_curio").ok and int(state.value.offerings.ember_truffle) == 2, "A treat the tale did not ask for is refused and nothing is spent")
	check(tales.advance("button_table", "ember_truffle").ok and int(state.value.offerings.ember_truffle) == 1, "Sharing spends exactly one treat")
	check(tales.advance("button_table").ok and tales.stage("button_table").id == "moment", "Any arrangement, even untouched, moves on")
	tales.answer("button_table", "together", "quiet")
	var end := tales.advance("button_table")
	check(end.ok and end.finished and tales.done("button_table") and not tales.active("button_table"), "Sitting down together finishes the tale")
	check(Array(end.lines).back() == "Button leaves the second cushion where it is.", "The ending closes on the tale's line")
	check(tales.record().done.button_table.picks == {"join": "love", "treat": "clover_biscuit", "on_the_table": "ember_truffle", "together": "quiet"}, "The finished record keeps the answers, and the treat actually shared")
	check("button_supper" in state.value.wander.notes and MoonSanctuary.new(state).available("supper_lamps"), "Button's tale gives a story and a light")
	var notes: int = state.value.wander.notes.size()
	check(not tales.advance("button_table").ok and not tales.start("button_table").ok and state.value.wander.notes.size() == notes, "A finished tale gives nothing twice")

func hex_checks() -> void:
	var world := fresh(["button", "hex"])
	var state: MoonState = world.state
	var tales: MoonTales = world.tales
	# The first telling of Hex's tale, for a save that was part-way through it
	# when the story was rewritten (hex_stone_test covers the new one).
	tales.record().active["hex_spell"] = {"stage": "clues", "picks": {}}
	check(tales.tale("hex_spell").name == "An Unfinished Spell" and tales.valid_record(state.value.tales), "A half-finished older telling is still the story it was")
	state.value.wander.found = ["ruins_scorch"]
	check(not tales.ready("hex_spell"), "One clue is not enough")
	state.value.owned_decor = ["crystal_ball"]
	state.value.placements["shelf"] = "crystal_ball"
	check(tales.ready("hex_spell") and tales.advance("hex_spell").ok, "A find and a treasure are two clues, from different parts of the game")
	state.value.offerings["ghostlight_elixir"] = 1
	var before: Dictionary = state.value.duplicate(true)
	var miss := tales.advance("hex_spell", "candle")
	check(miss.ok and not miss.changed and tales.stage("hex_spell").id == "ingredient", "A wrong guess keeps the question open")
	check(state.value == before, "A wrong guess changes and spends nothing")
	check(tales.advance("hex_spell", "truffle").ok and tales.stage("hex_spell").id == "ingredient", "Guessing again is free")
	check(not tales.advance("hex_spell", "broomstick").ok, "An unknown answer is refused")
	check(tales.advance("hex_spell", "elixir").changed and tales.stage("hex_spell").id == "brew", "The inference moves the tale on")
	check(int(state.value.offerings.ghostlight_elixir) == 1, "Working it out spends nothing; only handing it over does")
	check(tales.advance("hex_spell").ok and int(state.value.offerings.ghostlight_elixir) == 0, "The elixir is given once")
	var end := tales.advance("hex_spell", "sung")
	check(end.finished and "spellspark" in state.value.wander.palettes and "hex_spell" in state.value.wander.notes, "Hex's tale gives a colour and a story")
	check(MoonSanctuary.new(state).choose("spellspark").ok, "The sparkling light can be chosen")
	check(tales.record().done.hex_spell.picks == {"ingredient": "elixir", "cast": "sung"}, "Only answers that moved the tale are recorded")
	# A colour the player already owns is kept, never doubled.
	var again := fresh(["hex"])
	again.state.value.wander.palettes = ["spellspark"]
	again.tales.record().active["hex_spell"] = {"stage": "cast", "picks": {"ingredient": "elixir"}}
	check(again.tales.advance("hex_spell", "whisper").finished and again.state.value.wander.palettes.count("spellspark") == 1, "A reward already owned is not duplicated")

func velvet_checks() -> void:
	var world := fresh(["velvet"])
	var state: MoonState = world.state
	var tales: MoonTales = world.tales
	var keeper := {"id": "0123456789abcdef0123456789abcdef", "name": "Wren", "notes": "", "revision": 3, "appearance": MoonKeeperCatalog.new().default_appearance()}
	state.value.atelier.keeper_designs = [keeper]
	# The masquerade as it was first told, for a save part-way through it
	# (velvet_occasion_test tells the story anyone new hears).
	tales.record().active["velvet_masquerade"] = {"stage": "inspiration", "picks": {}}
	check(tales.tale("velvet_masquerade").name == "The Forgotten Masquerade" and tales.stage("velvet_masquerade").id == "inspiration", "Velvet's earlier tale goes on")
	state.value.wander.found = ["ruins_lace", "ruins_window"]
	check(tales.advance("velvet_masquerade").ok, "Two ruins finds inspire Velvet")
	state.value["atmosphere"] = "candlelit"
	state.value.owned_decor = ["skull_candle"]
	state.value.placements["lighting"] = "skull_candle"
	check(tales.met_count("velvet_masquerade") == 3 and tales.advance("velvet_masquerade").ok, "Treasures and a light dress the room in more than one way")
	check(tales.stage("velvet_masquerade").id == "costume" and not tales.ready("velvet_masquerade"), "A Keeper saved before Velvet asked does not count")
	check(tales.record().active.velvet_masquerade.seen == {keeper.id: 3}, "The stage remembers each Keeper's revision")
	keeper.revision = 4
	check(tales.ready("velvet_masquerade"), "Any change to a Keeper counts; nothing is graded")
	keeper.revision = 3
	state.value.atelier.keeper_designs.append({"id": "fedcba9876543210fedcba9876543210", "name": "Moth", "notes": "", "revision": 1, "appearance": MoonKeeperCatalog.new().default_appearance()})
	check(tales.ready("velvet_masquerade"), "A brand-new Keeper counts too")
	check(tales.advance("velvet_masquerade").ok and tales.stage("velvet_masquerade").type == "keeper", "Then Velvet asks who is coming (tale_keeper_test covers this part)")
	check(tales.advance("velvet_masquerade", "fedcba9876543210fedcba9876543210").ok and tales.stage("velvet_masquerade").type == "choose", "Then Velvet asks about masks")
	check(tales.advance("velvet_masquerade", "none").finished, "Coming as yourself is a perfectly good answer")
	var wardrobe := MoonWardrobe.new(state, world.catalog)
	check(wardrobe.available(wardrobe.look("masquerade")) and "masquerade" in state.value.wander.palettes, "The masquerade look and its colour are yours")
	check(wardrobe.source_text(wardrobe.look("masquerade")).contains("An Occasion of Our Own"), "The wardrobe names the tale, as anyone new would hear it, as the look's source")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-tales.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	check(state.value.version == 5 and state.value.tales == MoonTales.empty_record(), "A new save is v5 with no tales begun")
	state.value.familiars = ["button", "hex"]
	var tales := MoonTales.new(state, catalog)
	tales.start("hex_spell")
	tales.record().done["button_table"] = {"picks": {"seats": "lantern"}}
	check(store.valid(state.value) and store.save(state), "Tale progress saves")
	var loaded := MoonSaveStore.new(catalog, path).load_state()
	check(loaded.value.tales.active.hex_spell.stage == "the_stone" and loaded.value.tales.done.has("button_table"), "Progress survives closing the game mid-tale")
	var bad_records: Array = [
		{"active": {}, "done": {"made_up": {"picks": {}}}},
		{"active": {"hex_spell": {"stage": "nowhere", "picks": {}}}, "done": {}},
		{"active": {"hex_spell": {"stage": "clues", "picks": {}}}, "done": {"hex_spell": {"picks": {}}}},
		{"active": {}, "done": {"hex_spell": {"picks": {"ingredient": "candle"}}}},
		{"active": {}, "done": {"hex_spell": {"picks": {"clues": "elixir"}}}},
		{"active": {"velvet_masquerade": {"stage": "costume", "picks": {}, "seen": {"short": 1}}}, "done": {}},
		{"active": {"velvet_masquerade": {"stage": "costume", "picks": {}, "seen": {"0123456789abcdef0123456789abcdef": NAN}}}, "done": {}},
		{"active": {}, "done": {}, "extra": 1},
		{"active": [], "done": {}},
		[]]
	for bad in bad_records:
		var copy: Dictionary = state.value.duplicate(true)
		copy.tales = bad
		check(not store.valid(copy), "Invalid tales record refused: " + str(bad))
	var missing: Dictionary = state.value.duplicate(true)
	missing.erase("tales")
	check(not store.valid(missing), "A v5 save must carry its tales record")
	# A v4 document migrates to v5, keeping its exact bytes beside it.
	clean(path)
	var v4: Dictionary = MoonState.new().value
	v4.version = 4
	v4.erase("tales")
	v4.familiars = ["button"]
	check(store.valid_version(v4, 4) and not store.valid(v4), "A v4 document is valid as v4 only")
	var with_tales: Dictionary = v4.duplicate(true)
	with_tales["tales"] = MoonTales.empty_record()
	check(not store.valid_version(with_tales, 4), "A v4 document never carries tales")
	var text := JSON.stringify(v4)
	FileAccess.open(path, FileAccess.WRITE).store_string(text)
	var migrating := MoonSaveStore.new(catalog, path)
	var upgraded := migrating.load_state()
	check(upgraded.value.version == 5 and upgraded.value.tales == MoonTales.empty_record() and upgraded.value.familiars == ["button"], "v4 loads as v5 with no tales begun, everything else kept")
	check(FileAccess.get_file_as_string(path) == text, "Loading alone does not rewrite the v4 file")
	check(migrating.save(upgraded) and FileAccess.get_file_as_string(path + ".v4-original") == text, "The first save keeps the exact v4 bytes")
	check(int(JSON.parse_string(FileAccess.get_file_as_string(path)).version) == 5, "The save is now v5")
	var future: Dictionary = upgraded.value.duplicate(true)
	future.version = 6
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(future))
	var refused := MoonSaveStore.new(catalog, path)
	refused.load_state()
	check(not refused.writable, "A save from a newer game is refused, never overwritten")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func labels(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(func(item: Label) -> String: return item.text)

func press(app: Control, node_name: String) -> bool:
	var target: Node = app.overlay.find_child(node_name, true, false) if is_instance_valid(app.overlay) else null
	if target == null: target = app.content.find_child(node_name, true, false)
	if not target is Button or target.disabled: return false
	target.pressed.emit()
	return true

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-tales-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "hex"]
	app.state.value.wander.found = ["ruins_scorch", "ruins_crystals"]
	app.store.save(app.state)
	app.show_page("Home", true)
	await settle()
	var entry := app.content.find_child("OpenJournal", true, false) as Button
	check(entry != null and entry.text.contains("tale"), "Home says a tale is waiting to be told: " + (entry.text if entry else ""))
	var idea := app.content.find_child("Idea0_tale", true, false) as Button
	check(idea != null and idea.text.contains("Familiar Tale"), "The ideas card offers the tale first")
	# Tapping Hex at Home opens the offer; "Not now" changes nothing.
	app.interact("hex", Control.new())
	await settle()
	check(is_instance_valid(app.overlay) and app.overlay.find_child("TaleAccept_hex_spell", true, false) != null, "Tapping Hex opens the tale's offer")
	check(press(app, "DialogAction"), "Not now closes the offer")
	await settle()
	check(app.tales.status("hex_spell") == "available" and not is_instance_valid(app.overlay), "Declining begins nothing")
	app.interact("hex", Control.new())
	await settle()
	check(not is_instance_valid(app.overlay), "After Not now, tapping Hex is ordinary conversation for this session")
	app.show_page("Journal")
	await settle()
	check(app.content.find_child("FamiliarTales", true, false) != null and app.content.find_child("Tale_hex_spell", true, false) != null, "The journal lists Familiar Tales above the projects")
	check(app.content.find_child("Tale_velvet_masquerade", true, false) == null and app.content.find_child("TalesWaiting", true, false) != null, "Tales for friends not yet home stay hidden, with a count")
	check(press(app, "TaleBegin_hex_spell") and press(app, "TaleAccept_hex_spell"), "Hearing Hex out and agreeing to help")
	await settle()
	check(MoonSaveStore.new(app.catalog, app.save_path).load_state().value.tales.active.has("hex_spell"), "Beginning the tale is saved")
	app.close_overlay()
	# From here, a save that had begun the first telling: it plays to its end.
	app.state.value.tales.active["hex_spell"] = {"stage": "clues", "picks": {}}
	app.show_page("Journal", true)
	await settle()
	check(app.content.find_child("TaleIdea_hex_spell_0", true, false) != null and labels(app.content).has("✓ The scorch marks at the ruins"), "Clues show what is already true")
	check(press(app, "TaleContinue_hex_spell"), "Telling Hex about the clues")
	await settle()
	check(press(app, "TaleOnward_hex_spell"), "The next part is a conversation")
	await settle()
	check(press(app, "TaleOption_hex_spell_candle"), "Guessing the candle")
	await settle()
	check(app.overlay.find_child("TaleReply", true, false) != null and app.tales.stage("hex_spell").id == "ingredient", "A wrong guess gets a gentle reply and the question stays open")
	check(press(app, "TaleOption_hex_spell_elixir"), "Guessing the elixir")
	await settle()
	check(app.tales.stage("hex_spell").id == "brew" and app.overlay.find_child("TaleNextStep", true, false) != null, "The right answer moves on and names the next step")
	app.close_overlay()
	app.state.value.offerings["ghostlight_elixir"] = 1
	app.show_page("Journal", true)
	await settle()
	check(press(app, "TaleGive_hex_spell_ghostlight_elixir"), "Giving the elixir from the journal")
	await settle()
	check(int(app.state.value.offerings.ghostlight_elixir) == 0, "The elixir is spent once")
	app.close_overlay()
	app.show_page("Home", true)
	await settle()
	app.interact("hex", Control.new())
	await settle()
	check(press(app, "TaleOption_hex_spell_shouted"), "Tapping Hex at Home asks for the last word")
	await settle()
	check(app.overlay.find_child("TaleReward", true, false) != null and app.tales.done("hex_spell"), "The ending shows what is now yours")
	var saved := MoonSaveStore.new(app.catalog, app.save_path).load_state()
	check(saved.value.tales.done.has("hex_spell") and "spellspark" in saved.value.wander.palettes, "The finished tale and its reward are saved together")
	check("spellspark" in app.atelier_view.keeper_view.swatch_ids("cloth_primary"), "The tale colour joins the Keeper swatches")
	app.close_overlay()
	app.show_page("Journal")
	await settle()
	check(press(app, "JournalMemories"), "Memories are one tap away")
	await settle()
	check(app.content.find_child("TaleKept_hex_spell", true, false) != null, "The finished tale remembers what it gave")
	var path: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(path)
