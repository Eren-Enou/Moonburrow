extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		printerr("FAIL: ",message)
		failures += 1

func raster(path: String) -> Image:
	return (load(path) as Texture2D).get_image()

func adaptive(foreground: Image, background: Image, mask: String, size: int, tint: Color = Color.WHITE) -> Image:
	var front: Image = foreground.duplicate()
	for y in front.get_height():
		for x in front.get_width():
			var color := front.get_pixel(x,y)
			front.set_pixel(x,y,Color(color.r*tint.r,color.g*tint.g,color.b*tint.b,color.a))
	var image: Image = background.duplicate()
	image.blend_rect(front,Rect2i(0,0,432,432),Vector2i.ZERO)
	# Android's visible 72dp viewport within the full 108dp layers.
	var cropped := image.get_region(Rect2i(72,72,288,288))
	for y in 288:
		for x in 288:
			var point := (Vector2(x,y)+Vector2.ONE*0.5-Vector2(144,144))/144.0
			var inside := true
			match mask:
				"circle": inside = point.length_squared() <= 1.0
				"squircle": inside = pow(absf(point.x),4)+pow(absf(point.y),4) <= 1.0
				"rounded":
					var corner := Vector2(maxf(absf(point.x)-0.62,0),maxf(absf(point.y)-0.62,0))
					inside = corner.length() <= 0.38
			if not inside: cropped.set_pixel(x,y,Color.TRANSPARENT)
	cropped.resize(size,size,Image.INTERPOLATE_LANCZOS)
	return cropped

func add_preview(parent: Control, picture: Image, location: Vector2) -> void:
	var icon := TextureRect.new()
	icon.texture = ImageTexture.create_from_image(picture)
	icon.position = location
	icon.size = picture.get_size()
	parent.add_child(icon)

