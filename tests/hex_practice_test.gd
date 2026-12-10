extends SceneTree

# Hex's practice cauldron: a finished tale's `practice` scene, played as
# often as the player likes. Every combination works and draws something;
# some combinations add an effect (data: a scene's `effects`). Nothing is
# saved, spent, scored or given. Placeholder art and lines (provisional).

var checks := 0
var failures := 0
const ID := "hex_spell"
const SCENE := "hex_practice_cauldron"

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
	await ui_checks()
	print("HEX PRACTICE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func validator_checks() -> void:
	var catalog := MoonCatalog.new()
	var tales := MoonTales.new(MoonState.new(), catalog)
	check(tales.validate(catalog, MoonWandering.new()).is_empty(), "Tales validate with the practice cauldron: " + str(tales.validate(catalog, MoonWandering.new())))
	var broken := tales.data.duplicate(true)
	var cauldron: Dictionary = broken.scenes.filter(func(entry: Dictionary) -> bool: return entry.id == SCENE)[0]
	cauldron.effects.append({"id": "odd", "when": {"word": "shouted"}, "reaction": "Hm."})
	cauldron.effects.append({"id": "empty", "when": {"word": "sung"}})
	cauldron.effects.append({"id": "constellation", "when": {"word": "sung"}, "reaction": "Again."})
	var button: Dictionary = broken.tales.filter(func(entry: Dictionary) -> bool: return entry.id == "button_table")[0]
	button["practice"] = {"scene": "button_table_setting", "button": "Again", "prompt": "Again."}
	var velvet: Dictionary = broken.tales.filter(func(entry: Dictionary) -> bool: return entry.id == "velvet_masquerade")[0]
	velvet["practice"] = {"scene": "no_such_scene", "button": "Again", "prompt": "Again."}
	tales.data = broken
	var errors := " ".join(tales.validate(catalog, MoonWandering.new()))
	check(errors.contains("effect odd names an unknown word option shouted"), "An effect must name real options")
	check(errors.contains("effect empty does nothing"), "An effect must draw or say something")
	check(errors.contains("effect ids must be unique"), "Effect ids are unique")
	check(errors.contains("Tale button_table: the practice scene must not be one the tale keeps"), "Practice cannot touch a scene the tale keeps")
	check(errors.contains("Tale velvet_masquerade: practice needs a known scene"), "Practice needs a real scene")

func layer_names(tales: MoonTales) -> Array:
	return tales.scene_layers(ID, SCENE).map(func(layer: Dictionary) -> String: return str(layer.art).get_file().get_basename())

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	state.value.familiars = ["hex"]
	var tales := MoonTales.new(state, catalog)
	check(not tales.begin_practice(ID) and tales.arranging(ID) == "", "Practice opens only once the tale is finished")
	check(not tales.arrange(ID, "word", "sung").ok, "Nothing can be arranged before then")
	tales.record().done[ID] = {"picks": {"cast": "sung"}}
	var before := JSON.stringify(state.value)
	check(tales.begin_practice(ID) and tales.arranging(ID) == SCENE, "A finished Hex tale opens the practice cauldron")
	var scene := MoonTales.scene_def(SCENE)
	var combinations := 0
	var with_effect := 0
	var all_ok := true
	var seen_effects := {}
	for ingredient in scene.categories[0].options:
		for stir in scene.categories[1].options:
			for word in scene.categories[2].options:
				combinations += 1
				for pick in [["ingredient", ingredient.id], ["stir", stir.id], ["word", word.id]]:
					if not tales.arrange(ID, pick[0], pick[1]).ok: all_ok = false
				var names := layer_names(tales)
				if not (str(ingredient.id) in names and ("stir_" + str(stir.id)) in names and ("word_" + str(word.id)) in names and "cauldron" in names): all_ok = false
				var found := MoonTales.effects(scene, tales.selection(ID, SCENE))
				if not found.is_empty(): with_effect += 1
				for effect in found:
					seen_effects[effect.id] = true
					if effect.has("layers") and not ("effect_" + str(effect.id)) in names: all_ok = false
	check(combinations == 27 and all_ok, "All 27 combinations work and each draws its three choices")
	check(seen_effects.size() == scene.effects.size(), "Every effect can be reached")
	print("  %d of %d combinations add an effect; the rest are just themselves" % [with_effect, combinations])
	tales.begin_practice(ID)
	check(tales.selection(ID, SCENE).ingredient.option == "moonwater", "Each practice starts from the defaults")
	tales.arrange(ID, "ingredient", "moth_dust")
	var result := tales.arrange(ID, "word", "sung")
	check(result.ok and str(result.reaction).contains("constellation") and "effect_constellation" in layer_names(tales), "Moth dust, sung, makes a constellation, and Hex says so")
	result = tales.arrange(ID, "stir", "widdershins")
	check(result.ok and str(result.reaction).contains("Round the other way"), "A change that makes no new effect gets the option's own line")
	check(JSON.stringify(state.value) == before, "Practising changes nothing in the save")
	check(tales.memory(ID).scene == "", "The tale's memory is untouched")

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

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-hex-practice-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["hex"]
	app.tales.record().done[ID] = {"picks": {"cast": "sung"}}
	check(app.store.save(app.state), "A finished Hex tale saves")
	var saved := FileAccess.get_file_as_bytes(app.save_path)
	app.show_page("Journal", true)
	await settle()
	check(press(app, "JournalMemories"), "Memories are one tap away")
	await settle()
	check(press(app, "TalePractice_" + ID), "The finished card offers practice")
	await settle()
	check(app.overlay.find_child("TalePracticeView", true, false) != null and app.overlay.find_child("TaleArrangeDone_" + ID, true, false) == null, "Practice opens, with no 'That's it' to finish anything")
	check(press(app, "TaleSceneOption_ingredient_moth_dust"), "An ingredient is one tap")
	await settle()
	check(press(app, "TaleSceneOption_word_sung"), "So is the last word")
	await settle()
	var reaction := app.overlay.find_child("TaleReaction", true, false) as Label
	check(reaction != null and reaction.text.contains("constellation"), "Hex reacts to the combination")
	var drawn: Node = app.overlay.find_child("TaleScene_" + SCENE, true, false)
	check(drawn != null and drawn.get_children().any(func(child: Node) -> bool: return str(child.get_meta("art", "")).ends_with("effect_constellation.svg")), "The constellation is drawn")
	app.close_overlay()
	await settle()
	check(FileAccess.get_file_as_bytes(app.save_path) == saved, "Practising wrote nothing to the save file")
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	clean("user://test-hex-practice-ui.json")
