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
		return {"ok": false, "message": "Your basket is full. Store or harvest a tile to make room."}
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
