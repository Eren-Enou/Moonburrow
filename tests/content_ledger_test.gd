extends SceneTree

# What shipped content has promised to saves, line by line, in
# content/shipped_ledger.txt. A line that stops being true would make an older
# save unreadable, or quietly take something away from its owner; that fails
# here, and in tools/preflight.py before any build. New content only adds.
#
#   … --script tests/content_ledger_test.gd              check
#   … --script tests/content_ledger_test.gd -- --update  add the new lines
#
# --update never removes a line. To retire something, keep it readable the way
# docs/TALE_AUTHORING.md ("retired") and KEEPER_ID_MIGRATION_PLAN.md describe.

const LEDGER := "res://content/shipped_ledger.txt"

func _initialize() -> void:
	var now := facts()
	var update := "--update" in OS.get_cmdline_user_args()
	var shipped: Array = []
	if FileAccess.file_exists(LEDGER):
		for line in FileAccess.get_file_as_string(LEDGER).split("\n"):
			line = line.strip_edges()
			if not line.is_empty() and not line.begins_with("#"): shipped.append(line)
	var broken := shipped.filter(func(line: String) -> bool: return not now.has(line))
	var added := now.keys().filter(func(line: String) -> bool: return line not in shipped)
	added.sort()
	for line in broken: printerr("FAIL: no longer true of the content, but saves may rely on it: " + line)
	if update and not added.is_empty() and broken.is_empty():
		var all := shipped + added
		all.sort()
		var file := FileAccess.open(LEDGER, FileAccess.WRITE)
		file.store_string("# What saves may rely on. Never edit or remove a line by hand; see tests/content_ledger_test.gd.\n" + "\n".join(all) + "\n")
		file.close()
		print("  added %d lines" % added.size())
		added = []
	for line in added: printerr("FAIL: new, and not in the ledger yet (run with -- --update once it is ready to ship): " + line)
	# The check itself: something taken away is noticed.
	var slip := shipped.duplicate()
	slip.append("friend nobody")
	var noticed := slip.filter(func(line: String) -> bool: return not now.has(line)).size() == broken.size() + 1
	if not noticed: printerr("FAIL: the ledger would not notice a missing friend")
	print("CONTENT LEDGER: %d checks; %d failures" % [now.size() + 1, broken.size() + added.size() + (0 if noticed else 1)])
	quit(1 if not broken.is_empty() or not added.is_empty() or not noticed else 0)

