class_name MoonForaging
extends RefCounted

var state: MoonState
var catalog: MoonCatalog

func _init(s: MoonState, c: MoonCatalog) -> void:
	state = s
	catalog = c

func forage(family: String) -> Dictionary:
	var slot: int = state.value.board.find("")
	if slot < 0:
		return {"ok": false, "message": "Your basket is full. Pair up, store or harvest a tile to make room."}
	for ingredient in catalog.section("ingredients"):
		if ingredient.family == family and int(ingredient.tier) == 1:
			state.value.board[slot] = ingredient.id
			return {"ok": true, "message": ingredient.name + " found.", "slot": slot}
	return {"ok": false, "message": "That trail is unknown."}

func move(source: int, target: int) -> Dictionary:
	if source < 0 or source >= 30 or target < 0 or target >= 30 or source == target:
		return {"ok": false, "message": "Choose another tile."}
	var id: String = state.value.board[source]
	if id.is_empty():
		return {"ok": false, "message": "Choose an ingredient first."}
	if state.value.board[target] == "":
		state.value.board[target] = id
		state.value.board[source] = ""
		return {"ok": true, "message": "A little room to grow."}
	var next: String = catalog.ingredient(id).get("next", "")
	if state.value.board[target] == id and not next.is_empty():
		state.value.board[target] = next
		state.value.board[source] = ""
		return {"ok": true, "message": catalog.ingredient(next).name + " blossomed!", "merged": true}
	return {"ok": false, "message": "Merge two matching ingredients of the same tier."}

func collect(index: int, harvest: bool) -> Dictionary:
	if index < 0 or index >= 30 or state.value.board[index] == "":
		return {"ok": false, "message": "Select an ingredient first."}
	var id: String = state.value.board[index]
	var item := catalog.ingredient(id)
	state.value.board[index] = ""
	if harvest:
		var amount := int(item.harvest)
		state.value.dust += amount
		return {"ok": true, "message": "+%d Moon Dust" % amount}
	state.value.inventory[id] = int(state.value.inventory.get(id, 0)) + 1
	return {"ok": true, "message": item.name + " tucked into your pantry."}

# Several finds in one tap, as many as there is room for.
func handful(family: String, count: int = 5) -> Dictionary:
	var found := 0
	var last := {}
	for i in count:
		last = forage(family)
		if not last.ok: break
		found += 1
	if found == 0: return last
	return {"ok": true, "message": "%s × %d found." % [last_found(family), found], "found": found}

func last_found(family: String) -> String:
	for ingredient in catalog.section("ingredients"):
		if ingredient.family == family and int(ingredient.tier) == 1: return ingredient.name
	return ""

# Board tiles holding a finished ingredient the recipe still needs, never more
# of it than it needs.
func storable(requirements: Dictionary) -> Array:
	var result: Array = []
	for id in requirements:
		var need := int(requirements[id]) - int(state.value.inventory.get(id, 0))
		for index in state.value.board.size():
			if need <= 0: break
			if state.value.board[index] != id: continue
			result.append(index)
			need -= 1
	return result

func store_wanted(requirements: Dictionary) -> Dictionary:
	var tiles := storable(requirements)
	if tiles.is_empty(): return {"ok": false, "message": "Nothing here is finished for the wish yet."}
	var names: Array = []
	for index in tiles:
		var title: String = catalog.ingredient(state.value.board[index]).name
		if title not in names: names.append(title)
		collect(index, false)
	return {"ok": true, "message": "%s tucked into your pantry." % " and ".join(names), "stored": tiles.size()}

# Congestion helpers. Both only do what tapping could do, all at once; nothing
# is spent, lost or skipped.

# Sort: like ingredients side by side (by trail, highest tier first), empty
# spaces gathered at the end.
func tidy() -> Dictionary:
	var families: Array = []
	for item in catalog.section("ingredients"):
		if item.family not in families: families.append(item.family)
	var filled: Array = state.value.board.filter(func(id: String) -> bool: return not id.is_empty())
	filled.sort_custom(func(a: String, b: String) -> bool:
		var x := catalog.ingredient(a)
		var y := catalog.ingredient(b)
		if x.family != y.family: return families.find(x.family) < families.find(y.family)
		return int(x.tier) > int(y.tier))
	var board: Array = filled.duplicate()
	while board.size() < 30: board.append("")
	if board == state.value.board: return {"ok": false, "message": "Your basket is already tidy."}
	state.value.board = board
	return {"ok": true, "message": "Everything tucked neatly side by side."}

# Merge every matching pair once, at the tier it is now (a new Moonleaf does
# not merge again in the same pass), so lower tiers a recipe needs are never
# swept away in a chain.
func pair_up() -> Dictionary:
	var counts := {}
	for id in state.value.board:
		if not id.is_empty(): counts[id] = int(counts.get(id, 0)) + 1
	var merged := 0
	var board: Array = state.value.board.duplicate()
	for id in counts:
		var next: String = catalog.ingredient(id).get("next", "")
		if next.is_empty(): continue
		for pair in int(counts[id]) / 2:
			var first := board.find(id)
			var second := board.find(id, first + 1)
			board[first] = next
			board[second] = ""
			merged += 1
	if merged == 0: return {"ok": false, "message": "No matching pairs right now. Forage, store or harvest instead."}
	state.value.board = board
	return {"ok": true, "message": "%d pair%s blossomed together." % [merged, "" if merged == 1 else "s"], "merged": true, "pairs": merged}

# Which board tiles the current wish could use (for gentle highlighting).
func wanted(requirements: Dictionary) -> Array:
	var result: Array = []
	for id in requirements:
		var item := catalog.ingredient(id)
		var have := int(state.value.inventory.get(id, 0))
		if have >= int(requirements[id]): continue
		result.append(id)
		for tier in range(int(item.tier) - 1, 0, -1): result.append("%s_%d" % [item.family, tier])
	return result
