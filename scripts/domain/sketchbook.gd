class_name MoonSketchbook
extends RefCounted

# What a full sketchbook is for once nothing is left to earn: pages the
# player gathers Keepers on, under any heading they like, and whole looks a
# single Keeper can keep and change between. A page may begin with an idea
# (content/prompts.json). Nothing here is checked, counted toward anything or
# rewarded: the game never says whether a Keeper suits an idea, and a page is
# finished when the player says so, or never.

const MAX_PAGES := 24
const MAX_LOOKS := 6          # kept looks for one Keeper
const MAX_LOOKS_IN_ALL := 96  # across the sketchbook, so a save stays small

static var shared: Dictionary = {}
var data: Dictionary = shared_data()
var atelier: MoonAtelier
# Ideas already shown since the game opened, so "Others" brings new ones.
var shown: Array = []

static func shared_data() -> Dictionary:
	if shared.is_empty(): shared = JSON.parse_string(FileAccess.get_file_as_string("res://content/prompts.json"))
	return shared

func _init(rules: MoonAtelier = null) -> void:
	atelier = rules

static func prompt(id: String) -> Dictionary:
	for item in shared_data().prompts:
		if item.id == id: return item
	return {}

static func tidy(text: String) -> String:
	return MoonSanctuary.tidy_name(text)

# --- Pages ---------------------------------------------------------------

func pages() -> Array:
	return atelier.state.value.atelier.get("keeper_pages", [])

func page(index: int) -> Dictionary:
	return pages()[index] if index >= 0 and index < pages().size() else {}

func missing() -> Dictionary:
	return atelier.result(false, "That page is no longer in your sketchbook.")

func new_page(title: String, prompt_id: String = "") -> Dictionary:
	title = tidy(title)
	if title.is_empty(): return atelier.result(false, "A page needs a heading, even a small one.")
	if pages().size() >= MAX_PAGES: return atelier.result(false, "Let one page go to make room for another.")
	if not prompt_id.is_empty() and prompt(prompt_id).is_empty(): return atelier.result(false, "That idea has wandered off.")
	var candidate := atelier.copy_state()
	if not candidate.value.atelier.has("keeper_pages"): candidate.value.atelier["keeper_pages"] = []
	candidate.value.atelier.keeper_pages.append({"name": title, "prompt": prompt_id, "keepers": [], "finished": false})
	var outcome := atelier.commit(candidate, "A new page: “%s”." % title)
	outcome["index"] = pages().size() - 1
	return outcome

func rename_page(index: int, title: String) -> Dictionary:
	title = tidy(title)
	if page(index).is_empty(): return missing()
	if title.is_empty(): return atelier.result(false, "A page needs a heading, even a small one.")
	var candidate := atelier.copy_state()
	candidate.value.atelier.keeper_pages[index].name = title
	return atelier.commit(candidate, "The page is now called “%s”." % title)

func remove_page(index: int) -> Dictionary:
	if page(index).is_empty(): return missing()
	var title := str(page(index).name)
	var candidate := atelier.copy_state()
	candidate.value.atelier.keeper_pages.remove_at(index)
	if candidate.value.atelier.keeper_pages.is_empty(): candidate.value.atelier.erase("keeper_pages")
	return atelier.commit(candidate, "“%s” is gone. Everyone on it is still in your sketchbook." % title)

# On the page if they were not, off it if they were.
func toggle(index: int, keeper_id: String) -> Dictionary:
	if page(index).is_empty(): return missing()
	if atelier.keeper(keeper_id).is_empty(): return atelier.result(false, "That Keeper is no longer in your sketchbook.")
	var candidate := atelier.copy_state()
	var there: Array = candidate.value.atelier.keeper_pages[index].keepers
	var leaving := keeper_id in there
	if leaving: there.erase(keeper_id)
	else: there.append(keeper_id)
	return atelier.commit(candidate, "Taken off “%s”." % page(index).name if leaving else "Now on “%s”." % page(index).name)

# Only the player's word for it, and it can be taken back.
func set_finished(index: int, finished: bool) -> Dictionary:
	if page(index).is_empty(): return missing()
	var candidate := atelier.copy_state()
	candidate.value.atelier.keeper_pages[index].finished = finished
	return atelier.commit(candidate, "“%s” is finished, because you say so." % page(index).name if finished else "“%s” is open again." % page(index).name)

func pages_with(keeper_id: String) -> Array:
	return range(pages().size()).filter(func(index: int) -> bool: return keeper_id in pages()[index].keepers)

# --- Ideas ---------------------------------------------------------------

# Ideas about friends who live here and places already open; the rest would
# give something away.
func suits_now(item: Dictionary) -> bool:
	var about: Dictionary = item.get("about", {})
	if about.has("familiar") and about.familiar not in atelier.state.value.familiars: return false
	if about.has("place"): return MoonWandering.new(atelier.state, atelier.store.catalog).open(str(about.place))
	if about.has("light"): return MoonSanctuary.new(atelier.state).available(str(about.light))
	return true

