class_name MoonNotebookPage
extends Control

# A page of Hex's notebook: what was found, and what it was called. The paper
# is one picture; everything written on it is written by the game, so a name
# the player made up belongs there as much as any other. `bench.page` in
# content/tales.json names the paper, 960 by 1200; the writing keeps inside
# SAFE, in the paper's own pixels.

const PAPER := Vector2(960, 1200)
const SAFE := Rect2(124, 78, 756, 1010)
const INK := Color("33283f")
const FAINT := Color("5d4d70")

var writing: VBoxContainer
var picture: MoonWorkbenchPicture

func _init(experiment: Dictionary, discovery: Dictionary, still: bool) -> void:
	name = "NotebookPage"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var paper := TextureRect.new()
	paper.texture = MoonUI.texture(str(experiment.bench.page))
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(paper)
	writing = VBoxContainer.new()
	writing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	writing.alignment = BoxContainer.ALIGNMENT_CENTER
	writing.add_theme_constant_override("separation", 7)
	add_child(writing)
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	writing.add_child(holder)
	picture = MoonWorkbenchPicture.new(experiment, still, 222.0)
	picture.show_discovery(discovery)
	holder.add_child(picture)
	var called := MoonExperiments.word(experiment, discovery, "name")
	var what := MoonExperiments.word(experiment, discovery, "phenomenon")
	write("NotebookName", called, 26, INK)
	if what != called: write("NotebookPhenomenon", what, 18, FAINT)
	var beside := MoonExperiments.word(experiment, discovery, "specimens")
	write("NotebookSpecimens", beside.substr(0, 1).to_upper() + beside.substr(1) + ".", 16, INK)
	write("NotebookMethod", MoonExperiments.word(experiment, discovery, "method"), 16, INK)
	write("NotebookCaption", str(experiment.caption), 16, FAINT)
	# Words find their own height only once they know how wide the page is.
	writing.minimum_size_changed.connect(func() -> void: lay_out.call_deferred())

func write(node_name: String, text: String, size_of: int, ink: Color) -> void:
	var line := MoonUI.label(text, size_of, ink)
	line.name = node_name
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# One long word still stays on the paper.
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	writing.add_child(line)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and writing != null: lay_out()

func lay_out() -> void:
	custom_minimum_size.y = roundf(minf(size.x, 500.0) * PAPER.y / PAPER.x)
	var k := minf(size.x / PAPER.x, maxf(size.y, custom_minimum_size.y) / PAPER.y)
	var corner := (Vector2(size.x, maxf(size.y, custom_minimum_size.y)) - PAPER * k) * 0.5
	writing.position = corner + SAFE.position * k
	writing.size = SAFE.size * k
