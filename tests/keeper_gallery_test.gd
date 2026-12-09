extends SceneTree

# Keeper identity details (optional title and pronouns) and the full-screen
# gallery. Host evidence only: no phone, art or enjoyment acceptance.

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func frame() -> void:
	await process_frame
	await process_frame

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v4-original", ".keeper-draft", ".keeper-draft.tmp", ".atelier-draft", ".atelier-draft.tmp"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	validation_checks()
	await ui_checks()
	print("KEEPER GALLERY: %d checks; %d failures; host evidence only" % [checks, failures])
	quit(1 if failures else 0)

func world(path: String) -> Dictionary:
	clean(path)
	var catalog := MoonCatalog.new()
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	return {"catalog": catalog, "store": store, "state": state, "domain": MoonAtelier.new(state, store)}

func domain_checks() -> void:
	var path := "user://test-keeper-gallery-domain.json"
	var w := world(path)
	var domain: MoonAtelier = w.domain
	var look: Dictionary = domain.keepers.data.review_looks[0].appearance
	var plain := domain.save_keeper("", "Plain", "", look)
	check(plain.ok and not domain.keeper(plain.id).has("identity"), "A Keeper needs no identity details")
	var named := domain.save_keeper("", "Ink", "", look, -1, {"title": "  Keeper of the moon window ", "pronouns": "she/her"})
	check(named.ok and domain.keeper(named.id).identity == {"title": "Keeper of the moon window", "pronouns": "she/her"}, "Title and pronouns are kept, trimmed")
	var blank := domain.save_keeper("", "Blank", "", look, -1, {"title": "   ", "pronouns": ""})
	check(blank.ok and not domain.keeper(blank.id).has("identity"), "Empty details are not stored")
	check(domain.save_keeper(named.id, "Ink", "", look, 1).ok and domain.keeper(named.id).identity.title == "Keeper of the moon window", "Saving without details keeps what the Keeper had")
	check(domain.save_keeper(named.id, "Ink", "", look, 2, {"pronouns": "they/them"}).ok and domain.keeper(named.id).identity == {"pronouns": "they/them"}, "Details can change, and a cleared title goes")
	check(domain.save_keeper(named.id, "Ink", "", look, 3, {}).ok and not domain.keeper(named.id).has("identity"), "Clearing every detail removes them")
	domain.save_keeper(named.id, "Ink", "", look, 4, {"title": "Moth-friend"})
	var copy := domain.duplicate_keeper(named.id)
	check(copy.ok and domain.keeper(copy.id).get("identity", {}) == {"title": "Moth-friend"}, "Duplicating copies the details")
	var before: Dictionary = w.state.value.duplicate(true)
	check(not domain.save_keeper("", "Long", "", look, -1, {"title": "t".repeat(41)}).ok and w.state.value == before, "An overlong title is refused")
	check(not domain.save_keeper("", "Long", "", look, -1, {"pronouns": "p".repeat(25)}).ok and w.state.value == before, "Overlong pronouns are refused")
	check(not domain.save_keeper("", "Lines", "", look, -1, {"title": "two\nlines"}).ok and w.state.value == before, "A two-line title is refused")
	check(not domain.save_keeper("", "Odd", "", look, -1, {"birthday": "May"}).ok and w.state.value == before, "Unknown details are refused")
	var again: MoonState = MoonSaveStore.new(w.catalog, path).load_state()
	var kept := func(state: MoonState) -> Array: return state.value.atelier.keeper_designs.map(func(record: Dictionary) -> Array: return [record.id, record.get("identity", {})])
	check(kept.call(again) == kept.call(w.state) and again.value.atelier.keeper_designs.size() == 4, "Details survive saving and loading: %s" % str(kept.call(again)))
	clean(path)

