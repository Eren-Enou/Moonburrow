extends SceneTree

# The Keeper editor and catalogue rules the painted Atelier package needs,
# on a stand-in made from the vector catalogue that was live until Dec 24
# (tests/fixtures/keeper_portraits_vector.json; no painted art is used):
# retired pieces, face shapes, proportions, whole hairstyles, a drawing order
# that never depends on the order of choices, pictures of each choice, the
# closer preview and Surprise me. What the pictures look like needs a
# graphics card; here their recipes are checked.

const SAVE := "user://test-keeper-editor.json"

var checks := 0
var failures := 0
var live: Dictionary

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".animal-draft", ".atelier-draft"]: DirAccess.remove_absolute(SAVE + suffix)

func settle() -> void:
	for i in 3: await process_frame

func _initialize() -> void:
	call_deferred("run")

func registry(data: Dictionary) -> MoonKeeperCatalog:
	var result := MoonKeeperCatalog.new()
	result.data = data
	return result

func part(data: Dictionary, id: String) -> Dictionary:
	for item in data.parts:
		if item.id == id: return item
	return {}

# The live pieces arranged as the painted package will be.
func stand_in() -> Dictionary:
	var data: Dictionary = live.duplicate(true)
	var second: Dictionary = data.bases[0].duplicate(true)
	second.id = "keeper_bust_round"
	second.name = "Rounded"
	data.bases[0].name = "Oval"
	data.bases.append(second)
	for item in data.parts: item.compatible_bases.append(second.id)
	for id in MoonKeeperPackCheck.APPROVED_RETIREMENTS:
		part(data, id).layers = []
		part(data, id).retired_to = MoonKeeperPackCheck.APPROVED_RETIREMENTS[id]
	for id in ["rear_waves", "rear_curls"]: part(data, id).whole_hairstyle = true
	data.default_appearance.parts.erase("fringe")
	data.proportions = {"sizes": [{"id": "current", "name": "Delicate"}, {"id": "balanced", "name": "Balanced"}, {"id": "larger", "name": "Larger"}],
		"families": [{"current": "eyes_soft", "balanced": "eyes_almond", "larger": "eyes_round"}, {"current": "mouth_smile", "balanced": "mouth_calm"}]}
	return data

func press(app: Control, node_name: String) -> bool:
	var found := app.find_child(node_name, true, false) as Button
	if found == null or found.disabled: return false
	found.pressed.emit()
	return true

func run() -> void:
	# The painted Atelier is live since Dec 24 (painted_atelier_test presses its
	# every piece); these editor rules are still proved on the vector catalogue.
	live = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/keeper_portraits_vector.json"))
	catalogue_checks()
	order_checks()
	await editor_checks()
	await live_checks()
	clean()
	print("KEEPER EDITOR: %d checks; %d failures; host evidence only" % [checks, failures])
	quit(1 if failures else 0)

