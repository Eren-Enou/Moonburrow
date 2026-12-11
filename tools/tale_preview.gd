extends SceneTree

# Review a Familiar Tale without playing up to it. Run it through
# tools/tale_preview.py, which explains every command (TALE_AUTHORING.md,
# "Previewing a tale"). Everything happens in a throwaway save; nothing here
# is part of the game.

const Walker := preload("res://tools/authoring/tale_walker.gd")
const Lint := preload("res://tools/authoring/tale_lint.gd")
const Desk := preload("res://tools/authoring/tale_desk.gd")

var options := {}

func _initialize() -> void:
	call_deferred("run")

# --key value pairs after the command and the tale.
func read_options(args: PackedStringArray) -> Array:
	var plain: Array = []
	var index := 0
	while index < args.size():
		if args[index].begins_with("--"):
			options[args[index].trim_prefix("--")] = args[index + 1] if index + 1 < args.size() else ""
			index += 2
		else:
			plain.append(args[index])
			index += 1
	return plain

func list_of(key: String) -> Array:
	return Array(str(options.get(key, "")).split(",", false))

func fail(text: String) -> void:
	printerr(text)
	quit(2)

func run() -> void:
	var args := read_options(OS.get_cmdline_user_args())
	var command := str(args[0]) if not args.is_empty() else "list"
	var id := str(args[1]) if args.size() > 1 else ""
	if options.has("draft"):
		var refused := Walker.use_draft(str(options.draft))
		if not refused.is_empty(): return fail(refused)
		for line in Walker.standing_in: printerr("Draft: ", line)
	if not id.is_empty() and MoonTales.find(id).is_empty(): return fail("There is no tale called %s. `list` shows them." % id)
	match command:
		"list": print_list()
		"report": return report(id)
		"script":
			if id.is_empty(): return fail("Which tale?")
			deliver("\n".join(whole_script(MoonTales.find(id))))
		"read":
			if id.is_empty(): return fail("Which tale?")
			deliver("\n".join(one_reading(id)))
		"open", "shots":
			var desk: RefCounted = Desk.new(self, options)
			if command == "open": await desk.open(id, str(options.get("stage", "")))
			else: await desk.shots(id)
			return
		_: return fail("Unknown command: " + command)
	quit()

func deliver(text: String) -> void:
	if not options.has("out"):
		print(text)
		return
	var file := FileAccess.open(str(options.out), FileAccess.WRITE)
	file.store_string(text + "\n")
	file.close()
	print("Written to ", options.out)

func print_list() -> void:
	var walker := Walker.new()
	for item in MoonTales.shared_data().tales:
		print("%s · %s (%s)%s" % [item.id, item.name, item.familiar, " · " + str(item.status) if item.has("status") else ""])
		for stage in item.stages:
			var asks: Array = []
			if stage.type == "choose": asks.append("%s = %s" % [stage.id, " | ".join(stage.options.map(func(option: Dictionary) -> String: return str(option.id)))])
			if stage.type == "give": asks.append("%s = %s" % [stage.id, " | ".join(stage.offerings)])
			for beat in stage.get("beats", []):
				if beat.has("options"): asks.append("%s = %s" % [beat.id, " | ".join(beat.options.map(func(option: Dictionary) -> String: return str(option.id)))])
			if stage.type == "arrange": asks.append("scene %s, %d arrangements" % [stage.scene, Walker.arrangements(MoonTales.scene_def(str(stage.scene))).size()])
			if stage.type == "experiment": asks.append("%s = %s, each with /%s" % [stage.id, " | ".join(MoonExperiments.def(str(stage.experiment)).phenomena.map(func(found: Dictionary) -> String: return str(found.id))), ", /".join(MoonExperiments.def(str(stage.experiment)).methods.map(func(method: Dictionary) -> String: return str(method.id)))])
			print("    %s (%s)%s" % [stage.id, stage.type, "  " + "; ".join(asks) if not asks.is_empty() else ""])
		print("    %d ways to tell it" % walker.ways_to_tell(item))

func report(id: String) -> void:
	var found := Lint.new().all(id)
	var bad := 0
	for tale_id in found:
		var part: Dictionary = found[tale_id]
		if tale_id.is_empty() and part.errors.is_empty(): continue
		print("\n%s" % (MoonTales.find(tale_id).name if not tale_id.is_empty() else "The whole file"))
		for level in [["errors", "ERROR"], ["warnings", "look at"], ["notes", "note"]]:
			for line in part[level[0]]: print("  %-8s %s" % [level[1], line])
		bad += part.errors.size()
	print("\n%d errors. Warnings are for a reader to judge; this cannot tell whether a story is good." % bad)
	quit(1 if bad > 0 else 0)

# --- The whole tale on paper: every line, its condition, every answer --------

func in_words(test: Dictionary) -> String:
	if test.has("all"): return " and ".join(test.all.map(in_words))
	if test.has("not"): return "not (%s)" % in_words(test["not"])
	var of := " in %s" % test.tale if test.has("tale") else ""
	for key in test:
		match str(key):
			"home": return "%s lives here" % test.home
			"discovered": return "%s was remembered%s" % [" or ".join(MoonTales.as_lines(test.get("is", ["something"]))), of]
			"away": return "%s does not live here" % test.away
			"tale_done": return "%s is finished" % test.tale_done
			"named": return "%s was named%s" % [test.named, of]
			"brought": return "someone was brought at %s%s" % [test.brought, of]
			"choice": return "%s was %s%s" % [test.choice, " or ".join(MoonTales.as_lines(test.get("is", []))), of]
			"scene": return "the %s in %s is %s%s" % [test.get("category", ""), test.scene, " or ".join(MoonTales.as_lines(test.get("is", []))), of]
	return JSON.stringify(test)

