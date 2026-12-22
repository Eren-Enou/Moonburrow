extends SceneTree

# Nyx's "When the Stars Remember" (Astra; approved by Eren, December 22, with
# Ears V2 and Lantern V2), told every way it can be: three first looks x three
# shapes x two departures, 18 tellings, closed and reopened after every step.
# The sky part is new: a shape may be chosen again until its first group
# wakes; groups wake in order, by touch near them or by the button, never
# twice for one tap; leaving resumes at the same group. Each telling must say
# only its own shape's lines, remember the first look, the shape and the
# departure, give the Grimoire note once, and keep its sky. The approved words
# and the art's registration are pinned.

const ID := "nyx_stars"
const SKY := "nyx_starfall_trace"
const SAVE := "user://nyx-tale-test.json"
const NOTE := "nyx_star_trace"
const STAGES := ["nyx_earshot", SKY, "nyx_ordinary_evening", "nyx_home"]
const STORY := ["meadow_story", "ruins_story", "moss_story", "water_story", "star_story"]
const FIRST := {"count": "Nyx lost count over one very small star.",
	"near": "We wondered if two stars had moved a little closer.",
	"quiet": "We sat together until Nyx lost count."}
const SHAPES := {
	"cup": {"reply": "“The good one? With the little chip?”", "wakes": ["“That’s the rim.”", "“A little deeper. It’s a generous cup.”", "“Leave the handle turned out.”"],
		"after": "“I’ve been trying to catch somebody doing it ever since.”", "home": "“Caught you.”",
		"remember": "We set the good cup among the stars, its handle turned out. Back home, Nyx caught me turning it.", "visit": "“I’ve turned yours round too.”"},
	"ears": {"reply": "“I know just the pair.”", "wakes": ["“There’s one.”", "“The other one leans a little.”", "“Yes. Just like that.”"],
		"after": "“They said it back.”", "home": "Beside you, one of Nyx’s ears dips. Then the other.",
		"remember": "We put two uneven ears in the sky. I know how to say goodnight without making a sound.", "visit": "“Watch. I can say goodnight with just one now.”"},
	"lantern": {"reply": "“The one we leave by the door.”", "wakes": ["“There’s the little roof.”", "“Room for the light.”", "“And the loop to hang it by.”"],
		"after": "“I went back a little way so I could come home again.”", "home": "This time you come home together.",
		"remember": "We hung a lantern above Starfall. On the way back we came home twice.", "visit": "“We could take the long way home. Twice.”"}}
const LEAVE := {"stay": "We stayed a little longer. I remember a fine line of grass across my palm.",
	"race": "I challenged Nyx to a race. Nyx got a head start."}
