extends "res://docs/art-review/keeper-pilot-v3/b3j-contact-correction/contact_review.gd"

var checks := 0
var failures: Array[String] = []
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label)
func _initialize() -> void:
	registry = ContactCatalog.new()
	call_deferred("test_occlusion")
func test_occlusion() -> void:
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var rows: Array = []
	for imported in [false,true]:
		imported_inputs = imported
		cache.clear(); material_cache.clear()
		var scale := 0.8 if imported else 1.0
		for eye in registry.data.cosmetics.liner.styles[0].eyes:
			var off: Dictionary = registry.data.curated_off_looks[1].appearance.duplicate(true)
			off.parts.eyes=eye;off.erase("cosmetics")
			var plain := portrait(off,scale)
			# Independently sample opaque pixels in ORIGINAL fixed eye paint:
			# upper iris/pupil and natural lid/lashes, not a fitted-mask curve.
			var protected: Array[Vector2i] = []
			var part: Dictionary = registry.entry("parts",eye)
			for layer in part.layers:
				if layer.channel != "": continue
				var original := raster(layer.art,scale)
				for y in original.get_height():
					for x in original.get_width():
						if original.get_pixel(x,y).a == 1.0: protected.append(Vector2i(x,y))
			check(protected.size()>10,"opaque original samples "+eye+str(imported))
			for kind in ["liner","shadow","lashes"]:
				for style in registry.data.cosmetics[kind].styles:
					if style.id.ends_with("__before"): continue
					var a := off.duplicate(true)
					a["cosmetics"]={kind:{"style":style.id,"amount":1.0,"color":[.05,.9,.6,1.0]}}
					var corrected := portrait(a,scale)
					var changed := 0
					for at in protected:
						if corrected.get_pixelv(at)!=plain.get_pixelv(at): changed+=1
					check(changed==0,"preserved opaque ink/iris "+style.id+"/"+eye+str(imported))
					a.cosmetics[kind].style=style.id+"__before"
					var historical := portrait(a,scale)
					var old_changed := 0
					for at in protected:
						if historical.get_pixelv(at)!=plain.get_pixelv(at): old_changed+=1
					rows.append({"imported":imported,"eye":eye,"style":style.id,"original_opaque_samples":protected.size(),"corrected_changed":changed,"historical_changed":old_changed})
					a.cosmetics[kind].style=style.id;a.cosmetics[kind].amount=0.0
					check(portrait(a,scale).get_data()==plain.get_data(),"zero parity "+style.id+eye+str(imported))
	for kind in ["liner","shadow","lashes"]:
		check(registry.data.cosmetics[kind].order>69 and registry.data.cosmetics[kind].order<70,"order below original eye "+kind)
	for imported in [false,true]:
		var detected := 0
		for row in rows:
			if row.imported==imported and row.historical_changed>0: detected+=1
		check(detected>0,"old contact/order negative control detected "+str(imported))
	var report := FileAccess.open(OS.get_cmdline_user_args()[1],FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,"rows":rows,"scope":"Actual source-PNG and imported-Texture2D CPU portraits. Opaque original fixed-eye paint sampled independently; no GPU/device claim."},"  "))
	for failure in failures:printerr(failure)
	print("B3J OCCLUSION: ",checks," checks; ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
