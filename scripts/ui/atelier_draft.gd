class_name MoonAtelierDraft
extends RefCounted

var value: Dictionary = {}
var baseline := ""
var history: Array[Dictionary] = []
# What Undo took away, newest last, until something new is chosen.
var undone: Array[Dictionary] = []
# A look set aside to compare with. Only while this sketch is open.
var aside: Dictionary = {}
var domain: MoonAtelier
var path: String
# "familiar" keeps the original animal draft format; "keeper" adds notes and
# a profile marker, in its own file, so neither recovery can be misread.
var profile := "familiar"

func _init(rules: MoonAtelier, file_path: String, kind: String = "familiar") -> void:
	domain = rules
	path = file_path
	profile = kind

func keeper() -> bool:
	return profile == "keeper"

func record(id: String) -> Dictionary:
	return domain.keeper(id) if keeper() else domain.design(id)

func default_appearance() -> Dictionary:
	return domain.keepers.default_appearance() if keeper() else domain.registry.default_appearance()

func previewable(appearance: Variant) -> bool:
	return domain.keepers.valid_appearance(appearance, [], true) if keeper() else domain.registry.valid_appearance(appearance, [], true)

func snapshot() -> String:
	var fields := {"name": value.get("name", ""), "appearance": value.get("appearance", {})}
	if keeper():
		fields.notes = value.get("notes", "")
		fields.identity = MoonAtelier.tidy_identity(value.get("identity", {}))
	return JSON.stringify(fields, "", true)

func open(id: String = "") -> void:
	var design := record(id)
	value = {"id": id, "revision": design.get("revision", 0), "name": design.get("name", ""),
		"appearance": design.get("appearance", default_appearance()).duplicate(true)}
	if keeper():
		value.profile = "keeper"
		value.notes = design.get("notes", "")
		value.identity = design.get("identity", {}).duplicate()
	baseline = snapshot()
	history.clear()
	undone.clear()
	aside = {}

func dirty() -> bool:
	return not value.is_empty() and baseline != snapshot()

func change(appearance: Dictionary) -> void:
	if appearance == value.appearance: return
	history.append(value.duplicate(true))
	if history.size() > 40: history.pop_front()
	undone.clear()
	value.appearance = appearance.duplicate(true)

func undo() -> void:
	if not history.is_empty(): value = history.pop_back()

func flush() -> bool:
	if value.is_empty(): return true
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify(value))
	file.flush()
	file.close()
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

func recover() -> bool:
	if not FileAccess.file_exists(path) or FileAccess.get_file_as_bytes(path).size() > 65536: return false
	var saved = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not saved is Dictionary or not saved.get("id") is String or not saved.get("name") is String: return false
	if not domain.store.valid_name(saved.name): return false
	if keeper() and (saved.get("profile") != "keeper" or not domain.store.valid_notes(saved.get("notes"))): return false
	if keeper() and saved.has("identity"):
		if not saved.identity is Dictionary: return false
		var details := MoonAtelier.tidy_identity(saved.identity)
		if not details.is_empty() and not domain.store.valid_identity(details): return false
	if not previewable(saved.get("appearance")): return false
	var id: String = saved.id
	var design := record(id)
	if id != "" and (design.is_empty() or saved.get("revision") != design.revision): return false
	open(id)
	value = saved.duplicate(true)
	return true

func discard() -> void:
	value = {}
	history.clear()
	undone.clear()
	aside = {}
	baseline = ""
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".tmp")