# A few ideas not yet on a page and not just shown, in a shuffled order.
func ideas(count: int = 3, rng: RandomNumberGenerator = null) -> Array:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var used: Array = pages().map(func(item: Dictionary) -> String: return str(item.prompt))
	var all: Array = data.prompts.filter(func(item: Dictionary) -> bool: return suits_now(item) and item.id not in used)
	var fresh: Array = all.filter(func(item: Dictionary) -> bool: return item.id not in shown)
	if fresh.size() < mini(count, all.size()):
		shown.clear()
		fresh = all
	var result: Array = []
	# Different kinds of idea side by side, where there are any.
	while result.size() < count and not fresh.is_empty():
		var kinds: Array = result.map(func(item: Dictionary) -> String: return str(item.kind))
		var varied: Array = fresh.filter(func(item: Dictionary) -> bool: return item.kind not in kinds)
		var pool: Array = varied if not varied.is_empty() else fresh
		var chosen: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
		fresh = fresh.filter(func(item: Dictionary) -> bool: return item.id != chosen.id)
		result.append(chosen)
		shown.append(chosen.id)
	return result

# --- One Keeper, several looks -------------------------------------------

func looks(keeper_id: String) -> Array:
	return atelier.state.value.atelier.get("keeper_looks", {}).get(keeper_id, [])

func looks_in_all() -> int:
	var total := 0
	for keeper_id in atelier.state.value.atelier.get("keeper_looks", {}): total += looks(keeper_id).size()
	return total

static func same(one: Dictionary, other: Dictionary) -> bool:
	return JSON.stringify(one) == JSON.stringify(other)

func kept_as(keeper_id: String, appearance: Dictionary) -> int:
	var kept := looks(keeper_id)
	for index in kept.size():
		if same(kept[index].appearance, appearance): return index
	return -1

func room_for_look(keeper_id: String) -> bool:
	return looks(keeper_id).size() < MAX_LOOKS and looks_in_all() < MAX_LOOKS_IN_ALL

func free_name(keeper_id: String) -> String:
	var taken: Array = looks(keeper_id).map(func(item: Dictionary) -> String: return str(item.name))
	var number := 1
	while "Look %d" % number in taken: number += 1
	return "Look %d" % number

func keep_look(keeper_id: String, appearance: Dictionary, title: String = "") -> Dictionary:
	if atelier.keeper(keeper_id).is_empty(): return atelier.result(false, "Save your Keeper first; then they can keep other looks.")
	if not atelier.keeper_owned(appearance): return atelier.result(false, "Craft or remove the locked piece before keeping this look.")
	if kept_as(keeper_id, appearance) != -1: return atelier.result(false, "That look is already kept, as “%s”." % looks(keeper_id)[kept_as(keeper_id, appearance)].name)
	if not room_for_look(keeper_id): return atelier.result(false, "Let one of their looks go to make room for another.")
	title = tidy(title)
	var candidate := atelier.copy_state()
	var look := {"name": title if not title.is_empty() else free_name(keeper_id), "appearance": appearance.duplicate(true)}
	if not candidate.value.atelier.has("keeper_looks"): candidate.value.atelier["keeper_looks"] = {}
	if not candidate.value.atelier.keeper_looks.has(keeper_id): candidate.value.atelier.keeper_looks[keeper_id] = []
	candidate.value.atelier.keeper_looks[keeper_id].append(look)
	return atelier.commit(candidate, "Kept as “%s”." % look.name, keeper_id)

func rename_look(keeper_id: String, index: int, title: String) -> Dictionary:
	title = tidy(title)
	if index < 0 or index >= looks(keeper_id).size(): return atelier.result(false, "That look is no longer kept.")
	if title.is_empty(): return atelier.result(false, "It needs a name, even a small one.")
	var candidate := atelier.copy_state()
	candidate.value.atelier.keeper_looks[keeper_id][index].name = title
	return atelier.commit(candidate, "Now called “%s”." % title, keeper_id)

func remove_look(keeper_id: String, index: int) -> Dictionary:
	if index < 0 or index >= looks(keeper_id).size(): return atelier.result(false, "That look is no longer kept.")
	var title := str(looks(keeper_id)[index].name)
	var candidate := atelier.copy_state()
	candidate.value.atelier.keeper_looks[keeper_id].remove_at(index)
	forget_empty(candidate.value.atelier, keeper_id)
	return atelier.commit(candidate, "“%s” is no longer kept. They are dressed just as they were." % title, keeper_id)

