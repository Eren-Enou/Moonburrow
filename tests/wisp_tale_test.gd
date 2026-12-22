extends SceneTree

# Wisp's "Where the Lanterns Go" (Astra; approved by Eren, December 21), told
# every way it can be: three first replies x three places x three last
# replies, 27 tellings. The game is closed and opened again after every step.
# Each telling must say only its own placement passage, remember exactly what
# was chosen, give the Grimoire note once, and keep the lantern where it was
# set. The approved words are pinned so an edit cannot slip in unnoticed.

const ID := "wisp_lanterns"
const SCENE := "wisp_moonwater"
const SAVE := "user://wisp-tale-test.json"
const NOTE := "wisp_second_ring"
const STAGES := ["windowsill", "moonwater", "on_the_water", "afloat", "other_bank", "home_again"]
const FIRST := {"go_across": "I offered to walk around to the other side. Wisp wanted us both in the picture.",
	"two_lights": "I imagined us as two small lights. Wisp tried very hard not to flicker.",
	"mystery": "We let Wisp keep a lovely theory."}
const PLACES := {"left": ["The light rests to the left of the bright path across the water.", "We left a light beside the moonlit path for anyone coming home."],
	"centre": ["A little patch of gold sits among the silver ripples.", "We found a little golden window in the ripples."],
	"right": ["The lantern floats beside the moon’s reflection.", "Wisp wanted to take credit for the moon."]}
const LAST := {"answered": "I thought somebody might have answered. Wisp waved.",
	"our_light": "I wondered whether our own light had come back to us.",
	"the_end": "Between us, perhaps we saw the whole thing."}
