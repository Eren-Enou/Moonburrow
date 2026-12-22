extends SceneTree

# Cinder's "Something Worth Keeping" (Astra; approved by Eren, December 22),
# told every way it can be: three observations x two quilt places x sharing a
# truffle or just sitting x three last replies, 36 tellings. The game is
# closed and opened again after every step. Each telling must say only its
# own placement line, spend a truffle only when one is shared, remember
# exactly what happened, give the Grimoire note once, and keep the quilt
# where it was left. The approved words are pinned.

const ID := "cinder_keeping"
const SCENE := "cinder_resting_nook"
const SAVE := "user://cinder-tale-test.json"
const NOTE := "cinder_kept_quilt"
const TRUFFLE := "ember_truffle"
const STAGES := ["cinder_inspect", "cinder_place_quilt", "cinder_shared_truffle", "cinder_stay"]
const NOTICE := {"draft": "“From the left. I’ve been disagreeing with it since supper.”",
	"mend": "“Twice. First repair was too neat to hold.”",
	"spot": "“I am testing it. There’s a difference. Mostly in the paperwork.”"}
const PLACES := {"hearth_end": ["The fold nearest the hearth warms first. Cinder nudges the loose corner out toward your feet.", "You put the quilt by the hearth, where the folds warmed first.", "“The warm end’s spoken for. Not by me. By both of us.”"],
	"shadow_end": ["In the shade, Cinder opens both eyes for a moment, then nudges the loose corner out toward your feet.", "You put the quilt in the shade, where the light stayed out of Cinder’s eyes.", "“Best shade in the burrow. Don’t put that on a sign.”"]}
const COMPANY := {"sit": "You stayed, and the corner went quiet.",
	"fetch": "Cinder made a case for one quilt and two ends.",
	"inspect": "Cinder issued one last verdict, with both eyes shut."}
