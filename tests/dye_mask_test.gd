extends SceneTree

# Hairstyle-specific dye masks (the art workstream's HAIR_DYE_INTERFACE.md):
# optional numerical masks per existing pattern name, with the old UV
# patterns kept exactly when no mask is authored. Controlled fixtures stand
# in for production art. The GPU half is checked on the phone (playtest
# rehearsal); here: the shared policy, the CPU twin's numbers, validation,
# the pack check and the portrait's shader binding.

var checks := 0
var failures := 0
const FOLDER := "user://dye-mask-fixture"

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# The mask rules are proved on the vector catalogue that was live until
	# Dec 24, whose only masked hair is the one added here; the painted
	# catalogue, live since, brings its own masks and is checked at the end
	# (and dyed in every pattern by painted_atelier_test).
	MoonKeeperCatalog.shared = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/keeper_portraits_vector.json"))
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var bands := write_mask("bands.png", func(x: int, _y: int, w: int) -> int: return 0 if x < w / 3 else (128 if x < 2 * w / 3 else 255))
	policy_checks(bands)
	math_checks()
	validation_checks(bands)
	pack_checks(bands)
	await portrait_checks(bands)
	MoonKeeperCatalog.shared = {}
	var painted := MoonKeeperCatalog.new()
	var masked := 0
	for part in painted.data.parts:
		for layer in part.layers: masked += int(not layer.get("dye_masks", {}).is_empty())
	check(masked > 0 and painted.validate().is_empty(), "The live painted catalogue's own dye masks validate (%d layers)" % masked)
	for name in DirAccess.get_files_at(FOLDER): DirAccess.remove_absolute(FOLDER + "/" + name)
	DirAccess.remove_absolute(FOLDER)
	print("DYE MASKS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

# A 512×640 mask whose red (= green = blue) weight comes from value(x, y, w).
func write_mask(name: String, value: Callable, width := 512, height := 640, alpha := 255, tint := false) -> String:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	for y in height:
		for x in width:
			var v: int = value.call(x, y, width)
			image.set_pixel(x, y, Color8(v, v if not tint else 0, v, alpha))
	var path := FOLDER + "/" + name
	image.save_png(path)
	return path

func policy_checks(bands: String) -> void:
	var layer := {"art": "a.svg", "order": 10, "channel": "hair_primary", "hair_pattern": true, "dye_masks": {"split": bands, "streaks": bands}}
	check(MoonKeeperCatalog.dye_mask_path(layer, "split") == bands, "A non-solid pattern with a mask uses the mask")
	check(MoonKeeperCatalog.dye_mask_path(layer, "solid") == "", "Solid never uses a mask")
	check(MoonKeeperCatalog.dye_mask_path(layer, "gradient") == "", "A pattern without its own mask keeps the UV formula")
	var plain := layer.duplicate()
	plain.erase("dye_masks")
	check(MoonKeeperCatalog.dye_mask_path(plain, "split") == "", "A layer without masks keeps the UV formula")
	var ink := layer.duplicate()
	ink.hair_pattern = false
	check(MoonKeeperCatalog.dye_mask_path(ink, "split") == "", "A layer that is not a hair-pattern layer never uses a mask")

func one_pixel(rgb: Color, alpha: int = 255) -> Image:
	return Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, PackedByteArray([rgb.r8, rgb.g8, rgb.b8, alpha]))

func weight_image(weight: int) -> Image:
	return Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, PackedByteArray([weight, weight, weight, 255]))

func near(a: Color, b: Color, tolerance := 1.5 / 255.0) -> bool:
	return absf(a.r - b.r) <= tolerance and absf(a.g - b.g) <= tolerance and absf(a.b - b.b) <= tolerance

