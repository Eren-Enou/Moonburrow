extends "res://docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/contract_review.gd"

var checks := 0
var failures: Array[String] = []
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label)
func _initialize() -> void:
	registry = CosmeticsCatalog.new()
	call_deferred("test_contract")
func test_contract() -> void:
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	for section in ["style_looks","curated_looks","random_looks","palette_looks","curated_off_looks","proportion_looks","pigment_looks"]:
		for look in registry.data[section]: check(registry.valid_appearance(look.appearance,[],true),look.name)
	for kind in registry.data.cosmetics:
		for style in registry.data.cosmetics[kind].styles:
			for path in style.get("art_by_eyes",style.get("masks",{})).values():
				var texture := load(path) as Texture2D
				check(texture != null and texture.get_size()==Vector2(409,512),"imported cap "+path)
	var off: Dictionary = registry.data.curated_looks[0].appearance.duplicate(true)
	off.erase("cosmetics")
	var baseline := portrait(off,0.5)
	for kind in registry.data.cosmetics:
		var a := off.duplicate(true)
		a["cosmetics"]={kind:{"style":registry.data.cosmetics[kind].styles[0].id,"color":[0.8,0.1,0.4,1.0],"amount":0.0}}
		check(portrait(a,0.5).get_data()==baseline.get_data(),kind+" zero parity")
		for bad in [-.01,1.01,"1",null,NAN,INF]:
			a.cosmetics[kind].amount=bad
			check(not registry.valid_appearance(a,[],true),kind+" bad amount "+str(bad))
	var lip := off.duplicate(true)
	lip["cosmetics"]={"lipstick":{"style":"lip_pigment_b3h","color":[.08,.4,.36,1.0],"amount":.73}}
	var painted := portrait(lip,0.5)
	var path: String = registry.data.cosmetics.lipstick.styles[0].masks[off.parts.mouth]
	var support := raster(path,0.5)
	var changed := 0
	var escaped := 0
	for y in painted.get_height():
		for x in painted.get_width():
			if painted.get_pixel(x,y) != baseline.get_pixel(x,y):
				changed+=1
				if support.get_pixel(x,y).a == 0: escaped+=1
	check(changed>0,"independent lipstick changes actual mouth pigment")
	check(escaped==0,"lipstick changes stay inside selected mouth coverage")
	check(registry.layers(off).filter(func(l): return l.art==path).size()==1,"base mouth remains one untouched material")
	check(registry.layers(lip).filter(func(l): return l.art==path).size()==2,"same source used as two independently colored materials")
	check(portrait(off,0.5).get_data()==baseline.get_data(),"removing lipstick restores exact original pixels after recolored cache use")
	for bad_color in [[1,0,0], [1,0,0,.5], [NAN,0,0,1], [1.1,0,0,1], ["red",0,0,1]]:
		var a := lip.duplicate(true);a.cosmetics.lipstick.color=bad_color
		check(not registry.valid_appearance(a,[],true),"reject invalid cosmetic color "+str(bad_color))
	var unknown := lip.duplicate(true);unknown.cosmetics.lipstick.style="unknown_style"
	check(not registry.valid_appearance(unknown,[],true),"reject unknown style")
	unknown=lip.duplicate(true);unknown.cosmetics["unknown_kind"]=unknown.cosmetics.lipstick
	check(not registry.valid_appearance(unknown,[],true),"reject unknown kind")
	for mouth in registry.data.cosmetics.lipstick.styles[0].masks:
		var a := off.duplicate(true);a.parts.mouth=mouth
		var plain := portrait(a,0.5)
		a["cosmetics"]={"lipstick":{"style":"lip_pigment_b3h","color":[.1,.07,.14,1.0],"amount":0.0}}
		check(portrait(a,0.5).get_data()==plain.get_data(),"all-mouth zero parity "+mouth)
	# Same selected style resolves a different authored mask for every eye.
	for kind in ["liner","shadow","lashes"]:
		for style in registry.data.cosmetics[kind].styles:
			var resolved: Array = []
			for eye in style.eyes:
				var a := off.duplicate(true);a.parts.eyes=eye
				a["cosmetics"]={kind:{"style":style.id,"amount":.65,"color":[.1,.07,.13,1.0]}}
				var layer: Dictionary=registry.layers(a).filter(func(l):return l.get("cosmetic_kind","")==kind)[0]
				check(layer.art==style.art_by_eyes[eye],"eye-specific resolve "+style.id+"/"+eye)
				resolved.append(layer.art)
			check(resolved.size()==9,"all nine eyes "+style.id)
	for failure in failures:printerr(failure)
	print("B3H CONTRACT: ",checks," checks; ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
