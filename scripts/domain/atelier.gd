class_name MoonAtelier
extends RefCounted

var state: MoonState
var store: MoonSaveStore
var registry := MoonAtelierCatalog.new()
var keepers := MoonKeeperCatalog.new()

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

# --- Keeper portraits: a separate Sketchbook library sharing ownership and the
# atomic commit boundary with animal designs, never their records or displays.

func keeper(id: String) -> Dictionary:
	for item in state.value.atelier.keeper_designs:
		if item.id == id: return item.duplicate(true)
	return {}

func keeper_owned(appearance: Dictionary) -> bool:
	return keepers.valid_appearance(appearance, state.value.atelier.unlocked)

# Trims identity details and drops empty ones; {} means none.
static func tidy_identity(identity: Dictionary) -> Dictionary:
	var kept := {}
	for key in identity:
		var text := str(identity[key]).strip_edges()
		if not text.is_empty(): kept[key] = text
	return kept

# `identity` (title and pronouns) is optional: null keeps what the Keeper had.
func save_keeper(id: String, title: String, notes: String, appearance: Dictionary, revision: int = -1, identity: Variant = null) -> Dictionary:
	if not keeper_owned(appearance): return result(false, "Craft or remove the locked piece before saving. Previewing it is always free.")
	var details := {}
	if identity is Dictionary:
		details = tidy_identity(identity)
		if not details.is_empty() and not store.valid_identity(details): return result(false, "Keep a title within 40 characters and pronouns within 24, each on one line.")
	if not store.valid_name(title): return result(false, "Keep your Keeper's name within 40 characters on one line.")
	if not store.valid_notes(notes): return result(false, "Keep notes within 280 characters and 12 lines.")
	var candidate := copy_state()
	var records: Array = candidate.value.atelier.keeper_designs
	var index := -1
	for i in records.size():
		if records[i].id == id: index = i
	if not id.is_empty() and index == -1: return result(false, "That Keeper is no longer in your sketchbook.")
	if index == -1:
		if records.size() >= MoonSaveStore.MAX_KEEPERS: return result(false, "Your sketchbook is full. Remove a sketch to make room.")
		id = Crypto.new().generate_random_bytes(16).hex_encode()
		records.append({"id": id, "name": title.strip_edges(), "notes": notes.strip_edges(), "appearance": appearance.duplicate(true), "revision": 1})
		if not details.is_empty(): records.back()["identity"] = details
	else:
		var entry: Dictionary = records[index]
		if revision >= 0 and int(entry.revision) != revision: return result(false, "This Keeper changed after you opened it. Your sketch is kept; nothing was overwritten.")
		entry.name = title.strip_edges()
		entry.notes = notes.strip_edges()
		entry.appearance = appearance.duplicate(true)
		if identity is Dictionary:
			if details.is_empty(): entry.erase("identity")
			else: entry["identity"] = details
		entry.revision = int(entry.revision) + 1
	return commit(candidate, "Tucked into your sketchbook.", id)

func duplicate_keeper(id: String) -> Dictionary:
	var original := keeper(id)
	if original.is_empty(): return result(false, "Choose a saved Keeper first.")
	if not keeper_owned(original.appearance): return result(false, "This Keeper uses a piece you no longer own.")
	return save_keeper("", str(original.name).left(33) + " (copy)", original.notes, original.appearance, -1, original.get("identity", {}))

func delete_keeper(id: String) -> Dictionary:
	var candidate := copy_state()
	var records: Array = candidate.value.atelier.keeper_designs
	var found := false
	for i in records.size():
		if records[i].id == id:
			records.remove_at(i)
			found = true
			break
	if not found: return result(false, "That Keeper is no longer in your sketchbook.")
	for frame in candidate.value.atelier.portrait_displays.keys():
		if candidate.value.atelier.portrait_displays[frame] == id: candidate.value.atelier.portrait_displays.erase(frame)
	candidate.value.atelier.keeper_companions.erase(id)
	MoonSketchbook.forget_keeper(candidate.value.atelier, id)
	MoonSanctuary.forget_keeper(candidate.value, id)
	return commit(candidate, "Sketch removed. Its sanctuary frame is empty again.")

