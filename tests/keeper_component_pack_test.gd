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
	for file in ["gray.png", "colored.png", "odd.png"]: DirAccess.remove_absolute(dir + "/" + file)
	print("KEEPER COMPONENT PACKS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
