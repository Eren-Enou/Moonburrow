class_name MoonProgression
extends RefCounted

var state: MoonState
var catalog: MoonCatalog

func _init(s: MoonState, c: MoonCatalog) -> void:
	state = s
	catalog = c

func available(recipe: Dictionary) -> bool:
	return state.value.familiars.size() >= int(recipe.unlock)

func can_craft(recipe: Dictionary) -> bool:
	if not available(recipe):
		return false
	for id in recipe.requirements:
		if int(state.value.inventory.get(id, 0)) < int(recipe.requirements[id]):
			return false
	return true

func craft(id: String) -> Dictionary:
	var recipe := catalog.find_entry("recipes", id)
	if recipe.is_empty() or not can_craft(recipe):
		return {"ok": false, "message": "Store the required ingredients in your pantry first."}
	for ingredient in recipe.requirements:
		state.value.inventory[ingredient] -= int(recipe.requirements[ingredient])
	state.value.offerings[id] = int(state.value.offerings.get(id, 0)) + 1
	if id not in state.value.recipes:
		state.value.recipes.append(id)
	return {"ok": true, "message": recipe.name + " is ready for the altar.", "cue": "craft"}

func summon(id: String) -> Dictionary:
	var familiar := catalog.find_entry("familiars", id)
	if familiar.is_empty() or id in state.value.familiars:
		return {"ok": false, "message": "This friend already calls the Burrow home."}
	if state.value.familiars.size() < int(familiar.unlock) or int(state.value.offerings.get(familiar.offering, 0)) < 1:
		return {"ok": false, "message": "An offering will help this little soul find you."}
	state.value.offerings[familiar.offering] -= 1
	state.value.familiars.append(id)
	state.value.new_familiars.append(id)
	state.value.dust += int(familiar.reward)
	var rewards := advance_milestones()
	return {"ok": true, "message": "%s has found a home. +%d Moon Dust%s" % [familiar.name, int(familiar.reward), rewards], "discovered": id}

func advance_milestones() -> String:
	var message := ""
	for milestone in catalog.section("milestones"):
		if state.value.familiars.size() >= int(milestone.count) and milestone.id not in state.value.milestones:
			state.value.milestones.append(milestone.id)
			state.value.dust += int(milestone.reward)
			if int(milestone.count) > 0:
				message += "\n" + milestone.name
				if int(milestone.reward) > 0:
					message += " · +%d Dust" % int(milestone.reward)
	return message

func buy(id: String) -> Dictionary:
	var decor := catalog.find_entry("decorations", id)
	if decor.is_empty() or id in state.value.owned_decor or state.value.dust < int(decor.price):
		return {"ok": false, "message": "Gather a little more Moon Dust for this treasure."}
	state.value.dust -= int(decor.price)
	state.value.owned_decor.append(id)
	return {"ok": true, "message": decor.name + " is yours to keep."}

# With move, a treasure already placed elsewhere moves here instead.
func place(slot_id: String, decor_id: String, move: bool = false) -> Dictionary:
	var slot := catalog.find_entry("slots", slot_id)
	if slot.is_empty():
		return {"ok": false, "message": "Unknown decoration nook."}
	if decor_id == "":
		state.value.placements.erase(slot_id)
		return {"ok": true, "message": "A little space cleared."}
	var decor := catalog.find_entry("decorations", decor_id)
	if decor.is_empty() or decor_id not in state.value.owned_decor or decor.category not in slot.categories:
		return {"ok": false, "message": "That treasure belongs in a different nook."}
	for other in state.value.placements.keys():
		if state.value.placements[other] == decor_id and other != slot_id:
			if not move: return {"ok": false, "message": "This treasure is already placed."}
			state.value.placements.erase(other)
	state.value.placements[slot_id] = decor_id
	return {"ok": true, "message": decor.name + " looks lovely here."}