# A Keeper's companion is one familiar who lives in the burrow. A familiar
# may keep company with several Keepers; choosing none clears the link.
func set_companion(keeper_id: String, familiar_id: String) -> Dictionary:
	if keeper(keeper_id).is_empty(): return result(false, "That Keeper is no longer in your sketchbook.")
	if not familiar_id.is_empty() and familiar_id not in state.value.familiars: return result(false, "Only a friend who lives here can keep them company.")
	var candidate := copy_state()
	if familiar_id.is_empty(): candidate.value.atelier.keeper_companions.erase(keeper_id)
	else: candidate.value.atelier.keeper_companions[keeper_id] = familiar_id
	var name: String = store.catalog.find_entry("familiars", familiar_id).get("name", "")
	return commit(candidate, name + " will keep them company." if not familiar_id.is_empty() else "They will wander on their own for now.")

# Saved outfits: the outfit pieces and colours of a Keeper, reusable on any
# Keeper. Owned pieces only, so an outfit can always be worn.
func save_outfit(title: String, appearance: Dictionary) -> Dictionary:
	if not keeper_owned(appearance): return result(false, "Craft or remove the locked piece before saving this outfit.")
	if not store.valid_name(title) or title.strip_edges().is_empty(): return result(false, "Give the outfit a name of up to 40 characters.")
	var candidate := copy_state()
	var outfits: Array = candidate.value.atelier.get("keeper_outfits", [])
	if outfits.size() >= MoonWardrobe.MAX_OUTFITS: return result(false, "Your outfit rail is full. Remove one to make room.")
	var outfit := MoonWardrobe.new().capture(appearance)
	outfit["id"] = Crypto.new().generate_random_bytes(16).hex_encode()
	outfit["name"] = title.strip_edges()
	outfits.append(outfit)
	candidate.value.atelier["keeper_outfits"] = outfits
	return commit(candidate, "“%s” is on your outfit rail, for any Keeper." % outfit.name, outfit.id)

func delete_outfit(id: String) -> Dictionary:
	var candidate := copy_state()
	var outfits: Array = candidate.value.atelier.get("keeper_outfits", [])
	var kept := outfits.filter(func(item: Dictionary) -> bool: return item.id != id)
	if kept.size() == outfits.size(): return result(false, "That outfit is no longer on your rail.")
	candidate.value.atelier["keeper_outfits"] = kept
	return commit(candidate, "Outfit removed. Keepers wearing it are unchanged.")

# Renames a saved outfit; its pieces and colours are untouched.
func rename_outfit(id: String, title: String) -> Dictionary:
	if not store.valid_name(title) or title.strip_edges().is_empty(): return result(false, "Give the outfit a name of up to 40 characters.")
	var candidate := copy_state()
	for outfit in candidate.value.atelier.get("keeper_outfits", []):
		if outfit.id == id:
			if outfit.name == title.strip_edges(): return result(false, "That is already its name.")
			outfit.name = title.strip_edges()
			return commit(candidate, "Renamed “%s”." % outfit.name, id)
	return result(false, "That outfit is no longer on your rail.")

func outfits() -> Array:
	return state.value.atelier.get("keeper_outfits", [])

func companion(keeper_id: String) -> String:
	return state.value.atelier.keeper_companions.get(keeper_id, "")

func hang_portrait(id: String, frame: String) -> Dictionary:
	if store.frame_entry(frame).is_empty() or (not id.is_empty() and keeper(id).is_empty()): return result(false, "Choose a saved Keeper and a frame.")
	var candidate := copy_state()
	if id.is_empty(): candidate.value.atelier.portrait_displays.erase(frame)
	else: candidate.value.atelier.portrait_displays[frame] = id
	return commit(candidate, "Your portrait now hangs in the sanctuary." if not id.is_empty() else "The frame is resting empty.")

func displayed_frame(id: String) -> String:
	for frame in state.value.atelier.portrait_displays:
		if state.value.atelier.portrait_displays[frame] == id: return frame
	return ""
