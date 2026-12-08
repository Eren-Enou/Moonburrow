class_name MoonAtelier
extends RefCounted

var state: MoonState
var store: MoonSaveStore
var registry := MoonAtelierCatalog.new()

func _init(s: MoonState, persistence: MoonSaveStore) -> void:
	state = s
	store = persistence

func design(id: String) -> Dictionary:
	for item in state.value.atelier.designs:
		if item.id == id: return item.duplicate(true)
	return {}

func result(ok: bool, message: String, id: String = "") -> Dictionary:
	return {"ok": ok, "message": message, "id": id}

func commit(candidate: MoonState, message: String, id: String = "") -> Dictionary:
	if not store.save(candidate): return result(false, "Your changes could not be saved. Your previous design and materials are safe.")
	# Preserve the state object's identity, including existing domain references.
	state.value = candidate.value
	return result(true, message, id)

func copy_state() -> MoonState:
	var candidate := MoonState.new()
	candidate.value = state.value.duplicate(true)
	return candidate

func save_design(id: String, title: String, appearance: Dictionary) -> Dictionary:
	if not registry.valid_appearance(appearance, state.value.atelier.unlocked): return result(false, "Choose compatible pieces you own before saving.")
	if title.length() > 40 or title.contains("\n") or title.contains("\r"): return result(false, "Keep your character's name within 40 characters on one line.")
	var candidate := copy_state()
	var index := -1
	for i in candidate.value.atelier.designs.size():
		if candidate.value.atelier.designs[i].id == id: index = i
	if not id.is_empty() and index == -1: return result(false, "That character is no longer in your sketchbook.")
	if index == -1:
		if candidate.value.atelier.designs.size() >= 64: return result(false, "Your sketchbook is full. Keep a favorite or remove a sketch to make room.")
		id = Crypto.new().generate_random_bytes(16).hex_encode()
		candidate.value.atelier.designs.append({"id": id, "name": title.strip_edges(), "appearance": appearance.duplicate(true), "revision": 1})
	else:
		var entry: Dictionary = candidate.value.atelier.designs[index]
		entry.name = title.strip_edges()
		entry.appearance = appearance.duplicate(true)
		entry.revision += 1
	return commit(candidate, "Tucked into your sketchbook.", id)

func duplicate_design(id: String) -> Dictionary:
	var original := design(id)
	if original.is_empty(): return result(false, "Choose a saved character first.")
	return save_design("", str(original.name).left(33) + " (copy)", original.appearance)

func delete_design(id: String) -> Dictionary:
	var candidate := copy_state()
	var found := false
	for i in candidate.value.atelier.designs.size():
		if candidate.value.atelier.designs[i].id == id:
			candidate.value.atelier.designs.remove_at(i)
			found = true
			break
	if not found: return result(false, "That character is no longer in your sketchbook.")
	for anchor in candidate.value.atelier.displays.keys():
		if candidate.value.atelier.displays[anchor] == id: candidate.value.atelier.displays.erase(anchor)
	return commit(candidate, "Sketch removed. Its room spots return to their original guests.")

func display(id: String, anchor: String) -> Dictionary:
	if store.catalog.find_entry("familiars", anchor).is_empty() or (not id.is_empty() and design(id).is_empty()): return result(false, "Choose a saved character and a guest spot.")
	var candidate := copy_state()
	if id.is_empty(): candidate.value.atelier.displays.erase(anchor)
	else: candidate.value.atelier.displays[anchor] = id
	return commit(candidate, "Your sanctuary display is saved.")

func pin(id: String) -> Dictionary:
	if id != "" and (registry.entry("parts", id).is_empty() or registry.owned(id, state.value.atelier.unlocked)): return result(false, "Choose a piece you have yet to make.")
	var candidate := copy_state()
	candidate.value.atelier.project = id
	return commit(candidate, "Project pinned." if id != "" else "Project unpinned.")

func craft(id: String) -> Dictionary:
	var part := registry.entry("parts", id)
	if part.is_empty() or registry.owned(id, state.value.atelier.unlocked): return result(false, "That piece is already yours, or is unknown. Nothing was spent.")
	if state.value.familiars.size() < int(part.unlock_familiars): return result(false, "Welcome your first familiar to learn this keepsake.")
	for ingredient in part.requirements:
		if int(state.value.inventory.get(ingredient, 0)) < int(part.requirements[ingredient]): return result(false, "Gather the listed pantry ingredients first.")
	var candidate := copy_state()
	for ingredient in part.requirements: candidate.value.inventory[ingredient] -= int(part.requirements[ingredient])
	candidate.value.atelier.unlocked.append(id)
	if candidate.value.atelier.project == id: candidate.value.atelier.project = ""
	return commit(candidate, part.name + " is yours, for every character you make.")

func resident(visible: bool, sound: bool) -> Dictionary:
	var candidate := copy_state()
	candidate.value.atelier.resident = {"visible": visible, "sound": sound}
	return commit(candidate, "Companion preferences saved.")