func math_checks() -> void:
	var white := one_pixel(Color.WHITE)
	var pairs := {"dark": [Color8(20, 16, 30), Color8(60, 10, 20)], "pale": [Color8(245, 235, 250), Color8(230, 250, 240)], "saturated": [Color(1, 0, 0), Color(0, 0, 1)]}
	for name in pairs:
		var primary: Color = pairs[name][0]
		var secondary: Color = pairs[name][1]
		for weight in [0, 128, 255]:
			var out := MoonPortraitTint.tinted(white, primary, secondary, 1, false, weight_image(weight)).get_pixel(0, 0)
			check(near(out, primary.lerp(secondary, weight / 255.0)), "%s colours, weight %d: the mask weight is used as a number (%s)" % [name, weight, out])
	# Solid ignores any mask.
	var solid := MoonPortraitTint.tinted(white, Color(1, 0, 0), Color(0, 0, 1), 0, false, weight_image(255)).get_pixel(0, 0)
	check(near(solid, Color(1, 0, 0)), "Solid stays the primary colour even with a mask")
	# Texture and shading: the dye picks the tint; the painted value still shades it.
	var dark_value := MoonPortraitTint.tinted(one_pixel(Color(0.2, 0.2, 0.2)), Color(0.8, 0.3, 0.5), Color(0.2, 0.5, 0.9), 1, true, weight_image(128)).get_pixel(0, 0)
	var light_value := MoonPortraitTint.tinted(one_pixel(Color(0.8, 0.8, 0.8)), Color(0.8, 0.3, 0.5), Color(0.2, 0.5, 0.9), 1, true, weight_image(128)).get_pixel(0, 0)
	check(light_value.get_luminance() > dark_value.get_luminance() + 0.2, "Under a mask, painted shadows and highlights stay (ramp)")
	var mid := MoonPortraitTint.tinted(one_pixel(Color(0.5, 0.5, 0.5)), Color(1, 0, 0), Color(0, 0, 1), 1, true, weight_image(128)).get_pixel(0, 0)
	check(near(mid, Color(1, 0, 0).lerp(Color(0, 0, 1), 128.0 / 255.0), 3.0 / 255.0), "Mid-gray paint shows the blended dye exactly")
	# Alpha is the hair's own.
	var faint := MoonPortraitTint.tinted(one_pixel(Color.WHITE, 77), Color(1, 0, 0), Color(0, 0, 1), 1, false, weight_image(255))
	check(faint.get_pixel(0, 0).a8 == 77, "The mask never changes the hair's alpha")
	# Legacy: no mask gives exactly the old UV formula.
	var strip := Image.create(64, 1, false, Image.FORMAT_RGBA8)
	strip.fill(Color.WHITE)
	var legacy := MoonPortraitTint.tinted(strip, Color(1, 0, 0), Color(0, 0, 1), 1, false)
	check(near(legacy.get_pixel(5, 0), Color(1, 0, 0)) and near(legacy.get_pixel(60, 0), Color(0, 0, 1)), "Without a mask, split is the old left/right formula")
	var streaked := MoonPortraitTint.tinted(strip, Color(1, 0, 0), Color(0, 0, 1), 2, false)
	check(near(streaked.get_pixel(23, 0), Color(0, 0, 1)) and near(streaked.get_pixel(5, 0), Color(1, 0, 0)), "Without a mask, streaks are the old bands")

func catalog_with(masks: Variant, on_ink := false) -> MoonKeeperCatalog:
	var data: Dictionary = MoonKeeperCatalog.shared_data().duplicate(true)
	for part in data.parts:
		if part.id == "rear_waves": part.layers[1 if on_ink else 0]["dye_masks"] = masks
	var catalog := MoonKeeperCatalog.new()
	catalog.data = data
	return catalog

func validation_checks(bands: String) -> void:
	check(catalog_with({"split": bands, "streaks": bands, "gradient": bands}).validate().is_empty(), "A hair layer with masks for split, streaks and gradient validates")
	var cases := {
		"an unknown pattern": {"plaid": bands},
		"a mask for solid": {"solid": bands},
		"a missing file": {"split": FOLDER + "/nowhere.png"},
		"a JPEG": {"split": FOLDER + "/mask.jpg"},
		"an empty set": {},
		"a list instead of names": [bands],
	}
	for label in cases:
		check(not catalog_with(cases[label]).validate().is_empty(), "Validation refuses " + label)
	check(" ".join(catalog_with({"split": bands}, true).validate()).contains("only on hair-pattern layers"), "Validation refuses masks on a layer that is not a hair-pattern layer")
	var live := MoonKeeperCatalog.shared_data()
	check(MoonKeeperPackCheck.new().check_replacement(live, catalog_with({"split": bands}).data).is_empty(), "Adding masks to a shipped hairstyle opens no replacement gap")
	check(MoonKeeperPackCheck.unsupported_fields(catalog_with({"split": bands}).data).is_empty(), "dye_masks is a field this app now draws")

