class_name MoonKeeperPackCheck
extends RefCounted

# Production-method-neutral contract check for Keeper portrait component
# packs (procedural SVG, hand-drawn vector, painted PNG/WebP or hybrids).
# Every layer is a full-frame transparent image aligned to the base canvas
# (512×640 frame; raster layers may be any exact multiple, e.g. 1024×1280).
# Layers with a color channel must be grayscale so recoloring stays exact:
#   tint "multiply" (default): white = the chosen color.
#   tint "ramp": black = deep shade, mid-gray = the chosen color, white = highlight.
# Untinted layers (ink, eye whites, metals, lace, backgrounds) keep their colors.

const FORMATS := ["svg", "png", "webp"]
const GRAY_TOLERANCE := 0.09
const TEXTURE_CAP := 512
# A pack may add a larger copy of a layer, in a "large" folder beside it, for
# portraits drawn big (MoonKeeperPortrait). Same file, higher import limit.
const LARGE_CAP := 1024
# Per-file provenance for produced packs (catalog key "manifest").
const MANIFEST_FIELDS := ["file", "sha256", "parts", "role", "tint", "channel", "bases", "version", "source", "prompt_id", "template", "review"]
const ROLES := ["base", "color", "ink", "detail", "shine", "shade", "background"]
const REVIEW := ["candidate", "approved", "rejected", "fallback"]

# A pack that declares "manifest" must describe every layer file with
# matching bytes, so approvals never carry over to changed art.
func check_manifest(data: Dictionary) -> PackedStringArray:
	var found := PackedStringArray()
	if not data.has("manifest"): return found
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(data.manifest))
	if not parsed is Dictionary or not parsed.get("files") is Array:
		found.append("Manifest missing or unreadable: " + str(data.manifest))
		return found
	var entries := {}
	for entry in parsed.files:
		for field in MANIFEST_FIELDS:
			if not entry.has(field): found.append("Manifest entry lacks %s: %s" % [field, entry.get("file", "?")])
		entries[entry.get("file", "")] = entry
	for section in ["bases", "parts"]:
		for item in data.get(section, []):
			for contribution in item.layers:
				var path: String = contribution.art
				var entry: Dictionary = entries.get(path, {})
				if entry.is_empty():
					found.append("Layer not in manifest: " + path)
					continue
				if FileAccess.file_exists(path) and FileAccess.get_sha256(path) != entry.sha256: found.append("Manifest hash differs (art changed; re-review): " + path)
				if entry.role not in ROLES: found.append("Unknown manifest role: " + path)
				if entry.review not in REVIEW: found.append("Unknown review status: " + path)
				var tint: String = contribution.get("tint", "multiply") if contribution.channel != "" else "none"
				if entry.tint != tint or entry.channel != contribution.channel: found.append("Manifest tint/channel disagrees with catalog: " + path)
				if item.id not in entry.parts and section == "parts": found.append("Manifest does not list part %s for %s" % [item.id, path])
	return found

# Imported textures stay within the phone budget (one 512-px side per layer).
func check_import_caps(data: Dictionary) -> PackedStringArray:
	var found := PackedStringArray()
	var seen := {}
	for section in ["bases", "parts"]:
		for item in data.get(section, []):
			for contribution in item.layers:
				var path: String = contribution.art
				if seen.has(path) or not ResourceLoader.exists(path): continue
				seen[path] = true
				over_cap(path, found)
	for file in cosmetic_files(data):
		if seen.has(file.path) or not ResourceLoader.exists(file.path): continue
		seen[file.path] = true
		over_cap(file.path, found)
	found.append_array(check_large_copies(seen.keys()))
	return found

