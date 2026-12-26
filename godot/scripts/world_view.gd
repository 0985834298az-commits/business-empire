extends Control

signal plot_selected(index: int)

const COLS := 6
const ROWS := 6
const TILE_W := 92.0
const TILE_H := 46.0
const MIN_ZOOM := 0.65
const MAX_ZOOM := 1.65

var buildings: Array = []
var selected_plot: int = -1
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var touch_start := Vector2.ZERO
var last_pointer := Vector2.ZERO
var pointer_down := false
var pointer_moved := false
var active_touch := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(560, 430)
	queue_redraw()

func set_buildings(value: Array) -> void:
	buildings = value.duplicate()
	queue_redraw()

func _origin() -> Vector2:
	return Vector2(size.x * 0.50, 42.0)

func _center_for(row: int, col: int) -> Vector2:
	return Vector2((col - row) * TILE_W * 0.5, (col + row) * TILE_H * 0.5)

func _screen_center() -> Vector2:
	return size * 0.5 + camera_offset

func _world_to_screen(point: Vector2) -> Vector2:
	return _screen_center() + (point - Vector2(size.x * 0.5, 42.0)) * zoom_level

func _screen_to_world(point: Vector2) -> Vector2:
	return (point - _screen_center()) / zoom_level + Vector2(size.x * 0.5, 42.0)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101d2e"), true)
	draw_circle(Vector2(size.x * 0.5, size.y * 0.46), minf(size.x, size.y) * 0.39, Color("#14263a"))
	draw_set_transform(_screen_center() - Vector2(size.x * 0.5, 42.0) * zoom_level, 0.0, Vector2.ONE * zoom_level)
	for row in range(ROWS):
		for col in range(COLS):
			var index := row * COLS + col
			var c := Vector2(size.x * 0.5, 42.0) + _center_for(row, col)
			var diamond := PackedVector2Array([
				c + Vector2(0, -TILE_H * 0.5),
				c + Vector2(TILE_W * 0.5, 0),
				c + Vector2(0, TILE_H * 0.5),
				c + Vector2(-TILE_W * 0.5, 0)
			])
			var tile_color := Color("#345846") if (row + col) % 2 == 0 else Color("#2e5142")
			draw_colored_polygon(diamond, tile_color)
			draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color("#668a70"), 1.4, true)
			if index == selected_plot:
				draw_colored_polygon(diamond, Color(0.25, 0.72, 0.95, 0.25))
				draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color("#8bdcff"), 3.0, true)
			if index < buildings.size() and buildings[index] != "":
				_draw_building(c, str(buildings[index]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_camera_hint()

func _draw_camera_hint() -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(12, size.y - 14), "Перетягни карту · колесо / жест — масштаб", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#b7c9d9"))

func _draw_building(c: Vector2, kind: String) -> void:
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-23, 0), c + Vector2(0, 11), c + Vector2(25, 0), c + Vector2(0, -11)
	]), Color(0, 0, 0, 0.28))
	var wall := Color("#d8e1e8")
	var roof := Color("#d98a52")
	var label := "SHOP"
	if kind == "factory":
		wall = Color("#aab8c5")
		roof = Color("#6687a9")
		label = "FACT"
	elif kind == "warehouse":
		wall = Color("#c5b58d")
		roof = Color("#8b7654")
		label = "WH"
	elif kind == "office":
		wall = Color("#b9d4e8")
		roof = Color("#477ba8")
		label = "HQ"
	var top := c + Vector2(0, -35)
	var left := c + Vector2(-22, -24)
	var right := c + Vector2(22, -24)
	var front := c + Vector2(0, -13)
	draw_colored_polygon(PackedVector2Array([left, c + Vector2(-22, 0), c + Vector2(0, 12), front]), wall.darkened(0.18))
	draw_colored_polygon(PackedVector2Array([right, c + Vector2(22, 0), c + Vector2(0, 12), front]), wall.darkened(0.32))
	draw_colored_polygon(PackedVector2Array([top, left, front, right]), roof)
	draw_line(top, left, Color("#f4e4cf"), 1.5)
	draw_line(top, right, Color("#f4e4cf"), 1.5)
	draw_string(ThemeDB.fallback_font, c + Vector2(-17, -3), label, HORIZONTAL_ALIGNMENT_CENTER, 34, 9, Color("#182536"))

func _select_plot_at(screen_point: Vector2) -> void:
	var point := _screen_to_world(screen_point)
	for row in range(ROWS):
		for col in range(COLS):
			var center := Vector2(size.x * 0.5, 42.0) + _center_for(row, col)
			var delta := point - center
			if absf(delta.x) / (TILE_W * 0.5) + absf(delta.y) / (TILE_H * 0.5) <= 1.0:
				selected_plot = row * COLS + col
				queue_redraw()
				plot_selected.emit(selected_plot)
				return

func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var before := _screen_to_world(screen_point)
	zoom_level = clampf(zoom_level * factor, MIN_ZOOM, MAX_ZOOM)
	var after := _screen_to_world(screen_point)
	camera_offset += (after - before) * zoom_level
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			pointer_down = true
			active_touch = true
			pointer_moved = false
			touch_start = event.position
			last_pointer = event.position
		else:
			if pointer_down and not pointer_moved:
				_select_plot_at(event.position)
			pointer_down = false
			active_touch = false
			accept_event()
			return
	elif event is InputEventScreenDrag and pointer_down:
		var delta: Vector2 = event.position - last_pointer
		if event.position.distance_to(touch_start) > 8.0:
			pointer_moved = true
			camera_offset += delta
			queue_redraw()
		last_pointer = event.position
		accept_event()
		return
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(event.position, 1.12)
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(event.position, 0.89)
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				pointer_down = true
				pointer_moved = false
				touch_start = event.position
			else:
				if pointer_down and not pointer_moved:
					_select_plot_at(event.position)
				pointer_down = false
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_RIGHT:
			pointer_down = event.pressed
			last_pointer = event.position
			accept_event()
			return
	elif event is InputEventMouseMotion and pointer_down and not active_touch:
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			camera_offset += event.relative
			queue_redraw()
		elif event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if event.position.distance_to(touch_start) > 8.0:
				pointer_moved = true
		accept_event()
		return
	elif event is InputEventMagnifyGesture:
		_zoom_at(event.position, event.factor)
		accept_event()
		return