const SUMMARY := "We took a lantern to Moonwater. For a moment there was a glint on the far bank. At home, Wisp made a place for a second lantern."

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
	var told := 0
	for first in FIRST:
		for place in PLACES:
			for last in LAST:
				tell(first, place, last)
				told += 1
	check(told == 27, "27 tellings")
	interrupted_arranging()
	older_saves()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	print("WISP TALE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func fresh(hex_home := false) -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["button", "morel", "wisp"]
	if hex_home: state.value.familiars.append("hex")
	return state

# Written and read back, as if the game were closed here.
func reopened(tales: MoonTales, where: String) -> MoonTales:
	var store := MoonSaveStore.new(catalog, SAVE)
	check(store.valid(tales.state.value) and store.save(tales.state), "Saves at " + where)
	var again := MoonTales.new(MoonSaveStore.new(catalog, SAVE).load_state(), catalog)
	check(JSON.stringify(again.record(), "", true) == JSON.stringify(JSON.parse_string(JSON.stringify(tales.record())), "", true), "Reads back the same at " + where)
	return again

func at_stage(tales: MoonTales, id: String, where: String) -> void:
	check(tales.active(ID) and str(tales.stage(ID).id) == id, "%s: at %s (is %s)" % [where, id, tales.stage(ID).get("id", "finished")])

func said(tales: MoonTales) -> String:
	var beat: Dictionary = tales.stage(ID).beats[tales.resume_beat(ID)]
	return " ".join(tales.say(ID, beat.get("lines", [])))

func tell(first: String, place: String, last: String) -> void:
	# Wisp may come home before Hex: Hex is named only once Hex lives here (Eren, December 22).
	var hex_home := last == "our_light"
	var case := "%s/%s/%s%s" % [first, place, last, " with Hex" if hex_home else ""]
	var tales := MoonTales.new(fresh(hex_home), catalog)
	check(tales.available(ID), case + ": offered once Wisp is home")
	check(tales.start(ID).ok, case + ": it begins")
	tales = reopened(tales, case + " windowsill")
	at_stage(tales, "windowsill", case)
	var sill := said(tales)
	if hex_home: check(sill.contains("“I asked Hex once.” “There were diagrams.” “I don’t think either of us understood them.”") and not sill.contains("book"), case + ": the windowsill as written, with Hex")
	else: check(sill.contains("“I asked a very old book once.” “There were diagrams.” “I don’t think the book understood them either.”") and not sill.contains("Hex"), case + ": the windowsill without Hex")
	tales.advance(ID)
	tales = reopened(tales, case + " moonwater")
	at_stage(tales, "moonwater", case)
	check(tales.resume_beat(ID) == 0, case + ": Moonwater opens at its first lines")
	var answer := tales.answer(ID, "from_over_there", first)
	check(answer.ok, case + ": first reply")
	tales = reopened(tales, case + " after the first reply")
	check(tales.resume_beat(ID) == 3 and said(tales).contains("“You choose tonight.”"), case + ": resumes after the reply")
	tales.advance(ID)
	tales = reopened(tales, case + " the water")
	at_stage(tales, "on_the_water", case)
	check(tales.selection(ID, SCENE).position.option == "centre", case + ": the lantern starts in the centre")
	# Every place may be tried before one is chosen; nothing is said meanwhile.
	for option in ["left", "centre", "right"]:
		var tried := tales.arrange(ID, "position", option)
		check(tried.ok and str(tried.get("reaction", "")).is_empty(), case + ": previewing %s says nothing" % option)
	tales = reopened(tales, case + " mid-preview")
	check(tales.selection(ID, SCENE).position.option == "right", case + ": the last place tried is kept on reopening")
	tales.arrange(ID, "position", place)
	tales = reopened(tales, case + " chosen")
	tales.advance(ID)
	tales = reopened(tales, case + " afloat")
	at_stage(tales, "afloat", case)
	var passage := said(tales)
	for other in PLACES: check(passage.contains(PLACES[other][0]) == (other == place), "%s: says only its own place's passage (%s)" % [case, other])
	tales.advance(ID)
	tales = reopened(tales, case + " the other bank")
	at_stage(tales, "other_bank", case)
	check(said(tales).begins_with("For a moment, a pinprick of gold"), case + ": the far bank")
	check(tales.answer(ID, "did_you_see", last).ok, case + ": last reply")
	tales = reopened(tales, case + " after the last reply")
	check(said(tales).contains("“Careful of the clean bit.”"), case + ": the lantern comes out")
	tales.advance(ID)
	tales = reopened(tales, case + " home")
	at_stage(tales, "home_again", case)
	check(said(tales).contains("Two little rings sit side by side."), case + ": two rings")
	var end := tales.advance(ID)
	check(end.ok and end.get("finished", false) and end.lines.back() == "“In case it brings one back.”", case + ": ends as written")
	check(end.rewards.size() == 1, case + ": one reward")
	tales = reopened(tales, case + " the end")
	check(tales.done(ID) and not tales.start(ID).ok and not tales.advance(ID).ok, case + ": told once")
	check(tales.state.value.wander.notes.count(NOTE) == 1, case + ": the Grimoire note, once")
	check(tales.record().done[ID].picks == {"from_over_there": first, "did_you_see": last}, case + ": both replies kept")
	check(tales.kept_arrangement(ID, SCENE).position.option == place, case + ": the lantern stays where it was set")
	var memory: Array = tales.memory(ID).lines
	check(memory == [SUMMARY, PLACES[place][1], FIRST[first], LAST[last]], "%s: remembered as it was: %s" % [case, memory])
	var later: Array = tales.afterwords("wisp")
	check(later.size() == 3 and later.has("“I’ve dusted the sill. Around the important bits.”"), case + ": three return visits")
	check(later.has("“Hex brought another diagram. This one has us in it.”") == hex_home and later.has("“I’ve drawn a diagram. This one has us in it.”") == not hex_home, case + ": the diagram visit fits who is home")
	if not hex_home:
		tales.state.value.familiars.append("hex")
		check(tales.afterwords("wisp").has("“Hex brought another diagram. This one has us in it.”"), case + ": once Hex arrives, the visit names Hex")

# Left at the water and come back to: the place tried last is still there,
# and nothing is finished or given early.
func interrupted_arranging() -> void:
	var tales := MoonTales.new(fresh(), catalog)
	tales.start(ID)
	tales.advance(ID)
	tales.answer(ID, "from_over_there", "mystery")
	tales.advance(ID)
	tales.arrange(ID, "position", "left")
	for index in 3: tales = reopened(tales, "closed at the water %d" % index)
	at_stage(tales, "on_the_water", "interrupted")
	check(tales.selection(ID, SCENE).position.option == "left" and not tales.state.value.wander.notes.has(NOTE), "Left at the water: the lantern waits on the left, nothing given yet")

# Saves from before this tale existed are untouched, and can begin it.
func older_saves() -> void:
	for fixture in ["android_complete_v1.json", "native_partial_v1.json", "native_animal_atelier_v2.json", "keepers_before_painted.json"]:
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string("res://tests/fixtures/" + fixture))
		file.close()
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.valid(state.value), fixture + ": still loads")
		if "wisp" not in state.value.familiars: state.value.familiars.append("wisp")
		var tales := MoonTales.new(state, catalog)
		check(not tales.done(ID) and tales.start(ID).ok, fixture + ": can begin Wisp's tale")
		reopened(tales, fixture + " begun")

