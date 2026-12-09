extends SceneTree

const Fit = preload("res://docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/fit_review.gd")
var checks := 0
var failures := 0

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("B3H ADAPTER FAIL: ", label)

func _initialize() -> void:
	var catalog := Fit.EyeFitCatalog.new()
	catalog.data = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var looks: Array = catalog.data.alignment_looks
	for look in looks:
		expect(catalog.valid_appearance(look.appearance, [], true), "valid " + look.name)
		for layer in catalog.layers(look.appearance):
			if layer.has("eye_variants"):
				expect(layer.art == layer.eye_variants[look.appearance.parts.eyes], "automatic geometry resolution " + look.name)
	var source: Dictionary = looks[3].appearance.duplicate(true)
	for bad in [-0.01, 1.01, NAN, INF, "0.5", null]:
		var changed := source.duplicate(true)
		changed.cosmetic_intensity.makeup_liner = bad
		expect(not catalog.valid_appearance(changed, [], true), "reject invalid opacity " + str(bad))
	var malformed := source.duplicate(true)
	malformed.cosmetic_intensity["unknown"] = 0.5
	expect(not catalog.valid_appearance(malformed, [], true), "reject unknown control")
	malformed = source.duplicate(true)
	malformed.cosmetic_intensity = []
	expect(not catalog.valid_appearance(malformed, [], true), "reject non-dictionary strengths")
	var loaded := {}
	for part in catalog.data.parts:
		for layer in part.layers:
			if not layer.has("eye_variants"): continue
			for eye in layer.eye_variants:
				var path: String = layer.eye_variants[eye]
				if loaded.has(path): continue
				loaded[path] = true
				var tex := load(path) as Texture2D
				expect(tex != null and tex.get_size() == Vector2(409, 512), "actual imported variant " + eye + " / " + part.id)
	print("B3H ADAPTER: ", checks, " checks; ", failures, " failures; ", loaded.size(), " imported geometry textures")
	quit(1 if failures else 0)