func catalogue_checks() -> void:
	var data := stand_in()
	var keepers := registry(data)
	check(Array(keepers.validate()).is_empty(), "The stand-in package validates: " + str(keepers.validate()))
	check(Array(MoonKeeperPackCheck.new().check_replacement(live, data)).is_empty(), "The approved retirements are not gaps: " + str(MoonKeeperPackCheck.new().check_replacement(live, data)))
	# Every Keeper saved so far wears a fringe that is now retired.
	var old: Dictionary = live.default_appearance
	check(keepers.valid_appearance(old, []), "A Keeper saved with a retired piece is still valid")
	check(keepers.layers(old).filter(func(l: Dictionary) -> bool: return l.slot == "fringe").is_empty(), "A retired piece draws nothing")
	var angular: Dictionary = old.duplicate(true)
	angular.parts.nose = "nose_angular"
	check(keepers.layers(angular).filter(func(l: Dictionary) -> bool: return l.slot == "nose").map(func(l: Dictionary) -> String: return l.art) == part(live, "nose_soft").layers.map(func(l: Dictionary) -> String: return l.art), "A retired nose draws its replacement")
	check(angular.parts.nose == "nose_angular", "Drawing never rewrites the saved choice")
	for problem in [
		["fringe_blunt", "", "Retiring another piece needs approval"],
		["nose_angular", "", "An approved retirement cannot change what it becomes"]]:
		var other := stand_in()
		part(other, problem[0]).layers = []
		part(other, problem[0]).retired_to = problem[1]
		check(Array(MoonKeeperPackCheck.new().check_replacement(live, other)).any(func(line: String) -> bool: return line.contains(problem[0])), problem[2])
	var broken := stand_in()
	part(broken, "nose_angular").retired_to = ""
	check(not registry(broken).validate().is_empty(), "A required feature cannot be retired to nothing")
	broken = stand_in()
	part(broken, "nose_angular").retired_to = "mouth_smile"
	check(not registry(broken).validate().is_empty(), "A replacement must be of the same slot")
	broken = stand_in()
	part(broken, "fringe_blunt").layers = []
	check(not registry(broken).validate().is_empty(), "A piece that draws nothing must say it is retired")
	broken = stand_in()
	broken.default_appearance.parts.fringe = "fringe_wisps"
	check(not registry(broken).validate().is_empty(), "A new Keeper never starts with a retired piece")
	broken = stand_in()
	broken.proportions.families[0].larger = "mouth_calm"
	check(not registry(broken).validate().is_empty(), "A proportion family keeps to one feature")
	fit_checks()

	# Proportions: each size, and the nearest smaller where one is missing.
	var larger := keepers.resized(data.default_appearance, "larger")
	check(larger.parts.eyes == "eyes_round" and larger.parts.mouth == "mouth_calm", "Larger uses the largest drawn size of each feature")
	check(keepers.resized(larger, "current").parts == data.default_appearance.parts, "Current goes back exactly")
	check(larger.parts.brows == data.default_appearance.parts.brows, "Features without sizes are left alone")
	check(keepers.sizes_for(data.default_appearance).size() == 3, "Three sizes are offered when each looks different")
	var dreamy: Dictionary = data.default_appearance.duplicate(true)
	dreamy.parts.eyes = "eyes_dreamy"
	check(keepers.sizes_for(dreamy).size() == 2, "A size that would change nothing is not offered")
	dreamy.parts.mouth = "mouth_smirk"
	check(keepers.sizes_for(dreamy).is_empty(), "With no sized feature, no proportions are offered")

	# Face shapes, including one that cannot wear everything.
	var reshaped := keepers.reshaped(data.default_appearance, "keeper_bust_round")
	check(reshaped.base == "keeper_bust_round" and reshaped.parts == data.default_appearance.parts, "A face shape changes nothing else")
	part(data, "front_parted").compatible_bases.erase("keeper_bust_round")
	part(data, "eyes_soft").compatible_bases.erase("keeper_bust_round")
	reshaped = keepers.reshaped(data.default_appearance, "keeper_bust_round")
	check(not reshaped.parts.has("front_hair") and reshaped.parts.eyes != "eyes_soft" and keepers.valid_appearance(reshaped, []), "Pieces that do not fit the new shape are taken off or replaced")

# A layer's fit: the same picture, drawn somewhere else in the frame.
func fit_checks() -> void:
	var data := stand_in()
	part(data, "rear_curls").layers[0].fit = [-25.6, -16, 563.2, 672]
	check(Array(registry(data).validate()).is_empty() and MoonKeeperPackCheck.unsupported_fields(data).is_empty(), "A fitted layer validates, and is a field this app draws")
	for bad in [[0, 0, 512], [0, 0, 0, 640], [0, 0, -512, 640], [0, "0", 512, 640], [0, 0, 512, INF], "whole"]:
		var broken := stand_in()
		part(broken, "rear_curls").layers[0].fit = bad
		check(not registry(broken).validate().is_empty(), "A fit is four numbers with a size: " + str(bad))
	MoonKeeperCatalog.shared = data
	var look: Dictionary = data.default_appearance.duplicate(true)
	look.parts.rear_hair = "rear_curls"
	var picture := MoonKeeperPortrait.new()
	picture.size = Vector2(256, 320)
	root.add_child(picture)
	picture.set_appearance(look)
	var art: String = part(data, "rear_curls").layers[0].art
	var fitted: Array = picture.canvas.get_children().filter(func(image: Control) -> bool: return image.get_meta("source_art") == art)
	var others: Array = picture.canvas.get_children().filter(func(image: Control) -> bool: return image.get_meta("source_art") != art)
	check(fitted.size() == 1 and fitted[0].position.is_equal_approx(Vector2(-12.8, -8)) and fitted[0].size.is_equal_approx(Vector2(281.6, 336)), "The portrait draws it where its fit says, at any size: " + str(fitted.map(func(image: Control) -> Rect2: return image.get_rect())))
	check(others.all(func(image: Control) -> bool: return image.get_rect().is_equal_approx(Rect2(Vector2.ZERO, picture.canvas.size))), "Every other layer still covers the frame exactly")
	check(picture.canvas.clip_contents, "What a fit pushes past the frame is cut off")
	look.parts.erase("rear_hair")
	picture.set_appearance(look)
	check(not picture.canvas.clip_contents, "And a Keeper with no fitted layer is drawn as before")
	picture.free()
	MoonKeeperCatalog.shared = {}

