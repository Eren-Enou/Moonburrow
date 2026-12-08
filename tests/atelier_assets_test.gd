extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var registry := MoonAtelierCatalog.new()
	var errors := registry.validate(MoonCatalog.new())
	check(errors.is_empty(), "All definitions, frames, anchors and recipes resolve: " + str(errors))
	var a := registry.default_appearance()
	check(registry.valid_appearance(a, []), "Free creator appearance validates")
	a.parts.neck = "moon_pendant"
	check(not registry.valid_appearance(a, []) and registry.valid_appearance(a, [], true), "Locked preview is distinct from ownership")
	check(registry.valid_appearance(a, ["moon_pendant"]), "Earned part can be equipped")
	for base in registry.data.bases:
		a.base = base.id
		for part in registry.data.parts:
			a.parts = {part.slot: part.id}
			check(registry.valid_appearance(a, ["moon_pendant"]), "Part supports " + base.id + "/" + part.id)
			var actor := MoonLayeredActor.new()
			root.add_child(actor)
			actor.set_appearance(a)
			check(actor.get_child_count() == 4, "Body, ink, eyes, accessory are independent")
			actor.queue_free()
	var first := MoonLayeredActor.new()
	var second := MoonLayeredActor.new()
	root.add_child(first)
	root.add_child(second)
	first.set_appearance(registry.default_appearance())
	second.set_appearance(registry.default_appearance())
	check(first.get_child(0).material != second.get_child(0).material, "Preview materials are independent")
	check(first.get_child(0).texture == second.get_child(0).texture, "Immutable source texture is shared")
	for bad in [null, [], [1, 1, 1, 0], [NAN, 1, 1, 1], [1.1, 0, 0, 1], [true, 0, 0, 1]]:
		a = registry.default_appearance()
		a.primary = bad
		check(not registry.valid_appearance(a, []), "Malformed RGBA rejected")
	first.queue_free()
	second.queue_free()
	await process_frame
	if "--render" in OS.get_cmdline_user_args():
		root.size = Vector2i(720, 560)
		var background := ColorRect.new()
		background.color = MoonUI.INK
		background.size = Vector2(720, 560)
		root.add_child(background)
		for i in 2:
			var actor := MoonLayeredActor.new()
			actor.position = Vector2(20 + i * 350, 35)
			actor.size = Vector2(330, 440)
			a = registry.default_appearance()
			a.base = "upright" if i == 0 else "lop"
			a.pattern = "solid" if i == 0 else "split"
			a.primary = registry.data.palettes[0 if i == 0 else 3].rgba
			a.parts = {"head": "lace_bonnet" if i == 0 else "star_clip", "eyes": "spectacles", "neck": "moon_bow" if i == 0 else "moon_pendant"}
			root.add_child(actor)
			actor.set_appearance(a)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/atelier-pilot.png")
	print("ATELIER ASSETS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
