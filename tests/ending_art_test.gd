extends SceneTree

# The three approved ending paintings (Treatment B, Eren, December 24): Cinder
# asleep at the end of the bench the quilt was left at, and Wisp's windowsill
# from home_again on. Each above the closing words, with no portrait, in the
# ending, the Memory and a retelling; and everything as it was where the record
# holds no answer or the file is missing. Nothing in a save changes.

const SAVE := "user://ending-art.json"
const HEARTH := "res://assets/tales/endings/cinder_hearth.webp"
const SHADE := "res://assets/tales/endings/cinder_shade.webp"
const SILL := "res://assets/tales/endings/wisp_windowsill.webp"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func here(name: String) -> Control:
	return app.overlay.find_child(name, true, false) as Control if is_instance_valid(app.overlay) else null

func press(prefix: String) -> bool:
	if not is_instance_valid(app.overlay): return false
	var found: Array = app.overlay.find_children(prefix + "*", "BaseButton", true, false).filter(func(node: BaseButton) -> bool: return not node.disabled and node.is_visible_in_tree())
	if found.is_empty(): return false
	for telling in app.tales_view.tellings.values():
		while Time.get_ticks_msec() < telling.quiet_until: await process_frame
	while Time.get_ticks_msec() < app.tales_view.quiet_until: await process_frame
	found[0].pressed.emit()
	await settle()
	return true

func words() -> String:
	return "\n".join(app.overlay.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))

# The painting, as wide as the page less 18 on each side, the whole frame at
# its own proportions; the words 28 in, below it.
func painted(art: String, case: String) -> void:
	var plate := here("TaleEndingArt")
	check(plate != null and str(plate.get_meta("art")) == art, case + ": the painting " + art.get_file())
	check(here("TalePortrait") == null, case + ": no portrait beside it")
	if plate == null: return
	var page: float = app.overlay.size.x
	var scroller := plate.get_parent()
	while scroller != null and not scroller is ScrollContainer: scroller = scroller.get_parent()
	var bar: float = (scroller as ScrollContainer).get_v_scroll_bar().size.x if scroller != null and (scroller as ScrollContainer).get_v_scroll_bar().visible else 0.0
	check(absf(plate.get_global_rect().position.x - 18.0) <= 1.0 and absf(plate.size.x - (page - 36.0 - bar)) <= 1.0, "%s: 18 from the sides (%s of %s)" % [case, plate.get_global_rect(), page])
	check(absf(plate.size.y - roundf(plate.size.x * 768.0 / 1152.0)) <= 1.0, "%s: the whole frame, 3:2 (%s)" % [case, plate.size])
	var prose := here("TaleProse")
	var words_at: Control = prose.get_child(0) if prose != null else null
	check(words_at != null and absf(words_at.get_global_rect().position.x - 28.0) <= 1.0, case + ": the words 28 in")
	check(words_at != null and words_at.get_global_rect().position.y >= plate.get_global_rect().end.y, case + ": the words below the painting")

func unpainted(case: String) -> void:
	check(here("TaleEndingArt") == null, case + ": no ending painting")
	check(is_instance_valid(app.dialog_margin) and app.dialog_margin.get_theme_constant("margin_left") == 28, case + ": the page's sides as before")

func fresh() -> void:
	app.close_overlay()
	app.tales.record().active.clear()
	app.tales.record().done.clear()
	app.tales_view.tellings.clear()

func cinder_at_rest(quilt: String) -> void:
	var scenes := {"cinder_resting_nook": {"quilt": {"option": quilt, "color": ""}}} if not quilt.is_empty() else {}
	app.tales.record().active["cinder_keeping"] = {"stage": "cinder_stay", "picks": {"cinder_notice": "mend", "cinder_company": "sit"}, "scenes": scenes}

