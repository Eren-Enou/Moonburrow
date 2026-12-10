class_name MoonKeeperShelf
extends Control

# The Keepers' pictures on a scrolling page, each there only while its place
# is on the screen or about to be. A portrait is some twenty layers, so a full
# sketchbook of them at once made opening it slow, and held every piece that
# anyone wears in memory. The places keep their size, so nothing moves.

# How far beyond the screen, in screens, a picture is made ready.
const REACH := 0.75

var scroll: ScrollContainer
var places: Array = []   # [button, height, make: Callable -> Control]
var due := false

func _init(page: ScrollContainer = null) -> void:
	name = "KeeperShelf"
	# Takes no room on the page it looks after.
	visible = false
	scroll = page

func add(place: Control, height: float, make: Callable) -> void:
	place.custom_minimum_size = Vector2(height * 0.8, height)
	places.append([place, make])
	ask()

func _ready() -> void:
	scroll.get_v_scroll_bar().value_changed.connect(moved)
	scroll.get_v_scroll_bar().changed.connect(ask)
	scroll.resized.connect(ask)
	ask()

func moved(_value: float) -> void:
	ask()

# Once per frame at most, after the page has been laid out.
func ask() -> void:
	due = true
	set_process(true)

func _process(_delta: float) -> void:
	if not due:
		set_process(false)
		return
	due = false
	var reach := scroll.size.y * REACH
	for entry in places:
		var place: Control = entry[0]
		var top := place.global_position.y - scroll.global_position.y
		var wanted := top < scroll.size.y + reach and top + place.size.y > -reach
		if wanted and place.get_child_count() == 0:
			var picture: Control = entry[1].call()
			picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
			place.add_child(picture)
		elif not wanted and place.get_child_count() > 0:
			var picture := place.get_child(0)
			place.remove_child(picture)
			picture.queue_free()
