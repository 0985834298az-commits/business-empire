extends Control

signal plot_selected(index: int)

const COLS := 6
const ROWS := 6
const TILE_W := 92.0
const TILE_H := 46.0

var buildings: Array = []
var selected_plot: int = -1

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
	return _origin() + Vector2((col - row) * TILE_W * 0.5, (col + row) * TILE_H * 0.5)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101d2e"), true)
	draw_circle(Vector2(size.x * 0.5, size.y * 0.46), minf(size.x, size.y) * 0.39, Color("#14263a"))
	for row in range(ROWS):
		for col in range(COLS):
			var index := row * COLS + col
			var c := _center_for(row, col)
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

func _gui_input(event: InputEvent) -> void:
	var pressed := false
	var point := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		point = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
		point = event.position
	if not pressed:
		return
	for row in range(ROWS):
		for col in range(COLS):
			var center := _center_for(row, col)
			var delta := point - center
			if absf(delta.x) / (TILE_W * 0.5) + absf(delta.y) / (TILE_H * 0.5) <= 1.0:
				selected_plot = row * COLS + col
				queue_redraw()
				plot_selected.emit(selected_plot)
				accept_event()
				return
