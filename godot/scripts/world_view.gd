extends Control

signal plot_selected(index: int)

const COLS := 6
const ROWS := 6
var plot_rows: int = ROWS
const TILE_W := 92.0
const TILE_H := 46.0
const MIN_ZOOM := 0.65
const MAX_ZOOM := 1.65

var buildings: Array = []
var selected_plot: int = -1
var hovered_plot: int = -1
var camera_offset := Vector2.ZERO
var zoom_level := 1.0
var touch_start := Vector2.ZERO
var last_pointer := Vector2.ZERO
var pointer_down := false
var pointer_moved := false
var active_touch := false
var animation_clock := 0.0
var has_factory := false
var workforce_count := 0
var fleet_trucks := 0
var production_activity := 0
var sales_activity := 0
var logistics_activity := 0
var company_brand := "NORTHSTAR"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(560, 430)
	queue_redraw()

func _process(delta: float) -> void:
	animation_clock += delta
	queue_redraw()

func set_company_brand(value: String) -> void:
	company_brand = value.strip_edges().to_upper()
	if company_brand.is_empty():
		company_brand = "BUSINESS"
	queue_redraw()

func set_workforce(value: int) -> void:
	workforce_count = maxi(0, value)
	queue_redraw()

func set_fleet(value: int) -> void:
	fleet_trucks = clampi(value, 0, 12)
	queue_redraw()

func set_production_activity(value: int) -> void:
	production_activity = maxi(0, value)
	queue_redraw()

func set_sales_activity(value: int) -> void:
	sales_activity = maxi(0, value)
	queue_redraw()

func set_logistics_activity(value: int) -> void:
	logistics_activity = maxi(0, value)
	queue_redraw()

func set_plot_rows(value: int) -> void:
	plot_rows = clampi(value, ROWS, 10)
	queue_redraw()

