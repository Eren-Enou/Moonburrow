extends SceneTree

# Wardrobe: collection looks (earned, never consumed, outfit-only), saved
# outfits on any Keeper, collections with plain how-to text, and save safety.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".v3-original", ".keeper-draft", ".animal-draft", ".atelier-draft"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	save_checks()
	await ui_checks()
	print("WARDROBE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

const FACE := ["ears", "eyes", "brows", "nose", "mouth", "markings", "rear_hair", "front_hair", "fringe"]

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var state := MoonState.new()
	var wardrobe := MoonWardrobe.new(state, catalog)
	check(wardrobe.validate().is_empty(), "Wardrobe content is valid: " + str(wardrobe.validate()))
	var names: Array = wardrobe.data.collections.map(func(item: Dictionary) -> String: return item.name)
	for wanted in ["Velvet Reverie", "Mosswild Grove", "Astral Reverie", "Hollowveil", "Dreamtide Carnival", "Neon Menagerie", "Patchwork Atelier", "Hearth"]:
		check(wanted in names, "Collection: " + wanted)
	var free: Array = wardrobe.data.looks.filter(func(item: Dictionary) -> bool: return wardrobe.available(item))
	check(free.size() >= 4, "Several looks are yours from the start")
	var velvet := wardrobe.look("velvet_rose_gown")
	check(not wardrobe.available(velvet) and wardrobe.source_text(velvet) == "When Velvet comes home", "Velvet's look waits for Velvet, and says so")
	state.value.familiars.append("velvet")
	check(wardrobe.available(velvet), "It arrives with Velvet")
	check(wardrobe.source_text(wardrobe.look("frog_lantern")).contains("Mosswild Grove"), "A found look names where to look")
	check(wardrobe.source_text(wardrobe.look("moth_salon")).contains("A Midnight Salon"), "A project look names its project")
	check(not wardrobe.available(wardrobe.look("keepsake_keeper")), "The keepsake look waits for the crafted keepsake")
	state.value.atelier.unlocked = ["moon_pendant"]
	check(wardrobe.available(wardrobe.look("keepsake_keeper")), "Crafting the keepsake brings its look")
	# Wearing a look changes only the outfit, never the face.
	var keepers := MoonKeeperCatalog.new()
	var base := keepers.default_appearance()
	base.parts["glasses"] = "round_glasses"
	base.parts["markings"] = "freckles"
	var worn := wardrobe.apply(base, wardrobe.look("celestial"))
	for slot in FACE:
		check(worn.parts.get(slot, "") == base.parts.get(slot, ""), "Face and hair shape kept: " + slot)
	check(worn.colors.skin == base.colors.skin and worn.colors.eye_left == base.colors.eye_left, "Skin and eyes kept")
	check(worn.parts.clothing == "celestial_drape" and not worn.parts.has("glasses"), "The outfit changes and extras not in the look come off")
	check(worn.colors.hair_primary == base.colors.hair_primary, "A look without a hair suggestion leaves hair colour alone")
	var starry := wardrobe.apply(base, wardrobe.look("starfall_drape"))
	check(starry.hair_pattern == "streaks" and starry.colors.hair_primary != base.colors.hair_primary, "A look may suggest a hair colour")
	for item in wardrobe.data.looks:
		check(keepers.valid_appearance(wardrobe.apply(base, item), state.value.atelier.unlocked), "Wearable and saveable once yours: " + item.id)
	# Saved outfits capture outfit pieces and colours only.
	var outfit := wardrobe.capture(worn)
	check(not outfit.parts.has("eyes") and outfit.parts.clothing == "celestial_drape" and outfit.colors.keys() == wardrobe.data.outfit_channels, "An outfit captures outfit pieces and colours")
	var other := keepers.default_appearance()
	other.parts.eyes = "eyes_dreamy"
	var dressed := wardrobe.dress(other, outfit.parts, outfit.colors)
	check(dressed.parts.eyes == "eyes_dreamy" and dressed.parts.clothing == "celestial_drape", "Any Keeper can wear it and keep their own face")
	# Collections.
	var fresh := MoonWardrobe.new(MoonState.new(), catalog)
	var start := fresh.progress("astral_reverie")
	check(start.x >= 3 and start.x < start.y, "A collection starts partly yours, with more to find: %s" % start)
	var how: Array = fresh.members("velvet_reverie").filter(func(item: Dictionary) -> bool: return not item.owned).map(func(item: Dictionary) -> String: return item.how)
	check(not how.is_empty() and how.all(func(text: String) -> bool: return not text.is_empty()), "Everything not yet yours says how to find it")

func save_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-wardrobe.json"
	clean(path)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	var atelier := MoonAtelier.new(state, store)
	var wardrobe := MoonWardrobe.new(state, catalog)
	var look := wardrobe.apply(atelier.keepers.default_appearance(), wardrobe.look("hearthside"))
	var saved := atelier.save_outfit("Cosy", look)
	check(saved.ok and atelier.outfits().size() == 1, "An outfit is saved to the rail")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	check(reloaded.value.atelier.keeper_outfits.size() == 1 and reloaded.value.atelier.keeper_outfits[0].parts.clothing == "hearth_sweater", "It reloads")
	var keepsake := atelier.keepers.default_appearance()
	keepsake.parts["necklace"] = "keeper_keepsake"
	check(not atelier.save_outfit("Locked", keepsake).ok and atelier.outfits().size() == 1, "An outfit with a piece you do not own yet is not saved")
	var record: Dictionary = state.value.atelier.keeper_outfits[0]
	for change in [{"parts": {"eyes": "eyes_soft"}}, {"parts": {"necklace": "keeper_keepsake"}}, {"colors": {"skin": [1.0, 1.0, 1.0, 1.0]}}, {"colors": {"cloth_primary": [2.0, 0.0, 0.0, 1.0]}}, {"name": ""}, {"id": "nope"}]:
		var copy: Dictionary = state.value.duplicate(true)
		for key in change: copy.atelier.keeper_outfits[0][key] = change[key]
		check(not store.valid(copy), "Invalid outfit refused: " + str(change))
	var twice: Dictionary = state.value.duplicate(true)
	twice.atelier.keeper_outfits.append(record.duplicate(true))
	check(not store.valid(twice), "Duplicate outfit ids refused")
	var early: Dictionary = state.value.duplicate(true)
	early.atelier.erase("keeper_outfits")
	check(store.valid(early), "An early v4 document without outfits is valid")
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(early))
	check(MoonSaveStore.new(catalog, path).load_state().value.atelier.keeper_outfits.is_empty(), "Loading it adds an empty rail")
	var pieces: Dictionary = atelier.outfits()[0].parts.duplicate(true)
	check(atelier.rename_outfit(record.id, "  Sunday best ").ok and atelier.outfits()[0].name == "Sunday best", "An outfit can be renamed (P1); spaces trimmed")
	check(atelier.outfits()[0].parts == pieces and store.valid(state.value), "Renaming keeps its pieces and a valid save")
	check(MoonSaveStore.new(catalog, path).load_state().value.atelier.keeper_outfits[0].name == "Sunday best", "The new name is saved")
	for bad in ["", "   ", "x".repeat(41), "two
lines"]:
		check(not atelier.rename_outfit(record.id, bad).ok and atelier.outfits()[0].name == "Sunday best", "A bad name is refused and nothing changes: " + bad.c_escape())
	check(not atelier.rename_outfit("0".repeat(32), "Ghost").ok, "Renaming an outfit that is gone is refused")
	check(atelier.delete_outfit(record.id).ok and atelier.outfits().is_empty(), "An outfit can be removed")
	for index in MoonWardrobe.MAX_OUTFITS: atelier.save_outfit("Outfit %d" % index, look)
	check(not atelier.save_outfit("One too many", look).ok and atelier.outfits().size() == MoonWardrobe.MAX_OUTFITS, "The rail holds twelve")
	clean(path)

func settle() -> void:
	for frame in 4:
		await process_frame

func press(app: Control, node_name: String) -> bool:
	var button := app.find_child(node_name, true, false) as Button
	if button == null or button.disabled: return false
	button.pressed.emit()
	return true

func ui_checks() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-wardrobe-ui.json"
	clean(app.save_path)
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	app.show_page("Atelier", true)
	await settle()
	check(press(app, "CreateKeeper"), "Start a new Keeper")
	await settle()
	check(press(app, "KeeperTabLooks"), "The editor has a Looks tab")
	await settle()
	check(app.find_child("Look_hearthside", true, false) != null and not (app.find_child("Look_hearthside", true, false) as Button).disabled, "A free look can be worn")
	check((app.find_child("Look_velvet_rose_gown", true, false) as Button).disabled and app.find_child("LookHow_velvet_rose_gown", true, false) != null, "A look still to find is shown with how to find it")
	var face: String = app.atelier_view.keeper_view.draft.value.appearance.parts.eyes
	check(press(app, "Look_hearthside"), "Wear Hearthside")
	await settle()
	var worn: Dictionary = app.atelier_view.keeper_view.draft.value.appearance
	check(worn.parts.clothing == "hearth_sweater" and worn.parts.eyes == face, "The look is on; the face is unchanged")
	check(press(app, "KeeperUndo"), "Undo is offered")
	await settle()
	check(app.atelier_view.keeper_view.draft.value.appearance.parts.clothing != "hearth_sweater", "Undo takes the look straight back off")
	press(app, "Look_hearthside")
	await settle()
	check(press(app, "KeeperSaveOutfit"), "Save this outfit")
	await settle()
	check(app.atelier.outfits().size() == 1, "It is on the rail")
	var outfit_id: String = app.atelier.outfits()[0].id
	check(app.find_child("WearOutfit_" + outfit_id, true, false) != null, "The rail shows it, ready to wear")
	var wear_button := app.find_child("WearOutfit_" + outfit_id, true, false) as Button
	var remove_button := app.find_child("RemoveOutfit_" + outfit_id, true, false) as Button
	var picture := app.find_child("OutfitPicture_" + outfit_id, true, false) as TextureRect
	check(picture != null and picture.texture != null and picture.get_meta("appearance").parts.clothing == "hearth_sweater", "Each saved outfit shows a picture of the Keeper wearing it")
	check(wear_button.size.x > remove_button.size.x and remove_button.size.y < 120, "Wear fills the row; Remove keeps one readable line (phone found it squeezed)")
	check(press(app, "KeeperCollections"), "Collections open from the editor")
	await settle()
	check(app.overlay.find_child("CollectionsDialog", true, false) != null and app.page == "Atelier" and app.atelier_view.editing(), "As a dialog, without leaving the sketch")
	app.close_overlay()
	check(press(app, "RenameOutfit_" + outfit_id) and app.overlay.find_child("OutfitNameField", true, false) != null, "Rename opens a name field")
	(app.overlay.find_child("OutfitNameField", true, false) as LineEdit).text = "Rainy day"
	check(press(app, "OutfitRenameSave") and app.atelier.outfits()[0].name == "Rainy day" and app.atelier_view.editing(), "The new name is saved, without leaving the sketch")
	await settle()
	check((app.find_child("WearOutfit_" + outfit_id, true, false) as Button).text.contains("Rainy day"), "The rail shows the new name")
	check(press(app, "RemoveOutfit_" + outfit_id) and app.atelier.outfits().is_empty(), "An outfit can be removed from the rail")
	await settle()
	app.atelier_view.keeper_view.leave("Atelier")
	await settle()
	app.show_page("Journal", true)
	await settle()
	check(press(app, "OpenCollections"), "The journal links to Collections")
	await settle()
	check(press(app, "CollectionAll_hearth"), "Each collection unfolds to everything in it")
	await settle()
	check(app.page == "Collections" and app.content.find_child("Collection_hearth", true, false) != null and app.content.find_child("Member_look_hearthside", true, false) != null, "Collections list every theme and member")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(app.page == "Journal", "Back from Collections returns to the journal")
	var saved: String = app.save_path
	app.audio.stop_all()
	app.queue_free()
	await settle()
	clean(saved)