# The approved words, pinned.
func approved_words() -> void:
	var item := MoonTales.find(ID)
	check(item.name == "Where the Lanterns Go" and item.offer == "Wisp would like a second opinion about a lantern.", "Title and offer")
	check(item.accept == "Look through the glass" and item.decline == "Not now", "Invitation buttons")
	check(item.stages.map(func(stage: Dictionary) -> String: return stage.id) == STAGES, "Six parts, in order")
	check(item.stages.map(func(stage: Dictionary) -> String: return str(stage.get("hint", ""))) == ["Walk with Wisp to Moonwater.", "Choose a place for the lantern.", "Choose a place for the lantern.", "Watch the far bank with Wisp.", "Watch the far bank with Wisp.", "Bring the lantern home."], "The Journal's steps")
	check(item.stages[2].prompt == "Where shall we set it?" and item.stages[2].done == "Set it afloat", "The water's prompt and button")
	check(item.stages.map(func(stage: Dictionary) -> String: return str(stage.get("beats", [{}]).back().get("next", ""))) == ["Walk with Wisp", "Choose a place", "", "Watch a little longer", "Carry it home", "Finish"], "The buttons between parts")
	# Wisp hands the lantern over at Moonwater and holds none until it is lifted out at the far bank (Codex, MSG-0097, MSG-0099).
	var water: Dictionary = item.stages[1]
	check(str(water.pose).ends_with("wisp_lantern.png") and water.beats.slice(0, 3).all(func(beat: Dictionary) -> bool: return not beat.has("pose")) and str(water.beats[3].pose).ends_with("wisp_everyday.png"), "Wisp lets go of the lantern when it is handed over")
	check(str(item.stages[2].pose).ends_with("wisp_everyday.png") and str(item.stages[3].pose).ends_with("wisp_everyday.png") and not item.stages[3].beats[0].has("pose"), "No lantern in Wisp's arms while choosing a place or watching it float")
	var bank: Dictionary = item.stages[4]
	check(str(bank.pose).ends_with("wisp_everyday.png") and not bank.beats[0].has("pose") and not bank.beats[1].has("pose") and str(bank.beats[2].pose).ends_with("wisp_lantern.png"), "No lantern in Wisp's arms while it floats")
	var scene := MoonTales.scene_def(SCENE)
	var position: Dictionary = scene.categories[0]
	check(position.options.map(func(option: Dictionary) -> String: return option.id) == ["left", "centre", "right"] and position.default == "centre", "Three places, centre first")
	var expected := {"left": [[218, 725], [218, 707], [206, 546], [246, 579]], "centre": [[503, 725], [503, 707], [491, 546], [531, 579]], "right": [[788, 725], [788, 707], [776, 546], [816, 579]]}
	for option in position.options:
		check(option.layers.map(func(layer: Dictionary) -> Array: return [int(layer.at[0]), int(layer.at[1])]) == expected[option.id], option.id + ": E's four pieces at Codex's registration")
		check(option.layers.map(func(layer: Dictionary) -> String: return str(layer.art).get_file()) == ["reflection.png", "glow.png", "air_halo.png", "lantern.png"], option.id + ": drawn reflection, glow, halo, lantern")
	var note: Array = MoonWandering.shared_data().notes.filter(func(entry: Dictionary) -> bool: return entry.id == NOTE)
	check(note.size() == 1 and note[0].familiar == "wisp" and note[0].text == "A second ring · A lantern, a polishing cloth, and two circles in the dust. Wisp is very particular about which parts of the windowsill get cleaned.", "The Grimoire note")
