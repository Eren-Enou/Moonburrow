extends SceneTree

# Selene's "A Moon of Many Faces" (Astra; approved by Eren, December 22, with
# the empty gallery and the right-hand Keeper snapshot), told every way the
# contract lists: three reflections (the Mirror Pool, the star-glass, the
# window) x a Keeper or an empty frame x two places to look from x three
# answers, 36 tellings, closed and reopened after every step. Also: a Keeper
# with no name and one with a long name, an empty sketchbook, declining with
# Keepers to hand, the source design changed or deleted after it was hung,
# older saves, and the approved words. The picture is checked as layers: the
# painting alone when the frame is empty; the Keeper, then the rim, when not.

const ID := "selene_moon_gallery"
const SAVE := "user://selene-tale-test.json"
const NOTE := "selene_moon_gallery"
const GALLERY := "selene_gallery"
const STAGES := ["two_faces", "find_another_moon", "gallery_keeper", "second_frame", "gallery_opens"]
const ROSALIND := "0123456789abcdef0123456789abcdef"
const UNNAMED := "fedcba9876543210fedcba9876543210"
const REFLECTIONS := {"pool": "water_mirror", "glass": "meadow_starglass", "window": ""}
const FIND := "You tell Selene about the reflection you found."
const WINDOW := "Selene tilts the silver crescent until a second one rises in the window glass."
const VIEWS := {"beside": ["You stand beside Selene. One ear is exactly in your line of sight.", "You tip your head a little to the left.", "Selene moved one ear twice so you could see.", "“I’ve seen to the architecture.” Selene lowers one ear."],
	"down_low": ["Selene sits, then shifts a little to make room for you.", "From here you can see the underside of the sill. There’s a little square drawn on it, with rays.", "You discovered a second study of the rays under the sill.", "“I’ve taken a cushion to the gallery. For the visitors. I’m merely checking it.”"]}
const ANSWERS := {"both": ["“Yes. Though I distinctly recall being the one who moved.”", "You noticed there was light enough for both frames."],
	"changing": ["“A perfectly sensible thing to do. It hasn’t finished looking.”", "You watched the moonlight move before it could pick a favourite."],
	"floor": ["Selene looks over at you. “Then we shall reserve these places.”", "You liked the gallery best from just where you were."]}
const SHARED := "The little silver crescent sat on the sill. The opening speech was never given."
const ALWAYS := "“If you and I sit very still, the moon thinks it has the gallery to itself.”"

