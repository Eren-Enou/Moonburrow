extends SceneTree

const Fit = preload("res://docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/fit_review.gd")
var checks := 0
var failures := 0
func expect(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("B3H SKIN FAIL: ", label)
func _initialize() -> void:
	var cat := Fit.EyeFitCatalog.new()
	cat.data = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	for section in cat.data:
		if not section.ends_with("_looks"): continue
		for look in cat.data[section]: expect(cat.valid_appearance(look.appearance, [], true), "valid " + look.name)
	for look in cat.data.skin_looks:
		if not look.appearance.get("review_skin_aware", false): continue
		var tones := 0
		for layer in cat.layers(look.appearance):
			if layer.has("adaptive_art"):
				tones += 1
				expect(layer.art == layer.adaptive_art and layer.channel == "skin" and layer.tint == "ramp", "skin-derived head pigment " + look.name)
				var texture := load(layer.art) as Texture2D
				expect(texture != null and texture.get_size() == Vector2(409, 512), "imported head tone " + look.name)
		expect(tones == 2, "both fixed warmth contributions adapted " + look.name)
	var sample: Dictionary = cat.data.skin_looks[1].appearance.duplicate(true)
	for bad in ["yes", 1, null]:
		sample.review_skin_aware = bad
		expect(not cat.valid_appearance(sample, [], true), "reject malformed review mode")
	print("B3H ADAPTER: skin/polish ", checks, " checks; ", failures, " failures")
	quit(1 if failures else 0)
