extends SceneTree

# Component-pack contract for every Keeper art catalog in the project, plus the
# ramp tint mode used by painted components. Extra packs can be checked with:
#   --script tests/keeper_component_pack_test.gd -- res://content/<pack>.json

var failures := 0
var checks := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func ramp(value: float, tint: Color) -> Color:
	# Mirrors portrait_tint.gdshader tint_mode 1.
	var shadow := Color(tint.r * 0.32, tint.g * 0.28, tint.b * 0.42)
	var light := tint.lerp(Color.WHITE, 0.6)
	return shadow.lerp(tint, value * 2.0) if value < 0.5 else tint.lerp(light, (value - 0.5) * 2.0)

func _initialize() -> void:
	var catalogs: Array = ["res://content/keeper_portraits.json", "res://content/keeper_portraits_v2_pilot.json"]
	catalogs.append_array(OS.get_cmdline_user_args())
	for path in catalogs:
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		check(data is Dictionary, "Catalog parses: " + path)
		if not data is Dictionary: continue
		var pack := MoonKeeperPackCheck.new()
		var errors := pack.check(data)
		check(errors.is_empty(), "Component pack contract: %s %s" % [path, errors])
		check(pack.layers_checked > 0, "Pack has layers: " + path)
		var catalog := MoonKeeperCatalog.new()
		catalog.data = data
		var invalid := catalog.validate()
		check(invalid.is_empty(), "Catalog rules (slots, bases, anchors, looks): %s %s" % [path, invalid])
		var replacement := pack.check_replacement(MoonKeeperCatalog.shared_data(), data)
		print("  replacement gaps vs live catalog: ", replacement.size(), "" if replacement.is_empty() else " (first: %s)" % replacement[0])
		var caps := pack.check_import_caps(data)
		check(caps.is_empty(), "Imported textures within the phone cap: %s %s" % [path, caps])
		var manifest := pack.check_manifest(data)
		check(manifest.is_empty(), "Manifest (if declared) matches: %s %s" % [path, manifest])
		print("pack ", path.get_file(), ": ", pack.layers_checked, " layers, ", errors.size(), " contract errors")
	# Painted-component recoloring: dark colors keep highlights, light colors keep shade.
	var ink := Color("2a2433")
	var snow := Color("f1ecf4")
	check(ramp(0.5, ink).is_equal_approx(ink), "Ramp mid-gray is exactly the chosen color")
	check(ramp(1.0, ink).get_luminance() > ink.get_luminance() + 0.3, "Ramp highlight stays visible on dark hair")
	check(ramp(0.0, snow).get_luminance() < snow.get_luminance() - 0.4, "Ramp shadow stays visible on pale hair")
	check(ramp(0.25, ink).get_luminance() < ink.get_luminance(), "Ramp shade is darker than the chosen color")
	# Validation accepts only known tint modes and requires a channel for ramp.
	var registry := MoonKeeperCatalog.new()
	var probe: Dictionary = registry.data.duplicate(true)
	registry.data = probe
	probe.parts[0].layers[0]["tint"] = "ramp"
	var ramp_ok: bool = probe.parts[0].layers[0].channel != ""
	check(registry.validate().is_empty() == ramp_ok, "Ramp tint accepted on a colored layer")
	probe.parts[0].layers[0]["tint"] = "screen"
	check(not registry.validate().is_empty(), "Unknown tint mode rejected")
	# A synthetic painted layer passes the contract; a colored one is refused.
	var dir := "user://pack-probe"
	DirAccess.make_dir_recursive_absolute(dir)
	var gray := Image.create_empty(1024, 1280, false, Image.FORMAT_RGBA8)
	gray.fill_rect(Rect2i(300, 300, 400, 500), Color(0.55, 0.55, 0.55, 1))
	gray.save_png(dir + "/gray.png")
	var colored := gray.duplicate()
	colored.fill_rect(Rect2i(300, 300, 400, 500), Color(0.8, 0.3, 0.4, 1))
	colored.save_png(dir + "/colored.png")
	var odd := Image.create_empty(1000, 1280, false, Image.FORMAT_RGBA8)
	odd.fill_rect(Rect2i(10, 10, 50, 50), Color.WHITE)
	odd.save_png(dir + "/odd.png")
	var pack := MoonKeeperPackCheck.new()
	pack.check_layer("probe", dir + "/gray.png", true, false, [512, 640])
	check(pack.errors.is_empty(), "Painted grayscale 1024x1280 PNG layer passes: " + str(pack.errors))
	pack.errors.clear()
	pack.check_layer("probe", dir + "/colored.png", true, false, [512, 640])
	check(pack.errors.size() == 1 and pack.errors[0].contains("grayscale"), "Colored recolorable layer refused")
	pack.errors.clear()
	pack.check_layer("probe", dir + "/colored.png", false, false, [512, 640])
	check(pack.errors.is_empty(), "Colored untinted layer (ink, metal, lace) allowed")
	pack.errors.clear()
	pack.check_layer("probe", dir + "/odd.png", false, false, [512, 640])
	check(pack.errors.size() == 1 and pack.errors[0].contains("aligned"), "Misaligned frame refused")
	# Replacement contract: the live catalog replaces itself cleanly; a pack
	# that drops or moves a shipped part is refused.
	var live: Dictionary = MoonKeeperCatalog.shared_data()
	check(pack.check_replacement(live, live).is_empty(), "Live catalog satisfies its own replacement contract")
	var shrunk: Dictionary = live.duplicate(true)
	shrunk.parts.pop_back()
	shrunk.parts[0].slot = "necklace" if shrunk.parts[0].slot != "necklace" else "choker"
	check(pack.check_replacement(live, shrunk).size() == 2, "Dropped and re-slotted shipped parts refused")
	# Manifest: every layer described, bytes match, fields complete.
	var art := dir + "/gray.png"
	var probe_pack := {"manifest": dir + "/manifest.json", "bases": [], "parts": [
		{"id": "probe_hair", "slot": "rear_hair", "layers": [{"art": art, "order": 10, "channel": "hair_primary", "tint": "ramp", "hair_pattern": true}]}]}
	var entry := {"file": art, "sha256": FileAccess.get_sha256(art), "parts": ["probe_hair"], "role": "color", "tint": "ramp", "channel": "hair_primary",
		"bases": ["keeper_bust_v1"], "version": "v3-probe", "source": "synthetic test", "prompt_id": "none", "template": "none", "review": "candidate"}
	var write_manifest := func(files: Array) -> void:
		var f := FileAccess.open(dir + "/manifest.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"files": files}))
		f.close()
	write_manifest.call([entry])
	check(pack.check_manifest(probe_pack).is_empty(), "Complete matching manifest passes")
	var changed := entry.duplicate()
	changed.sha256 = "0".repeat(64)
	write_manifest.call([changed])
	check(pack.check_manifest(probe_pack).size() == 1, "Changed art bytes require re-review")
	var partial := entry.duplicate()
	partial.erase("prompt_id")
	write_manifest.call([partial])
	check(not pack.check_manifest(probe_pack).is_empty(), "Missing metadata field refused")
	var wrong_tint := entry.duplicate()
	wrong_tint.tint = "multiply"
	write_manifest.call([wrong_tint])
	check(not pack.check_manifest(probe_pack).is_empty(), "Manifest tint must agree with the catalog")
	write_manifest.call([])
	check(not pack.check_manifest(probe_pack).is_empty(), "Undescribed layer refused")
	DirAccess.remove_absolute(dir + "/manifest.json")
	for file in ["gray.png", "colored.png", "odd.png"]: DirAccess.remove_absolute(dir + "/" + file)
	print("KEEPER COMPONENT PACKS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
