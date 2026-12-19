class_name MoonTelling
extends MoonTales

# A tale told on paper: the same stages, words and choices as the story
# itself, over a copy of the player's sanctuary. Nothing asked for on the way
# is asked again, nothing is spent or given, and nothing reaches the save.
# "Tell it again" uses it for a finished tale, and the authoring preview
# (tools/tale_preview.gd) for any tale, stage or household.

var told := ""

func _init(source: MoonTales, id: String) -> void:
	var copy := MoonState.new()
	copy.value = source.state.value.duplicate(true)
	super(copy, source.catalog)
	told = id
	lend()
	begin_again()

# Everything this tale might ask for is simply at hand.
func lend() -> void:
	for entry in tale(told).get("stages", []):
		for offering in entry.get("offerings", []): state.value.offerings[offering] = 99
	# A guest who has since left the sketchbook may still come along, as the
	# memory knows them.
	for snapshot in record().done.get(told, {}).get("keepers", {}).values():
		if state.value.atelier.keeper_designs.any(func(keeper: Dictionary) -> bool: return keeper.id == snapshot.id): continue
		state.value.atelier.keeper_designs.append({"id": snapshot.id, "name": snapshot.name, "notes": "", "revision": 0, "appearance": snapshot.appearance.duplicate(true)})

func begin_again() -> void:
	record().done.erase(told)
	record().active[told] = {"stage": "", "picks": {}}
	enter(told, next_stage(told, -1))

# Straight to a stage, with whatever earlier answers the teller supplies.
func begin_at(stage_id: String, progress: Dictionary = {}) -> bool:
	if not tale(told).stages.any(func(entry: Dictionary) -> bool: return entry.id == stage_id): return false
	record().done.erase(told)
	record().active[told] = {"stage": "", "picks": {}}.merged(progress.duplicate(true), true)
	enter(told, tale(told).stages.filter(func(entry: Dictionary) -> bool: return entry.id == stage_id)[0])
	return true

func ready(id: String) -> bool:
	return true if str(stage(id).get("type", "")) == "gather" else super(id)

# The planned treat can always be brewed here.
func hint(id: String, entry: Dictionary) -> String:
	return format_line(id, str(entry.get("hint", "")))

func finish(id: String, lines: Array) -> Dictionary:
	var result := super(id, lines)
	result.rewards = []
	return result

# What this telling would be remembered as, once finished ({} before that).
func remembered() -> Dictionary:
	return record().done.get(told, {}).duplicate(true)

# Puts a finished telling in place of the memory in `real`. Only the memory:
# the tale stays finished, and nothing is given again. The caller saves.
func replace_memory(real: MoonTales) -> Dictionary:
	var memory := remembered()
	if memory.is_empty() or not real.done(told): return {"ok": false, "message": "That telling has no ending yet."}
	# What goes on living after the tale has one beginning, and keeps it.
	if not real.redesign_scene(told).is_empty(): return {"ok": false, "message": "The first telling stays as it was."}
	real.record().done[told] = memory
	return {"ok": true, "message": "Remembered this way now.", "cue": "page"}