func validation_checks() -> void:
	var w := world("user://test-keeper-gallery-valid.json")
	var store: MoonSaveStore = w.store
	var look: Dictionary = w.domain.keepers.data.review_looks[0].appearance
	var record := {"id": "0123456789abcdef0123456789abcdef", "name": "Ink", "notes": "", "appearance": look, "revision": 1}
	var unlocked: Array = w.state.value.atelier.unlocked
	check(store.valid_keeper(record, unlocked), "A record without details is valid")
	for case in [[{"title": "Moth-friend"}, true], [{"pronouns": "any"}, true], [{}, false], [{"title": ""}, false], [{"title": " padded"}, false], [{"title": 4}, false], [{"title": "two
lines"}, false], [{"title": "twolines"}, false], [{"nickname": "x"}, false], ["Moth-friend", false]]:
		var with := record.duplicate(true)
		with["identity"] = case[0]
		check(store.valid_keeper(with, unlocked) == case[1], "Details %s are %s" % [str(case[0]), "accepted" if case[1] else "refused"])
	var older := record.duplicate(true)
	older["identity"] = {"title": "Moth-friend"}
	check(not store.valid_keeper(older, unlocked, 4), "A v4 document carrying details is refused")
	clean("user://test-keeper-gallery-valid.json")

func ui_checks() -> void:
	root.size = Vector2i(720, 1600)
	var path := "user://test-keeper-gallery-ui.json"
	clean(path)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	app.close_overlay()
	await frame()
	var looks: Array = app.atelier.keepers.data.review_looks
	app.atelier.save_keeper("", "Ink", "Likes rain.", looks[0].appearance, -1, {"title": "Keeper of the moon window", "pronouns": "she/her"})
	app.atelier.save_keeper("", "Hearth", "", looks[1].appearance)
	app.atelier.save_keeper("", "", "", looks[2].appearance)
	var ids: Array = app.state.value.atelier.keeper_designs.map(func(record: Dictionary) -> String: return record.id)
	app.show_page("Atelier", true)
	await frame()
	var gallery := app.content.find_child("KeeperGallery", true, false) as Button
	check(gallery != null and gallery.text.contains("3 Keepers"), "The sketchbook offers the gallery")
	check(app.content.find_child("ViewKeeper_" + ids[1], true, false) != null, "Each Keeper card has View")
	var before := JSON.stringify(app.state.value)
	gallery.pressed.emit()
	await frame()
	var viewer: Node = app.overlay.find_child("KeeperViewer", true, false) if app.overlay else null
	check(viewer != null and viewer.get_meta("keeper") == ids[0], "The gallery opens on the first Keeper")
	var big := app.overlay.find_child("KeeperViewPortrait", true, false) as Control
	var screen: Vector2 = app.get_viewport_rect().size
	check(big != null and big.custom_minimum_size.x >= screen.x * 0.75, "The portrait fills the screen's width (%d of %d)" % [int(big.custom_minimum_size.x) if big else 0, int(screen.x)])
	check((app.overlay.find_child("KeeperViewTitle", true, false) as Label).text == "Keeper of the moon window", "The title shows beneath the name")
	check((app.overlay.find_child("KeeperViewFacts", true, false) as Label).text.contains("she/her"), "Pronouns show with the portrait")
	check((app.overlay.find_child("KeeperViewNotes", true, false) as Label).text == "Likes rain.", "Notes show in full")
	check((app.overlay.find_child("KeeperViewPlace", true, false) as Label).text == "1 of 3", "The place in the gallery shows")
	var width: float = root.get_visible_rect().size.x
	var wide: Array = app.overlay.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree() and (node as Control).get_global_rect().end.x > width + 1.0)
	check(wide.is_empty(), "Nothing in the viewer runs past the screen edge: " + str(wide.slice(0, 3).map(func(node: Node) -> String: return str(node.name))))
	(app.overlay.find_child("KeeperViewNext", true, false) as Button).pressed.emit()
	await frame()
	check(app.overlay.find_child("KeeperViewer", true, false).get_meta("keeper") == ids[1] and app.overlay.find_child("KeeperViewTitle", true, false) == null, "Next shows the next Keeper, without details it does not have")
	(app.overlay.find_child("KeeperViewNext", true, false) as Button).pressed.emit()
	await frame()
	(app.overlay.find_child("KeeperViewNext", true, false) as Button).pressed.emit()
	await frame()
	check(app.overlay.find_child("KeeperViewer", true, false).get_meta("keeper") == ids[0], "The gallery wraps around")
	(app.overlay.find_child("KeeperViewPrevious", true, false) as Button).pressed.emit()
	await frame()
	check(app.overlay.find_child("KeeperViewer", true, false).get_meta("keeper") == ids[2] and (app.overlay.find_child("DialogAction", true, false) as Button) != null, "Previous goes back, and Close is there")
	check(JSON.stringify(app.state.value) == before, "Viewing changes nothing")
	(app.overlay.find_child("KeeperViewEdit", true, false) as Button).pressed.emit()
	await frame()
	var view: MoonKeeperView = app.atelier_view.keeper_view
	check(view.draft.value.id == ids[2] and app.find_child("KeeperPreview", true, false) != null and app.overlay == null, "Edit opens that Keeper in the editor")
	view.category("Name")
	await frame()
	var title_field := app.content.find_child("KeeperIdentity_title", true, false) as LineEdit
	var pronouns_field := app.content.find_child("KeeperIdentity_pronouns", true, false) as LineEdit
	check(title_field != null and pronouns_field != null and title_field.text.is_empty(), "The Name tab has optional title and pronouns")
	title_field.text = "Lantern-bearer"
	title_field.text_changed.emit(title_field.text)
	pronouns_field.text = "they/them"
	pronouns_field.text_changed.emit(pronouns_field.text)
	check(view.draft.dirty(), "Typing details makes the sketch unsaved")
	# The on-screen keyboard (a stand-in top edge here) never hides the field
	# being typed in, and the player can still scroll while it is open.
	var keyboard_top := app.get_viewport().get_visible_rect().size.y * 0.55
	app.scroll.scroll_vertical = 0
	await frame()
	var notes_field := app.content.find_child("KeeperNotes", true, false) as Control
	check(notes_field.get_global_rect().end.y > keyboard_top, "Notes start where the keyboard would cover them")
	for field_name in ["KeeperName", "KeeperIdentity_pronouns", "KeeperNotes"]:
		var field := app.content.find_child(field_name, true, false) as Control
		app.scroll.scroll_vertical = 0
		field.grab_focus()
		await frame()
		await app.lift_above_keyboard(keyboard_top)
		await frame()
		var rect := field.get_global_rect()
		check(rect.end.y <= keyboard_top - 11 and rect.position.y >= app.scroll.get_global_rect().position.y, "%s rises above the keyboard" % field_name)
	check(app.content.find_child("KeyboardRoom", true, false) != null, "Room is added beneath the last fields")
	app.scroll.scroll_vertical = 0
	await frame()
	await frame()
	check(app.scroll.scroll_vertical == 0, "The player can still scroll while the keyboard is open")
	app.lift_above_keyboard(INF)
	await frame()
	check(app.content.find_child("KeyboardRoom", true, false) == null, "The room goes when the keyboard closes")
	notes_field.release_focus()
	view.save()
	await frame()
	var saved: Dictionary = app.atelier.keeper(ids[2])
	check(saved.get("identity", {}) == {"title": "Lantern-bearer", "pronouns": "they/them"}, "Saving keeps the details")
	app.show_page("Atelier", true)
	await frame()
	(app.content.find_child("KeeperThumbOpen_" + ids[2], true, false) as Button).pressed.emit()
	await frame()
	check(app.overlay != null and app.overlay.find_child("KeeperViewer", true, false).get_meta("keeper") == ids[2] and (app.overlay.find_child("KeeperViewTitle", true, false) as Label).text == "Lantern-bearer", "Tapping a portrait opens it full screen, with its new title")
	app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	clean(path)