const GENERAL := ["“I’ve given up counting. I kept wanting to go back to my favourites.”", "“I heard the kettle stop this morning. I was quite pleased.”"]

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
	touch()
	var told := 0
	var turn := 0
	for first in FIRST:
		for shape in SHAPES:
			for leave in LEAVE:
				tell(first, shape, leave, turn)
				told += 1
				turn += 1
	check(told == 18, "18 tellings")
	interrupted()
	older_saves()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	print("NYX TALE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func fresh(pages: int = 5, nyx_home: bool = true) -> MoonState:
	var state := MoonState.new()
	state.value.tutorial = 6
	state.value.familiars = ["button", "nyx"] if nyx_home else ["button"]
	for index in pages: state.value.wander.found.append(STORY[index])
	return state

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

# Offered only with Nyx home and all five story pages; nothing else matters.
func unlock() -> void:
	check(MoonTales.new(fresh(5), catalog).available(ID), "Offered with Nyx home and all five story pages")
	check(not MoonTales.new(fresh(4), catalog).available(ID), "Not with four story pages")
	check(not MoonTales.new(fresh(5, false), catalog).available(ID), "Not with Nyx away")
	# The Journal says what is still needed once Nyx is home (contract 1),
	# and keeps the tale counted, unnamed, while Nyx is away.
	for pages in 5:
		var waiting := MoonTales.new(fresh(pages), catalog)
		check(waiting.locked(ID) and waiting.locked_shown().map(func(item: Dictionary) -> String: return item.id) == [ID], "Nyx home with %d pages: the Journal shows what the tale waits for" % pages)
		check(waiting.waiting_count() == MoonTales.new(fresh(pages, false), catalog).waiting_count() - 1, "Shown as waiting on pages, not counted among tales for friends to come (%d pages)" % pages)
	check(not MoonTales.new(fresh(4, false), catalog).locked(ID) and MoonTales.new(fresh(4, false), catalog).locked_shown().is_empty(), "Nyx away: not named in the Journal")
	check(not MoonTales.new(fresh(5), catalog).locked(ID), "Five pages: offered, no longer waiting")
	var none_told := MoonTales.new(fresh(5), catalog)
	check(none_told.record().done.is_empty() and none_told.available(ID), "No other tale needs telling first")

# Touch: the stars that wake next hear a tap near them or between them; other
# groups and the open sky do not. Every shape, every group.
func touch() -> void:
	var tales := MoonTales.new(fresh(), catalog)
	var entry: Dictionary = tales.tale(ID).stages[1]
	var sky := MoonTales.sky_def(str(entry.sky))
	check(float(sky.get("reach", 84.0)) == 84.0, "Reach is 84 painting pixels (34 logical px on a Moto G)")
	for shape in SHAPES:
		var groups: Array = MoonTales.sky_route(entry, shape).groups
		check(groups.size() == 3, shape + ": three groups")
		for index in groups.size():
			for node in groups[index].nodes:
				var star := Vector2(node[0], node[1])
				check(MoonTales.sky_hears(entry, shape, index, star), "%s group %d: its own star is heard" % [shape, index + 1])
				check(MoonTales.sky_hears(entry, shape, index, star + Vector2(80, 0)) or MoonTales.sky_hears(entry, shape, index, star + Vector2(-80, 0)), "%s group %d: near enough is heard" % [shape, index + 1])
			for segment in groups[index].segments:
				var middle := (Vector2(segment[0][0], segment[0][1]) + Vector2(segment[1][0], segment[1][1])) * 0.5
				check(MoonTales.sky_hears(entry, shape, index, middle), "%s group %d: between two of its stars is heard" % [shape, index + 1])
			check(not MoonTales.sky_hears(entry, shape, index, Vector2(100, 1200)), "%s group %d: the open sky is not" % [shape, index + 1])
		check(not MoonTales.sky_hears(entry, shape, 3, Vector2(groups[2].nodes[0][0], groups[2].nodes[0][1])), shape + ": once all are awake, nothing listens")
		for awake in 4:
			var layers := MoonTales.sky_layers(entry, shape, awake)
			check(layers.size() == 2 + awake, "%s at %d: the painting, %d trails and one star layer" % [shape, awake, awake])
	check(MoonTales.sky_layers(entry, "", 0).size() == 1, "No shape: the painting alone")

func tell(first: String, shape: String, leave: String, turn: int) -> void:
	var case := "%s/%s/%s" % [first, shape, leave]
	var tales := MoonTales.new(fresh(), catalog)
	check(tales.start(ID).ok, case + ": it begins")
	tales = reopened(tales, case + " begun")
	at_stage(tales, "nyx_earshot", case)
	check(said(tales).begins_with("By the time you reach Starfall Clearing"), case + ": at Starfall")
	check(tales.answer(ID, "nyx_first_look", first).ok, case + ": first look")
	tales = reopened(tales, case + " after the first look")
	tales.advance(ID)
	tales = reopened(tales, case + " the sky")
	at_stage(tales, SKY, case)
	check(tales.sky_choice(ID).is_empty() and tales.stars_awake(ID) == 0, case + ": nothing chosen yet")
	check(tales.hint(ID, tales.stage(ID)) == "Choose a little thing about home.", case + ": the Journal step before a shape")
	check(not tales.wake_stars(ID, 1).ok, case + ": no stars wake before a shape")
	check(not tales.advance(ID).ok, case + ": cannot look together yet")
	# Try another shape first, change the mind, then choose.
	var other: String = SHAPES.keys()[(SHAPES.keys().find(shape) + 1) % 3]
	var tried := tales.choose_sky(ID, other)
	check(tried.ok and tried.lines == [SHAPES[other].reply], case + ": the other shape's own line")
	tales = reopened(tales, case + " previewing another")
	check(tales.sky_choice(ID) == other, case + ": the preview is kept on reopening")
	check(tales.clear_sky(ID).ok and tales.sky_choice(ID).is_empty(), case + ": choose another clears it")
	var chose := tales.choose_sky(ID, shape)
	check(chose.ok and chose.lines == [SHAPES[shape].reply], case + ": its own line")
	check(tales.hint(ID, tales.stage(ID)) == "Wake the stars with Nyx.", case + ": the Journal step once a shape is chosen")
	tales = reopened(tales, case + " chosen")
	for group in 3:
		check(not tales.wake_stars(ID, group + 2).ok, "%s: group %d cannot wake before %d" % [case, group + 2, group + 1])
		# Alternate touch and button: both go through the same guarded wake.
		var woke := tales.wake_stars(ID, group + 1)
		check(woke.ok and woke.lines == [SHAPES[shape].wakes[group]] and tales.stars_awake(ID) == group + 1, "%s: group %d wakes with its line" % [case, group + 1])
		check(not tales.wake_stars(ID, group + 1).ok and tales.stars_awake(ID) == group + 1, "%s: a second tap for group %d wakes nothing" % [case, group + 1])
		if group == 0:
			check(not tales.clear_sky(ID).ok and not tales.choose_sky(ID, other).ok and tales.sky_choice(ID) == shape, case + ": once waking, the shape is this telling's")
		tales = reopened(tales, "%s group %d" % [case, group + 1])
		check(tales.stars_awake(ID) == group + 1, "%s: resumes with %d awake" % [case, group + 1])
	check(not tales.wake_stars(ID, 4).ok, case + ": nothing past the third group")
	check(tales.advance(ID).ok, case + ": look together")
	tales = reopened(tales, case + " the evening")
	at_stage(tales, "nyx_ordinary_evening", case)
	check(said(tales).ends_with(SHAPES[shape].after), case + ": its own story of the shape")
	for others in SHAPES:
		if others != shape: check(not said(tales).contains(SHAPES[others].after), case + ": not another shape's story")
	check(tales.answer(ID, "nyx_departure", leave).ok, case + ": departure")
	tales = reopened(tales, case + " after the departure")
	# The evening ends on that question: its reply, then "Carry on" home.
	at_stage(tales, "nyx_ordinary_evening", case + " (the reply)")
	check(tales.advance(ID).ok, case + ": on home")
	tales = reopened(tales, case + " home")
	at_stage(tales, "nyx_home", case)
	check(said(tales).ends_with(SHAPES[shape].home), case + ": its own homecoming")
	var end := tales.advance(ID)
	check(end.ok and end.get("finished", false) and end.lines == ["You hear the kettle begin to sing again."], case + ": ends as written")
	check(end.rewards.size() == 1, case + ": one reward")
	tales = reopened(tales, case + " the end")
	check(tales.done(ID) and not tales.start(ID).ok and not tales.advance(ID).ok, case + ": told once")
	check(tales.state.value.wander.notes.count(NOTE) == 1, case + ": the Grimoire note, once")
	check(tales.record().done[ID].picks == {"nyx_first_look": first, SKY: shape, "nyx_departure": leave} and not tales.record().done[ID].has("awake"), case + ": kept the first look, the shape and the departure")
	var kept := tales.kept_sky(ID, SKY)
	check(kept.shape == shape and kept.awake == 3, case + ": the finished sky is kept, every star awake")
	check(tales.memory(ID).lines == [FIRST[first], SHAPES[shape].remember, LEAVE[leave]], "%s: remembered in order: %s" % [case, tales.memory(ID).lines])
	var later: Array = tales.afterwords("nyx")
	check(later == GENERAL + [SHAPES[shape].visit], "%s: the two visits and its own: %s" % [case, later])

# Left at every count, and on the way back: it resumes exactly there.
func interrupted() -> void:
	for awake in 4:
		var tales := MoonTales.new(fresh(), catalog)
		tales.start(ID)
		tales.answer(ID, "nyx_first_look", "quiet")
		tales.advance(ID)
		tales.choose_sky(ID, "lantern")
		for group in awake: tales.wake_stars(ID, group + 1)
		for index in 2: tales = reopened(tales, "closed with %d awake %d" % [awake, index])
		at_stage(tales, SKY, "closed with %d awake" % awake)
		check(tales.sky_choice(ID) == "lantern" and tales.stars_awake(ID) == awake, "Closed with %d awake: resumes there" % awake)
		check(not tales.state.value.wander.notes.has(NOTE), "Closed with %d awake: nothing given yet" % awake)
	var tales := MoonTales.new(fresh(), catalog)
	tales.start(ID)
	tales.answer(ID, "nyx_first_look", "count")
	tales.advance(ID)
	tales.choose_sky(ID, "ears")
	for group in 3: tales.wake_stars(ID, group + 1)
	tales.advance(ID)
	tales.answer(ID, "nyx_departure", "race")
	tales.advance(ID)
	tales = reopened(tales, "on the walk back")
	at_stage(tales, "nyx_home", "on the walk back")
	check(tales.kept_sky(ID, SKY).get("shape", "") == "ears" and tales.kept_sky(ID, SKY).get("awake", 0) == 3 and not tales.record().active[ID].has("awake"), "On the walk back: the shape is kept, all awake, for the memory")
	# A save that claims stars awake with no shape chosen is refused.
	var bad := MoonTales.new(fresh(), catalog)
	bad.start(ID)
	bad.answer(ID, "nyx_first_look", "count")
	bad.advance(ID)
	bad.record().active[ID]["awake"] = 1
	check(not bad.valid_record(bad.record()), "A sky awake without a shape is refused")
	bad.record().active[ID].picks[SKY] = "cup"
	bad.record().active[ID]["awake"] = 4
	check(not bad.valid_record(bad.record()), "More groups awake than the sky has is refused")
	bad.record().active[ID]["awake"] = 2
	check(bad.valid_record(bad.record()), "Two of three awake is a real place to be")

func older_saves() -> void:
	for fixture in ["android_complete_v1.json", "native_partial_v1.json", "native_animal_atelier_v2.json", "keepers_before_painted.json"]:
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(FileAccess.get_file_as_string("res://tests/fixtures/" + fixture))
		file.close()
		var store := MoonSaveStore.new(catalog, SAVE)
		var state := store.load_state()
		check(store.valid(state.value), fixture + ": still loads")
		if "nyx" not in state.value.familiars: state.value.familiars.append("nyx")
		for page in STORY: if page not in state.value.wander.found: state.value.wander.found.append(page)
		var tales := MoonTales.new(state, catalog)
		check(not tales.done(ID) and tales.start(ID).ok, fixture + ": can begin Nyx's tale")
		reopened(tales, fixture + " begun")

func approved_words() -> void:
	var item := MoonTales.new(fresh(), catalog).tale(ID)
	check(item.name == "When the Stars Remember" and item.offer == "Nyx wants to find out how far the sound of the kettle carries.", "Title and offer")
	check(item.locked == "Find all five island story pages.", "The Journal's words while pages are missing")
	check(item.accept == "Walk with Nyx" and item.decline == "Not now", "Invitation buttons")
	check(JSON.stringify(item.requires) == JSON.stringify([{"kind": "familiar", "id": "nyx"}, {"kind": "story", "count": 5.0}]), "Needs Nyx and the five story pages, nothing else")
	check(item.stages.map(func(stage: Dictionary) -> String: return stage.id) == STAGES, "Four parts, in order")
	check(item.stages.map(func(stage: Dictionary) -> String: return str(stage.get("hint", ""))) == ["Look up with Nyx at Starfall Clearing.", "Choose a little thing about home.", "Look at the finished constellation.", "Go home together."], "The Journal's steps")
	var sky: Dictionary = item.stages[1]
	check([sky.instruction, sky.wake, sky.again, sky.done] == ["Touch the stars or use the button.", "Wake the stars", "Choose another", "Look together"], "The sky's words")
	check(sky.options.map(func(option: Dictionary) -> String: return option.id) == ["cup", "ears", "lantern"] and sky.options.map(func(option: Dictionary) -> String: return option.text) == ["The Cup", "The Ears", "The Lantern"], "Three shapes")
	check(str(item.stages[0].pose).ends_with("nyx_stars.png") and str(item.stages[3].pose).ends_with("nyx_everyday.png"), "Beneath the Stars (FP2) at Starfall, H5 at home")
	check(item.ending_sky == SKY and item.reward == {"note": NOTE} and not item.has("ending_scene"), "The sky in the memory only; one note")
	check(FileAccess.get_file_as_string("res://content/wanderings.json").contains("\"text\": \"Out of Earshot · Somewhere between home and Starfall, the kettle falls quiet. We gave an ordinary evening a shape we could find again.\""), "The Grimoire note's words")
	# Registration, as Codex's manifests have it (art b84914c).
	var routes: Dictionary = MoonTales.sky_def(str(sky.sky)).routes
	check(at(routes.cup.trails[0]) == Vector2i(411, 334) and at(routes.cup.stars[0]) == Vector2i(395, 320) and at(routes.cup.stars[3]) == Vector2i(372, 297), "Cup registration")
	check(at(routes.ears.trails[0]) == Vector2i(443, 296) and at(routes.ears.stars[0]) == Vector2i(430, 280) and at(routes.ears.stars[3]) == Vector2i(407, 257), "Ears V2 registration")
	check(routes.lantern.groups.map(func(group: Dictionary) -> int: return group.nodes.size()) == [5, 4, 5], "Lantern V2 groups")
	for route in routes.values():
		for layer in route.trails + route.stars: check(ResourceLoader.exists(str(layer[0])), "Sky art exists: " + str(layer[0]))

static func at(layer: Array) -> Vector2i:
	return Vector2i(int(layer[1][0]), int(layer[1][1]))