func facts() -> Dictionary:
	var result := {}
	var say := func(line: String) -> void: result[line] = true
	var catalog := MoonCatalog.new()
	for pair in [["ingredients", "ingredient"], ["recipes", "offering"], ["familiars", "friend"], ["milestones", "milestone"]]:
		for item in catalog.section(pair[0]): say.call("%s %s" % [pair[1], item.id])
	for slot in catalog.section("slots"):
		for decor in catalog.section("decorations"):
			if decor.category in slot.categories: say.call("treasure %s fits %s" % [decor.id, slot.id])
	for decor in catalog.section("decorations"): say.call("treasure %s" % decor.id)
	# A sketchbook page remembers the idea it began with.
	for item in MoonSketchbook.shared_data().prompts: say.call("idea %s" % item.id)
	var animals := MoonAtelierCatalog.new()
	for part in animals.data.parts:
		say.call("companion piece %s is %s, %s" % [part.id, part.slot, "free" if part.starter else "earned"])
		for base in part.art_by_base: say.call("companion piece %s fits %s" % [part.id, base])
	for key in ["bases", "eyes"]:
		for item in animals.data[key]: say.call("companion %s %s" % [key, item.id])
	var keepers := MoonKeeperCatalog.new()
	for item in keepers.data.bases: say.call("keeper base %s" % item.id)
	for pattern in keepers.data.hair_patterns: say.call("keeper hair pattern %s" % pattern)
	var channels: Array = keepers.data.default_appearance.colors.keys()
	channels.sort()
	say.call("keeper colour channels: " + ", ".join(channels))
	var needed: Array = keepers.data.slots.keys().filter(func(slot: String) -> bool: return keepers.data.slots[slot].required)
	needed.sort()
	say.call("keeper always has: " + ", ".join(needed))
	for part in keepers.data.parts:
		say.call("keeper piece %s is %s, %s" % [part.id, part.slot, "free" if part.starter else "earned by " + str(part.entitlement)])
		for base in part.compatible_bases: say.call("keeper piece %s fits %s" % [part.id, base])
		var apart: Array = part.excludes.duplicate()
		apart.sort()
		say.call("keeper piece %s %s" % [part.id, "never with: " + ", ".join(apart) if not apart.is_empty() else "goes with everything"])
	for kind in keepers.data.get("cosmetics", {}):
		for style in keepers.data.cosmetics[kind].styles: say.call("keeper makeup %s %s" % [kind, style.id])
	var wandering := MoonWandering.new()
	for place in wandering.data.locations:
		say.call("place %s opens with %d friends" % [place.id, int(place.unlock_familiars)])
		for entry in place.points: say.call("find %s in %s" % [entry.id, place.id])
	for entry in wandering.data.notes: say.call("story %s of %s" % [entry.id, entry.familiar])
	for id in wandering.data.palettes: say.call("colour %s" % id)
	var journal := MoonJournal.new()
	for item in journal.data.projects: say.call("page %s gives colour %s" % [item.id, item.reward.palette])
	# What is yours because of something else you did stays yours only while
	# the reason stays the same.
	var wardrobe := MoonWardrobe.new()
	for item in wardrobe.data.looks: say.call("look %s from %s %s" % [item.id, str(item.source.keys()[0]), str(item.source.values()[0])])
	for item in wardrobe.data.collections: say.call("collection %s" % item.id)
	for item in MoonSanctuary.shared_data().atmospheres:
		say.call("light %s from %s" % [item.id, "project " + str(item.project) if item.has("project") else ("tale " + str(item.tale) if item.has("tale") else "the start")])
	for item in JSON.parse_string(FileAccess.get_file_as_string("res://content/sanctuary_frames.json")).frames: say.call("frame %s" % item.id)
	for item in MoonTales.shared_data().tales:
		say.call("tale %s with %s" % [item.id, item.familiar])
		var reward: Array = item.reward.keys().filter(func(kind: String) -> bool: return kind in ["look", "palette", "light", "note"]).map(func(kind: String) -> String: return "%s %s" % [kind, item.reward[kind]])
		for line in reward: say.call("tale %s gives %s" % [item.id, line])
		# An older telling a save may still hold is as much a promise.
		for telling in MoonTales.tellings(item).slice(1):
			for entry in telling.stages:
				say.call("tale %s can be at %s" % [item.id, entry.id])
				if entry.get("type") == "keeper": say.call("tale %s remembers a Keeper at %s" % [item.id, entry.id])
				if entry.get("type") == "arrange": say.call("tale %s keeps the scene %s" % [item.id, entry.scene])
				if not MoonTales.name_entry(telling, entry.id).is_empty(): say.call("tale %s remembers a name at %s" % [item.id, entry.id])
			for choice in MoonTales.choice_ids(telling):
				for option in MoonTales.choice_entry(telling, choice).options:
					if option.get("advance", true): say.call("tale %s remembers %s: %s" % [item.id, choice, option.id])
		for entry in item.stages + item.get("retired", {}).get("stages", {}).keys().map(func(id: String) -> Dictionary: return {"id": id}):
			say.call("tale %s can be at %s" % [item.id, entry.id])
			if entry.get("type") == "keeper": say.call("tale %s remembers a Keeper at %s" % [item.id, entry.id])
			if entry.get("type") == "arrange": say.call("tale %s keeps the scene %s" % [item.id, entry.scene])
			if entry.get("type") == "experiment": say.call("tale %s keeps a discovery from %s" % [item.id, entry.experiment])
			if not MoonTales.name_entry(item, entry.id).is_empty(): say.call("tale %s remembers a name at %s" % [item.id, entry.id])
		for entry in item.get("retired", {}).get("names", []): say.call("tale %s remembers a name at %s" % [item.id, entry.id])
		for choice in MoonTales.choice_ids(item) + MoonTales.retired_choice_ids(item):
			for option in MoonTales.choice_entry(item, choice).options:
				if option.get("advance", true): say.call("tale %s remembers %s: %s" % [item.id, choice, option.id])
	for experiment in MoonTales.shared_data().get("experiments", []):
		for thing in experiment.specimens: say.call("experiment %s specimen %s" % [experiment.id, thing.id])
		for thing in experiment.methods: say.call("experiment %s method %s" % [experiment.id, thing.id])
		for thing in experiment.phenomena: say.call("experiment %s %s from %s" % [experiment.id, thing.id, " and ".join(thing.of)])
	for scene in MoonTales.shared_data().scenes:
		# Shown, never arranged; its id is still kept in finished tales.
		if scene.get("fixed", false): say.call("scene %s is shown as painted" % scene.id)
		for category in scene.get("categories", []):
			for option in category.options + category.get("retired_options", []): say.call("scene %s %s can be %s" % [scene.id, category.id, option.id])
			for color in category.get("colors", []) + category.get("retired_colors", []): say.call("scene %s %s in %s" % [scene.id, category.id, color.id])
			if category.get("colors", []).is_empty(): say.call("scene %s %s without a colour" % [scene.id, category.id])
	return result