func order_checks() -> void:
	# Two pieces at the same order, as painted hair is: the result must not
	# depend on which was chosen first.
	var data := stand_in()
	for id in ["rear_bob", "front_parted"]:
		for layer in part(data, id).layers: layer.order = 100
	var keepers := registry(data)
	var one: Dictionary = data.default_appearance.duplicate(true)
	one.parts.rear_hair = "rear_bob"
	one.parts.front_hair = "front_parted"
	var two: Dictionary = one.duplicate(true)
	two.parts = {}
	var slots: Array = one.parts.keys()
	slots.reverse()
	for slot in slots: two.parts[slot] = one.parts[slot]
	var first := keepers.layers(one)
	check(JSON.stringify(first) == JSON.stringify(keepers.layers(two)), "The same Keeper draws the same whatever was chosen first")
	var tied: Array = first.filter(func(l: Dictionary) -> bool: return l.order == 100).map(func(l: Dictionary) -> String: return l.slot)
	check(tied.find("front_hair") > tied.rfind("rear_hair"), "Side locks lie over the hairstyle")

func open_editor() -> Control:
	clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	app.state.value.tutorial = 6
	app.audio.stop_all()
	app.show_page("Atelier", true)
	await settle()
	press(app, "CreateKeeper")
	await settle()
	return app

func close_editor(app: Control) -> void:
	app.atelier_view.keeper_view.draft.discard()
	app.audio.stop_all()
	app.queue_free()
	await settle()

func editor_checks() -> void:
	var previous: Dictionary = MoonKeeperCatalog.shared
	MoonKeeperCatalog.shared = stand_in()
	var app := await open_editor()
	var view: MoonKeeperView = app.atelier_view.keeper_view
	var waves := app.find_child("KeeperPart_rear_waves", true, false) as Button
	check(waves != null and waves.icon != null and not waves.text.is_empty(), "Each choice has a picture and a name")
	check(app.find_child("KeeperPart_fringe_wisps", true, false) == null, "Retired pieces are not offered")
	check(not view.thumbs.waiting.is_empty(), "The pictures are queued to be drawn")
	var blanks := {}
	for key in view.thumbs.waiting: blanks[view.thumbs.waiting[key].texture.atlas] = true
	check(blanks.size() == 1, "Pictures not drawn yet share one blank: %d" % blanks.size())
	for key in view.thumbs.waiting:
		var asked: Dictionary = view.thumbs.waiting[key]
		var drawn := MoonKeeperPortrait.new()
		drawn.shown = MoonKeeperThumbs.VIEWS[asked.view][1]
		drawn.set_appearance(asked.appearance)
		check(not drawn.get_meta("fallback") and (drawn.canvas.get_child_count() > 0), "Picture recipe draws: " + str(asked.view))
		drawn.free()

	# An older Keeper wearing a retired fringe sees None chosen.
	view.edit(func(a: Dictionary) -> void: a.parts.fringe = "fringe_wisps")
	await settle()
	check((app.find_child("KeeperNone_fringe", true, false) as Button).text.begins_with("✓"), "A retired piece that draws nothing shows as None")
	view.undo()

	var tab_places := {}
	for key in MoonKeeperView.CATEGORIES:
		press(app, "KeeperTab" + key)
		await settle()
		tab_places[(app.find_child("KeeperTabFace", true, false) as Control).global_position] = true
	check(tab_places.size() == 1, "The tabs stay in the same place on every page: %s" % str(tab_places.keys()))

	press(app, "KeeperTabFace")
	await settle()
	check(app.find_child("KeeperPart_eyes_round", true, false) != null and app.find_child("KeeperPart_nose_soft", true, false) == null, "The Face tab shows one feature at a time, eyes first")
	check(view.close_preview(), "The preview moves closer for the face")
	press(app, "KeeperPreviewZoom")
	await settle()
	check(not view.close_preview(), "A tap shows the whole portrait")
	var before: int = view.draft.history.size()
	press(app, "KeeperFeature_nose")
	await settle()
	check(app.find_child("KeeperPart_nose_soft", true, false) != null and app.find_child("KeeperPart_nose_angular", true, false) == null, "Choosing Nose shows the noses that are offered")
	check(view.draft.history.size() == before, "Looking around changes nothing")
	press(app, "KeeperFeature_shape")
	await settle()
	check(press(app, "KeeperBase_keeper_bust_round"), "Choose a face shape")
	await settle()
	check(view.draft.value.appearance.base == "keeper_bust_round", "The face shape is worn")
	check(press(app, "KeeperSize_larger"), "Choose larger proportions")
	await settle()
	check(view.draft.value.appearance.parts.eyes == "eyes_round" and view.draft.value.appearance.base == "keeper_bust_round", "The proportions are worn on the same face")
	view.undo()
	view.undo()
	check(view.draft.value.appearance.base == "keeper_bust_v1" and view.draft.value.appearance.parts.eyes == "eyes_soft", "Undo takes both back off")

	var shapes := {}
	var valid := true
	var doubled := 0
	var retired := 0
	for i in 60:
		view.surprise()
		var made: Dictionary = view.draft.value.appearance
		shapes[made.base] = true
		valid = valid and app.atelier.keepers.valid_appearance(made, [])
		if app.atelier.keepers.entry("parts", str(made.parts.get("rear_hair", ""))).get("whole_hairstyle", false) and (made.parts.has("front_hair") or made.parts.has("fringe")): doubled += 1
		for id in made.parts.values():
			if app.atelier.keepers.entry("parts", id).has("retired_to"): retired += 1
	check(valid and retired == 0, "Surprise me makes valid Keepers from offered pieces")
	check(doubled == 0, "Surprise me adds no side locks over a whole hairstyle")
	check(shapes.size() == 2, "Surprise me uses every face shape")

	# Saved with the new choices, and read back.
	var look: Dictionary = view.draft.value.appearance.duplicate(true)
	view.save()
	await settle()
	var kept: Array = app.state.value.atelier.keeper_designs
	check(kept.size() == 1 and kept[0].appearance == look, "A Keeper with the new choices saves exactly")
	check(view.thumbs.waiting.keys().all(MoonKeeperThumbs.is_portrait) and view.thumbs.kept.keys().all(MoonKeeperThumbs.is_portrait), "Leaving the editor lets its pictures go")
	small_portraits(view, look)
	var store := MoonSaveStore.new(MoonCatalog.new(), SAVE)
	check(store.valid_source(store.read_file(SAVE)), "The save loads again")
	await close_editor(app)
	MoonKeeperCatalog.shared = previous