func paper(lines: Variant) -> Array:
	return MoonTales.as_lines(lines).map(func(line: Variant) -> String:
		var when := "*[if %s]* " % in_words(line["if"]) if line is Dictionary and line.has("if") else ""
		var by := "**%s:** " % line.by if line is Dictionary and line.has("by") else ""
		return when + by + MoonTales.line_text(line) + "\n")

func answers_on_paper(options_list: Array) -> Array:
	var page: Array = []
	for option in options_list:
		page.append("- **%s** `%s`%s" % [option.text, option.id, "" if option.get("advance", true) else " (a gentle miss: asks again)"])
		for line in paper(option.reply): page.append("  " + str(line).strip_edges())
		if option.has("remember"): page.append("  *Remembered as:* " + " ".join(paper(option.remember)).strip_edges())
	page.append("")
	return page

func whole_script(item: Dictionary) -> Array:
	var page: Array = ["# %s" % item.name, "", "%s's tale. Made by `tools/tale_preview.py script %s`; the words live in content/tales.json." % [item.familiar.capitalize(), item.id], ""]
	if item.has("status"): page.append_array(["Status: " + str(item.status), ""])
	page.append_array(["## Opening", ""])
	page.append_array(paper(item.opening))
	page.append_array(["> " + str(item.accept), ""])
	for stage in item.stages:
		page.append_array(["## %s" % stage.title, "", "`%s` · %s%s%s" % [stage.id, stage.type, " · optional" if stage.get("optional", false) else "", " · only if " + in_words(stage["if"]) if stage.has("if") else ""], ""])
		if stage.has("hint"): page.append_array(["*Hint:* " + str(stage.hint), ""])
		for condition in stage.get("conditions", []): page.append("- " + str(condition.text))
		if stage.has("need"): page.append_array(["", "Any %d of these." % int(stage.need), ""])
		if stage.has("offerings"): page.append_array(["Any of: " + ", ".join(stage.offerings), ""])
		if stage.has("prompt"): page.append_array(paper(stage.prompt))
		if stage.has("options"): page.append_array(answers_on_paper(stage.options))
		for beat in stage.get("beats", []):
			if beat.has("if"): page.append_array(["*(this part only if %s)*" % in_words(beat["if"]), ""])
			page.append_array(paper(beat.get("lines", [])))
			if beat.has("specimens"):
				for specimen in MoonExperiments.def(str(beat.specimens)).specimens: page.append("- **%s** %s" % [specimen.name, specimen.about])
				page.append("")
			if beat.has("options"):
				page.append_array(["**%s**" % beat.ask, ""])
				page.append_array(answers_on_paper(beat.options))
		if stage.has("scene"):
			for category in MoonTales.scene_def(str(stage.scene)).categories:
				page.append_array(["**%s**" % category.name, ""])
				for option in category.options: page.append("- **%s** %s" % [option.name, option.get("reaction", "")])
				page.append("")
		if stage.type == "experiment": page.append_array(experiment_on_paper(MoonExperiments.def(str(stage.experiment))))
		if stage.has("lines"): page.append_array(paper(stage.lines))
		if stage.has("skip_lines"): page.append_array(["*If skipped:*", ""] + paper(stage.skip_lines))
	page.append_array(["## Ending", ""])
	page.append_array(paper(item.ending))
	if item.has("memory"): page.append_array(["## Remembered", ""] + paper(item.memory))
	if item.has("afterwards"): page.append_array(["## Now and then, afterwards", ""] + paper(item.afterwards))
	return page

func experiment_on_paper(experiment: Dictionary) -> Array:
	var page: Array = []
	for found in experiment.phenomena:
		page.append("- **%s** (%s) %s %s" % [found.name, " and ".join(found.of), found.description, found.reaction])
	page.append("")
	page.append("Asked by: %s." % ", ".join(experiment.methods.map(func(method: Dictionary) -> String: return str(method.name))))
	for remark in experiment.remarks: page.append("- *%s:* %s" % [remark, experiment.remarks[remark]])
	page.append("")
	return page

func one_reading(id: String) -> Array:
	var walker := Walker.new()
	var answers := {}
	for pair in list_of("answers"): answers[pair.get_slice("=", 0)] = pair.get_slice("=", 1)
	var home := list_of("home") if options.has("home") else walker.friends()
	if home == ["alone"]: home = [MoonTales.find(id).familiar]
	var shown: Array = []
	for page in walker.read(id, home, list_of("done"), answers, str(options.get("stage", ""))):
		match str(page[0]):
			"title": shown.append("# %s\n" % page[1])
			"stage": shown.append("\n## %s\n" % page[1])
			"ask": shown.append("   **%s**" % page[1])
			"you": shown.append("> %s" % page[1])
			"stuck": shown.append("!! %s" % page[1])
			_: shown.append(str(page[1]))
	return shown
