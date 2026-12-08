class_name MoonAtelierDraft
extends RefCounted

var value: Dictionary = {}
var baseline := ""
var history: Array[Dictionary] = []
var domain: MoonAtelier
var path: String

func _init(rules: MoonAtelier, file_path: String) -> void:
	domain = rules
	path = file_path

func snapshot() -> String:
	return JSON.stringify({"name": value.get("name", ""), "appearance": value.get("appearance", {})}, "", true)

func open(id: String = "") -> void:
	var design := domain.design(id)
	value = {"id": id, "revision": design.get("revision", 0), "name": design.get("name", ""),
		"appearance": design.get("appearance", domain.registry.default_appearance()).duplicate(true)}
	baseline = snapshot()
	history.clear()

func dirty() -> bool:
	return not value.is_empty() and baseline != snapshot()

func change(appearance: Dictionary) -> void:
	if appearance == value.appearance: return
	history.append(value.duplicate(true))
	if history.size() > 20: history.pop_front()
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
	if saved.name.length() > 40 or saved.name.contains("\n") or saved.name.contains("\r"): return false
	if not domain.registry.valid_appearance(saved.get("appearance"), [], true): return false
	var id: String = saved.id
	var design := domain.design(id)
	if id != "" and (design.is_empty() or saved.get("revision") != design.revision): return false
	open(id)
	value = saved.duplicate(true)
	return true

func discard() -> void:
	value = {}
	history.clear()
	baseline = ""
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".tmp")
