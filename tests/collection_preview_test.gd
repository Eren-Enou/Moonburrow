extends SceneTree

# Collections you can want: a look still to find can be previewed on your
# own Keeper (nothing changes), followed from there, and the followed
# collection leads the Looks tab. A finished project shows its colour on
# your Keeper instead of only naming it.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle() -> void:
	for frame in 4:
		await process_frame

func run() -> void:
	var path := "user://test-collection-preview.json"
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(path + suffix)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.begin_tutorial()
	app.choose_first_keeper("hearthside")
	await settle()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	var record: Dictionary = app.state.value.atelier.keeper_designs[0]
	var saved_before: Dictionary = record.duplicate(true)
	app.show_page("Atelier", true)
	app.atelier_view.keeper_view.open_keeper(record.id)
	app.atelier_view.keeper_view.category("Looks")
	await settle()
	var preview := app.content.find_child("PreviewLook_velvet_rose_gown", true, false) as Button
	check(preview != null and not preview.disabled, "A look still to find offers a preview")
	check(not (app.content.find_child("Look_velvet_rose_gown", true, false) as Button).visible, "…instead of a greyed-out button")
	var draft_before: Dictionary = app.atelier_view.keeper_view.draft.value.appearance.duplicate(true)
	preview.pressed.emit()
	await settle()
	check(app.overlay.find_child("LookPreview", true, false) != null and app.overlay.find_child("LookPreviewPortrait", true, false) != null, "The preview shows your Keeper in the look")
	var how := app.overlay.find_child("LookPreviewHow", true, false) as Label
	check(how != null and how.text.contains("Velvet"), "…and how it is earned: " + (how.text if how else "none"))
	check(app.atelier_view.keeper_view.draft.value.appearance == draft_before, "Previewing changes nothing in the editor")
	(app.overlay.find_child("LookPreviewFollow", true, false) as Button).pressed.emit()
	await settle()
	check(app.journal.following() == "velvet_reverie" and MoonSaveStore.new(app.catalog, path).load_state().value.journal.get("follow", "") == "velvet_reverie", "Following from the preview is saved")
	check(app.overlay.find_child("LookPreviewFollow", true, false) == null, "The preview then says it is followed")
	app.close_overlay()
	app.atelier_view.keeper_view.category("Looks")
	await settle()
	var headings: Array = app.content.find_children("*", "Label", true, false).filter(func(node: Node) -> bool: return (node as Label).text.ends_with("· following"))
	check(headings.size() == 1 and (headings[0] as Label).text.begins_with("Velvet Reverie"), "The followed collection leads the Looks tab")
	app.atelier_view.keeper_view.flush()
	app.atelier_view.keeper_view.request_leave("Home")
	app.close_overlay()
	app.state.value.atelier.keeper_designs[0] = saved_before
	# A finished project shows its colour on the Keeper.
	app.show_page("Journal", true)
	await settle()
	var ready := app.content.find_child("FinishProject_keeper_of_your_own", true, false) as Button
	if ready == null:
		# Its third idea (a companion) is optional; two of three are met.
		app.state.value.atelier.keeper_companions[record.id] = "button"
		app.show_page("Journal", true)
		await settle()
		ready = app.content.find_child("FinishProject_keeper_of_your_own", true, false) as Button
	check(ready != null, "A Keeper of Your Own is ready")
	ready.pressed.emit()
	await settle()
	check(app.overlay.find_child("ProjectSwatch", true, false) != null and app.overlay.find_child("ProjectPortrait", true, false) != null, "The reward colour is shown, on the player's Keeper")
	check(app.state.value.atelier.keeper_designs[0].appearance == saved_before.appearance, "The Keeper itself is unchanged (a preview)")
	print("COLLECTION PREVIEW: %d checks; %d failures" % [checks, failures])
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(path + suffix)
	quit(1 if failures > 0 else 0)
