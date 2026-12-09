extends "res://docs/art-review/keeper-pilot-v3/b3f-production/mask_review.gd"

var fixture_mask: Image
var checks := 0
var failures := 0

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ", label)

func pixels(_path: String, _scale: float, _frame: Vector2i) -> Image:
	return fixture_mask

func _initialize() -> void:
	var source := Image.create_empty(8, 1, false, Image.FORMAT_RGBA8)
	fixture_mask = Image.create_empty(8, 1, false, Image.FORMAT_RGBA8)
	for i in 8:
		source.set_pixel(i, 0, Color(i / 7.0, i / 7.0, i / 7.0, i / 7.0))
		fixture_mask.set_pixel(i, 0, Color(i / 7.0, i / 7.0, i / 7.0, 1))
	for color in [Color("20192b"), Color("f5e5cf"), Color("e0288f")]:
		var secondary := Color("26b7b0")
		current_mask = ""
		var primary_reference := tinted(source, color, secondary, 0, true)
		var fallback := tinted(source, color, secondary, 2, true)
		current_mask = "fixture"
		var solid := tinted(source, color, secondary, 0, true)
		check(solid.get_data() == primary_reference.get_data(), "solid ignores mask")
		var result := tinted(source, color, secondary, 2, true)
		var secondary_reference := tinted(source, secondary, Color.WHITE, 0, true)
		for i in 8:
			check(result.get_pixel(i, 0).a8 == source.get_pixel(i, 0).a8, "alpha unchanged")
			var expected := primary_reference.get_pixel(i, 0).lerp(secondary_reference.get_pixel(i, 0), fixture_mask.get_pixel(i, 0).r)
			var actual := result.get_pixel(i, 0)
			check(maxf(absf(expected.r - actual.r), maxf(absf(expected.g - actual.g), absf(expected.b - actual.b))) <= 1.01 / 255, "source-value ramp preserved under dye blend")
		check(result.get_pixel(7, 0) == secondary_reference.get_pixel(7, 0), "white mask reaches secondary")
		current_mask = ""
		check(tinted(source, color, secondary, 2, true).get_data() == fallback.get_data(), "missing mask preserves old UV fallback")
	var fractional_source := Image.create_empty(179, 224, false, Image.FORMAT_RGBA8)
	fractional_source.fill(Color(0.5, 0.5, 0.5, 0.7))
	fixture_mask = Image.create_empty(179, 223, false, Image.FORMAT_RGBA8)
	fixture_mask.fill(Color(0.5, 0.5, 0.5, 1))
	current_mask = "fractional_fixture"
	var fractional := tinted(fractional_source, Color.PURPLE, Color.TEAL, 2, true)
	check(fractional.get_size() == fractional_source.get_size(), "non-integral scale mask exact size")
	check(fractional.get_pixel(178, 223).a8 == fractional_source.get_pixel(178, 223).a8, "last fractional row alpha preserved")
	print("MASK CPU MATH: ", checks, " checks; ", failures, " failures; no GPU claim.")
	quit(1 if failures else 0)
