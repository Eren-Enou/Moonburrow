extends Control

# The shared drawing surface of every prototype: a 480 by 420 picture drawn
# by a prototype's own `paint`, scaled to fit, and the point that was tapped.
# Everything is lines, circles and one soft light; no shader, no second
# viewport and no new art, so it costs about as much as a page of text.

const SIZE := Vector2(480, 420)
const NIGHT := Color("191324")

signal touched(point: Vector2)
signal drawn(from: Vector2, to: Vector2)  # a finger drawing, see `grabs`
signal lifted

var painter: Callable
var still := false       # reduced motion: one moment, held
var moment := 1.4        # which moment that is
var clock := 0.0
var begun := 0.0         # when the last thing started, by `clock`
var pressed_at := Vector2(-1, -1)
# point -> bool: a finger put down there draws, and does not scroll the page.
var grabs := Callable()
var grabbed := false
var drawing := false

static var soft: GradientTexture2D

func _init(paint: Callable, held: bool = false) -> void:
	painter = paint
	still = held
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	# A drag on the picture still scrolls the page.
	mouse_filter = Control.MOUSE_FILTER_PASS

# As tall as its width asks for, so there is never an empty edge.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED: custom_minimum_size.y = roundf(size.x * SIZE.y / SIZE.x)

func _process(delta: float) -> void:
	if still or not is_visible_in_tree(): return
	clock += delta
	queue_redraw()

# Seconds since the last `begin`, or the held moment.
func since() -> float:
	return moment if still else clock - begun

func begin() -> void:
	begun = clock
	queue_redraw()

func fit() -> Transform2D:
	var k := minf(size.x / SIZE.x, size.y / SIZE.y)
	return Transform2D(0.0, Vector2(k, k), 0.0, (size - SIZE * k) * 0.5)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	draw_set_transform_matrix(fit())
	painter.call(self, moment if still else clock)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _gui_input(event: InputEvent) -> void:
	if grabbed and (event is InputEventScreenTouch or event is InputEventScreenDrag): accept_event()
	if grabbed and event is InputEventMouseMotion:
		accept_event()
		if drawing or event.position.distance_to(pressed_at) >= 14.0:
			drawing = true
			drawn.emit(fit().affine_inverse() * pressed_at, fit().affine_inverse() * event.position)
		return
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT: return
	if event.pressed:
		pressed_at = event.position
		drawing = false
		grabbed = grabs.is_valid() and grabs.call(fit().affine_inverse() * event.position)
		if grabbed: accept_event()
		return
	if grabbed: accept_event()
	grabbed = false
	if drawing:
		drawing = false
		pressed_at = Vector2(-1, -1)
		lifted.emit()
		return
	# A tap, not the end of a scroll.
	if pressed_at.x >= 0 and event.position.distance_to(pressed_at) < 14.0:
		touched.emit(fit().affine_inverse() * event.position)
	pressed_at = Vector2(-1, -1)

# --- What every picture borrows -------------------------------------------

# A soft round light.
func glow(at: Vector2, radius: float, colour: Color) -> void:
	if soft == null:
		var fade := Gradient.new()
		fade.set_color(0, Color.WHITE)
		fade.set_color(1, Color(1, 1, 1, 0))
		soft = GradientTexture2D.new()
		soft.gradient = fade
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		soft.width = 128
		soft.height = 128
	draw_texture_rect(soft, Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, colour)

func star(at: Vector2, radius: float, colour: Color, turn: float = 0.0, points: int = 4) -> void:
	var shape := PackedVector2Array()
	for index in points * 2:
		var reach := radius if index % 2 == 0 else radius * 0.34
		shape.append(at + Vector2.from_angle(turn + TAU * index / (points * 2.0) - PI * 0.5) * reach)
	draw_colored_polygon(shape, colour)

func crescent(at: Vector2, radius: float, colour: Color, fullness: float = 0.35, turn: float = 0.0) -> void:
	# fullness: 0 a sliver, 1 a full moon.
	var shape := PackedVector2Array()
	for index in 25: shape.append(at + (Vector2.from_angle(-PI * 0.5 + PI * index / 24.0) * radius).rotated(turn))
	for index in 25:
		var angle := PI * 0.5 - PI * index / 24.0
		shape.append(at + (Vector2(cos(angle) * radius * (1.0 - fullness * 2.0), sin(angle) * radius)).rotated(turn))
	if fullness >= 0.98: draw_circle(at, radius, colour)
	else: draw_colored_polygon(shape, colour)

# A sky with a few quiet stars, the same ones every time.
func night(top: Color, bottom: Color, seed_value: int, count: int, t: float, horizon: float = 420.0) -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(480, 0), Vector2(480, horizon), Vector2(0, horizon)]), PackedColorArray([top, top, bottom, bottom]))
	var chance := RandomNumberGenerator.new()
	chance.seed = seed_value
	for index in count:
		var at := Vector2(chance.randf_range(8, 472), chance.randf_range(8, horizon - 12))
		draw_circle(at, chance.randf_range(0.6, 1.6), Color(1, 0.96, 0.86, 0.35 + 0.3 * sin(t * 0.9 + index * 1.7)))

func leaf(from: Vector2, to: Vector2, width: float, colour: Color) -> void:
	var across := (to - from).orthogonal().normalized() * width
	var middle := from.lerp(to, 0.45)
	draw_colored_polygon(PackedVector2Array([from, middle + across, to, middle - across]), colour)
