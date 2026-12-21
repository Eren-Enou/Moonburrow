extends SceneTree

# Candidate Keeper catalogue acceptance check (read only).
#
#   godot --headless --path . --script tools/keeper_candidate_check.gd -- \
#       --catalog PATH [--art-root FOLDER] [--save COPY_OF_SAVE ...] [--json OUT]
#       [--playtest ID,ID,...] [--also-ships CATALOG]
#
# --catalog   the candidate catalogue JSON (for example extracted with
#             `git show origin/art/keeper-pilot-v3:<path>`; never checked out).
# --art-root  folder holding the candidate's res:// files when the art is not
#             in this project yet; omit after copying it in.
# --save      copies of real saves that must stay loadable (never originals).
# --playtest  for the isolated playtest only: the pieces known to borrow older
#             drawings (C11). The verdict stays NOT READY; the exit code is 0
#             if exactly these are missing and every other criterion passed.
# --also-ships  another catalogue exported in the same package (the isolated
#             playtest carries the live game as well): its art counts as in
#             use for C10. Never for judging a live switch.
# Otherwise exit code 0 only when the verdict is READY. See KEEPER_ART_INTEGRATION.md §8.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var catalog_path := ""
	var art_root := ""
	var out := ""
	var saves: Array = []
	var expected: Array = []
	var beside: Dictionary = {}
	var i := 0
	while i < args.size():
		match args[i]:
			"--catalog": catalog_path = args[i + 1]
			"--art-root": art_root = args[i + 1]
			"--save": saves.append(args[i + 1])
			"--json": out = args[i + 1]
			"--playtest": expected = Array(args[i + 1].split(","))
			"--also-ships": beside = JSON.parse_string(FileAccess.get_file_as_string(args[i + 1]))
			_:
				printerr("Unknown argument: " + args[i])
				quit(2)
				return
		i += 2
	var candidate: Variant = JSON.parse_string(FileAccess.get_file_as_string(catalog_path)) if not catalog_path.is_empty() else null
	if not candidate is Dictionary:
		printerr("Give --catalog with a readable catalogue JSON")
		quit(2)
		return
	var check = preload("res://tools/keeper_candidate.gd").new()
	var report: Dictionary = check.evaluate(candidate, art_root, saves, beside)
	for item in report.criteria:
		print("%-8s %s  %s" % [item.status.to_upper(), item.id, item.title])
		for line in item.details.slice(0, 12): print("           - " + str(line))
		if item.details.size() > 12: print("           ... %d more" % (item.details.size() - 12))
	print("FACTS ", JSON.stringify(report.facts))
	print("VERDICT ", report.verdict)
	if not out.is_empty():
		var file := FileAccess.open(out, FileAccess.WRITE)
		file.store_string(JSON.stringify(report, "  "))
		file.close()
	expected.sort()
	var trial: bool = not expected.is_empty() and report.facts.stand_ins == expected and report.criteria.all(func(item: Dictionary) -> bool: return item.id == "C11" or item.status == "pass")
	if trial: print("PLAYTEST may carry it: only the %d known stand-ins are missing. It is not ready to go live." % expected.size())
	quit(0 if report.ready or trial else 1)