const BASE := "Cinder kept a paw on the mended corner. There was room under the other end."
const CRUMBS := "Cinder left Ember Truffle crumbs on the new arrangement, which made it official."
const CRUMB_VISIT := "“That isn’t a crumb. It’s a small repair.”"
const SHARED := "Cinder takes the truffle with one eye shut. A few crumbs land on the quilt."
const SAT := "You sit. The bench gives a small, familiar creak. Cinder lets out a long breath."
const LAST_LINE := "This time Cinder leaves it there."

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
	for notice in NOTICE:
		for place in PLACES:
			for share in [true, false]:
				for company in COMPANY:
					# Sitting is tried both with truffles in stock and without.
					tell(notice, place, share, company, 2 if share or company == "sit" else 0)
					told += 1
	check(told == 36, "36 tellings")
	interrupted()
	older_saves()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	print("CINDER TALE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func fresh(truffles: int, friends: Array = []) -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["cinder"] + friends
	state.value.offerings[TRUFFLE] = truffles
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

func truffles(tales: MoonTales) -> int:
	return int(tales.state.value.offerings.get(TRUFFLE, 0))

func tell(notice: String, place: String, share: bool, company: String, stock: int) -> void:
	var case := "%s/%s/%s/%s (%d truffles)" % [notice, place, "shared" if share else "sat", company, stock]
	# A friend at home tests the cameos: Button in some tellings, Nyx in others.
	var friends: Array = ["button"] if notice == "draft" else (["nyx"] if notice == "mend" else [])
	var tales := MoonTales.new(fresh(stock, friends), catalog)
	check(tales.available(ID), case + ": offered with only Cinder home")
	check(tales.start(ID).ok, case + ": it begins")
	tales = reopened(tales, case + " begun")
	at_stage(tales, "cinder_inspect", case)
	check(said(tales).begins_with("Cinder noses a folded plum quilt"), case + ": the quilt comes out")
	var answer := tales.answer(ID, "cinder_notice", notice)
	check(answer.ok and " ".join(answer.get("lines", [])).contains(NOTICE[notice]), case + ": only its own reply")
	tales = reopened(tales, case + " after noticing")
	check(said(tales).contains("“Both good. Annoying.”"), case + ": both ends are good")
	tales.advance(ID)
	tales = reopened(tales, case + " the nook")
	at_stage(tales, "cinder_place_quilt", case)
	check(tales.selection(ID, SCENE).quilt.option == "hearth_end", case + ": the quilt starts by the hearth")
	for option in ["shadow_end", "hearth_end", "shadow_end"]:
		var tried := tales.arrange(ID, "quilt", option)
		check(tried.ok, case + ": tries " + option)
	tales = reopened(tales, case + " mid-preview")
	check(tales.selection(ID, SCENE).quilt.option == "shadow_end", case + ": the last place tried is kept on reopening")
	tales.arrange(ID, "quilt", place)
	tales = reopened(tales, case + " chosen")
	var placed := tales.advance(ID)
	var placed_words := " ".join(placed.get("lines", []))
	for other in PLACES: check(placed_words.contains(PLACES[other][0]) == (other == place), "%s: only its own placement line (%s)" % [case, other])
	tales = reopened(tales, case + " the truffle")
	at_stage(tales, "cinder_shared_truffle", case)
	var before := truffles(tales)
	var shared: Dictionary
	if share:
		shared = tales.advance(ID, TRUFFLE)
		check(shared.ok and " ".join(shared.lines).contains(SHARED) and not " ".join(shared.lines).contains(SAT), case + ": the truffle is shared")
		check(truffles(tales) == before - 1, case + ": exactly one truffle spent")
	else:
		shared = tales.pass_by(ID)
		check(shared.ok and " ".join(shared.lines).contains(SAT) and not " ".join(shared.lines).contains(SHARED), case + ": just sitting")
		check(truffles(tales) == before, case + ": nothing spent by sitting")
	tales = reopened(tales, case + " after the truffle")
	at_stage(tales, "cinder_stay", case)
	check(said(tales).contains("“You can use that end. It’s warmer than it looks.”"), case + ": the other end")
	check(tales.answer(ID, "cinder_company", company).ok, case + ": last reply")
	tales = reopened(tales, case + " after the last reply")
	check(said(tales).begins_with("The fringe has stopped moving."), case + ": Cinder falls asleep")
	var end := tales.advance(ID)
	check(end.ok and end.get("finished", false) and end.lines.back() == LAST_LINE, case + ": ends as written")
	check(end.rewards.size() == 1, case + ": one reward")
	tales = reopened(tales, case + " the end")
	check(tales.done(ID) and not tales.start(ID).ok and not tales.advance(ID).ok, case + ": told once")
	check(tales.state.value.wander.notes.count(NOTE) == 1, case + ": the Grimoire note, once")
	check(truffles(tales) == stock - (1 if share else 0), case + ": the right number of truffles in the end")
	var picks: Dictionary = tales.record().done[ID].picks
	var expected := {"cinder_notice": notice, "cinder_company": company}
	if share: expected["cinder_shared_truffle"] = TRUFFLE
	check(picks == expected, "%s: kept what happened: %s" % [case, picks])
	check(tales.kept_arrangement(ID, SCENE).quilt.option == place, case + ": the quilt stays where it was left")
	var memory: Array = tales.memory(ID).lines
	var remembered := [BASE, PLACES[place][1]] + ([CRUMBS] if share else []) + [COMPANY[company]]
	check(memory == remembered, "%s: remembered as it was: %s" % [case, memory])
	var later: Array = tales.afterwords("cinder")
	check(later.has("Cinder pats the quilt with one paw. “Still here. Good.”") and later.has(PLACES[place][2]), case + ": the visits for its own place")
	for other in PLACES: if other != place: check(not later.has(PLACES[other][2]), case + ": no visit for the other place")
	check(later.has(CRUMB_VISIT) == share, case + ": crumbs mentioned only when shared")
	check(later.any(func(line: String) -> bool: return line.begins_with("Button offers a second quilt")) == friends.has("button"), case + ": Button only when Button lives here")
	check(later.any(func(line: String) -> bool: return line.begins_with("Nyx is at the darker end")) == friends.has("nyx"), case + ": Nyx only when Nyx lives here")

# Left in the middle, twice: the quilt waits where it was last tried, and a
# truffle cannot be shared without one in stock, nor twice by a double tap.
func interrupted() -> void:
	var tales := MoonTales.new(fresh(0), catalog)
	tales.start(ID)
	tales.answer(ID, "cinder_notice", "spot")
	tales.advance(ID)
	tales.arrange(ID, "quilt", "shadow_end")
	for index in 3: tales = reopened(tales, "closed in the nook %d" % index)
	at_stage(tales, "cinder_place_quilt", "interrupted")
	check(tales.selection(ID, SCENE).quilt.option == "shadow_end" and not tales.state.value.wander.notes.has(NOTE), "Left in the nook: the quilt waits in the shade, nothing given yet")
	tales.advance(ID)
	tales = reopened(tales, "at the truffle with none")
	check(not tales.advance(ID, TRUFFLE).ok, "No truffle in stock: nothing can be shared")
	at_stage(tales, "cinder_shared_truffle", "a failed share stays put")
	check(not tales.record().active[ID].picks.has("cinder_shared_truffle"), "A failed share records nothing")
	tales.state.value.offerings[TRUFFLE] = 1
	check(tales.advance(ID, TRUFFLE).ok, "Brewed one: shared")
	# The page's button belongs to the truffle part (tales_view.advance's `from`): pressed again, it finds that part done.
	check(str(tales.stage(ID).id) != "cinder_shared_truffle" and truffles(tales) == 0, "A second tap finds the part done and shares nothing more")
	tales = reopened(tales, "after sharing")
	at_stage(tales, "cinder_stay", "after sharing")

# Saves from before this tale existed are untouched, and can begin it.
func older_saves() -> void:
	for fixture in ["android_complete_v1.json", "native_partial_v1.json", "native_animal_atelier_v2.json", "keepers_before_painted.json"]:
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string("res://tests/fixtures/" + fixture))
		file.close()
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.valid(state.value), fixture + ": still loads")
		if "cinder" not in state.value.familiars: state.value.familiars.append("cinder")
		var tales := MoonTales.new(state, catalog)
		check(not tales.done(ID) and tales.start(ID).ok, fixture + ": can begin Cinder's tale")
		reopened(tales, fixture + " begun")