# Today's placeholder art: the same editor, with only what it has.
func live_checks() -> void:
	MoonKeeperCatalog.shared = live
	var app := await open_editor()
	var view: MoonKeeperView = app.atelier_view.keeper_view
	press(app, "KeeperTabFace")
	await settle()
	for key in ["shape", "facial_shading", "makeup"]: check(app.find_child("KeeperFeature_" + key, true, false) == null, "The live art has no choice of " + key + ", so none is shown")
	var listed := {}
	for tab in MoonKeeperView.CATEGORIES:
		view.category(tab)
		await settle()
		for key in (view.features(view.draft.value.appearance) if tab == "Face" else [""]):
			if not key.is_empty():
				view.choose_feature(key)
				await settle()
			for item in live.parts:
				if app.content.find_child("KeeperPart_" + item.id, true, false) != null: listed[item.id] = true
	check(listed.size() == live.parts.size(), "Every live piece can still be reached (%d of %d)" % [listed.size(), live.parts.size()])
	await close_editor(app)

# The sketchbook shows small pictures, each drawn once, not whole portraits.
func small_portraits(view: MoonKeeperView, look: Dictionary) -> void:
	var small: Array = view.app.content.find_children("KeeperThumb_*", "TextureRect", true, false)
	check(small.size() == 1 and small[0].texture != null and view.app.content.find_children("*", "MoonKeeperPortrait", true, false).is_empty(), "The sketchbook holds no Keeper's layers")
	var thumbs := view.thumbs
	var other: Dictionary = look.duplicate(true)
	other.parts.background = "back_prism" if look.parts.background != "back_prism" else "back_moss"
	for kind in ["look", "portrait"]:
		check(thumbs.key_of(look, kind, Vector2i.ONE) != thumbs.key_of(other, kind, Vector2i.ONE), "Two looks in the same colours have a picture each (%s)" % kind)
	check(thumbs.holds("portrait", "clothing") and thumbs.holds("portrait", "makeup") and not thumbs.holds("eyes", "clothing"), "A whole portrait is drawn whole")
	var made: Dictionary = look.duplicate(true)
	made["cosmetics"] = {"blush": {}}
	check(thumbs.key_of(look, "portrait", Vector2i.ONE) != thumbs.key_of(made, "portrait", Vector2i.ONE), "Makeup changes it")
	var held := thumbs.picture(other, "portrait")
	var key: String = thumbs.waiting.keys().back()
	check(not MoonKeeperThumbs.unwanted(thumbs.waiting[key].texture), "A picture on the page waits its turn")
	held = null
	check(MoonKeeperThumbs.unwanted(thumbs.waiting[key].texture), "One scrolled past is not drawn at all")