# Changes a saved Keeper into a kept look. What they were wearing is kept in
# turn, so changing never loses anything.
func change_into(keeper_id: String, index: int) -> Dictionary:
	var record := atelier.keeper(keeper_id)
	if record.is_empty() or index < 0 or index >= looks(keeper_id).size(): return atelier.result(false, "That look is no longer kept.")
	var wanted: Dictionary = looks(keeper_id)[index]
	if same(wanted.appearance, record.appearance): return atelier.result(false, "They are wearing it now.")
	if not atelier.keeper_owned(wanted.appearance): return atelier.result(false, "This look uses a piece you no longer own.")
	var candidate := atelier.copy_state()
	var before := ""
	if kept_as(keeper_id, record.appearance) == -1:
		if not room_for_look(keeper_id): return atelier.result(false, "What they are wearing is not kept yet, and there is no room for it. Let one of their looks go first.")
		before = free_name(keeper_id)
		candidate.value.atelier.keeper_looks[keeper_id].append({"name": before, "appearance": record.appearance.duplicate(true)})
	for item in candidate.value.atelier.keeper_designs:
		if item.id == keeper_id:
			item.appearance = wanted.appearance.duplicate(true)
			item.revision = int(item.revision) + 1
	return atelier.commit(candidate, "Changed into “%s”.%s" % [wanted.name, " What they wore before is kept as “%s”." % before if not before.is_empty() else ""], keeper_id)

static func forget_empty(value: Dictionary, keeper_id: String) -> void:
	if value.get("keeper_looks", {}).get(keeper_id, []).is_empty() and value.has("keeper_looks"): value.keeper_looks.erase(keeper_id)
	if value.has("keeper_looks") and value.keeper_looks.is_empty(): value.erase("keeper_looks")

# A Keeper who leaves the sketchbook leaves its pages, and takes their looks.
static func forget_keeper(value: Dictionary, keeper_id: String) -> void:
	for item in value.get("keeper_pages", []): item.keepers.erase(keeper_id)
	if value.has("keeper_looks"):
		value.keeper_looks.erase(keeper_id)
		forget_empty(value, keeper_id)

# --- Save validation -----------------------------------------------------

static func valid_title(value: Variant) -> bool:
	return value is String and not value.is_empty() and value == tidy(value)

func valid_pages(value: Variant, keeper_ids: Array) -> bool:
	if not value is Array or value.is_empty() or value.size() > MAX_PAGES: return false
	for item in value:
		if not item is Dictionary or item.size() != 4 or not valid_title(item.get("name")): return false
		if not item.get("prompt") is String or (item.prompt != "" and prompt(item.prompt).is_empty()): return false
		if not item.get("finished") is bool or not item.get("keepers") is Array: return false
		var seen: Array = []
		for keeper_id in item.keepers:
			if not keeper_id is String or keeper_id not in keeper_ids or keeper_id in seen: return false
			seen.append(keeper_id)
	return true

func valid_looks(value: Variant, keeper_ids: Array, appearance_ok: Callable) -> bool:
	if not value is Dictionary or value.is_empty(): return false
	var total := 0
	for keeper_id in value:
		var kept: Variant = value[keeper_id]
		if keeper_id not in keeper_ids or not kept is Array or kept.is_empty() or kept.size() > MAX_LOOKS: return false
		total += kept.size()
		for item in kept:
			if not item is Dictionary or item.size() != 2 or not valid_title(item.get("name")) or not appearance_ok.call(item.get("appearance")): return false
	return total <= MAX_LOOKS_IN_ALL

# --- Content validation --------------------------------------------------

# Words that would turn an idea into an assignment or a judgement.
const JUDGING := ["must", "should", "best", "perfect", "correct", "score", "beautiful", "attractive", "fashionable", "wrong", "ugly", "better"]

func validate(catalog: MoonCatalog, wandering: MoonWandering) -> PackedStringArray:
	var errors := PackedStringArray()
	var ids: Array = []
	for item in data.get("prompts", []):
		var id := str(item.get("id", ""))
		if id.is_empty() or not id.is_valid_identifier() or id in ids: errors.append("Idea ids must be unique letters, digits and underscores: " + id)
		ids.append(id)
		for key in ["name", "idea", "kind"]:
			if str(item.get(key, "")).is_empty(): errors.append("Idea %s has no %s" % [id, key])
		if not valid_title(item.get("name")): errors.append("Idea %s: its name is also a page's heading, so one line of at most 40 letters" % id)
		for word in (str(item.get("idea", "")) + " " + str(item.get("name", ""))).to_lower().split(" "):
			if word.trim_suffix(".").trim_suffix(",").trim_suffix("?") in JUDGING: errors.append("Idea %s judges or demands: “%s”" % [id, word])
		var about: Variant = item.get("about", {})
		if not about is Dictionary: errors.append("Idea %s: about must be an object" % id)
		else:
			for key in about:
				match key:
					"familiar": if catalog.find_entry("familiars", str(about[key])).is_empty(): errors.append("Idea %s: unknown familiar" % id)
					"place": if wandering.location(str(about[key])).is_empty(): errors.append("Idea %s: unknown place" % id)
					"light": if MoonSanctuary.new().atmosphere(str(about[key])).is_empty(): errors.append("Idea %s: unknown light" % id)
					_: errors.append("Idea %s: unknown about key %s" % [id, key])
	return errors