# The approved words, pinned.
func approved_words() -> void:
	var item := MoonTales.new(fresh(0), catalog).tale(ID)
	check(item.name == "Something Worth Keeping" and item.offer == "Cinder is inspecting the warm corner. The corner has not been informed.", "Title and offer")
	check(item.accept == "Hear the verdict" and item.decline == "Not now", "Invitation buttons")
	check(item.requires == [{"kind": "familiar", "id": "cinder"}], "Needs only Cinder at home")
	check(item.stages.map(func(stage: Dictionary) -> String: return stage.id) == STAGES, "Four parts, in order")
	check(item.stages.map(func(stage: Dictionary) -> String: return str(stage.get("hint", ""))) == ["Inspect the warm corner with Cinder.", "Choose an end of the bench for the quilt.", "There’s time for an Ember Truffle, or just for sitting.", "See what Cinder thinks of the other end."], "The Journal's steps")
	var give: Dictionary = item.stages[2]
	check(give.offerings == [TRUFFLE] and give.remembers and give.optional and give.pass == "Just sit", "Only an Ember Truffle, remembered, and sitting always offered")
	check(item.stages[1].done == "Leave it here", "The quilt's button")
	check(item.stages[3].beats[1].pose.ends_with("cinder_sleeping.png") and item.stages.all(func(stage: Dictionary) -> bool: return str(stage.pose).ends_with("cinder_everyday.png")), "Everyday Cinder, then the Sleeping Loaf only as Cinder falls asleep")
	check(item.ending_scene == SCENE and item.reward == {"note": NOTE} and not item.has("redesign"), "The nook under the ending; one note; no redecorating")
	var scene := MoonTales.scene_def(SCENE)
	var quilt: Dictionary = scene.categories[0]
	check(quilt.options.map(func(option: Dictionary) -> String: return option.id) == ["hearth_end", "shadow_end"] and quilt.default == "hearth_end", "Two ends, the hearth first")
	check(registered(quilt.options[0].layers) == ["contact_shadow.png (297, 349) 10", "quilt.png (289, 325) 20"], "The hearth registration")
	check(registered(quilt.options[1].layers) == ["contact_shadow.png (792, 349) 10", "quilt.png (784, 325) 20"], "The shade registration")
	check(quilt.options[0].reaction == "“Warms through. Useful quality.”" and quilt.options[1].reaction == "“Doesn’t glare. That’s a point in its favor.”", "The preview lines")
	check(FileAccess.get_file_as_string("res://content/wanderings.json").contains("\"text\": \"Something Worth Keeping · Cinder says the good quilt has two ends. One was left for the Keeper.\""), "The Grimoire note's words")

func registered(layers: Array) -> Array:
	return layers.map(func(layer: Dictionary) -> String: return "%s %s %d" % [str(layer.art).get_file(), str(Vector2i(int(layer.at[0]), int(layer.at[1]))), int(layer.order)])