# All or none (a face of mixed sharpness looks wrong), and byte for byte the
# approved layer, so an approval never covers a picture nobody saw.
static func check_large_copies(paths: Array) -> PackedStringArray:
	var found := PackedStringArray()
	var copies := {}
	for path in paths:
		var copy := MoonKeeperPortrait.large_copy(path)
		if not copy.is_empty(): copies[path] = copy
	if copies.is_empty(): return found
	for path in paths:
		if not copies.has(path):
			found.append("No larger copy of this layer, though others have one (tools/make_large_keeper_layers.py): " + path)
			continue
		if FileAccess.get_sha256(copies[path]) != FileAccess.get_sha256(path): found.append("Larger copy is not the same picture: " + copies[path])
		var texture := load(copies[path]) as Texture2D
		if texture == null or maxi(texture.get_width(), texture.get_height()) > LARGE_CAP: found.append("Larger copy exceeds %d px (run tools/make_large_keeper_layers.py): %s" % [LARGE_CAP, copies[path]])
	return found

static func over_cap(path: String, found: PackedStringArray) -> void:
	var texture := load(path) as Texture2D
	if texture == null or maxi(texture.get_width(), texture.get_height()) > TEXTURE_CAP:
		found.append("Imported texture exceeds %d px (run tools/set_import_cap.py): %s" % [TEXTURE_CAP, path])

# Every makeup file a pack names: {owner, path, tinted}. Stand-in paths
# (synthetic://, playtest only) are not files.
static func cosmetic_files(data: Dictionary) -> Array:
	var files: Array = []
	var defined: Variant = data.get("cosmetics", {})
	if not defined is Dictionary: return files
	for kind in defined:
		if not defined[kind] is Dictionary: continue
		var tinted: bool = defined[kind].get("tint", "ramp") == "ramp"
		for style in defined[kind].get("styles", []):
			var paths: Array = []
			if style.get("art") is String: paths.append(style.art)
			for field in ["art_by_eyes", "masks"]:
				if style.get(field) is Dictionary: paths.append_array(style[field].values())
			for path in paths:
				if not str(path).begins_with("synthetic://"): files.append({"owner": "%s/%s" % [kind, str(style.get("id", ""))], "path": str(path), "tinted": tinted})
	return files

var errors := PackedStringArray()
var layers_checked := 0

func load_layer(path: String) -> Image:
	if path.get_extension().to_lower() == "svg":
		var image := Image.new()
		if image.load_svg_from_string(FileAccess.get_file_as_string(path), 0.5) != OK: return null
		return image
	var raster := Image.load_from_file(path)
	return raster if raster != null and not raster.is_empty() else null

func check(data: Dictionary) -> PackedStringArray:
	errors.clear()
	layers_checked = 0
	var seen := {}
	for section in ["bases", "parts"]:
		for item in data.get(section, []):
			var canvas: Array = [512, 640]
			if section == "bases": canvas = item.canvas
			var background: bool = section == "parts" and item.slot == "background"
			for contribution in item.layers:
				var masks: Variant = contribution.get("dye_masks", {})
				if masks is Dictionary:
					for pattern in masks:
						var mask_path := str(masks[pattern])
						if seen.has(mask_path): continue
						seen[mask_path] = true
						check_mask(item.id, mask_path, canvas)
				var path: String = contribution.art
				if seen.has(path): continue
				seen[path] = true
				check_layer(item.id, path, contribution.channel != "", background, canvas)
	for file in cosmetic_files(data):
		if seen.has(file.path): continue
		seen[file.path] = true
		check_layer(file.owner, file.path, file.tinted, false, [512, 640])
	return errors

# A dye mask is numbers, not a picture: every pixel exactly gray (red = the
# weight), fully opaque (alpha never controls hair coverage), registered to
# the same frame as the layers, and imported so nothing alters the values.
func check_mask(owner: String, path: String, canvas: Array) -> void:
	var label := owner + " mask " + path.get_file()
	if path.get_extension().to_lower() not in ["png", "webp"]:
		errors.append("Dye mask must be PNG or lossless WebP: " + label)
		return
	if not FileAccess.file_exists(path):
		errors.append("Missing dye mask: " + label)
		return
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		errors.append("Dye mask does not decode: " + label)
		return
	image.convert(Image.FORMAT_RGBA8)
	var width := image.get_width()
	var height := image.get_height()
	if width * int(canvas[1]) != height * int(canvas[0]) or width < int(canvas[0]):
		errors.append("Dye mask is not registered to the %dx%d frame (%dx%d): %s" % [canvas[0], canvas[1], width, height, label])
	var bytes := image.get_data()
	var colored := 0
	var see_through := 0
	var i := 0
	while i < bytes.size():
		if bytes[i] != bytes[i + 1] or bytes[i] != bytes[i + 2]: colored += 1
		if bytes[i + 3] != 255: see_through += 1
		i += 4
	if colored > 0: errors.append("Dye mask is not exactly grayscale (%d pixels): %s" % [colored, label])
	if see_through > 0: errors.append("Dye mask is not fully opaque (%d pixels): %s" % [see_through, label])
	errors.append_array(mask_import_errors(path))