func run() -> void:
	var main := raster("res://assets/ui/icon-main-v2.svg")
	var foreground := raster("res://assets/ui/icon-foreground-v2.svg")
	var background := raster("res://assets/ui/icon-background-v2.svg")
	var monochrome := raster("res://assets/ui/icon-monochrome-v2.svg")
	check(main.get_size() == Vector2i(512,512),"legacy icon raster is 512px")
	for layer in [foreground,background,monochrome]:
		check(layer.get_size() == Vector2i(432,432),"adaptive layer raster is 432px")
	for layer in [foreground,monochrome]:
		var outside := 0
		var visible := 0
		var min_point := Vector2i(432,432)
		var max_point := Vector2i.ZERO
		for y in 432:
			for x in 432:
				if layer.get_pixel(x,y).a <= 0.05: continue
				visible += 1
				min_point = min_point.min(Vector2i(x,y))
				max_point = max_point.max(Vector2i(x,y))
				if (Vector2(x,y)+Vector2.ONE*0.5-Vector2(216,216)).length() > 132: outside += 1
		check(visible > 3000 and outside == 0,"all essential foreground ink stays inside conservative 66dp safe circle")
		var dimensions := max_point-min_point+Vector2i.ONE
		check(dimensions.x >= 192 and dimensions.y >= 192,"mark meets 48dp minimum dimensions")
		print("ICON SAFE MARK: ",dimensions," pixels; ",outside," pixels outside 66dp safe circle")
	var opaque_background := true
	var mono_is_white := true
	for y in 432:
		for x in 432:
			if background.get_pixel(x,y).a < 0.99: opaque_background = false
			var color := monochrome.get_pixel(x,y)
			if color.a > 0.05 and (color.r < 0.99 or color.g < 0.99 or color.b < 0.99): mono_is_white = false
	check(opaque_background,"adaptive background is full bleed and opaque")
	check(mono_is_white,"monochrome is alpha-only white artwork for system tinting")
	for eye in [Vector2(120,176),Vector2(148,176)]:
		var pixel := Vector2i(eye*1.28+Vector2(36.8,63.68))
		check(monochrome.get_pixelv(pixel).a < 0.01,"monochrome eye cutout survives SVG import")
	check(ProjectSettings.get_setting("application/config/icon") == "res://assets/ui/icon-main-v2.svg","application icon uses v2 candidate")
	var config := ConfigFile.new()
	check(config.load("res://export_presets.cfg") == OK,"export presets load")
	for section in ["preset.0.options","preset.2.options"]:
		for entry in [["main_192x192","main"],["adaptive_foreground_432x432","foreground"],["adaptive_background_432x432","background"],["adaptive_monochrome_432x432","monochrome"]]:
			check(config.get_value(section,"launcher_icons/"+entry[0],"") == "res://assets/ui/icon-"+entry[1]+"-v2.svg","both Android presets bind the correct "+entry[1]+" icon")
	for directory in OS.get_cmdline_user_args():
		for entry in [["foreground",foreground],["background",background],["monochrome",monochrome]]:
			var exported := Image.load_from_file(directory.path_join("icon_"+entry[0]+".png"))
			var source: Image = entry[1]
			check(exported != null and exported.get_size() == source.get_size(),"packaged "+entry[0]+" dimensions")
			if exported == null or exported.get_size() != source.get_size(): continue
			var differences := 0
			for y in 432:
				for x in 432:
					var a := source.get_pixel(x,y)
					var b := exported.get_pixel(x,y)
					if absf(a.a-b.a)>0.005 or (maxf(a.a,b.a)>0.01 and (absf(a.r-b.r)>0.005 or absf(a.g-b.g)>0.005 or absf(a.b-b.b)>0.005)): differences += 1
			check(differences == 0,"actual packaged "+entry[0]+" pixels match SVG raster")
	if DisplayServer.get_name() != "headless":
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		root.size = Vector2i(1000,640)
		var canvas := Control.new()
		canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas.theme = MoonUI.theme()
		root.add_child(canvas)
		var backdrop := ColorRect.new()
		backdrop.color = MoonUI.INK
		backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas.add_child(backdrop)
		var title := MoonUI.label("Moonburrow · launcher candidates",28,MoonUI.GOLD)
		title.position = Vector2(24,16); title.size.x = 950
		canvas.add_child(title)
		var columns := ["Legacy","Circle","Squircle","Rounded","Mono dark","Mono light"]
		for column in columns.size():
			var heading := MoonUI.label(columns[column],17)
			heading.position = Vector2(90+column*150,76); heading.size.x = 140
			canvas.add_child(heading)
		var row := 0
		for size in [48,64,96]:
			var label := MoonUI.label("%dpx" % size,16)
			label.position = Vector2(16,142+row*145); label.size.x = 70
			canvas.add_child(label)
			var legacy: Image = main.duplicate(); legacy.resize(size,size,Image.INTERPOLATE_LANCZOS)
			var dark := Image.create(432,432,false,Image.FORMAT_RGBA8); dark.fill(MoonUI.INK)
			var light := Image.create(432,432,false,Image.FORMAT_RGBA8); light.fill(MoonUI.IVORY)
			var previews := [legacy,adaptive(foreground,background,"circle",size),adaptive(foreground,background,"squircle",size),adaptive(foreground,background,"rounded",size),adaptive(monochrome,dark,"circle",size,MoonUI.GOLD),adaptive(monochrome,light,"circle",size,MoonUI.PLUM)]
			for column in previews.size():
				add_preview(canvas,previews[column],Vector2(100+column*150,125+row*145))
			row += 1
		var note := MoonUI.label("Desktop mask approximations · final launcher/device approval pending",16,Color("bfb0cc"))
		note.position = Vector2(24,596); note.size.x = 950
		canvas.add_child(note)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var screenshot := root.get_texture().get_image()
		check(screenshot.get_size() == Vector2i(1000,640),"preview captures exact pixel sizes without viewport stretching")
		DirAccess.make_dir_recursive_absolute("res://test-results")
		FileAccess.open("res://test-results/.gdignore",FileAccess.WRITE).close()
		screenshot.save_png("res://test-results/Launcher-icons-v2.png")
		canvas.queue_free()
		await process_frame
	print("LAUNCHER ICON REVIEW: %d checks; %d failures; rendered preview: %s" % [checks,failures,DisplayServer.get_name() != "headless"])
	quit(1 if failures else 0)
