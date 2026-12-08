extends SceneTree

# Review actual imported transparency over contrasting native Control backings.
# Hidden RGB in alpha-zero source pixels is not visible background artwork.
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ",message)

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Decoration edge review requires a renderer for backing-pixel checks")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1280,1000)
	var canvas := Control.new()
	canvas.theme = MoonUI.theme()
	root.add_child(canvas)
	var backdrop := ColorRect.new()
	backdrop.color = MoonUI.INK
	backdrop.size = Vector2(1280,1000)
	canvas.add_child(backdrop)
	var title := MoonUI.label("Decoration alpha review · current imported candidates",28,MoonUI.GOLD)
	title.position = Vector2(20,10)
	title.size.x = 1240
	canvas.add_child(title)
	var colors := [MoonUI.INK, MoonUI.IVORY, Color("819b83"), Color("927bbf")]
	var names := ["Midnight", "Ivory", "Moss", "Amethyst"]
	for column in 4:
		var label := MoonUI.label(names[column],20)
		label.position = Vector2(20+column*315,56)
		label.size.x = 300
		canvas.add_child(label)
	var row := 0
	var pixel_checks: Array[Dictionary] = []
	for id in ["black_lace_curtain","velvet_cushion","cloud_pillow","patchwork_rug"]:
		var path: String = "res://assets/decorations/"+id+"-painted-v1.png"
		var texture := load(path) as Texture2D
		var source := Image.new()
		check(source.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK,"source decodes: "+id)
		check(texture != null,"imported texture loads: "+id)
		var clear := 0
		var soft := 0
		var solid := 0
		var hidden_color := 0
		for y in source.get_height():
			for x in source.get_width():
				var pixel := source.get_pixel(x,y)
				if pixel.a == 0.0:
					clear += 1
					if maxf(pixel.r,maxf(pixel.g,pixel.b)) > 0.05: hidden_color += 1
				elif pixel.a < 0.95: soft += 1
				else: solid += 1
		check(clear > 0 and solid > 0,"source contains clear background and physical artwork: "+id)
		print("DECOR ALPHA ",id,": ",source.get_size()," clear/soft/solid ",clear,"/",soft,"/",solid,"; hidden colored RGB pixels ",hidden_color)
		# Cloud's physical top lobe reaches y=.18, unlike the other silhouettes.
		# Probe its visible exterior glow above that lobe, not the actual fabric.
		var points := [Vector2(.5,.10 if id == "cloud_pillow" else .18),Vector2(.05,.5),Vector2(.95,.5),Vector2(.5,.93)]
		for point in points:
			var source_point := Vector2i(Vector2(source.get_size())*point)
			check(source.get_pixelv(source_point).a == 0.0,"visible glow probe is actually alpha zero: "+id)
		for column in 4:
			var panel := ColorRect.new()
			panel.color = colors[column]
			panel.position = Vector2(20+column*315,90+row*220)
			panel.size = Vector2(300,185)
			canvas.add_child(panel)
			var art := TextureRect.new()
			art.texture = texture
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.position = panel.position+Vector2(8,8)
			art.size = panel.size-Vector2(16,16)
			canvas.add_child(art)
			var drawn_size := texture.get_size()*minf(art.size.x/texture.get_width(),art.size.y/texture.get_height())
			var origin := art.position+(art.size-drawn_size)*0.5
			for point in points:
				pixel_checks.append({"point":Vector2i(origin+drawn_size*point),"expected":panel.color,"id":id})
			var label := MoonUI.label(id.replace("_"," "),16)
			label.position = Vector2(20+column*315,280+row*220)
			label.size.x = 300
			canvas.add_child(label)
		row += 1
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var screenshot := root.get_texture().get_image()
	check(screenshot.get_size() == Vector2i(1280,1000),"native composite pixel dimensions")
	for probe in pixel_checks:
		var actual := screenshot.get_pixelv(probe.point)
		var expected: Color = probe.expected
		check(absf(actual.r-expected.r)<0.01 and absf(actual.g-expected.g)<0.01 and absf(actual.b-expected.b)<0.01,"imported sprite leaves the true backing visible at alpha-zero glow probe: "+probe.id)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	FileAccess.open("res://test-results/.gdignore",FileAccess.WRITE).close()
	screenshot.save_png("res://test-results/Decoration-alpha-backings.png")
	print("DECOR EDGE REVIEW: ",checks," checks; ",failures," failures; 16 native imported-texture composites; human edge review still required")
	canvas.queue_free()
	await process_frame
	quit(1 if failures else 0)