# Import settings that keep mask weights exact on the phone: lossless, no
# mipmaps, the 512 px cap, and never switched to VRAM compression.
static func mask_import_errors(path: String) -> PackedStringArray:
	var found := PackedStringArray()
	if not path.begins_with("res://"): return found
	var settings := FileAccess.get_file_as_string(path + ".import")
	if settings.is_empty():
		found.append("Dye mask has not been imported: " + path)
		return found
	return import_settings_errors(settings, path)

static func import_settings_errors(settings: String, path: String) -> PackedStringArray:
	var found := PackedStringArray()
	for line in ["compress/mode=0", "mipmaps/generate=false", "detect_3d/compress_to=0"]:
		if not settings.contains("\n" + line): found.append("Dye mask import needs %s: %s" % [line, path])
	var cap := settings.find("\nprocess/size_limit=")
	var limit := int(settings.substr(cap + 20).get_slice("\n", 0)) if cap >= 0 else 0
	if limit < 1 or limit > TEXTURE_CAP: found.append("Dye mask import needs process/size_limit 1–%d: %s" % [TEXTURE_CAP, path])
	return found

func check_layer(owner: String, path: String, tinted: bool, background: bool, canvas: Array) -> void:
	layers_checked += 1
	var label := owner + " " + path.get_file()
	if path.get_extension().to_lower() not in FORMATS:
		errors.append("Unsupported layer format: " + label)
		return
	if not FileAccess.file_exists(path):
		errors.append("Missing layer: " + label)
		return
	var image := load_layer(path)
	if image == null:
		errors.append("Layer does not decode: " + label)
		return
	image.convert(Image.FORMAT_RGBA8)
	var width := image.get_width()
	var height := image.get_height()
	if width * int(canvas[1]) != height * int(canvas[0]):
		errors.append("Layer is not aligned to the %dx%d frame (%dx%d): %s" % [canvas[0], canvas[1], width, height, label])
	if path.get_extension().to_lower() != "svg" and width < int(canvas[0]):
		errors.append("Raster layer is smaller than the frame: " + label)
	var bytes := image.get_data()
	var visible := 0
	var transparent := 0
	var colored := 0
	var step := maxi(1, (width * height) / 20000)
	var i := 0
	while i < width * height:
		var a := bytes[i * 4 + 3]
		if a == 0: transparent += 1
		else: visible += 1
		if tinted and a > 128:
			var r := bytes[i * 4]
			var g := bytes[i * 4 + 1]
			var b := bytes[i * 4 + 2]
			if (maxi(r, maxi(g, b)) - mini(r, mini(g, b))) / 255.0 > GRAY_TOLERANCE: colored += 1
		i += step
	if visible == 0: errors.append("Layer is empty: " + label)
	if not background and transparent == 0: errors.append("Non-background layer has no transparency: " + label)
	if tinted and colored > 0: errors.append("Recolorable layer is not grayscale (%d sampled colored pixels): %s" % [colored, label])

# Save compatibility: a pack meant to replace the live catalog must keep every
# shipped base and part ID (saved Keepers reference IDs, and a save with an
# unknown ID is refused). Same slot, same entitlement and starter flag, still
# compatible with every base it supported, same frame. New IDs are additive.
static func channels_of(part: Dictionary) -> Array:
	var found: Array = []
	for layer in part.get("layers", []):
		var channel := str(layer.get("channel", ""))
		if not channel.is_empty() and channel not in found: found.append(channel)
	return found

static func patterned(part: Dictionary) -> bool:
	return part.get("layers", []).any(func(layer: Dictionary) -> bool: return layer.get("hair_pattern", false))