func set_buildings(value: Array) -> void:
	buildings = value.duplicate()
	has_factory = buildings.has("factory")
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
	_draw_sky_ambience()
	draw_set_transform(_screen_center() - Vector2(size.x * 0.5, 42.0) * zoom_level, 0.0, Vector2.ONE * zoom_level)
	var city_center := Vector2(size.x * 0.5, 42.0)
	_draw_city_backdrop(city_center)
	var road := PackedVector2Array([
		city_center + Vector2(0, -178),
		city_center + Vector2(326, 0),
		city_center + Vector2(0, 356),
		city_center + Vector2(-326, 0)
	])
	draw_colored_polygon(road, Color("#293746"))
	draw_polyline(road + PackedVector2Array([road[0]]), Color("#647383"), 5.0, true)
	# Broken center lines and curb lights make the perimeter road read as a street.
	for segment_index in range(4):
		var road_from: Vector2 = road[segment_index].lerp(road[(segment_index + 1) % 4], 0.18)
		var road_to: Vector2 = road[segment_index].lerp(road[(segment_index + 1) % 4], 0.82)
		for dash_index in range(7):
			var dash_start := road_from.lerp(road_to, float(dash_index) / 7.0)
			var dash_end := road_from.lerp(road_to, (float(dash_index) + 0.42) / 7.0)
			draw_line(dash_start, dash_end, Color("#d6c99a"), 1.6)
	for lamp_index in range(8):
		var lamp_angle := TAU * float(lamp_index) / 8.0
		var lamp_position := city_center + Vector2(cos(lamp_angle) * 292.0, sin(lamp_angle) * 160.0)
		_draw_street_lamp(lamp_position)
	for truck_index in range(fleet_trucks):
		_draw_delivery_van(city_center, truck_index)
	for row in range(plot_rows):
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
			if index == hovered_plot and index != selected_plot:
				draw_colored_polygon(diamond, Color(0.85, 0.94, 1.0, 0.12))
				draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color("#d4e8f7"), 2.0, true)
			if index == selected_plot:
				draw_colored_polygon(diamond, Color(0.25, 0.72, 0.95, 0.28))
				draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color("#8bdcff"), 3.0, true)
				var plot_font := ThemeDB.fallback_font
				draw_string(plot_font, c + Vector2(-8, 18), "№%d" % (index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e5f5ff"))
			if index < buildings.size() and buildings[index] != "":
				_draw_building(c, str(buildings[index]), index)
				if workforce_count > 0 and str(buildings[index]) in ["factory", "shop", "warehouse", "office"]:
					_draw_workers(c, index)
			else:
				_draw_greenery(c, index)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_camera_hint()

func _draw_sky_ambience() -> void:
	# Slow drifting clouds and a small bird flock give the city a sense of scale.
	for cloud_index in range(5):
		var travel := fposmod(animation_clock * (5.0 + float(cloud_index)) + float(cloud_index) * 137.0, size.x + 180.0)
		var cloud_position := Vector2(travel - 90.0, 52.0 + float((cloud_index * 47) % 155))
		var cloud_alpha := 0.10 + float(cloud_index % 3) * 0.025
		var cloud_color := Color(0.72, 0.82, 0.9, cloud_alpha)
		draw_circle(cloud_position, 13.0, cloud_color)
		draw_circle(cloud_position + Vector2(12, -4), 17.0, cloud_color)
		draw_circle(cloud_position + Vector2(27, 1), 11.0, cloud_color)
	var flock_x := fposmod(animation_clock * 24.0, size.x + 80.0) - 40.0
	for bird_index in range(3):
		var bird := Vector2(flock_x - float(bird_index) * 9.0, 116.0 + sin(animation_clock * 2.0 + float(bird_index)) * 4.0)
		draw_line(bird + Vector2(-4, 0), bird, Color("#9fb4c6"), 1.2)
		draw_line(bird, bird + Vector2(4, 0), Color("#9fb4c6"), 1.2)

func _draw_city_backdrop(center: Vector2) -> void:
	# Low-contrast skyline silhouettes frame the playable district.
	var skyline_colors := [Color("#1a3041"), Color("#20384a"), Color("#263e50")]
	for building_index in range(13):
		var x := center.x - 430.0 + float(building_index) * 72.0
		var width := 42.0 + float((building_index * 7) % 4) * 6.0
		var height := 38.0 + float((building_index * 13) % 5) * 13.0
		var base := center.y - 142.0
		draw_rect(Rect2(Vector2(x, base - height), Vector2(width, height)), skyline_colors[building_index % skyline_colors.size()])
		if building_index % 3 == 0:
			draw_rect(Rect2(Vector2(x + width * 0.35, base - height - 9.0), Vector2(width * 0.3, 9.0)), Color("#29485a"))
		for window_row in range(2):
			for window_col in range(2):
				var window_pos := Vector2(x + 8.0 + float(window_col) * 15.0, base - height + 10.0 + float(window_row) * 14.0)
				draw_rect(Rect2(window_pos, Vector2(5, 6)), Color(0.83, 0.72, 0.48, 0.34))
	# Distant park islands soften the edge of the business district.
	for tree_index in range(9):
		var tree_pos := center + Vector2(-390.0 + float(tree_index) * 96.0, 178.0 + sin(float(tree_index) * 1.7) * 22.0)
		draw_circle(tree_pos + Vector2(0, 5), 13.0, Color("#172f36"))
		draw_circle(tree_pos, 10.0, Color("#315c49"))
		draw_circle(tree_pos + Vector2(-5, -4), 6.0, Color("#3e7053"))

func _draw_street_lamp(position: Vector2) -> void:
	var pulse := 0.82 + sin(animation_clock * 2.0 + position.x * 0.01) * 0.08
	draw_line(position, position + Vector2(0, -19), Color("#788a91"), 2.0)
	draw_line(position + Vector2(0, -19), position + Vector2(5, -21), Color("#788a91"), 2.0)
	draw_circle(position + Vector2(5, -21), 5.0, Color(0.95, 0.78, 0.43, 0.12 * pulse))
	draw_circle(position + Vector2(5, -21), 2.1, Color("#f3d38a"))

func _draw_camera_hint() -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(12, size.y - 14), "Перетягни карту · колесо / жест — масштаб", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#b7c9d9"))

func _draw_delivery_van(center: Vector2, truck_index: int) -> void:
	# A small delivery van follows the outer street loop.
	var path := [
		center + Vector2(0, -178),
		center + Vector2(326, 0),
		center + Vector2(0, 356),
		center + Vector2(-326, 0)
	]
	var progress := fmod(animation_clock * 0.12 + float(truck_index) * 0.19, 4.0)
	var segment := int(progress)
	var blend := progress - float(segment)
	var from_point: Vector2 = path[segment]
	var to_point: Vector2 = path[(segment + 1) % path.size()]
	var van_position := from_point.lerp(to_point, blend)
	var direction := (to_point - from_point).normalized()
	var side := Vector2(-direction.y, direction.x)
	draw_colored_polygon(PackedVector2Array([
		van_position - direction * 9.0 - side * 5.0,
		van_position + direction * 8.0 - side * 5.0,
		van_position + direction * 8.0 + side * 5.0,
		van_position - direction * 9.0 + side * 5.0
	]), Color("#e9bd65") if truck_index % 2 == 0 else Color("#78b8d8"))
	draw_circle(van_position - direction * 5.0 + side * 5.0, 2.0, Color("#182433"))
	draw_circle(van_position + direction * 5.0 + side * 5.0, 2.0, Color("#182433"))

func _draw_workers(c: Vector2, index: int) -> void:
	var count := mini(workforce_count, 3)
	for worker_index in range(count):
		var phase := animation_clock * 4.0 + float(index * 2 + worker_index)
		var bob := sin(phase) * 1.5
		var worker_position := c + Vector2(-30.0 + float(worker_index) * 9.0, 5.0 + bob)
		draw_line(worker_position, worker_position + Vector2(0, 6), Color("#24384b"), 2.0)
		draw_line(worker_position, worker_position + Vector2(-3, 9), Color("#24384b"), 1.5)
		draw_line(worker_position, worker_position + Vector2(3, 9), Color("#24384b"), 1.5)
		draw_circle(worker_position + Vector2(0, -3), 2.5, Color("#f0c49a"))
		draw_line(worker_position + Vector2(-2, 2), worker_position + Vector2(3, 4), Color("#d18b4e"), 2.0)

func _draw_greenery(c: Vector2, index: int) -> void:
	# Small deterministic landscaping keeps vacant plots from looking empty.
	var bush_offset := Vector2(25 if index % 2 == 0 else -25, 5)
	var bush_color := Color("#39744f") if index % 3 == 0 else Color("#477f54")
	draw_circle(c + bush_offset, 5.5, Color("#254a37"))
	draw_circle(c + bush_offset + Vector2(-3, -3), 4.5, bush_color)
	draw_circle(c + bush_offset + Vector2(3, -2), 4.0, bush_color.lightened(0.12))
	# Rotate through small landscape props so empty plots feel maintained.
	if index % 4 == 1:
		var tree := c + Vector2(-25, -3)
		draw_line(tree + Vector2(0, 8), tree + Vector2(0, -5), Color("#75563c"), 3.0)
		draw_circle(tree + Vector2(0, -9), 8.0, Color("#254a37"))
		draw_circle(tree + Vector2(-4, -12), 5.5, Color("#477d54"))
		draw_circle(tree + Vector2(4, -11), 5.0, Color("#568d5e"))
	elif index % 4 == 2:
		var bench := c + Vector2(-25, 4)
		draw_rect(Rect2(bench, Vector2(15, 3)), Color("#a77b4c"))
		draw_line(bench + Vector2(3, 3), bench + Vector2(3, 7), Color("#596b67"), 1.5)
		draw_line(bench + Vector2(12, 3), bench + Vector2(12, 7), Color("#596b67"), 1.5)
	else:
		for flower_index in range(3):
			var flower := c + Vector2(-27.0 + float(flower_index) * 6.0, 5.0)
			draw_line(flower, flower + Vector2(0, -5), Color("#8ab47b"), 1.2)
			draw_circle(flower + Vector2(0, -6), 1.8, Color("#e9c17c") if flower_index % 2 == 0 else Color("#d98c9b"))
	if index % 7 == 0:
		var lamp := c + Vector2(-27, -5)
		draw_line(lamp, lamp + Vector2(0, -16), Color("#9ba9ad"), 2.0)
		draw_circle(lamp + Vector2(0, -18), 3.0, Color("#f4d88a"))

func _draw_building(c: Vector2, kind: String, plot_index: int) -> void:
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
	# Facade details vary by business type so plots read clearly at phone scale.
	if kind == "shop":
		draw_rect(Rect2(c + Vector2(-17, -13), Vector2(34, 5)), Color("#f0c36e"))
		for stripe in range(4):
			draw_line(c + Vector2(-14 + stripe * 9, -13), c + Vector2(-14 + stripe * 9, -8), Color("#9d5944"), 1.8)
		draw_rect(Rect2(c + Vector2(-14, -7), Vector2(28, 6)), Color("#9ed4e8"))
		draw_rect(Rect2(c + Vector2(-12, -6), Vector2(10, 4)), Color("#d7f2f4"))
		draw_rect(Rect2(c + Vector2(2, -6), Vector2(10, 4)), Color("#d7f2f4"))
		draw_line(c + Vector2(0, -7), c + Vector2(0, -1), Color("#527b91"), 1.2)
		draw_rect(Rect2(c + Vector2(-3, -2), Vector2(7, 13)), Color("#755640"))
		var sign_glow := 0.82 + sin(animation_clock * 2.4) * 0.12
		draw_rect(Rect2(c + Vector2(-15, -30), Vector2(30, 7)), Color(0.16, 0.31, 0.38, 0.95))
		draw_rect(Rect2(c + Vector2(-13, -28), Vector2(26, 3)), Color(0.96, 0.78, 0.43, sign_glow))
		var sign_text := company_brand.substr(0, mini(company_brand.length(), 10))
		draw_string(ThemeDB.fallback_font, c + Vector2(-14, -22), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 28, 5, Color("#f8edcf"))
		if sales_activity > 0:
			var shoppers := mini(3, 1 + int(sales_activity / 8))
			for shopper_index in range(shoppers):
				var walk_phase := animation_clock * (1.0 + float(shopper_index) * 0.13) + float(plot_index) * 0.7 + float(shopper_index) * 2.1
				var shopper := c + Vector2(sin(walk_phase) * 19.0, 10.0 + cos(walk_phase * 1.8) * 1.5)
				draw_line(shopper, shopper + Vector2(0, 5), Color("#26394a"), 1.6)
				draw_line(shopper + Vector2(0, 2), shopper + Vector2(-2, 6), Color("#26394a"), 1.2)
				draw_line(shopper + Vector2(0, 2), shopper + Vector2(2, 6), Color("#26394a"), 1.2)
				draw_circle(shopper + Vector2(0, -2), 2.0, Color("#edc49c") if shopper_index % 2 == 0 else Color("#d9b68e"))
	elif kind == "warehouse":
		draw_rect(Rect2(c + Vector2(-14, -14), Vector2(28, 15)), Color("#6c604b"))
		draw_rect(Rect2(c + Vector2(-11, -12), Vector2(22, 11)), Color("#c9b88f"))
		for slat in range(4):
			draw_line(c + Vector2(-10, -10 + slat * 2.5), c + Vector2(10, -10 + slat * 2.5), Color("#8b7654"), 1.0)
		draw_rect(Rect2(c + Vector2(-20, -2), Vector2(5, 5)), Color("#b88950"))
		draw_rect(Rect2(c + Vector2(15, -2), Vector2(5, 5)), Color("#d1a45e"))
		# Stacked freight boxes make the loading bay visually readable.
		for crate_index in range(3):
			var crate_pos := c + Vector2(-24.0 + float(crate_index) * 8.0, 8.0 - float(crate_index % 2) * 5.0)
			draw_rect(Rect2(crate_pos, Vector2(7, 6)), Color("#b88950") if crate_index % 2 == 0 else Color("#d0a568"))
			draw_line(crate_pos + Vector2(3.5, 0), crate_pos + Vector2(3.5, 6), Color("#8b6846"), 0.8)
		# A small animated pallet mover makes the loading area feel active.
		var mover_x := 20.0 + sin(animation_clock * 1.8) * 3.0
		var mover := c + Vector2(mover_x, 3)
		draw_rect(Rect2(mover + Vector2(-4, -7), Vector2(8, 5)), Color("#e3b64f"))
		draw_line(mover + Vector2(-3, -2), mover + Vector2(5, -2), Color("#263746"), 1.5)
		draw_circle(mover + Vector2(-2, 0), 1.8, Color("#263746"))
		draw_circle(mover + Vector2(4, 0), 1.8, Color("#263746"))
		if logistics_activity > 0:
			var beacon := 0.72 + sin(animation_clock * 5.0 + float(plot_index)) * 0.22
			draw_circle(c + Vector2(24, -24), 5.0, Color(0.95, 0.72, 0.32, 0.18 * beacon))
			draw_circle(c + Vector2(24, -24), 2.2, Color("#f3c66c"))
	elif kind == "office":
		for floor in range(3):
			for window in range(3):
				var window_color := Color("#d9f1fa") if (floor + window + int(animation_clock * 0.2)) % 4 != 0 else Color("#f1d99a")
				draw_rect(Rect2(c + Vector2(-15 + window * 11, -22 + floor * 6), Vector2(6, 4)), window_color)
		draw_rect(Rect2(c + Vector2(-3, -2), Vector2(7, 13)), Color("#496783"))
		draw_line(c + Vector2(19, -24), c + Vector2(19, -43), Color("#d2d9dc"), 1.5)
		draw_colored_polygon(PackedVector2Array([c + Vector2(20, -43), c + Vector2(31, -39), c + Vector2(20, -35)]), Color("#d86e62"))
		draw_rect(Rect2(c + Vector2(-8, -29), Vector2(16, 3)), Color("#345b78"))
	elif kind == "factory":
		draw_rect(Rect2(c + Vector2(-17, -13), Vector2(34, 6)), Color("#526b80"))
		for panel in range(4):
			draw_rect(Rect2(c + Vector2(-14 + panel * 9, -12), Vector2(5, 4)), Color("#e4b96b"))
		draw_rect(Rect2(c + Vector2(-3, -2), Vector2(7, 13)), Color("#465a6c"))
		# Industrial tank and pipework add a stronger factory silhouette.
		draw_rect(Rect2(c + Vector2(-27, -19), Vector2(7, 18)), Color("#71899a"))
		draw_arc(c + Vector2(-23.5, -19), 3.5, PI, TAU, 12, Color("#a9bdc8"), 1.2)
		draw_line(c + Vector2(-20, -16), c + Vector2(-16, -16), Color("#a9bdc8"), 2.0)
		draw_line(c + Vector2(-16, -16), c + Vector2(-16, -25), Color("#a9bdc8"), 2.0)
	draw_string(ThemeDB.fallback_font, c + Vector2(-17, -3), label, HORIZONTAL_ALIGNMENT_CENTER, 34, 9, Color("#182536"))
	if kind == "factory":
		# A working conveyor carries small product cartons across the factory front.
		if production_activity > 0:
			var belt_y := c.y + 5
			draw_line(c + Vector2(-19, belt_y), c + Vector2(19, belt_y), Color("#273c4d"), 3.0)
			for carton in range(mini(production_activity, 4)):
				var carton_x := -14.0 + fmod(animation_clock * 18.0 + float(carton) * 9.0, 29.0)
				var carton_pos := c + Vector2(carton_x, 0)
				draw_rect(Rect2(carton_pos + Vector2(-3, -7), Vector2(6, 6)), Color("#e2bd78"))
				draw_line(carton_pos + Vector2(0, -7), carton_pos + Vector2(0, -1), Color("#9d7549"), 1.0)
		var chimney := c + Vector2(15, -42)
		draw_rect(Rect2(chimney, Vector2(7, 20)), Color("#596b7a"))
		draw_rect(Rect2(chimney + Vector2(-2, -2), Vector2(11, 4)), Color("#3e5263"))
		for puff in range(3):
			var phase := animation_clock * 1.5 + float(puff) * 1.7
			var smoke_pos := chimney + Vector2(4 + sin(phase) * 5.0, -8.0 - float(puff) * 10.0 - fmod(animation_clock * 9.0 + float(puff) * 8.0, 12.0))
			draw_circle(smoke_pos, 3.5 + float(puff), Color(0.78, 0.84, 0.88, 0.38 - float(puff) * 0.08))
		var warning_light := Color("#f5c76a") if int(animation_clock * 2.0) % 2 == 0 else Color("#bd6a58")
		draw_circle(c + Vector2(21, -37), 2.2, warning_light)
	elif kind == "office":
		var office_pulse := 0.75 + sin(animation_clock * 1.4 + float(plot_index)) * 0.15
		draw_circle(c + Vector2(24, -29), 4.0, Color(0.35, 0.78, 0.95, 0.16 * office_pulse))
		draw_circle(c + Vector2(24, -29), 1.8, Color("#91d5ed"))

func _plot_index_at(screen_point: Vector2) -> int:
	var point := _screen_to_world(screen_point)
	for row in range(plot_rows):
		for col in range(COLS):
			var center := Vector2(size.x * 0.5, 42.0) + _center_for(row, col)
			var delta := point - center
			if absf(delta.x) / (TILE_W * 0.5) + absf(delta.y) / (TILE_H * 0.5) <= 1.0:
				return row * COLS + col
	return -1

func _select_plot_at(screen_point: Vector2) -> void:
	var plot_index := _plot_index_at(screen_point)
	if plot_index >= 0:
		selected_plot = plot_index
		hovered_plot = plot_index
		queue_redraw()
		plot_selected.emit(selected_plot)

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
	elif event is InputEventMouseMotion:
		if not pointer_down:
			var next_hover := _plot_index_at(event.position)
			if next_hover != hovered_plot:
				hovered_plot = next_hover
				queue_redraw()
		if pointer_down and not active_touch and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			camera_offset += event.relative
			queue_redraw()
		elif pointer_down and not active_touch and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if event.position.distance_to(touch_start) > 8.0:
				pointer_moved = true
		accept_event()
		return
	elif event is InputEventMagnifyGesture:
		_zoom_at(event.position, event.factor)
		accept_event()
		return
