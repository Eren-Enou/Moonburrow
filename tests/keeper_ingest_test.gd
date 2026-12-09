extends SceneTree

# MoonKeeperIngest on synthetic stand-ins for generated art: fitting a
# generation canvas to the frame, extracting an edit from its master template,
# grayscale ramp normalization and alpha cleanup. Output must pass the
# component-pack contract. No real artwork involved.

var failures := 0
var checks := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	var frame := Vector2i(1024, 1280)
	# A 1024×1536 "generation" whose portrait sits in rows 128..1408.
	var template := Image.create_empty(1024, 1536, false, Image.FORMAT_RGBA8)
	template.fill(Color(0.12, 0.1, 0.16, 1))
	template.fill_rect(Rect2i(380, 500, 264, 340), Color(0.85, 0.7, 0.62, 1))
	var edited := template.duplicate() as Image
	# The edit adds painted "hair" (warm brown, light-to-dark) and a little
	# whole-image noise, as regenerated pixels are rarely identical.
	for y in range(300, 900):
		for x in range(330, 700):
			if x > 400 and x < 620 and y > 520: continue
			var value := 0.25 + 0.35 * float(y - 300) / 600.0
			edited.set_pixel(x, y, Color(value * 1.3, value, value * 0.8, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 4000:
		var x := rng.randi_range(0, 1023)
		var y := rng.randi_range(0, 1535)
		var c := edited.get_pixel(x, y)
		edited.set_pixel(x, y, Color(clampf(c.r + 0.02, 0, 1), c.g, c.b, 1))
	var crop := Rect2i(0, 128, 1024, 1280)
	var fitted := MoonKeeperIngest.fit(edited, frame, crop)
	check(fitted.get_size() == frame, "Generation canvas fitted to the 1024x1280 frame")
	var layer := MoonKeeperIngest.extract(fitted, MoonKeeperIngest.fit(template, frame, crop))
	var inside := layer.get_pixel(360, 400 - 128).a
	var face := layer.get_pixel(500, 600 - 128).a
	var noise_alpha := 0
	var bytes := layer.get_data()
	for y in range(1000, 1280):
		for x in range(0, 300):
			if bytes[(y * 1024 + x) * 4 + 3] > 0: noise_alpha += 1
	check(inside > 0.95, "Edited hair is extracted opaque")
	check(face < 0.05, "Unchanged template face is excluded")
	check(noise_alpha == 0, "Small regeneration noise is ignored")
	# Region mask limits extraction to a slot area (white = keep).
	var region := Image.create_empty(1024, 1280, false, Image.FORMAT_RGBA8)
	region.fill(Color.BLACK)
	region.fill_rect(Rect2i(0, 0, 512, 1280), Color.WHITE)
	var left_only := MoonKeeperIngest.extract(fitted, MoonKeeperIngest.fit(template, frame, crop), 0.08, region)
	check(left_only.get_pixel(360, 272).a > 0.95 and left_only.get_pixel(680, 272).a < 0.05, "Region mask keeps only its slot area")
	# Ramp: median visible tone becomes mid-gray; light and dark paint survive.
	var gray := MoonKeeperIngest.ramp(layer)
	var median := MoonKeeperIngest.median_value(gray)
	check(absf(median - 0.5) < 0.02, "Ramp median is mid-gray (the chosen color): %.3f" % median)
	var top := gray.get_pixel(360, 310 - 128)
	var bottom := gray.get_pixel(360, 890 - 128)
	check(top.r < bottom.r and absf(top.r - top.g) < 0.01 and absf(top.g - top.b) < 0.01, "Ramp keeps painted value variation as neutral gray")
	# Clean removes near-invisible fringe.
	var fringe := Image.create_empty(1024, 1280, false, Image.FORMAT_RGBA8)
	fringe.fill_rect(Rect2i(10, 10, 20, 20), Color(1, 1, 1, 4.0 / 255.0))
	fringe.fill_rect(Rect2i(100, 100, 20, 20), Color(1, 1, 1, 1))
	var cleaned := MoonKeeperIngest.clean(fringe)
	check(cleaned.get_pixel(15, 15).a == 0 and cleaned.get_pixel(105, 105).a == 1, "Clean drops alpha fringe, keeps paint")
	# The result satisfies the component-pack contract as a recolorable layer.
	var dir := "user://ingest-probe"
	DirAccess.make_dir_recursive_absolute(dir)
	MoonKeeperIngest.clean(gray).save_png(dir + "/hair.png")
	var pack := MoonKeeperPackCheck.new()
	pack.check_layer("ingest", dir + "/hair.png", true, false, [512, 640])
	check(pack.errors.is_empty(), "Ingested layer passes the pack contract: " + str(pack.errors))
	DirAccess.remove_absolute(dir + "/hair.png")
	print("KEEPER INGEST: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