var catalog := MoonCatalog.new()
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	approved_words()
	unlock()
	var told := 0
	for reflection in REFLECTIONS:
		for exhibit in ["portrait", "empty"]:
			for view in VIEWS:
				for answer in ANSWERS:
					tell(reflection, exhibit, view, answer)
					told += 1
	check(told == 36, "36 tellings")
	names()
	no_keepers()
	changed_after()
	interrupted()
	older_saves()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	print("SELENE TALE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func design(id: String, name: String) -> Dictionary:
	return {"id": id, "name": name, "notes": "", "revision": 1, "appearance": MoonKeeperCatalog.new().default_appearance()}

func fresh(found: String = "", keepers: Array = []) -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["button", "selene"]
	if not found.is_empty(): state.value.wander.found.append(found)
	state.value.atelier.keeper_designs = keepers if not keepers.is_empty() else [design(ROSALIND, "Rosalind")]
	return state

func reopened(tales: MoonTales, where: String) -> MoonTales:
	var store := MoonSaveStore.new(catalog, SAVE)
	check(store.valid(tales.state.value) and store.save(tales.state), "Saves at " + where)
	var again := MoonTales.new(MoonSaveStore.new(catalog, SAVE).load_state(), catalog)
	check(JSON.stringify(again.record(), "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(tales.record())), "", true), "Reads back the same at " + where)
	return again

func at_stage(tales: MoonTales, id: String, where: String) -> void:
	check(tales.active(ID) and str(tales.stage(ID).id) == id, "%s: at %s (is %s)" % [where, id, tales.stage(ID).get("id", "finished")])

func all_lines(tales: MoonTales) -> String:
	var said: Array = []
	for beat in tales.stage(ID).get("beats", []):
		if not beat.has("if") or tales.line_holds(ID, beat["if"]): said.append_array(tales.say(ID, beat.get("lines", [])))
	return "\n".join(said)

func layers(tales: MoonTales) -> Array:
	return tales.scene_layers(ID, GALLERY).map(func(layer: Dictionary) -> String: return "keeper" if layer.has("keeper") else str(layer.art).get_file())

# Offered with Selene home; nothing else.
func unlock() -> void:
	check(MoonTales.new(fresh(), catalog).available(ID), "Offered with Selene home")
	var away := fresh()
	away.value.familiars = ["button"]
	check(not MoonTales.new(away, catalog).available(ID), "Not with Selene away")

func to_frame(tales: MoonTales, reflection: String, case: String) -> MoonTales:
	check(tales.start(ID).ok, case + ": it begins")
	tales = reopened(tales, case + " begun")
	at_stage(tales, "two_faces", case)
	check(layers(tales) == ["gallery.png"], case + ": the gallery empty, without a rim")
	check(tales.advance(ID).ok, case + ": the studies looked at")
	tales = reopened(tales, case + " the reflection")
	at_stage(tales, "find_another_moon", case)
	var moved: Dictionary
	if REFLECTIONS[reflection].is_empty():
		check(not tales.ready(ID) and not tales.advance(ID).ok, case + ": nothing found, nothing to tell")
		moved = tales.pass_by(ID)
		check(moved.ok and moved.lines.front() == WINDOW, case + ": the window")
	else:
		check(tales.ready(ID), case + ": a known find counts at once")
		moved = tales.advance(ID)
		check(moved.ok and moved.lines.front() == FIND, case + ": the reflection told")
	tales = reopened(tales, case + " the frame")
	at_stage(tales, "gallery_keeper", case)
	return tales

func tell(reflection: String, exhibit: String, view: String, answer: String) -> void:
	var case := "%s/%s/%s/%s" % [reflection, exhibit, view, answer]
	var tales := MoonTales.new(fresh(REFLECTIONS[reflection]), catalog)
	tales = to_frame(tales, reflection, case)
	var hung := tales.advance(ID, ROSALIND) if exhibit == "portrait" else tales.pass_by(ID)
	check(hung.ok, case + ": the frame")
	if exhibit == "portrait":
		check(hung.lines.front() == "Selene studies the portrait of Rosalind.", case + ": the portrait named")
		check(tales.guest(ID, "gallery_keeper").get("name", "") == "Rosalind", case + ": Rosalind kept as she was")
		check(layers(tales) == ["gallery.png", "keeper", "right_rim.png"], case + ": wall, then the Keeper, then the rim: %s" % [layers(tales)])
	else:
		check(hung.lines.front() == "A sliver of moonlight falls across the stone inside the arch.", case + ": the empty frame's moonlight")
		check(tales.guest(ID, "gallery_keeper").is_empty() and layers(tales) == ["gallery.png"], case + ": no snapshot; the painting alone")
	tales = reopened(tales, case + " the view")
	at_stage(tales, "second_frame", case)
	var looked := tales.advance(ID, view)
	check(looked.ok and looked.lines.front() == VIEWS[view][0], case + ": its own view")
	tales = reopened(tales, case + " the visitors")
	at_stage(tales, "gallery_opens", case)
	var heard := all_lines(tales)
	check(heard.contains(VIEWS[view][1]) and not heard.contains(VIEWS["beside" if view == "down_low" else "down_low"][1]), case + ": its own viewing beat")
	check(heard.contains("Rosalind, by moonlight.") == (exhibit == "portrait") and heard.contains("The Moon at the Right-Hand Edge") == (exhibit == "empty"), case + ": its own exhibit")
	check(not heard.contains("That’s my Keeper") and not heard.contains("{"), case + ": nothing unnamed, nothing left in braces")
	var stage := tales.stage(ID)
	var seated: Array = stage.beats.filter(func(beat: Dictionary) -> bool: return str(beat.get("pose", "")).ends_with("selene_gallery_appreciation.png"))
	check(seated.size() == 1 and seated[0]["if"] == {"choice": "second_frame", "is": "down_low"}, case + ": the seated pose only on the floor")
	var replied := tales.answer(ID, "moon_favourite", answer)
	check(replied.ok, case + ": the last answer")
	tales = reopened(tales, case + " answered")
	var end := tales.advance(ID)
	check(end.ok and end.get("finished", false) and end.lines.back() == "“Oh,” says Selene. “I think we’re open.”", case + ": ends as written")
	check(end.rewards.size() == 1, case + ": one reward")
	tales = reopened(tales, case + " the end")
	check(tales.done(ID) and not tales.start(ID).ok and not tales.advance(ID).ok, case + ": told once")
	check(tales.state.value.wander.notes.count(NOTE) == 1, case + ": the Grimoire note, once")
	check(tales.record().done[ID].picks == {"second_frame": view, "moon_favourite": answer}, case + ": kept the view and the answer: %s" % [tales.record().done[ID].picks])
	var exhibit_line := "Selene announced a portrait of Rosalind in her very best gallery voice." if exhibit == "portrait" else "Each time the moon moved, Selene gave the painting a new title."
	check(tales.memory(ID).lines == [exhibit_line, SHARED, VIEWS[view][2], ANSWERS[answer][1]], "%s: remembered in order: %s" % [case, tales.memory(ID).lines])
	check(tales.memory(ID).scene == GALLERY and tales.memory(ID).keeper.is_empty(), case + ": the memory shows the gallery, no second portrait")
	check(layers(tales) == (["gallery.png", "keeper", "right_rim.png"] if exhibit == "portrait" else ["gallery.png"]), case + ": the memory's gallery as it was hung")
	check(tales.afterwords("selene") == [ALWAYS, VIEWS[view][3]], "%s: the visits: %s" % [case, tales.afterwords("selene")])

# Unnamed: the contract's own lines; a long name and a name with braces are
# put in as written, once.
func names() -> void:
	for name in ["", "Wilhelmina Featherstonehaugh", "{friends}"]:
		var tales := MoonTales.new(fresh("", [design(UNNAMED, name)]), catalog)
		tales = to_frame(tales, "window", "named '%s'" % name)
		var hung := tales.advance(ID, UNNAMED)
		var shown: String = name if not name.is_empty() else "your Keeper"
		check(hung.lines.front() == "Selene studies the portrait of %s." % shown, "'%s': the portrait line: %s" % [name, hung.lines.front()])
		tales.advance(ID, "beside")
		var heard := all_lines(tales)
		if name.is_empty():
			check(heard.contains("You point to the portrait. “That’s my Keeper.”\nSelene clears her throat.\n“A Keeper, by moonlight.”") and not heard.contains("You read the name"), "Unnamed: the contract's lines in place of the name")
		else:
			check(heard.contains("You read the name from your sketchbook. “%s.”" % name) and heard.contains("“%s, by moonlight.”" % name) and not heard.contains("That’s my Keeper"), "'%s': read out as written" % name)
			check(heard.count(name) == 2, "'%s': put in twice, never doubled" % name)

func no_keepers() -> void:
	var state := fresh()
	state.value.atelier.keeper_designs = []
	var tales := MoonTales.new(state, catalog)
	tales = to_frame(tales, "window", "empty sketchbook")
	check(not tales.ready(ID) and not tales.advance(ID, ROSALIND).ok, "Empty sketchbook: nobody to hang")
	check(tales.pass_by(ID).ok and tales.guest(ID, "gallery_keeper").is_empty(), "Empty sketchbook: the frame left empty, and the tale goes on")
	# Keepers to hand, and the frame left empty all the same.
	var declined := to_frame(MoonTales.new(fresh(), catalog), "window", "declined")
	check(declined.pass_by(ID).ok and declined.guest(ID, "gallery_keeper").is_empty() and layers(declined) == ["gallery.png"], "Declined with Rosalind to hand: empty, and stays so")

# What was hung stays as it was hung: renamed, redrawn or deleted afterwards.
func changed_after() -> void:
	var tales := to_frame(MoonTales.new(fresh(), catalog), "window", "changed")
	tales.advance(ID, ROSALIND)
	var before := JSON.stringify(tales.guest(ID, "gallery_keeper"))
	var source: Dictionary = tales.state.value.atelier.keeper_designs[0]
	source.name = "Not Rosalind"
	source.revision = 2
	source.appearance.colors.hair_primary = [1.0, 0.0, 0.0, 1.0]
	tales = reopened(tales, "renamed and redrawn")
	check(JSON.stringify(tales.guest(ID, "gallery_keeper")) == before, "Renamed and redrawn: the portrait stays as it was hung")
	tales.state.value.atelier.keeper_designs.clear()
	tales = reopened(tales, "deleted")
	tales.advance(ID, "down_low")
	check(all_lines(tales).contains("Rosalind, by moonlight.") and layers(tales).has("keeper"), "Deleted from the sketchbook: still hung, still Rosalind")
	tales.answer(ID, "moon_favourite", "changing")
	check(tales.advance(ID).ok and tales.memory(ID).lines.front().contains("Rosalind"), "Deleted: the memory keeps her")

# Left at every part, it resumes there.
func interrupted() -> void:
	for steps in 5:
		var tales := MoonTales.new(fresh("water_mirror"), catalog)
		tales.start(ID)
		var moves := [func() -> void: tales.advance(ID), func() -> void: tales.advance(ID), func() -> void: tales.advance(ID, ROSALIND), func() -> void: tales.advance(ID, "beside"), func() -> void: tales.answer(ID, "moon_favourite", "both")]
		for step in steps: moves[step].call()
		var where := str(tales.stage(ID).id)
		for index in 2: tales = reopened(tales, "left after %d steps (%d)" % [steps, index])
		at_stage(tales, where, "left after %d steps" % steps)
		check(not tales.state.value.wander.notes.has(NOTE), "Left after %d steps: nothing given yet" % steps)

func older_saves() -> void:
	for fixture in ["android_complete_v1.json", "native_partial_v1.json", "native_animal_atelier_v2.json", "keepers_before_painted.json"]:
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string("res://tests/fixtures/" + fixture))
		file.close()
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.valid(state.value), fixture + ": still loads")
		if "selene" not in state.value.familiars: state.value.familiars.append("selene")
		var tales := MoonTales.new(state, catalog)
		check(not tales.done(ID) and tales.start(ID).ok, fixture + ": can begin Selene's tale")
		reopened(tales, fixture + " begun")

func approved_words() -> void:
	var item := MoonTales.new(fresh(), catalog).tale(ID)
	check(item.name == "A Moon of Many Faces" and item.offer == "Selene is opening a gallery. She needs an opinion on the view.", "Title and offer")
	check(item.accept == "Visit the gallery" and item.decline == "Not now", "Invitation buttons")
	check(JSON.stringify(item.requires) == JSON.stringify([{"kind": "familiar", "id": "selene"}]), "Needs Selene home, nothing else")
	check(item.stages.map(func(stage: Dictionary) -> String: return stage.id) == STAGES, "Five parts, in the contract's order")
	check(item.stages.map(func(stage: Dictionary) -> String: return str(stage.get("hint", ""))) == ["Look at Selene’s studies.", "Recall a reflection or stay by the window.", "Choose a Keeper or leave the frame empty.", "Choose where to look from.", "Attend the opening with Selene."], "The Journal's steps")
	check(item.stages[1].pass == "Stay in the gallery" and item.stages[2].pass == "Leave the frame empty", "The ways past")
	check(item.stages[3].options.map(func(option: Dictionary) -> String: return option.text) == ["Side by side", "Sit on the floor"], "Two places to look from")
	check(item.stages[4].beats.back().options.map(func(option: Dictionary) -> String: return option.id) == ["both", "changing", "floor"], "The answers in table order")
	check(item.ending_scene == GALLERY and item.reward == {"note": NOTE} and not item.has("ending_keeper"), "The gallery at the end; one note; no second portrait")
	check(FileAccess.get_file_as_string("res://content/wanderings.json").contains("\"text\": \"An Open Gallery · Selene saved the second frame for the moonlight. By the time she thought to open the gallery, the first two visitors had been there for ages.\""), "The Grimoire note's words")
	# The picture, as Codex's manifests have it.
	var scene := MoonTales.scene_def(GALLERY)
	check(scene.canvas == [1586.0, 992.0] and scene.fixed, "SELENE-04 V1 at 1586 x 992, shown, never arranged")
	var keeper: Dictionary = scene.base[1]
	check(keeper.at == [900.0, 133.0] and keeper.size == [465.0, 607.0] and keeper.order == 20.0, "The opening (900,133), 465 x 607, order 20")
	check(keeper.surface.portrait == 0.92 and keeper.surface.warm == [6.0, 4.0, 0.0] and keeper.surface.cool == [-2.0, -2.0, 2.0] and keeper.surface.soften == 1.2, "The approved surface recipe")
	check(scene.base[2].at == [880.0, 100.0] and scene.base[2].order == 30.0 and scene.base[2].with_keeper == "gallery_keeper", "The rim at (880,100), order 30, only with a portrait")
	for path in ["res://assets/tales/selene_gallery/gallery.png", "res://assets/tales/selene_gallery/right_rim.png", "res://assets/tales/selene_gallery/arch_right_mask.png"]:
		var size := (load(path) as Texture2D).get_size()
		check(size == {"gallery.png": Vector2(1586, 992), "right_rim.png": Vector2(505, 665), "arch_right_mask.png": Vector2(1586, 992)}[path.get_file()], path.get_file() + " at its approved size")
