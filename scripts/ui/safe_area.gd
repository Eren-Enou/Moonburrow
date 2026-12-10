class_name MoonSafeArea
extends RefCounted

# How far in from each edge the phone asks apps to stay (the camera hole, a
# notch), in the game's own units. Read from the phone, never from its model.

const EDGES := ["left", "top", "right", "bottom"]
# Breathing room between the camera's edge and the first thing drawn.
const GAP := 8.0
# No cutout takes this much of a side. The open keyboard does, on phones that
# report it here, and app.gd already makes room for that itself.
const MOST := 0.12

# Tests and the viewport review describe a phone here: a Rect2i in pixels.
static var trial := Rect2i()

static func none() -> Dictionary:
	return {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}

static func read(logical: Vector2) -> Dictionary:
	var window: Vector2i = (Engine.get_main_loop() as SceneTree).root.size
	if trial.has_area(): return insets(window, trial, logical)
	if not OS.has_feature("mobile"): return none()
	return insets(window, DisplayServer.get_display_safe_area(), logical)

static func insets(window: Vector2i, safe: Rect2i, logical: Vector2) -> Dictionary:
	var result := none()
	if window.x <= 0 or window.y <= 0 or not safe.has_area(): return result
	# What the phone holds back in all, shared between the two sides: when the
	# window is already placed clear of the camera, that is nothing.
	var held := Vector2i(maxi(window.x - safe.size.x, 0), maxi(window.y - safe.size.y, 0))
	var near := Vector2i(clampi(safe.position.x, 0, held.x), clampi(safe.position.y, 0, held.y))
	var far := held - near
	var unit := logical / Vector2(window)
	for entry in [["left", near.x, 0], ["top", near.y, 1], ["right", far.x, 0], ["bottom", far.y, 1]]:
		if entry[1] <= window[entry[2]] * MOST: result[entry[0]] = entry[1] * unit[entry[2]]
	return result

# A page's usual margin where that already clears the camera, or just enough.
static func margin(usual: float, inset: float) -> int:
	return ceili(maxf(usual, inset + GAP)) if inset > 0.0 else int(usual)
