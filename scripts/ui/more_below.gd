class_name MoonMoreBelow
extends Control

# A page that goes on past the bottom of the screen says so: its last lines
# fade, with a small arrow. Without it a page whose text happened to end at
# the edge looked finished, with its only way on out of sight. Gone once the
# end is reached. It takes no touches.

const TALL := 46.0
const ENOUGH := 12.0

var page: ScrollContainer
var dark: Color

func _init(scroller: ScrollContainer, behind: Color) -> void:
	page = scroller
	dark = behind
	name = "MoreBelow"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	var bar := page.get_v_scroll_bar()
	bar.changed.connect(follow)
	bar.value_changed.connect(func(_to: float) -> void: follow())
	page.resized.connect(follow)

func follow() -> void:
	if not is_inside_tree() or not is_instance_valid(page): return
	var bar := page.get_v_scroll_bar()
	visible = bar.max_value - bar.page - bar.value > ENOUGH
	if not visible: return
	var area := page.get_global_rect()
	global_position = Vector2(area.position.x, area.end.y - TALL)
	size = Vector2(area.size.x, TALL)
	queue_redraw()

func _draw() -> void:
	var clear := Color(dark, 0.0)
	var most := Color(dark, 0.94)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PackedColorArray([clear, clear, most, most]))
	var at := Vector2(size.x * 0.5, size.y - 14)
	draw_polyline(PackedVector2Array([at + Vector2(-11, -5), at + Vector2(0, 5), at + Vector2(11, -5)]), MoonUI.GOLD, 2.5, true)