# Layer fields this app version draws. Anything else in a candidate pack (for
# example the proposed per-hairstyle "dye_masks") is ignored when drawn, so a
# swap must say so rather than assume it works.
const LAYER_FIELDS := ["art", "order", "channel", "hair_pattern", "tint", "order_by_base", "dye_masks", "fit"]

static func unsupported_fields(pack: Dictionary) -> PackedStringArray:
	var counts := {}
	for section in ["bases", "parts"]:
		for item in pack.get(section, []):
			for layer in item.get("layers", []):
				for key in layer:
					if key not in LAYER_FIELDS: counts[key] = int(counts.get(key, 0)) + 1
	var found := PackedStringArray()
	for key in counts: found.append("Ignored by this app version: %s (%d layers)" % [key, counts[key]])
	return found

# Shipped pieces the developer approved retiring (DECISIONS.md, December 9,
# 2026), and what each draws instead. Adding one needs the same approval.
const APPROVED_RETIREMENTS := {"front_swept": "", "front_short": "", "fringe_wisps": "", "fringe_curl": "",
	"star_marks": "", "crescent_piercing": "", "nose_angular": "nose_soft"}

func check_replacement(live: Dictionary, pack: Dictionary) -> PackedStringArray:
	var found := PackedStringArray()
	var bases := {}
	for base in pack.get("bases", []): bases[base.id] = base
	for base in live.bases:
		if not bases.has(base.id): found.append("Replacement lacks shipped base: " + base.id)
		elif bases[base.id].frame_version != base.frame_version or bases[base.id].canvas != base.canvas: found.append("Replacement changes base frame: " + base.id)
	var parts := {}
	for part in pack.get("parts", []): parts[part.id] = part
	for part in live.parts:
		var next: Dictionary = parts.get(part.id, {})
		if next.is_empty():
			found.append("Replacement lacks shipped part: " + part.id)
			continue
		if next.slot != part.slot: found.append("Replacement moves part to another slot: " + part.id)
		if next.entitlement != part.entitlement or next.starter != part.starter: found.append("Replacement changes ownership of: " + part.id)
		for base_id in part.compatible_bases:
			if base_id not in next.compatible_bases: found.append("Replacement drops base compatibility: %s/%s" % [part.id, base_id])
		if next.has("retired_to"):
			if not APPROVED_RETIREMENTS.has(part.id) or APPROVED_RETIREMENTS[part.id] != next.retired_to: found.append("Retirement not approved: %s -> \"%s\"" % [part.id, next.retired_to])
			continue
		# Colours are chosen per channel and kept in saves and outfits. A
		# repaint may add layers but must keep every channel a piece could be
		# recoloured on, and a hair-pattern layer if it had one; otherwise a
		# player's chosen colour on that piece silently disappears.
		var had := channels_of(part)
		var has := channels_of(next)
		for channel in had:
			if channel not in has: found.append("Replacement drops a colour channel from %s: %s" % [part.id, channel])
		if patterned(part) and not patterned(next): found.append("Replacement drops the hair-pattern layer from: " + part.id)
		# A new exclusion between shipped parts could make a saved Keeper,
		# a saved outfit or a wardrobe look an invalid combination.
		for excluded in next.get("excludes", []):
			if excluded not in part.excludes and live.parts.any(func(other: Dictionary) -> bool: return other.id == excluded): found.append("Replacement adds an exclusion between shipped parts: %s/%s" % [part.id, excluded])
	for key in ["slots", "hair_patterns"]:
		for value in live[key]:
			if value not in pack.get(key, {} if key == "slots" else []): found.append("Replacement lacks %s entry: %s" % [key, value])
	# Wardrobe looks and saved outfits may name Keeper palettes by ID.
	for palette in live.get("palettes", {}):
		if not pack.get("palettes", {}).has(palette): found.append("Replacement lacks palette: " + palette)
	for channel in live.default_appearance.colors:
		if not pack.get("default_appearance", {}).get("colors", {}).has(channel): found.append("Replacement lacks color channel: " + channel)
	return found