func pack_checks(bands: String) -> void:
	var pack := MoonKeeperPackCheck.new()
	pack.errors.clear()
	pack.check_mask("rear_waves", bands, [512, 640])
	check(pack.errors.is_empty(), "A registered, gray, opaque mask passes the pack check: " + str(pack.errors))
	var tinted := write_mask("tinted.png", func(x: int, _y: int, _w: int) -> int: return 200, 512, 640, 255, true)
	var see_through := write_mask("alpha.png", func(_x: int, _y: int, _w: int) -> int: return 0, 512, 640, 0)
	var squashed := write_mask("squashed.png", func(_x: int, _y: int, _w: int) -> int: return 0, 512, 512)
	var small := write_mask("small.png", func(_x: int, _y: int, _w: int) -> int: return 0, 256, 320)
	for entry in [[tinted, "not exactly grayscale"], [see_through, "not fully opaque"], [squashed, "not registered"], [small, "not registered"]]:
		pack.errors.clear()
		pack.check_mask("rear_waves", entry[0], [512, 640])
		check(" ".join(pack.errors).contains(entry[1]), "The pack check finds a mask that is %s" % entry[1])
	var good := "[params]\ncompress/mode=0\nmipmaps/generate=false\nprocess/size_limit=512\ndetect_3d/compress_to=0\n"
	check(MoonKeeperPackCheck.import_settings_errors(good, "m.png").is_empty(), "Lossless, unmipmapped, capped and never-VRAM import settings pass")
	for bad in [good.replace("compress/mode=0", "compress/mode=2"), good.replace("detect_3d/compress_to=0", "detect_3d/compress_to=1"), good.replace("process/size_limit=512", "process/size_limit=0"), good.replace("mipmaps/generate=false", "mipmaps/generate=true")]:
		check(not MoonKeeperPackCheck.import_settings_errors(bad, "m.png").is_empty(), "Import settings that could alter weights are refused")

func portrait_checks(bands: String) -> void:
	var view := MoonKeeperPortrait.new()
	view.registry = catalog_with({"split": bands})
	var generated := ImageTexture.create_from_image(Image.load_from_file(bands))
	view.mask_source = func(_path: String) -> Texture2D: return generated
	view.size = Vector2(256, 320)
	root.add_child(view)
	for pattern in ["split", "solid", "streaks"]:
		var appearance: Dictionary = view.registry.default_appearance()
		appearance.hair_pattern = pattern
		view.set_appearance(appearance)
		await process_frame
		var hair: Array = view.canvas.get_children().filter(func(node: Node) -> bool: return str(node.get_meta("source_art", "")).ends_with("rear_waves_color.svg"))
		var other: Array = view.canvas.get_children().filter(func(node: Node) -> bool: return node.get_meta("color_channel", "") == "hair_primary" and not str(node.get_meta("source_art", "")).ends_with("rear_waves_color.svg"))
		check(hair.size() == 1, "The rear hair layer is drawn (%s)" % pattern)
		if hair.is_empty(): continue
		var material := (hair[0] as TextureRect).material as ShaderMaterial
		var uses: bool = material.get_shader_parameter("use_dye_mask") == true
		check(uses == (pattern == "split"), "%s: the authored mask is bound only for split" % pattern)
		if pattern == "split": check(material.get_shader_parameter("dye_mask") == generated, "The bound mask is the hairstyle's own texture")
		check(other.all(func(node: Node) -> bool: return ((node as TextureRect).material as ShaderMaterial).get_shader_parameter("use_dye_mask") != true), "%s: other hair pieces without masks keep the UV formula" % pattern)
		check(not view.get_meta("fallback", false), "%s: the recipe draws as itself" % pattern)
	view.queue_free()