func run() -> void:
	root.size = Vector2i(540, 1200)
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	check(app.tales.validate(app.catalog, app.wandering).is_empty(), "The tales, with ending_art, are valid: %s" % app.tales.validate(app.catalog, app.wandering))
	for path in [HEARTH, SHADE, SILL]:
		var texture := load(path) as Texture2D
		check(texture != null and texture.get_size() == Vector2(1152, 768), path.get_file() + " imports at 1152 x 768")

	# Cinder, both ends: the ending page, its Memory, and a retelling of it.
	for quilt in ["hearth_end", "shadow_end"]:
		var art := HEARTH if quilt == "hearth_end" else SHADE
		fresh()
		cinder_at_rest(quilt)
		app.tales_view.open("cinder_keeping")
		await settle()
		check(here("TalePortrait") != null and str(here("TalePortrait").get_meta("art")).ends_with("cinder_sleeping.png"), quilt + ": the Sleeping Loaf stays on the last beat")
		check(here("TaleEndingArt") == null, quilt + ": the painting waits for the ending")
		check(await press("TaleBeatNext_"), quilt + ": on to the ending")
		check(app.tales.done("cinder_keeping"), quilt + ": finished")
		await settle()
		painted(art, quilt + " ending")
		check(here("TaleScene_cinder_resting_nook") == null, quilt + " ending: the painting stands for the nook")
		check(words().contains("One hind foot slips off the quilt and onto the bare wood."), quilt + " ending: the bare-wood line")
		check(here("DialogAction") != null and (quilt != "hearth_end" or here("TaleReward") != null), quilt + " ending: the way on, and the reward the first time")
		check(JSON.stringify(app.tales.record().done.cinder_keeping.scenes) == JSON.stringify({"cinder_resting_nook": {"quilt": {"option": quilt, "color": ""}}}), quilt + ": the record is as saved")
		app.tales_view.remember("cinder_keeping")
		await settle()
		painted(art, quilt + " memory")
		check(here("TaleScene_cinder_resting_nook") != null, quilt + " memory: the nook as arranged, below")
		check(words().contains("One hind foot slips off the quilt and onto the bare wood."), quilt + " memory: the bare-wood line")
		# Told again, ending at the other end: the painting follows the telling.
		app.tales_view.tell_again("cinder_keeping", Callable())
		await settle()
		var telling: MoonTellingView = app.tales_view.tellings["cinder_keeping"]
		var other := "shadow_end" if quilt == "hearth_end" else "hearth_end"
		telling.domain.record().active["cinder_keeping"] = {"stage": "cinder_stay", "picks": {"cinder_notice": "mend", "cinder_company": "fetch"}, "scenes": {"cinder_resting_nook": {"quilt": {"option": other, "color": ""}}}}
		telling.open("cinder_keeping")
		await settle()
		check(await press("TaleBeatNext_"), quilt + ": the retelling reaches its ending")
		await settle()
		painted(SHADE if other == "shadow_end" else HEARTH, quilt + " retold at the other end")
		check(words().contains("One hind foot slips off the quilt and onto the bare wood."), quilt + " retold: the bare-wood line")
		check(app.tales.record().done.cinder_keeping.scenes.cinder_resting_nook.quilt.option == quilt, quilt + ": a retelling changes nothing kept")

	# A finished record always keeps the nook (MoonTales.finish). One kept
	# without it, as an older save might be: the Memory as before, never the
	# painting of a default.
	fresh()
	app.tales.record().done["cinder_keeping"] = {"picks": {"cinder_notice": "mend", "cinder_company": "sit"}}
	check(app.tales_view.ending_painting("cinder_keeping") == "", "No quilt recorded: no painting")
	app.tales_view.remember("cinder_keeping")
	await settle()
	unpainted("No quilt recorded, memory")
	# An answer with no painting, or a painting that is missing: as before.
	fresh()
	cinder_at_rest("hearth_end")
	app.tales.record().active.cinder_keeping.scenes.cinder_resting_nook.quilt.option = "somewhere_else"
	check(app.tales_view.ending_painting("cinder_keeping") == "", "An answer the art does not know: no painting")
	var art_def: Dictionary = app.tales.tale("cinder_keeping").ending_art
	var kept: String = art_def.by.hearth_end
	art_def.by.hearth_end = "res://assets/tales/endings/not_there.webp"
	app.tales.record().active.cinder_keeping.scenes.cinder_resting_nook.quilt.option = "hearth_end"
	app.tales_view.open("cinder_keeping")
	await settle()
	await press("TaleBeatNext_")
	unpainted("A missing painting")
	check(here("TaleScene_cinder_resting_nook") != null, "A missing painting: the nook as arranged, as before")
	art_def.by.hearth_end = kept

	# Wisp: the windowsill from home_again, through Finish and in Memory.
	fresh()
	app.tales.record().active["wisp_lanterns"] = {"stage": "home_again", "picks": {"from_over_there": "two_lights", "did_you_see": "our_light"}, "scenes": {"wisp_moonwater": {"position": {"option": "right", "color": ""}}}}
	app.tales_view.open("wisp_lanterns")
	await settle()
	painted(SILL, "Wisp at home")
	check(words().contains("Two little rings sit side by side."), "Wisp at home: the rings")
	check(await press("TaleBeatNext_"), "Wisp: Finish")
	check(app.tales.done("wisp_lanterns"), "Wisp finished")
	await settle()
	painted(SILL, "Wisp ending")
	check(words().contains("“In case it brings one back.”"), "Wisp ending: the last line")
	app.tales_view.remember("wisp_lanterns")
	await settle()
	painted(SILL, "Wisp memory")
	# Earlier parts keep their own pictures.
	fresh()
	app.tales.record().active["wisp_lanterns"] = {"stage": "moonwater", "picks": {}}
	app.tales_view.open("wisp_lanterns")
	await settle()
	check(here("TaleEndingArt") == null and here("TaleScene_picture") != null, "Wisp at Moonwater: its own picture, not the sill")
	unpainted("Wisp at Moonwater")

	# Every other tale's ending is as it was.
	for item in app.tales.data.tales:
		if str(item.id) in ["cinder_keeping", "wisp_lanterns"]: continue
		check(not item.has("ending_art") and app.tales_view.ending_painting(str(item.id)) == "", str(item.id) + ": no ending painting")

	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	print("ENDING ART: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
