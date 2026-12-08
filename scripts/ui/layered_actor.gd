class_name MoonLayeredActor
extends Control

var registry := MoonAtelierCatalog.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func set_appearance(appearance: Dictionary) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	if not registry.valid_appearance(appearance, [], true): return
	var base := registry.entry("bases", appearance.base)
	var fur := layer(base.fur)
	var tint := ShaderMaterial.new()
	tint.shader = preload("res://scripts/ui/atelier_fur.gdshader")
	for channel in ["primary", "secondary"]:
		var rgba: Array = appearance[channel]
		tint.set_shader_parameter(channel + "_color", Color(rgba[0], rgba[1], rgba[2], rgba[3]))
	tint.set_shader_parameter("split_coat", appearance.pattern == "split")
	fur.material = tint
	layer(base.ink)
	layer(registry.entry("eyes", appearance.eyes).art)
	for slot in ["head", "eyes", "neck"]:
		if appearance.parts.has(slot): layer(registry.entry("parts", appearance.parts[slot]).art_by_base[appearance.base])

func layer(path: String) -> TextureRect:
	var image := MoonUI.image(path, Vector2.ZERO)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(image)
	return image
