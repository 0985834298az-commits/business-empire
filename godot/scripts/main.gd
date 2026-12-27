extends Control

const WorldViewScript = preload("res://scripts/world_view.gd")
const SAVE_PATH := "user://business_empire_save.cfg"
const NEW_COMPANY_PATH := "user://business_empire_new_company.cfg"
const BASE_PLOT_COUNT := 36
const PLOT_COLUMNS := 6
const MAX_PLOT_ROWS := 10
const LAND_ROW_COSTS := [8000, 14000, 22000, 32000]
const SUPPLIERS := {
	"local": {"title": "Місцевий", "price": 650, "days": 1, "delay_chance": 0.03},
	"regional": {"title": "Регіональний", "price": 450, "days": 2, "delay_chance": 0.10},
	"global": {"title": "Міжнародний", "price": 300, "days": 4, "delay_chance": 0.25}
}
const CHINA_SUPPLIERS := {
	"budget": {"title": "Shenzhen Value", "goods": 110, "freight": 150, "days": 7, "delay": 0.25, "quality": 0.90},
	"standard": {"title": "Pearl River Trading", "goods": 150, "freight": 100, "days": 5, "delay": 0.12, "quality": 1.00},
	"premium": {"title": "Shanghai Prime", "goods": 210, "freight": 80, "days": 4, "delay": 0.05, "quality": 1.15}
}
const PRODUCT_RECIPES := {
	"daily": {"title": "Базова косметика", "materials": 1, "output": 1, "suggested_price": 75, "processing_cost": 8},
	"premium": {"title": "Преміальний догляд", "materials": 2, "output": 1, "suggested_price": 125, "processing_cost": 14},
	"gift": {"title": "Подарункові набори", "materials": 3, "output": 1, "suggested_price": 190, "processing_cost": 20}
}
const MARKET_BASE_PRICE := 75
const RIVAL_NAMES := ["CityMart", "NovaTrade", "MarketPro"]
const CITY_MARKETS := {
	"Одеса": {"country": "Україна", "unlock_cost": 0, "tax": 5, "demand": 70, "price": 75},
	"Київ": {"country": "Україна", "unlock_cost": 1500, "tax": 7, "demand": 82, "price": 79},
	"Варшава": {"country": "Польща", "unlock_cost": 4000, "tax": 12, "demand": 78, "price": 84},
	"Берлін": {"country": "Німеччина", "unlock_cost": 6500, "tax": 18, "demand": 72, "price": 92},
	"Шанхай": {"country": "Китай", "unlock_cost": 8500, "tax": 13, "demand": 92, "price": 68},
	"Шеньчжень": {"country": "Китай", "unlock_cost": 10500, "tax": 15, "demand": 88, "price": 72},
	"Нью-Йорк": {"country": "США", "unlock_cost": 12000, "tax": 21, "demand": 95, "price": 115},
	"Лос-Анджелес": {"country": "США", "unlock_cost": 14000, "tax": 19, "demand": 90, "price": 108}
}
const BUILDINGS := {
	"shop": {"title": "Магазин", "cost": 1500, "income": 280, "expense": 70},
	"warehouse": {"title": "Склад", "cost": 1000, "income": 0, "expense": 25},
	"factory": {"title": "Фабрика", "cost": 4200, "income": 760, "expense": 310},
	"office": {"title": "Офіс", "cost": 2400, "income": 150, "expense": 135}
}

var cash: int = 10000
var day: int = 1
var reputation: int = 10
var raw_materials: int = 0
var raw_material_unit_cost: float = 18.0
var pending_material_unit_cost: float = 0.0
var auto_procurement_enabled: bool = false
var auto_procurement_supplier := "regional"
var auto_procurement_button: Button
var pending_china_material_unit_cost: float = 0.0
var finished_goods: int = 0
var product_inventory: Dictionary = {"daily": 0, "premium": 0, "gift": 0}
var workers: int = 0
var technicians: int = 0
var sales_managers: int = 0
var pending_materials: int = 0
var materials_arrival_day: int = 0
var pending_supplier := ""
var market_price: int = MARKET_BASE_PRICE
var player_price: int = MARKET_BASE_PRICE
var marketing_days: int = 0
var market_demand: int = 70
var market_competition: int = 25
var market_trend := "стабільний"
var selected_market := "Одеса"
var market_states: Dictionary = {}
var city_branches: Dictionary = {}
var branch_auto_restock: Dictionary = {}
var branch_auto_restock_button: Button
var branch_shipment_destination := ""
var branch_shipment_product := "daily"
var branch_shipment_units: int = 0
var branch_shipment_arrival_day: int = 0
var branch_shipment_freight: int = 0
var branch_destination_option: OptionButton
var branch_status_detail_label: Label
var branch_destinations: Array[String] = []
var trucks: int = 0
var drivers: int = 0
var fleet_status_label: Label
var unlocked_markets: Array = ["Одеса"]
var market_tax_rate: int = 5
var pending_export_goods: int = 0
var export_arrival_day: int = 0
var export_destination := ""
var export_payout: int = 0
var export_freight_cost: int = 0
var pending_china_import: int = 0
var china_import_arrival_day: int = 0
var china_import_total_cost: int = 0
var china_contract_active: bool = false
var selected_china_supplier := "standard"
var pending_china_supplier := ""
var pending_china_quality: float = 1.0
var raw_material_quality: float = 1.0
var selected_recipe := "daily"
var factory_upgrade_level: int = 0
var recipe_upgrade_levels: Dictionary = {"daily": 0, "premium": 0, "gift": 0}
var recipe_research_levels: Dictionary = {"daily": 0, "premium": 0, "gift": 0}
var production_today: int = 0
var sales_today: int = 0
var last_day_gross_revenue: int = 0
var last_day_tax: int = 0
var last_day_expenses: int = 0
var last_day_profit: int = 0
var lifetime_revenue: int = 0
var lifetime_tax: int = 0
var lifetime_expenses: int = 0
var lifetime_profit: int = 0
var finance_report_label: Label
var loan_status_label: Label
var loan_principal: int = 0
var loan_balance: int = 0
var loan_daily_payment: int = 0
var loan_days_remaining: int = 0
var loan_days_total: int = 0
var brand_name := "Northstar Beauty"
var brand_awareness: int = 10
var brand_campaign_days: int = 0
var brand_campaign_button: Button
var brand_awareness_label: Label
var rival_prices: Dictionary = {"CityMart": 72, "NovaTrade": 79, "MarketPro": 68}
var rival_market_shares: Dictionary = {"CityMart": 24, "NovaTrade": 18, "MarketPro": 15}
var rival_brand_strength: Dictionary = {"CityMart": 68, "NovaTrade": 76, "MarketPro": 62}
var customer_segments: Dictionary = {"budget": 45, "mainstream": 40, "premium": 15}
var company_name := "Northstar Group"
var selected_kind := "shop"
var selected_plot: int = -1
var buildings: Array = []
var plot_rows: int = 6
var land_status_label: Label
var world_view: Control
var cash_label: Label
var day_label: Label
var reputation_label: Label
var stock_label: Label
var workforce_label: Label
var assets_label: Label
var plot_status_label: Label
var tutorial_label: Label
var delivery_label: Label
var market_label: Label
var player_price_label: Label
var pricing_strategy_option: OptionButton
var pricing_strategies: Dictionary = {}
var marketing_label: Label
var rivals_label: Label
var city_option: OptionButton
var city_status_label: Label
var branch_status_label: Label
var network_status_label: Label
var export_status_label: Label
var china_import_status_label: Label
var china_supplier_option: OptionButton
var recipe_option: OptionButton
var production_status_label: Label
var brand_name_input: LineEdit
var message_label: Label
var company_label: Label
var building_buttons: Dictionary = {}
var supplier_buttons: Dictionary = {}
var stats_container: GridContainer
var side_panel: PanelContainer
var side_scroll: ScrollContainer
var body_container: BoxContainer
var root_container: VBoxContainer
var start_overlay: Control
var start_name_input: LineEdit
var start_continue_button: Button
var start_new_button: Button
var start_touch_debug: Label
var new_game_confirmation: ConfirmationDialog
var pending_company_name := ""

func _ready() -> void:
	buildings.resize(BASE_PLOT_COUNT)
	buildings.fill("")
	_load_game()
	var pending_config := ConfigFile.new()
	if pending_config.load(NEW_COMPANY_PATH) == OK:
		company_name = str(pending_config.get_value("new_game", "company_name", company_name))
		brand_name = str(pending_config.get_value("new_game", "brand_name", brand_name))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(NEW_COMPANY_PATH))
	buildings.resize(plot_rows * PLOT_COLUMNS)
	_build_interface()
	get_viewport().size_changed.connect(_adapt_layout)
	_adapt_layout()
	_refresh()
	_show_start_screen()

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#0b1422")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var root := VBoxContainer.new()
	root_container = root
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	root.add_theme_constant_override("margin_left", 18)
	root.add_theme_constant_override("margin_right", 18)
	root.add_theme_constant_override("margin_top", 14)
	root.add_theme_constant_override("margin_bottom", 14)
	add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	company_label = _label("BUSINESS EMPIRE  ·  " + company_name, 25, Color("#eff6ff"))
	company_label.add_theme_color_override("font_shadow_color", Color("#1d91a8"))
	company_label.add_theme_constant_override("shadow_offset_x", 1)
	company_label.add_theme_constant_override("shadow_offset_y", 2)
	header.add_child(company_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var day_caption := _label("ІГРОВИЙ ДЕНЬ", 11, Color("#8fa8c0"))
	header.add_child(day_caption)
	day_label = _label("ДЕНЬ %02d" % day, 18, Color("#f2c879"))
	day_label.add_theme_stylebox_override("normal", _panel_style())
	header.add_child(day_label)
	var stats := GridContainer.new()
	stats_container = stats
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 8)
	stats.add_theme_constant_override("v_separation", 6)
	root.add_child(stats)
	cash_label = _stat_card(stats, "КАПІТАЛ", "$10,000", Color("#50dda8"))
	stock_label = _stat_card(stats, "ТОВАРИ / СИРОВИНА", "0 / 0", Color("#e9f1fa"))
	reputation_label = _stat_card(stats, "РЕПУТАЦІЯ", "10 / 100", Color("#83b8ff"))
	workforce_label = _stat_card(stats, "КОМАНДА", "0", Color("#f2c879"))
	assets_label = _stat_card(stats, "БІЗНЕСИ", "0 / 36", Color("#b7a3ff"))
	delivery_label = _stat_card(stats, "ДОСТАВКА", "Немає", Color("#f2c879"))
	market_label = _stat_card(stats, "ЦІНА / ПОПИТ", "$75 / 70", Color("#50dda8"))
	var body := BoxContainer.new()
	body_container = body
	body.vertical = false
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)
	world_view = WorldViewScript.new()
	world_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	world_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_view.plot_selected.connect(_on_plot_selected)
	body.add_child(world_view)
	side_scroll = ScrollContainer.new()
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	side_scroll.custom_minimum_size = Vector2(300, 0)
	side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(side_scroll)
	var side := PanelContainer.new()
	side_panel = side
	side.custom_minimum_size = Vector2(300, 0)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_scroll.add_child(side)
	var side_box := VBoxContainer.new()
	side_box.add_theme_constant_override("separation", 9)
	side.add_child(side_box)
	side_box.add_child(_label("БУДІВНИЦТВО", 19, Color("#ffffff")))
	side_box.add_child(_label("ПЕРШІ КРОКИ", 14, Color("#f2c879")))
	tutorial_label = _label("", 12, Color("#c8d8e8"))
	tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(tutorial_label)
	side_box.add_child(_label("ЗЕМЕЛЬНА ЕКСПАНСІЯ", 15, Color("#ffffff")))
	land_status_label = _label("", 11, Color("#9fb1c7"))
	land_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(land_status_label)
	var expand_land_button := Button.new()
	expand_land_button.text = "Придбати наступну ділянку землі"
	expand_land_button.custom_minimum_size = Vector2(0, 42)
	expand_land_button.pressed.connect(_expand_land)
	side_box.add_child(expand_land_button)
	side_box.add_child(_label("Обери споруду, потім вільну ділянку.", 13, Color("#a9b9ca")))
	plot_status_label = _label("Ділянка не вибрана", 12, Color("#8bdcff"))
	plot_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(plot_status_label)
	for kind in ["shop", "warehouse", "factory", "office"]:
		var data: Dictionary = BUILDINGS[kind]
		var button := Button.new()
		button.text = "%s  ·  $%s" % [data.title, _money(data.cost)]
		button.custom_minimum_size = Vector2(0, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_building_chosen.bind(kind))
		side_box.add_child(button)
		building_buttons[kind] = button
	side_box.add_child(HSeparator.new())
	side_box.add_child(_label("ГЛОБАЛЬНА ЕКСПАНСІЯ", 15, Color("#ffffff")))
	city_option = OptionButton.new()
	city_option.custom_minimum_size = Vector2(0, 40)
	for city_name in CITY_MARKETS.keys():
		city_option.add_item("%s · %s" % [city_name, CITY_MARKETS[city_name].country])
	city_option.item_selected.connect(_on_market_selected)
	side_box.add_child(city_option)
	var unlock_city_button := Button.new()
	unlock_city_button.text = "Відкрити наступний ринок"
	unlock_city_button.custom_minimum_size = Vector2(0, 40)
	unlock_city_button.pressed.connect(_unlock_next_market)
	side_box.add_child(unlock_city_button)
	city_status_label = _label("", 11, Color("#9fb1c7"))
	city_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(city_status_label)
	side_box.add_child(_label("МЕРЕЖА МАГАЗИНІВ", 14, Color("#ffffff")))
	branch_status_label = _label("", 11, Color("#9fb1c7"))
	branch_auto_restock_button = Button.new()
	branch_auto_restock_button.custom_minimum_size = Vector2(0, 40)
	branch_auto_restock_button.pressed.connect(_toggle_branch_auto_restock)
	side_box.add_child(branch_auto_restock_button)
	branch_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(branch_status_label)
	network_status_label = _label("", 11, Color("#b9c9da"))
	network_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(network_status_label)
	branch_destination_option = OptionButton.new()
	branch_destination_option.custom_minimum_size = Vector2(0, 38)
	side_box.add_child(branch_destination_option)
	var send_branch_goods_button := Button.new()
	send_branch_goods_button.text = "Відправити 10 од. в інший магазин"
	send_branch_goods_button.custom_minimum_size = Vector2(0, 40)
	send_branch_goods_button.pressed.connect(_send_branch_shipment)
	side_box.add_child(send_branch_goods_button)
	branch_status_detail_label = _label("", 11, Color("#9fb1c7"))
	branch_status_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(branch_status_detail_label)
	side_box.add_child(_label("ВЛАСНИЙ АВТОПАРК", 14, Color("#ffffff")))
	var buy_truck_button := Button.new()
	buy_truck_button.text = "Придбати вантажівку · $3,500"
	buy_truck_button.custom_minimum_size = Vector2(0, 40)
	buy_truck_button.pressed.connect(_buy_truck)
	side_box.add_child(buy_truck_button)
	var hire_driver_button := Button.new()
	hire_driver_button.text = "Найняти водія · $500"
	hire_driver_button.custom_minimum_size = Vector2(0, 40)
	hire_driver_button.pressed.connect(_hire_driver)
	side_box.add_child(hire_driver_button)
	fleet_status_label = _label("", 11, Color("#9fb1c7"))
	fleet_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(fleet_status_label)
	var open_branch_button := Button.new()
	open_branch_button.text = "Відкрити магазин у місті · $2,500"
	open_branch_button.custom_minimum_size = Vector2(0, 40)
	open_branch_button.pressed.connect(_open_city_branch)
	side_box.add_child(open_branch_button)
	var stock_branch_button := Button.new()
	stock_branch_button.text = "Поставити 10 товарів у магазин"
	stock_branch_button.custom_minimum_size = Vector2(0, 40)
	stock_branch_button.pressed.connect(_stock_city_branch)
	side_box.add_child(stock_branch_button)
	var hire_branch_button := Button.new()
	hire_branch_button.text = "Найняти продавця · $700"
	hire_branch_button.custom_minimum_size = Vector2(0, 40)
	hire_branch_button.pressed.connect(_hire_branch_worker)
	side_box.add_child(hire_branch_button)
	var export_button := Button.new()
	export_button.text = "Експортувати 10 од. на цей ринок"
	export_button.custom_minimum_size = Vector2(0, 42)
	export_button.pressed.connect(_start_export)
	side_box.add_child(export_button)
	export_status_label = _label("Експорт: немає активних відправлень", 11, Color("#9fb1c7"))
	export_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(export_status_label)
	side_box.add_child(HSeparator.new())
	side_box.add_child(_label("ОПЕРАЦІЇ", 16, Color("#ffffff")))
	side_box.add_child(_label("ФІНАНСОВИЙ ЗВІТ", 14, Color("#ffffff")))
	finance_report_label = _label("", 12, Color("#b9c9da"))
	finance_report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(finance_report_label)
	side_box.add_child(_label("БАНКІВСЬКЕ ФІНАНСУВАННЯ", 14, Color("#ffffff")))
	var loan_small_button := Button.new()
	loan_small_button.text = "Кредит $5,000 · 12% · 20 днів"
	loan_small_button.custom_minimum_size = Vector2(0, 38)
	loan_small_button.pressed.connect(_take_loan.bind(5000))
	side_box.add_child(loan_small_button)
	var loan_large_button := Button.new()
	loan_large_button.text = "Кредит $15,000 · 12% · 20 днів"
	loan_large_button.custom_minimum_size = Vector2(0, 38)
	loan_large_button.pressed.connect(_take_loan.bind(15000))
	side_box.add_child(loan_large_button)
	loan_status_label = _label("", 11, Color("#9fb1c7"))
	loan_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(loan_status_label)
	side_box.add_child(_label("ЦІНОУТВОРЕННЯ", 15, Color("#ffffff")))
	var price_row := HBoxContainer.new()
	var lower_price := Button.new()
	lower_price.text = "− $5"
	lower_price.custom_minimum_size = Vector2(0, 38)
	lower_price.pressed.connect(_change_player_price.bind(-5))
	price_row.add_child(lower_price)
	player_price_label = _label("$%d" % player_price, 17, Color("#50dda8"))
	player_price_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_row.add_child(player_price_label)
	var raise_price := Button.new()
	raise_price.text = "+ $5"
	raise_price.custom_minimum_size = Vector2(0, 38)
	raise_price.pressed.connect(_change_player_price.bind(5))
	price_row.add_child(raise_price)
	side_box.add_child(price_row)
	pricing_strategy_option = OptionButton.new()
	pricing_strategy_option.custom_minimum_size = Vector2(0, 38)
	pricing_strategy_option.add_item("Ручна ціна", 0)
	pricing_strategy_option.add_item("За ціною ринку", 1)
	pricing_strategy_option.add_item("Конкурентна · −$5", 2)
	pricing_strategy_option.add_item("Преміум · +$5", 3)
	pricing_strategy_option.item_selected.connect(_on_pricing_strategy_selected)
	side_box.add_child(pricing_strategy_option)
	var marketing_button := Button.new()
	marketing_button.text = "Реклама · $300 / 3 дні"
	marketing_button.custom_minimum_size = Vector2(0, 40)
	marketing_button.pressed.connect(_launch_marketing)
	side_box.add_child(marketing_button)
	marketing_label = _label("Реклама не активна", 11, Color("#9fb1c7"))
	side_box.add_child(marketing_label)
	side_box.add_child(HSeparator.new())
	side_box.add_child(_label("КОНКУРЕНТИ", 15, Color("#ffffff")))
	rivals_label = _label("", 12, Color("#b9c9da"))
	rivals_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(rivals_label)
	side_box.add_child(HSeparator.new())
	side_box.add_child(_label("ПОСТАЧАЛЬНИКИ · 25 ОД.", 13, Color("#9fb1c7")))
	for supplier_id in ["local", "regional", "global"]:
		var supplier: Dictionary = SUPPLIERS[supplier_id]
		var supplier_button := Button.new()
		supplier_button.text = "%s · $%s · %d дн." % [supplier.title, _money(supplier.price), supplier.days]
		supplier_button.custom_minimum_size = Vector2(0, 40)
		supplier_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		supplier_button.pressed.connect(_order_materials.bind(supplier_id))
		side_box.add_child(supplier_button)
		supplier_buttons[supplier_id] = supplier_button
	auto_procurement_button = Button.new()
	auto_procurement_button.custom_minimum_size = Vector2(0, 40)
	auto_procurement_button.pressed.connect(_toggle_auto_procurement)
	side_box.add_child(auto_procurement_button)
	side_box.add_child(HSeparator.new())
	side_box.add_child(HSeparator.new())
	side_box.add_child(_label("ВИРОБНИЦТВО ТА БРЕНД", 14, Color("#ffffff")))
	brand_name_input = LineEdit.new()
	brand_name_input.text = brand_name
	brand_name_input.placeholder_text = "Назва власного бренду"
	brand_name_input.custom_minimum_size = Vector2(0, 38)
	side_box.add_child(brand_name_input)
	var apply_brand_button := Button.new()
	apply_brand_button.text = "Зберегти назву бренду"
	apply_brand_button.custom_minimum_size = Vector2(0, 36)
	apply_brand_button.pressed.connect(_apply_brand_name)
	side_box.add_child(apply_brand_button)
	brand_campaign_button = Button.new()
	brand_campaign_button.text = "Кампанія бренду · $1,200 / 5 днів"
	brand_campaign_button.custom_minimum_size = Vector2(0, 40)
	brand_campaign_button.pressed.connect(_launch_brand_campaign)
	side_box.add_child(brand_campaign_button)
	brand_awareness_label = _label("", 11, Color("#9fb1c7"))
	side_box.add_child(brand_awareness_label)
	recipe_option = OptionButton.new()
	recipe_option.custom_minimum_size = Vector2(0, 38)
	for recipe_id in PRODUCT_RECIPES.keys():
		recipe_option.add_item(str(PRODUCT_RECIPES[recipe_id].title))
	recipe_option.item_selected.connect(_on_recipe_selected)
	side_box.add_child(recipe_option)
	var line_upgrade_button := Button.new()
	line_upgrade_button.text = "Модернізувати лінію продукту · від $2,500"
	line_upgrade_button.custom_minimum_size = Vector2(0, 40)
	line_upgrade_button.pressed.connect(_upgrade_product_line)
	side_box.add_child(line_upgrade_button)
	var research_button := Button.new()
	research_button.text = "Дослідження продукту · від $1,800"
	research_button.custom_minimum_size = Vector2(0, 40)
	research_button.pressed.connect(_research_product)
	side_box.add_child(research_button)
	var upgrade_factory_button := Button.new()
	upgrade_factory_button.text = "Модернізувати фабрики · $1,500"
	upgrade_factory_button.custom_minimum_size = Vector2(0, 40)
	upgrade_factory_button.pressed.connect(_upgrade_factories)
	side_box.add_child(upgrade_factory_button)
	production_status_label = _label("", 11, Color("#9fb1c7"))
	production_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(production_status_label)
	side_box.add_child(_label("ІМПОРТ ІЗ КИТАЮ", 14, Color("#ffffff")))
	china_supplier_option = OptionButton.new()
	china_supplier_option.custom_minimum_size = Vector2(0, 38)
	for supplier_id in CHINA_SUPPLIERS.keys():
		var supplier_data: Dictionary = CHINA_SUPPLIERS[supplier_id]
		china_supplier_option.add_item("%s · $%d · %d дн." % [supplier_data.title, supplier_data.goods + supplier_data.freight, supplier_data.days])
	china_supplier_option.item_selected.connect(_on_china_supplier_selected)
	side_box.add_child(china_supplier_option)
	var china_contract_button := Button.new()
	china_contract_button.text = "Укласти контракт · $800"
	china_contract_button.custom_minimum_size = Vector2(0, 38)
	china_contract_button.pressed.connect(_sign_china_contract)
	side_box.add_child(china_contract_button)
	var china_import_button := Button.new()
	china_import_button.text = "Замовити 25 од. із Китаю"
	china_import_button.custom_minimum_size = Vector2(0, 42)
	china_import_button.pressed.connect(_order_china_import)
	side_box.add_child(china_import_button)
	china_import_status_label = _label("", 11, Color("#9fb1c7"))
	china_import_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(china_import_status_label)
	var worker_button := Button.new()
	worker_button.text = "Найняти працівника · $700"
	worker_button.custom_minimum_size = Vector2(0, 42)
	worker_button.pressed.connect(_hire_worker)
	side_box.add_child(worker_button)
	var technician_button := Button.new()
	technician_button.text = "Найняти технолога · $900"
	technician_button.custom_minimum_size = Vector2(0, 40)
	technician_button.pressed.connect(_hire_technician)
	side_box.add_child(technician_button)
	var sales_manager_button := Button.new()
	sales_manager_button.text = "Найняти менеджера продажів · $800"
	sales_manager_button.custom_minimum_size = Vector2(0, 40)
	sales_manager_button.pressed.connect(_hire_sales_manager)
	side_box.add_child(sales_manager_button)
	message_label = _label("Обрано: Магазин. Натисни на вільну клітинку.", 13, Color("#b9c9da"))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side_box.add_child(message_label)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_box.add_child(fill)
	var finish := Button.new()
	finish.text = "▶  ЗАВЕРШИТИ ДЕНЬ"
	finish.custom_minimum_size = Vector2(0, 54)
	finish.add_theme_color_override("font_color", Color.WHITE)
	finish.add_theme_stylebox_override("normal", _button_style(Color("#13865e")))
	finish.add_theme_stylebox_override("hover", _button_style(Color("#19a873")))
	finish.pressed.connect(_finish_day)
	side_box.add_child(finish)
	var save_button := Button.new()
	save_button.text = "ЗБЕРЕГТИ ГРУ"
	save_button.custom_minimum_size = Vector2(0, 42)
	save_button.pressed.connect(_on_save_pressed)
	side_box.add_child(save_button)


func _show_start_screen() -> void:
	start_overlay = Control.new()
	start_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	start_overlay.z_index = 100
	start_overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(start_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.025, 0.055, 0.09, 0.94)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	start_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	start_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 0)
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := _label("BUSINESS EMPIRE", 27, Color("#f3f7ff"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var subtitle := _label("ПОБУДУЙ СВОЮ БІЗНЕС-ІМПЕРІЮ", 12, Color("#8bdcff"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	var intro := _label("Від першого магазину до міжнародної мережі.\nТвоя стратегія — твої правила.", 13, Color("#c3d2e2"))
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(intro)
	var name_caption := _label("НАЗВА КОМПАНІЇ", 11, Color("#9fb1c7"))
	content.add_child(name_caption)
	start_name_input = LineEdit.new()
	start_name_input.text = company_name
	start_name_input.placeholder_text = "Наприклад, Northstar Group"
	start_name_input.custom_minimum_size = Vector2(0, 44)
	content.add_child(start_name_input)
	var continue_button := Button.new()
	start_continue_button = continue_button
	continue_button.text = "ПРОДОВЖИТИ ГРУ"
	continue_button.custom_minimum_size = Vector2(0, 48)
	continue_button.disabled = not FileAccess.file_exists(SAVE_PATH)
	continue_button.focus_mode = Control.FOCUS_NONE
	continue_button.pressed.connect(_continue_game)
	content.add_child(continue_button)
	var new_button := Button.new()
	start_new_button = new_button
	new_button.text = "СТВОРИТИ НОВУ КОМПАНІЮ"
	new_button.custom_minimum_size = Vector2(0, 48)
	new_button.add_theme_stylebox_override("normal", _button_style(Color("#13865e")))
	new_button.add_theme_stylebox_override("hover", _button_style(Color("#19a873")))
	new_button.focus_mode = Control.FOCUS_NONE
	new_button.pressed.connect(_request_new_company)
	content.add_child(new_button)
	var footnote := _label("Автозбереження прогресу на цьому пристрої", 10, Color("#8194aa"))
	footnote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(footnote)
	new_game_confirmation = ConfirmationDialog.new()
	new_game_confirmation.title = "Нова компанія"
	new_game_confirmation.dialog_text = "Поточне збереження буде замінено. Створити нову компанію?"
	new_game_confirmation.confirmed.connect(_create_new_company)
	start_overlay.add_child(new_game_confirmation)
	start_touch_debug = _label("Очікую дотик…", 10, Color("#ffcf75"))
	start_touch_debug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_touch_debug.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	start_touch_debug.offset_top = -28
	start_touch_debug.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_overlay.add_child(start_touch_debug)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(start_overlay) or not start_overlay.is_visible_in_tree():
		return
	var press_position := Vector2(-1, -1)
	if event is InputEventScreenTouch and event.pressed:
		press_position = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		press_position = event.position
	if press_position.x < 0.0:
		return
	if is_instance_valid(start_touch_debug):
		start_touch_debug.text = "ДОТИК ОТРИМАНО: %.0f, %.0f" % [press_position.x, press_position.y]
	if is_instance_valid(start_new_button) and start_new_button.get_global_rect().has_point(press_position):
		if is_instance_valid(start_touch_debug):
			start_touch_debug.text += " · НОВА КОМПАНІЯ"
		_request_new_company()
		get_viewport().set_input_as_handled()
	elif is_instance_valid(start_continue_button) and not start_continue_button.disabled and start_continue_button.get_global_rect().has_point(press_position):
		if is_instance_valid(start_touch_debug):
			start_touch_debug.text += " · ПРОДОВЖИТИ"
		_continue_game()
		get_viewport().set_input_as_handled()
	else:
		if is_instance_valid(start_touch_debug):
			start_touch_debug.text += " · ПОЗА КНОПКАМИ"

func _continue_game() -> void:
	if is_instance_valid(start_overlay):
		start_overlay.queue_free()

func _request_new_company() -> void:
	pending_company_name = start_name_input.text.strip_edges().left(28)
	if pending_company_name.is_empty():
		pending_company_name = "Northstar Group"
	if FileAccess.file_exists(SAVE_PATH):
		new_game_confirmation.popup_centered()
	else:
		_create_new_company()

func _create_new_company() -> void:
	var new_config := ConfigFile.new()
	new_config.set_value("new_game", "company_name", pending_company_name)
	new_config.set_value("new_game", "brand_name", pending_company_name + " Beauty")
	var pending_error := new_config.save(NEW_COMPANY_PATH)
	if pending_error != OK:
		if is_instance_valid(message_label):
			message_label.text = "Не вдалося створити нову компанію. Код: %d" % pending_error
		return
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	get_tree().reload_current_scene()

func _adapt_layout() -> void:
	var viewport_size := get_viewport_rect().size
	var portrait := viewport_size.x < viewport_size.y
	var compact := viewport_size.x < 1050.0 or viewport_size.y < 650.0
	if is_instance_valid(body_container):
		body_container.vertical = portrait
		body_container.add_theme_constant_override("separation", 8 if compact else 12)
	if is_instance_valid(stats_container):
		stats_container.columns = 2 if portrait else (4 if compact else 7)
		stats_container.add_theme_constant_override("h_separation", 5 if compact else 10)
		stats_container.add_theme_constant_override("v_separation", 5 if compact else 8)
	if is_instance_valid(side_scroll):
		side_scroll.custom_minimum_size = Vector2(0, 360) if portrait else Vector2(285 if compact else 310, 0)
		side_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL if portrait else Control.SIZE_SHRINK_END
		side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if is_instance_valid(side_panel):
		side_panel.custom_minimum_size = Vector2(0, 0) if portrait else Vector2(285 if compact else 310, 0)
		side_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if is_instance_valid(world_view):
		if portrait:
			world_view.custom_minimum_size = Vector2(0, clampf(viewport_size.y * 0.42, 250.0, 390.0))
			world_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			world_view.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		else:
			world_view.custom_minimum_size = Vector2(360, 250) if compact else Vector2(560, 430)
			world_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			world_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if is_instance_valid(root_container):
		root_container.add_theme_constant_override("separation", 5 if compact else 10)
		root_container.add_theme_constant_override("margin_left", 7 if compact else 18)
		root_container.add_theme_constant_override("margin_right", 7 if compact else 18)
		root_container.add_theme_constant_override("margin_top", 6 if compact else 14)
		root_container.add_theme_constant_override("margin_bottom", 6 if compact else 14)
	if is_instance_valid(company_label):
		company_label.add_theme_font_size_override("font_size", 15 if portrait else (18 if compact else 25))
	if is_instance_valid(day_label):
		day_label.add_theme_font_size_override("font_size", 14 if compact else 18)
	if is_instance_valid(message_label):
		message_label.add_theme_font_size_override("font_size", 11 if compact else 13)

func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _stat_card(parent: GridContainer, title: String, value: String, value_color: Color) -> Label:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(0, 66)
	var card_style := _panel_style()
	card_style.border_color = value_color.darkened(0.35)
	card_style.set_border_width(SIDE_LEFT, 3)
	card_style.bg_color = Color("#122238")
	panel.add_theme_stylebox_override("panel", card_style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	panel.add_child(box)
	var title_label := _label(title, 10, Color("#91a7bd"))
	title_label.add_theme_font_size_override("font_size", 10)
	box.add_child(title_label)
	var value_label := _label(value, 21, value_color)
	value_label.add_theme_color_override("font_shadow_color", value_color.darkened(0.65))
	box.add_child(value_label)
	return value_label

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14253a")
	style.border_color = Color("#304761")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(9)
	style.content_margin_left = 8
	style.content_margin_right = 8
	return style

func _on_building_chosen(kind: String) -> void:
	selected_kind = kind
	var data: Dictionary = BUILDINGS[kind]
	message_label.text = "Обрано: %s. Вартість $%s. Тепер натисни на вільну ділянку." % [data.title, _money(data.cost)]
	_refresh_buttons()

func _expand_land() -> void:
	if plot_rows >= MAX_PLOT_ROWS:
		message_label.text = "Територію вже розширено до максимального розміру."
		return
	var cost := int(LAND_ROW_COSTS[plot_rows - 6])
	if cash < cost:
		message_label.text = "Для придбання наступних 6 ділянок потрібно $%s." % _money(cost)
		return
	cash -= cost
	plot_rows += 1
	buildings.resize(plot_rows * PLOT_COLUMNS)
	for i in range(BASE_PLOT_COUNT, buildings.size()):
		if buildings[i] == null:
			buildings[i] = ""
	message_label.text = "Придбано 6 нових земельних ділянок. Тепер доступно %d місць для будівництва." % buildings.size()
	_update_world()
	_refresh()
	_save_game()

func _update_plot_status() -> void:
	if not is_instance_valid(plot_status_label):
		return
	if selected_plot < 0 or selected_plot >= buildings.size():
		plot_status_label.text = "Ділянка не вибрана"
		return
	var plot_row := int(selected_plot / PLOT_COLUMNS) + 1
	var plot_column := selected_plot % PLOT_COLUMNS + 1
	var occupancy := "зайнята · %s" % str(BUILDINGS.get(str(buildings[selected_plot]), {}).get("title", "будівля")) if buildings[selected_plot] != "" else "вільна"
	plot_status_label.text = "Ділянка #%d · ряд %d, місце %d · %s" % [selected_plot + 1, plot_row, plot_column, occupancy]

func _on_plot_selected(index: int) -> void:
	if index < 0 or index >= buildings.size():
		return
	selected_plot = index
	_update_plot_status()
	if buildings[index] != "":
		var occupied_kind := str(buildings[index])
		var occupied_data: Dictionary = BUILDINGS.get(occupied_kind, {})
		var occupied_title := str(occupied_data.get("title", "Будівля"))
		var daily_expense := int(occupied_data.get("expense", 0))
		var daily_income := int(occupied_data.get("income", 0))
		message_label.text = "%s · ділянка #%d · утримання $%s/день · базовий дохід $%s/день. Обери вільну ділянку для нового будівництва." % [occupied_title, index + 1, _money(daily_expense), _money(daily_income)]
		return
	if selected_kind == "":
		message_label.text = "Спочатку обери споруду праворуч."
		return
	var data: Dictionary = BUILDINGS[selected_kind]
	var cost: int = data.cost
	if cash < cost:
		message_label.text = "Недостатньо коштів для будівництва."
		return
	cash -= cost
	buildings[index] = selected_kind
	_update_plot_status()
	message_label.text = "Побудовано: %s. Обери наступну споруду або заверши день." % data.title
	_update_world()
	_refresh()
	_save_game()

func _take_loan(amount: int) -> void:
	if loan_balance > 0:
		message_label.text = "Спочатку погаси поточний кредит."
		return
	if amount != 5000 and amount != 15000:
		message_label.text = "Недоступна сума кредиту."
		return
	const TERM_DAYS := 20
	const INTEREST_PERCENT := 12
	loan_principal = amount
	loan_balance = int(ceil(float(amount) * (1.0 + float(INTEREST_PERCENT) / 100.0)))
	loan_days_total = TERM_DAYS
	loan_days_remaining = TERM_DAYS
	loan_daily_payment = int(ceil(float(loan_balance) / float(TERM_DAYS)))
	cash += amount
	message_label.text = "Банк видав кредит $%s. Загальне погашення $%s за %d днів." % [_money(amount), _money(loan_balance), TERM_DAYS]
	_refresh()
	_save_game()

func _network_summary() -> String:
	var open_count := 0
	var total_stock := 0
	var total_workers := 0
	var daily_cost := 0
	var lines: Array[String] = []
	for city_variant in CITY_MARKETS.keys():
		var city_name := str(city_variant)
		var branch: Dictionary = _get_city_branch(city_name)
		if not bool(branch.get("open", false)):
			continue
		open_count += 1
		var stock := int(branch.get("stock", 0))
		var branch_workers := int(branch.get("workers", 0))
		total_stock += stock
		total_workers += branch_workers
		daily_cost += 100 + branch_workers * 50
		var restock_mark := " · авто" if bool(branch_auto_restock.get(city_name, false)) else ""
		var today_sold := int(branch.get("last_day_sold", 0))
		var customer_satisfaction := int(branch.get("customer_satisfaction", 65))
		var city_revenue := int(branch.get("lifetime_revenue", 0))
		var branch_profit := int(branch.get("last_day_profit", 0))
		lines.append("%s: запас %d · продажі %d · лояльність %d%% · виручка $%s · результат %s$%s%s" % [city_name, stock, today_sold, customer_satisfaction, _money(city_revenue), "+" if branch_profit >= 0 else "-", _money(absi(branch_profit)), restock_mark])
	if open_count == 0:
		return "Мережа ще не має відкритих магазинів."
	return "МЕРЕЖА: %d магазинів · %d товарів · %d продавців · $%s/день\n%s" % [open_count, total_stock, total_workers, _money(daily_cost), "\n".join(lines)]

func _season_profile() -> Dictionary:
	# Each market moves through a compact four-season cycle; city offsets prevent identical global timing.
	var city_offset := CITY_MARKETS.keys().find(selected_market) % 4
	var season_index := int(floor(float((day + city_offset * 3) % 12) / 3.0))
	var seasons := [
		{"name": "Весна", "demand": 1.05, "price": 1},
		{"name": "Літо", "demand": 0.92, "price": -1},
		{"name": "Осінь", "demand": 1.12, "price": 2},
		{"name": "Зима", "demand": 0.96, "price": 0}
	]
	return seasons[season_index]

func _product_quality_score(recipe_id: String = "") -> int:
	var quality_recipe := recipe_id if recipe_id != "" and PRODUCT_RECIPES.has(recipe_id) else selected_recipe
	var line_level := int(recipe_upgrade_levels.get(quality_recipe, 0))
	var research_level := int(recipe_research_levels.get(quality_recipe, 0))
	return clampi(int(round(70.0 + (raw_material_quality - 1.0) * 45.0 + line_level * 5.0 + research_level * 6.0)), 40, 100)

func _customer_segment_fit(product_quality: int, product_price: int = -1) -> float:
	# City customer mix: value, mainstream and premium shoppers.
	var budget_share := float(customer_segments.get("budget", 45)) / 100.0
	var mainstream_share := float(customer_segments.get("mainstream", 40)) / 100.0
	var premium_share := float(customer_segments.get("premium", 15)) / 100.0
	var effective_price := product_price if product_price >= 0 else player_price
	var price_position := float(effective_price - market_price)
	var budget_fit := clampf(1.0 - price_position / 70.0, 0.35, 1.25)
	var mainstream_fit := clampf(1.0 - absf(price_position) / 100.0, 0.55, 1.05)
	var premium_fit := clampf(0.75 + float(product_quality - 60) / 100.0 + maxf(price_position, 0.0) / 150.0, 0.45, 1.25)
	return clampf(budget_share * budget_fit + mainstream_share * mainstream_fit + premium_share * premium_fit, 0.60, 1.15)

func _simulate_city_branch_sales(branch: Dictionary) -> Dictionary:
	var sales_capacity := 8 + int(branch.get("workers", 0)) + sales_managers * 2
	var season: Dictionary = _season_profile()
	var demand_factor := clampf(float(market_demand) / 70.0 * float(season.demand), 0.15, 1.35)
	var rival_average_price := _rival_average_price()
	var reputation_factor := clampf(0.90 + float(reputation) / 500.0, 0.90, 1.10)
	var rival_brand_average := 0.0
	for rival_name in RIVAL_NAMES:
		rival_brand_average += float(rival_brand_strength.get(rival_name, 60))
	rival_brand_average /= float(RIVAL_NAMES.size())
	var brand_competition_factor := clampf(1.05 - rival_brand_average / 500.0, 0.82, 1.02)
	var customer_satisfaction := int(branch.get("customer_satisfaction", 65))
	var loyalty_factor := clampf(0.80 + float(customer_satisfaction) / 250.0, 0.85, 1.20)
	var product_stock: Dictionary = (branch.get("product_stock", {"daily": int(branch.get("stock", 0)), "premium": 0, "gift": 0}) as Dictionary).duplicate(true)
	var product_prices: Dictionary = (branch.get("product_prices", {}) as Dictionary).duplicate(true)
	var product_sales: Dictionary = (branch.get("product_sales", {}) as Dictionary).duplicate(true)
	var total_sold := 0
	var total_revenue := 0
	var satisfaction_change := 0
	for recipe_variant in PRODUCT_RECIPES.keys():
		var recipe_id := str(recipe_variant)
		var recipe: Dictionary = PRODUCT_RECIPES[recipe_id]
		var product_price := int(product_prices.get(recipe_id, recipe.suggested_price))
		var price_factor := clampf(1.2 - float(product_price - market_price) / 100.0, 0.30, 1.20)
		var competitive_factor := clampf(1.0 - float(product_price - rival_average_price) / 120.0, 0.45, 1.15)
		var product_quality := _product_quality_score(recipe_id)
		var quality_factor := clampf(0.90 + float(product_quality - 70) / 300.0, 0.80, 1.10)
		var own_brand_factor := clampf(0.90 + float(brand_awareness) / 500.0, 0.90, 1.10)
		var segment_factor := _customer_segment_fit(product_quality, product_price)
		var effective_sales := int(floor(float(sales_capacity) * price_factor * demand_factor * competitive_factor * reputation_factor * loyalty_factor * quality_factor * brand_competition_factor * segment_factor * own_brand_factor))
		var available_stock := int(product_stock.get(recipe_id, 0))
		var city_sold := mini(available_stock, effective_sales)
		product_stock[recipe_id] = available_stock - city_sold
		product_sales[recipe_id] = {
			"last_day_sold": city_sold,
			"last_day_revenue": city_sold * product_price,
			"lifetime_sold": int(product_sales.get(recipe_id, {}).get("lifetime_sold", 0)) + city_sold,
			"lifetime_revenue": int(product_sales.get(recipe_id, {}).get("lifetime_revenue", 0)) + city_sold * product_price
		}
		total_sold += city_sold
		total_revenue += city_sold * product_price
		if city_sold > 0:
			if product_price <= market_price:
				satisfaction_change += 1
			elif product_price >= market_price + 12:
				satisfaction_change -= 2
			if product_quality >= 85:
				satisfaction_change += 1
			elif product_quality < 55:
				satisfaction_change -= 1
	if total_sold == 0:
		satisfaction_change -= 2
	branch["customer_satisfaction"] = clampi(customer_satisfaction + clampi(satisfaction_change, -3, 3), 10, 100)
	branch["product_stock"] = product_stock
	branch["product_prices"] = product_prices
	branch["product_sales"] = product_sales
	branch["stock"] = int(product_stock.get("daily", 0)) + int(product_stock.get("premium", 0)) + int(product_stock.get("gift", 0))
	return {"sold": total_sold, "revenue": total_revenue, "product_sales": product_sales}

func _simulate_retail_network() -> Dictionary:
	var total_sold := 0
	var total_gross := 0
	var total_tax := 0
	var total_branch_expenses := 0
	var original_market := selected_market
	for city_variant in CITY_MARKETS.keys():
		var city_name := str(city_variant)
		if not unlocked_markets.has(city_name):
			continue
		var branch: Dictionary = _get_city_branch(city_name)
		if not bool(branch.get("open", false)):
			continue
		selected_market = city_name
		_load_selected_market_state()
		market_tax_rate = int(CITY_MARKETS[city_name].tax)
		_apply_pricing_strategy()
		var branch_workers := int(branch.get("workers", 0))
		total_branch_expenses += 100 + branch_workers * 50
		var sales_result: Dictionary = _simulate_city_branch_sales(branch)
		var city_sold := int(sales_result.sold)
		city_branches[city_name] = branch
		var city_gross := int(sales_result.revenue)
		var city_tax := int(round(float(city_gross) * float(market_tax_rate) / 100.0))
		branch["last_day_sold"] = city_sold
		branch["last_day_satisfaction"] = int(branch.get("customer_satisfaction", 65))
		branch["last_day_revenue"] = city_gross
		branch["last_day_tax"] = city_tax
		var branch_daily_cost := 100 + branch_workers * 50
		var branch_day_profit := city_gross - city_tax - branch_daily_cost
		branch["last_day_profit"] = branch_day_profit
		branch["lifetime_sold"] = int(branch.get("lifetime_sold", 0)) + city_sold
		branch["lifetime_revenue"] = int(branch.get("lifetime_revenue", 0)) + city_gross
		branch["lifetime_tax"] = int(branch.get("lifetime_tax", 0)) + city_tax
		branch["lifetime_profit"] = int(branch.get("lifetime_profit", 0)) + branch_day_profit
		city_branches[city_name] = branch
		total_sold += city_sold
		total_gross += city_gross
		total_tax += city_tax
		_update_market()
		_store_selected_market_state()
	selected_market = original_market
	_load_selected_market_state()
	market_tax_rate = int(CITY_MARKETS[selected_market].tax)
	return {"sold": total_sold, "gross": total_gross, "tax": total_tax, "expenses": total_branch_expenses}

func _finish_day() -> void:
	_apply_pricing_strategy()
	var income := 0
	var expenses := workers * 50 + technicians * 70 + sales_managers * 60 + trucks * 35 + drivers * 50
	var loan_payment := mini(loan_daily_payment, loan_balance) if loan_balance > 0 else 0
	expenses += loan_payment
	var produced := 0
	var production_cost_today := 0
	var sold := 0
	var factories := 0
	var shops := 0
	for kind in buildings:
		if kind == "":
			continue
		var data: Dictionary = BUILDINGS[kind]
		expenses += int(data.expense)
		if kind == "factory":
			factories += 1
			expenses += factory_upgrade_level * 40
		elif kind == "shop":
			shops += 1
	# Selected recipe determines how many raw-material units each product consumes.
	var recipe: Dictionary = PRODUCT_RECIPES[selected_recipe]
	var line_level := int(recipe_upgrade_levels.get(selected_recipe, 0))
	var batches_per_factory := int(floor(float(5 + workers * 2 + technicians * 3) * (1.0 + float(factory_upgrade_level) * 0.25) * (1.0 + float(line_level) * 0.15)))
	var total_batches := factories * batches_per_factory
	var material_per_batch := int(recipe.materials)
	var output_per_batch := int(recipe.output)
	var possible_batches := int(floor(float(raw_materials) / float(material_per_batch)))
	var quality_batches := int(floor(float(total_batches) * raw_material_quality))
	var completed_batches := mini(possible_batches, quality_batches)
	produced = completed_batches * output_per_batch
	production_cost_today = completed_batches * (material_per_batch * int(round(raw_material_unit_cost)) + int(recipe.processing_cost))
	expenses += production_cost_today
	production_today = produced
	raw_materials -= completed_batches * material_per_batch
	product_inventory[selected_recipe] = int(product_inventory.get(selected_recipe, 0)) + produced
	finished_goods += produced
	# Every open city branch trades during each in-game day.
	if brand_campaign_days > 0:
		brand_awareness = mini(100, brand_awareness + 2)
		brand_campaign_days -= 1
	var retail_result: Dictionary = _simulate_retail_network()
	sold = int(retail_result.get("sold", 0))
	sales_today = sold
	var gross_income := int(retail_result.get("gross", 0))
	var tax_amount := int(retail_result.get("tax", 0))
	expenses += int(retail_result.get("expenses", 0))
	income = gross_income - tax_amount
	var result := income - expenses
	if loan_payment > 0:
		loan_balance = maxi(0, loan_balance - loan_payment)
		loan_days_remaining = maxi(0, loan_days_remaining - 1)
		if loan_balance == 0:
			loan_daily_payment = 0
			loan_days_remaining = 0
	last_day_gross_revenue = gross_income
	last_day_tax = tax_amount
	last_day_expenses = expenses
	last_day_profit = result
	lifetime_revenue += gross_income
	lifetime_tax += tax_amount
	lifetime_expenses += expenses
	lifetime_profit += result
	cash += result
	day += 1
	var delivery_message := ""
	if pending_materials > 0 and day >= materials_arrival_day:
		var delivered_units := pending_materials
		var old_stock_value := float(raw_materials) * raw_material_unit_cost
		raw_material_unit_cost = (old_stock_value + float(delivered_units) * pending_material_unit_cost) / float(maxi(1, raw_materials + delivered_units))
		raw_materials += delivered_units
		delivery_message = " Доставка прибула: +%d сировини." % pending_materials
		pending_materials = 0
		pending_material_unit_cost = 0.0
		materials_arrival_day = 0
		pending_supplier = ""
	if pending_export_goods > 0 and day >= export_arrival_day:
		cash += export_payout
		delivery_message += " Експорт до %s завершено: +$%s за %d од." % [export_destination, _money(export_payout), pending_export_goods]
		pending_export_goods = 0
		export_arrival_day = 0
		export_destination = ""
		export_payout = 0
		export_freight_cost = 0
	if branch_shipment_units > 0 and day >= branch_shipment_arrival_day:
		var destination_branch := _get_city_branch(branch_shipment_destination)
		var destination_stock: Dictionary = (destination_branch.get("product_stock", {"daily": int(destination_branch.get("stock", 0)), "premium": 0, "gift": 0}) as Dictionary).duplicate(true)
		destination_stock[branch_shipment_product] = int(destination_stock.get(branch_shipment_product, 0)) + branch_shipment_units
		destination_branch["product_stock"] = destination_stock
		destination_branch["stock"] = int(destination_stock.get("daily", 0)) + int(destination_stock.get("premium", 0)) + int(destination_stock.get("gift", 0))
		city_branches[branch_shipment_destination] = destination_branch
		delivery_message += " Власний магазин у %s отримав %d од. товару." % [branch_shipment_destination, branch_shipment_units]
		branch_shipment_units = 0
		branch_shipment_destination = ""
		branch_shipment_product = "daily"
		branch_shipment_arrival_day = 0
		branch_shipment_freight = 0
	if pending_china_import > 0 and day >= china_import_arrival_day:
		var delivered_china_units := pending_china_import
		var old_china_stock_value := float(raw_materials) * raw_material_unit_cost
		raw_material_unit_cost = (old_china_stock_value + float(delivered_china_units) * pending_china_material_unit_cost) / float(maxi(1, raw_materials + delivered_china_units))
		raw_materials += delivered_china_units
		raw_material_quality = pending_china_quality
		delivery_message += " Імпорт %s прибув: +%d од. сировини (якість %.0f%%)." % [str(CHINA_SUPPLIERS.get(pending_china_supplier, {}).get("title", "Китай")), pending_china_import, pending_china_quality * 100.0]
		pending_china_import = 0
		china_import_arrival_day = 0
		china_import_total_cost = 0
		pending_china_supplier = ""
	_process_auto_procurement()
	_process_branch_auto_restock()
	if sold > 0:
		reputation = mini(100, reputation + 1)
	elif result < 0:
		reputation = maxi(0, reputation - 1)
	_refresh()
	_save_game()
	message_label.text = "День %d · уся мережа: продано %d од. · після податків $%s · податки $%s · витрати $%s · результат %s$%s.%s" % [day - 1, sold, _money(income), _money(tax_amount), _money(expenses), "+" if result >= 0 else "-", _money(absi(result)), delivery_message]

func _objective_line(done: bool, title: String) -> String:
	return ("✓ " if done else "○ ") + title

func _tutorial_summary() -> String:
	var shop_built := buildings.has("shop")
	var factory_built := buildings.has("factory")
	var materials_ready := raw_materials > 0 or pending_materials > 0 or pending_china_import > 0
	var team_ready := workers > 0 or technicians > 0
	var first_day_done := day > 1
	var completed := int(shop_built) + int(factory_built) + int(materials_ready) + int(team_ready) + int(first_day_done)
	var next_step := "Побудуй перший магазин" if not shop_built else "Побудуй фабрику" if not factory_built else "Замов сировину у постачальника" if not materials_ready else "Найми першого працівника" if not team_ready else "Заверши перший ігровий день" if not first_day_done else "Перший запуск завершено! Розвивай компанію та відкривай нові ринки."
	return "Прогрес: %d/5\n%s\n%s\n%s\n%s\n%s\n\nНАСТУПНА ЦІЛЬ\n%s" % [completed, _objective_line(shop_built, "Побудувати магазин"), _objective_line(factory_built, "Побудувати фабрику"), _objective_line(materials_ready, "Забезпечити сировину"), _objective_line(team_ready, "Найняти працівника"), _objective_line(first_day_done, "Завершити перший день"), next_step]

func _refresh() -> void:
	cash_label.text = "$" + _money(cash)
	if is_instance_valid(tutorial_label):
		tutorial_label.text = _tutorial_summary()
	day_label.text = "ДЕНЬ %02d" % day
	reputation_label.text = "%d / 100" % reputation
	market_label.text = "$%d · %d%%" % [market_price, market_demand]
	if is_instance_valid(loan_status_label):
		if loan_balance > 0:
			loan_status_label.text = "Залишок боргу: $%s · платіж $%s/день · днів до завершення: %d" % [_money(loan_balance), _money(loan_daily_payment), loan_days_remaining]
		else:
			loan_status_label.text = "Активних кредитів немає."
	if is_instance_valid(finance_report_label):
		finance_report_label.text = "Останній день: виручка $%s · податки $%s · витрати $%s · чистий результат %s$%s\nЗа весь час: виручка $%s · податки $%s · витрати $%s · результат %s$%s" % [_money(last_day_gross_revenue), _money(last_day_tax), _money(last_day_expenses), "+" if last_day_profit >= 0 else "-", _money(absi(last_day_profit)), _money(lifetime_revenue), _money(lifetime_tax), _money(lifetime_expenses), "+" if lifetime_profit >= 0 else "-", _money(absi(lifetime_profit))]
	if is_instance_valid(city_status_label):
		var city_data: Dictionary = CITY_MARKETS[selected_market]
		var season: Dictionary = _season_profile()
		city_status_label.text = "%s · %s · податок %d%% · попит %d%%" % [city_data.country, season.name, market_tax_rate, market_demand]
	if is_instance_valid(branch_auto_restock_button):
		branch_auto_restock_button.text = "Автопоповнення %s: %s · партія 10" % [selected_market, "УВІМКНЕНО" if bool(branch_auto_restock.get(selected_market, false)) else "вимкнено"]
	if is_instance_valid(branch_status_label):
		var branch: Dictionary = _get_city_branch(selected_market)
		if bool(branch.get("open", false)):
			var branch_mix: Dictionary = branch.get("product_stock", {})
			branch_status_label.text = "Магазин відкритий · база %d / преміум %d / набори %d · продавці %d · $%d/день" % [int(branch_mix.get("daily", 0)), int(branch_mix.get("premium", 0)), int(branch_mix.get("gift", 0)), int(branch.get("workers", 0)), 100 + int(branch.get("workers", 0)) * 50]
		else:
			branch_status_label.text = "У цьому місті ще немає твого магазину."
	if is_instance_valid(network_status_label):
		network_status_label.text = _network_summary()
	if is_instance_valid(branch_destination_option):
		_refresh_branch_destinations()
	if is_instance_valid(branch_status_detail_label):
		if branch_shipment_units > 0:
			branch_status_detail_label.text = "Відправлення: %s · %d од. до %s · день %d · $%s" % [str(PRODUCT_RECIPES[branch_shipment_product].title), branch_shipment_units, branch_shipment_destination, branch_shipment_arrival_day, _money(branch_shipment_freight)]
		else:
			branch_status_detail_label.text = "Немає активних міжміських відправлень."
	if is_instance_valid(fleet_status_label):
		fleet_status_label.text = "Вантажівки: %d · водії: %d/%d · утримання: $%d/день · місткість: %d од." % [trucks, drivers, trucks, trucks * 35 + drivers * 50, trucks * 10]
	if is_instance_valid(export_status_label):
		if pending_export_goods > 0:
			export_status_label.text = "У дорозі до %s: %d од. · прибуття день %d · очікувана виручка $%s" % [export_destination, pending_export_goods, export_arrival_day, _money(export_payout)]
		else:
			export_status_label.text = "Експорт: немає активних відправлень"
	if is_instance_valid(china_import_status_label):
		if pending_china_import > 0:
			china_import_status_label.text = "%s: %d од. · прибуття день %d" % [str(CHINA_SUPPLIERS.get(pending_china_supplier, {}).get("title", "Китайський постачальник")), pending_china_import, china_import_arrival_day]
		else:
			china_import_status_label.text = "Якість сировини: %.0f%% · контракт: %s" % [raw_material_quality * 100.0, "−15%%" if china_contract_active else "немає"]
	if is_instance_valid(auto_procurement_button):
		auto_procurement_button.text = "Автозакупівля: %s · поріг 8 од. · %s" % ["УВІМКНЕНА" if auto_procurement_enabled else "вимкнена", SUPPLIERS[auto_procurement_supplier].title]
	if is_instance_valid(china_supplier_option):
		china_supplier_option.select(CHINA_SUPPLIERS.keys().find(selected_china_supplier))
	if is_instance_valid(recipe_option):
		recipe_option.select(PRODUCT_RECIPES.keys().find(selected_recipe))
	if is_instance_valid(production_status_label):
		var recipe_info: Dictionary = PRODUCT_RECIPES[selected_recipe]
		var unit_cost := int(recipe_info.materials) * int(round(raw_material_unit_cost)) + int(recipe_info.processing_cost)
		var unit_margin := player_price - unit_cost
		production_status_label.text = "%s · якість %d/100 · %d сировини/партію · собівартість ~$%d/од. · маржа %s$%d · фабрика %d · лінія %d/3 · R&D %d/3 · сьогодні %d од." % [brand_name, _product_quality_score(), int(recipe_info.materials), unit_cost, "+" if unit_margin >= 0 else "-", absi(unit_margin), factory_upgrade_level, int(recipe_upgrade_levels.get(selected_recipe, 0)), int(recipe_research_levels.get(selected_recipe, 0)), production_today]
	if is_instance_valid(city_option):
		for i in range(CITY_MARKETS.size()):
			if city_option.get_item_text(i).begins_with(selected_market + " ·"):
				city_option.select(i)
				break
	if is_instance_valid(rivals_label):
		rivals_label.text = _rivals_summary()
	if is_instance_valid(player_price_label):
		var price_branch := _get_city_branch(selected_market)
		var price_map: Dictionary = price_branch.get("product_prices", {})
		player_price_label.text = "$%d" % int(price_map.get(selected_recipe, player_price))
	if is_instance_valid(marketing_label):
		marketing_label.text = "Реклама: ще %d дн." % marketing_days if marketing_days > 0 else "Реклама не активна"
	if is_instance_valid(brand_awareness_label):
		brand_awareness_label.text = "Впізнаваність %s: %d/100 · кампанія: %d дн." % [brand_name, brand_awareness, brand_campaign_days]
	if is_instance_valid(brand_campaign_button):
		brand_campaign_button.disabled = brand_campaign_days > 0
	stock_label.text = "Готова продукція: %d од. (база %d · преміум %d · набори %d)\nСировина: %d од." % [finished_goods, int(product_inventory.get("daily", 0)), int(product_inventory.get("premium", 0)), int(product_inventory.get("gift", 0)), raw_materials]
	workforce_label.text = "%d + %d техн. + %d продажі" % [workers, technicians, sales_managers]
	assets_label.text = "%d / %d" % [_building_count(), plot_rows * PLOT_COLUMNS]
	if pending_materials > 0:
		var supplier_title: String = str(SUPPLIERS.get(pending_supplier, {}).get("title", "Постачальник"))
		delivery_label.text = "%s · %d од. · д.%d" % [supplier_title, pending_materials, materials_arrival_day]
	else:
		delivery_label.text = "Немає"
	if is_instance_valid(land_status_label):
		if plot_rows >= MAX_PLOT_ROWS:
			land_status_label.text = "Максимальна територія: %d ділянок." % (plot_rows * PLOT_COLUMNS)
		else:
			var next_cost := int(LAND_ROW_COSTS[plot_rows - 6])
			land_status_label.text = "Територія: %d ділянок · наступні 6 коштують $%s." % [plot_rows * PLOT_COLUMNS, _money(next_cost)]
	_update_world()
	_refresh_buttons()

func _launch_brand_campaign() -> void:
	const CAMPAIGN_COST := 1200
	if brand_campaign_days > 0:
		message_label.text = "Кампанія бренду вже триває."
		return
	if cash < CAMPAIGN_COST:
		message_label.text = "Для кампанії бренду потрібно $%s." % _money(CAMPAIGN_COST)
		return
	cash -= CAMPAIGN_COST
	brand_campaign_days = 5
	brand_awareness = mini(100, brand_awareness + 8)
	message_label.text = "Кампанію %s запущено. Впізнаваність бренду зростатиме 5 днів." % brand_name
	_refresh()
	_save_game()

func _apply_brand_name() -> void:
	var new_name := brand_name_input.text.strip_edges()
	if new_name.is_empty():
		message_label.text = "Введи назву бренду."
		return
	brand_name = new_name.left(28)
	brand_name_input.text = brand_name
	company_label.text = "BUSINESS EMPIRE  ·  " + company_name
	message_label.text = "Назву бренду збережено: %s." % brand_name
	_refresh()
	_save_game()

func _on_recipe_selected(index: int) -> void:
	selected_recipe = str(PRODUCT_RECIPES.keys()[index])
	var recipe: Dictionary = PRODUCT_RECIPES[selected_recipe]
	var branch := _get_city_branch(selected_market)
	var prices: Dictionary = (branch.get("product_prices", {}) as Dictionary).duplicate(true)
	player_price = int(prices.get(selected_recipe, recipe.suggested_price))
	message_label.text = "Обрано продукт: %s. Ціна продажу $%d." % [recipe.title, player_price]
	_refresh()
	_save_game()

func _research_product() -> void:
	var level := int(recipe_research_levels.get(selected_recipe, 0))
	if level >= 3:
		message_label.text = "Продукт уже має максимальний рівень досліджень."
		return
	var cost := 1800 * (level + 1)
	if cash < cost:
		message_label.text = "Дослідження продукту коштує $%s." % _money(cost)
		return
	cash -= cost
	recipe_research_levels[selected_recipe] = level + 1
	var title: String = str(PRODUCT_RECIPES[selected_recipe].title)
	message_label.text = "Дослідження «%s» завершено. Якість продукту +6 пунктів." % title
	_refresh()
	_save_game()

func _upgrade_product_line() -> void:
	var factory_count := 0
	for kind in buildings:
		if kind == "factory":
			factory_count += 1
	if factory_count == 0:
		message_label.text = "Спочатку побудуй фабрику."
		return
	var level := int(recipe_upgrade_levels.get(selected_recipe, 0))
	if level >= 3:
		message_label.text = "Виробнича лінія цього продукту вже має максимальний рівень."
		return
	var cost := 2500 * (level + 1) * factory_count
	if cash < cost:
		message_label.text = "Модернізація лінії коштує $%s." % _money(cost)
		return
	cash -= cost
	recipe_upgrade_levels[selected_recipe] = level + 1
	var recipe_title: String = str(PRODUCT_RECIPES[selected_recipe].title)
	message_label.text = "Лінію «%s» модернізовано до рівня %d. Продуктивність цієї лінії +15%%." % [recipe_title, level + 1]
	_refresh()
	_save_game()

func _upgrade_factories() -> void:
	var factory_count := 0
	for kind in buildings:
		if kind == "factory":
			factory_count += 1
	if factory_count == 0:
		message_label.text = "Спочатку побудуй фабрику."
		return
	if factory_upgrade_level >= 3:
		message_label.text = "Фабрики вже мають максимальний рівень модернізації."
		return
	var upgrade_cost := 1500 * (factory_upgrade_level + 1) * factory_count
	if cash < upgrade_cost:
		message_label.text = "Модернізація %d фабрик коштує $%s." % [factory_count, _money(upgrade_cost)]
		return
	cash -= upgrade_cost
	factory_upgrade_level += 1
	message_label.text = "Фабрики модернізовано до рівня %d. Продуктивність +25%%, утримання +$%d/день за фабрику." % [factory_upgrade_level, factory_upgrade_level * 40]
	_refresh()
	_save_game()

func _storage_capacity() -> int:
	var warehouse_count := 0
	for kind in buildings:
		if kind == "warehouse":
			warehouse_count += 1
	return 25 + warehouse_count * 50

func _sign_china_contract() -> void:
	if china_contract_active:
		message_label.text = "Контракт із китайським постачальником уже діє."
		return
	const CONTRACT_COST := 800
	if cash < CONTRACT_COST:
		message_label.text = "Для контракту потрібно $%s." % _money(CONTRACT_COST)
		return
	cash -= CONTRACT_COST
	china_contract_active = true
	message_label.text = "Підписано контракт із постачальником у Китаї. Наступні замовлення отримують знижку 15%% на товар."
	_refresh()
	_save_game()

func _on_china_supplier_selected(index: int) -> void:
	selected_china_supplier = str(CHINA_SUPPLIERS.keys()[index])
	_refresh()

func _order_china_import() -> void:
	if pending_china_import > 0:
		message_label.text = "Китайська партія вже перебуває в дорозі."
		return
	const IMPORT_UNITS := 25
	if raw_materials + pending_materials + pending_china_import + IMPORT_UNITS > _storage_capacity():
		message_label.text = "Недостатньо місця на складі для китайської партії. Побудуй склад."
		return
	var supplier: Dictionary = CHINA_SUPPLIERS[selected_china_supplier]
	var goods_cost := int(supplier.goods)
	if china_contract_active:
		goods_cost = int(round(float(goods_cost) * 0.85))
	var freight_cost := int(supplier.freight)
	var customs_duty := int(round(float(goods_cost) * 0.10))
	var total_cost := goods_cost + freight_cost + customs_duty
	if cash < total_cost:
		message_label.text = "Імпорт від %s коштує $%s з урахуванням доставки та мита." % [supplier.title, _money(total_cost)]
		return
	cash -= total_cost
	pending_china_import = IMPORT_UNITS
	pending_china_supplier = selected_china_supplier
	pending_china_quality = float(supplier.quality)
	pending_china_material_unit_cost = float(total_cost) / float(IMPORT_UNITS)
	var delay_days := 1 if randf() < float(supplier.delay) else 0
	china_import_arrival_day = day + int(supplier.days) + delay_days
	china_import_total_cost = total_cost
	message_label.text = "%s: 25 од. · товар $%s · доставка $%s · мито $%s · якість %.0f%% · прибуття день %d." % [supplier.title, _money(goods_cost), _money(freight_cost), _money(customs_duty), float(supplier.quality) * 100.0, china_import_arrival_day]
	_refresh()
	_save_game()

func _start_export() -> void:
	if pending_export_goods > 0:
		message_label.text = "Одне експортне відправлення вже в дорозі."
		return
	if selected_market == "Одеса":
		message_label.text = "Обери закордонний ринок для експорту."
		return
	const SHIPMENT_UNITS := 10
	if int(product_inventory.get(selected_recipe, 0)) < SHIPMENT_UNITS:
		message_label.text = "Для експорту потрібно 10 одиниць обраного продукту на складі."
		return
	var city_data: Dictionary = CITY_MARKETS[selected_market]
	var country := str(city_data.country)
	var freight := 250
	var travel_days := 2
	match country:
		"Німеччина":
			freight = 400
			travel_days = 3
		"Китай":
			freight = 700
			travel_days = 5
		"США":
			freight = 1000
			travel_days = 6
	if cash < freight:
		message_label.text = "Недостатньо коштів на міжнародну доставку: $%s." % _money(freight)
		return
	product_inventory[selected_recipe] = int(product_inventory.get(selected_recipe, 0)) - SHIPMENT_UNITS
	finished_goods -= SHIPMENT_UNITS
	cash -= freight
	pending_export_goods = SHIPMENT_UNITS
	export_destination = selected_market
	export_freight_cost = freight
	export_arrival_day = day + travel_days
	var gross_payout := SHIPMENT_UNITS * player_price
	export_payout = gross_payout - int(round(float(gross_payout) * float(market_tax_rate) / 100.0))
	message_label.text = "Експорт оформлено: %d од. до %s. Доставка %d дн., логістика $%s." % [SHIPMENT_UNITS, selected_market, travel_days, _money(freight)]
	_refresh()
	_save_game()


func _buy_truck() -> void:
	const COST := 3500
	if cash < COST:
		message_label.text = "Для придбання вантажівки потрібно $%s." % _money(COST)
		return
	cash -= COST
	trucks += 1
	message_label.text = "Вантажівку придбано. Потрібно найняти водія; утримання $35/день."
	_refresh()
	_save_game()

func _hire_driver() -> void:
	const COST := 500
	if trucks <= drivers:
		message_label.text = "Спочатку придбай вантажівку без водія."
		return
	if cash < COST:
		message_label.text = "Для найму водія потрібно $%s." % _money(COST)
		return
	cash -= COST
	drivers += 1
	message_label.text = "Водія найнято. Зарплата $50/день."
	_refresh()
	_save_game()

func _refresh_branch_destinations() -> void:
	branch_destination_option.clear()
	branch_destinations.clear()
	for city_name in CITY_MARKETS.keys():
		if city_name == selected_market or not unlocked_markets.has(city_name):
			continue
		var branch := _get_city_branch(str(city_name))
		if bool(branch.get("open", false)):
			branch_destinations.append(str(city_name))
			branch_destination_option.add_item(str(city_name))
	if branch_destinations.is_empty():
		branch_destination_option.add_item("Немає інших відкритих магазинів")
		branch_destination_option.disabled = true
	else:
		branch_destination_option.disabled = false

func _branch_route_terms(destination: String) -> Dictionary:
	var country := str(CITY_MARKETS[destination].country)
	var freight := 200
	var travel_days := 1
	match country:
		"Польща":
			freight = 250
			travel_days = 2
		"Німеччина":
			freight = 400
			travel_days = 3
		"Китай":
			freight = 700
			travel_days = 5
		"США":
			freight = 1000
			travel_days = 6
	return {"freight": freight, "days": travel_days}

func _send_branch_shipment() -> void:
	if branch_shipment_units > 0:
		message_label.text = "Спочатку дочекайся прибуття поточного відправлення."
		return
	if branch_destinations.is_empty() or branch_destination_option.selected < 0 or branch_destination_option.selected >= branch_destinations.size():
		message_label.text = "Потрібен інший відкритий магазин як пункт призначення."
		return
	var source := _get_city_branch(selected_market)
	if not bool(source.get("open", false)):
		message_label.text = "У поточному місті немає відкритого магазину-відправника."
		return
	if trucks <= 0 or drivers <= 0:
		message_label.text = "Для перевезень потрібні власна вантажівка та водій."
		return
	var source_stock: Dictionary = (source.get("product_stock", {"daily": int(source.get("stock", 0)), "premium": 0, "gift": 0}) as Dictionary).duplicate(true)
	var units := mini(trucks * 10, int(source_stock.get(selected_recipe, 0)))
	if units <= 0:
		message_label.text = "У магазині-відправнику немає товару для перевезення."
		return
	var destination := branch_destinations[branch_destination_option.selected]
	var target := _get_city_branch(destination)
	if int(target.get("stock", 0)) + units > 50:
		message_label.text = "У магазині %s недостатньо вільного місця." % destination
		return
	var route := _branch_route_terms(destination)
	var freight := int(ceil(float(route.freight) * float(units) / 10.0))
	if cash < freight:
		message_label.text = "Недостатньо коштів на доставку: $%s." % _money(freight)
		return
	source_stock[selected_recipe] = int(source_stock.get(selected_recipe, 0)) - units
	source["product_stock"] = source_stock
	source["stock"] = int(source_stock.get("daily", 0)) + int(source_stock.get("premium", 0)) + int(source_stock.get("gift", 0))
	city_branches[selected_market] = source
	cash -= freight
	branch_shipment_destination = destination
	branch_shipment_product = selected_recipe
	branch_shipment_units = units
	branch_shipment_freight = freight
	branch_shipment_arrival_day = day + int(route.days)
	message_label.text = "Відправлено %d од. з %s до %s. У дорозі %d дн.; логістика $%s." % [units, selected_market, destination, int(route.days), _money(freight)]
	_refresh()
	_save_game()

func _get_city_branch(city_name: String) -> Dictionary:
	if not city_branches.has(city_name):
		city_branches[city_name] = {"open": false, "stock": 0, "workers": 0}
	return (city_branches[city_name] as Dictionary).duplicate(true)

func _open_city_branch() -> void:
	var shop_count := 0
	for kind in buildings:
		if kind == "shop":
			shop_count += 1
	if shop_count == 0:
		message_label.text = "Спочатку побудуй магазин на карті міста."
		return
	var branch := _get_city_branch(selected_market)
	if bool(branch.get("open", false)):
		message_label.text = "У %s твій магазин уже працює." % selected_market
		return
	const BRANCH_COST := 2500
	if cash < BRANCH_COST:
		message_label.text = "Для відкриття магазину потрібно $%s." % _money(BRANCH_COST)
		return
	cash -= BRANCH_COST
	branch["open"] = true
	if not branch.has("product_stock"):
		branch["product_stock"] = {"daily": int(branch.get("stock", 0)), "premium": 0, "gift": 0}
	if not branch.has("product_prices"):
		branch["product_prices"] = {"daily": 75, "premium": 125, "gift": 190}
	city_branches[selected_market] = branch
	message_label.text = "Відкрито магазин у місті %s! Щоденне утримання $100." % selected_market
	_refresh()
	_save_game()

func _stock_city_branch() -> void:
	var branch := _get_city_branch(selected_market)
	if not bool(branch.get("open", false)):
		message_label.text = "Спочатку відкрий магазин у цьому місті."
		return
	if not branch.has("product_stock"):
		branch["product_stock"] = {"daily": int(branch.get("stock", 0)), "premium": 0, "gift": 0}
	if not branch.has("product_prices"):
		branch["product_prices"] = {"daily": 75, "premium": 125, "gift": 190}
	const STOCK_UNITS := 10
	if int(product_inventory.get(selected_recipe, 0)) < STOCK_UNITS:
		message_label.text = "На центральному складі недостатньо обраного продукту. Потрібно 10 одиниць."
		return
	var reserved_units := branch_shipment_units if branch_shipment_units > 0 and branch_shipment_destination == selected_market else 0
	var product_stock: Dictionary = (branch.get("product_stock", {"daily": int(branch.get("stock", 0)), "premium": 0, "gift": 0}) as Dictionary).duplicate(true)
	if int(branch.get("stock", 0)) + reserved_units + STOCK_UNITS > 50:
		message_label.text = "З урахуванням товару в дорозі місткість магазину обмежена 50 одиницями."
		return
	product_inventory[selected_recipe] = int(product_inventory.get(selected_recipe, 0)) - STOCK_UNITS
	finished_goods -= STOCK_UNITS
	product_stock[selected_recipe] = int(product_stock.get(selected_recipe, 0)) + STOCK_UNITS
	branch["product_stock"] = product_stock
	branch["stock"] = int(branch.get("stock", 0)) + STOCK_UNITS
	city_branches[selected_market] = branch
	message_label.text = "До магазину в %s доставлено 10 одиниць товару." % selected_market
	_refresh()
	_save_game()

func _hire_branch_worker() -> void:
	var branch := _get_city_branch(selected_market)
	if not bool(branch.get("open", false)):
		message_label.text = "Спочатку відкрий магазин у цьому місті."
		return
	if int(branch.get("workers", 0)) >= 5:
		message_label.text = "У магазині вже максимальна команда — 5 продавців."
		return
	const HIRING_COST := 700
	if cash < HIRING_COST:
		message_label.text = "Для найму продавця потрібно $%s." % _money(HIRING_COST)
		return
	cash -= HIRING_COST
	branch["workers"] = int(branch.get("workers", 0)) + 1
	city_branches[selected_market] = branch
	message_label.text = "Продавця найнято в магазин %s. Зарплата $50/день." % selected_market
	_refresh()
	_save_game()

func _store_selected_market_state() -> void:
	market_states[selected_market] = {
		"pricing_strategy": str(pricing_strategies.get(selected_market, "manual")),
		"price": market_price,
		"player_price": player_price,
		"marketing_days": marketing_days,
		"demand": market_demand,
		"competition": market_competition,
		"trend": market_trend,
		"rival_prices": rival_prices.duplicate(true),
		"rival_market_shares": rival_market_shares.duplicate(true),
		"rival_brand_strength": rival_brand_strength.duplicate(true),
		"customer_segments": customer_segments.duplicate(true)
	}

func _load_selected_market_state() -> void:
	var city_data: Dictionary = CITY_MARKETS[selected_market]
	var state: Dictionary = market_states.get(selected_market, {})
	market_price = int(state.get("price", city_data.price))
	player_price = int(state.get("player_price", city_data.price))
	pricing_strategies[selected_market] = str(state.get("pricing_strategy", pricing_strategies.get(selected_market, "manual")))
	if not ["manual", "market", "competitive", "premium"].has(pricing_strategies[selected_market]):
		pricing_strategies[selected_market] = "manual"
	if is_instance_valid(pricing_strategy_option):
		var strategy_ids := ["manual", "market", "competitive", "premium"]
		pricing_strategy_option.select(strategy_ids.find(pricing_strategies[selected_market]))
	marketing_days = int(state.get("marketing_days", 0))
	market_demand = int(state.get("demand", city_data.demand))
	market_competition = int(state.get("competition", 25))
	market_trend = str(state.get("trend", "стабільний"))
	rival_prices = (state.get("rival_prices", {"CityMart": 72, "NovaTrade": 79, "MarketPro": 68}) as Dictionary).duplicate(true)
	rival_market_shares = (state.get("rival_market_shares", {"CityMart": 24, "NovaTrade": 18, "MarketPro": 15}) as Dictionary).duplicate(true)
	rival_brand_strength = (state.get("rival_brand_strength", {"CityMart": 68, "NovaTrade": 76, "MarketPro": 62}) as Dictionary).duplicate(true)
	customer_segments = (state.get("customer_segments", {"budget": 45, "mainstream": 40, "premium": 15}) as Dictionary).duplicate(true)
	_store_selected_market_state()

func _on_market_selected(index: int) -> void:
	var city_name := str(CITY_MARKETS.keys()[index])
	if not unlocked_markets.has(city_name):
		message_label.text = "Цей ринок ще закритий. Спочатку придбай доступ."
		city_option.select(CITY_MARKETS.keys().find(selected_market))
		return
	_store_selected_market_state()
	selected_market = city_name
	_load_selected_market_state()
	var city_data: Dictionary = CITY_MARKETS[selected_market]
	market_tax_rate = int(city_data.tax)
	message_label.text = "Тепер ти працюєш на ринку: %s, %s. Його ринкові умови збережені окремо." % [selected_market, city_data.country]
	_refresh()
	_save_game()

func _unlock_next_market() -> void:
	for city_name in CITY_MARKETS.keys():
		if unlocked_markets.has(city_name):
			continue
		var city_data: Dictionary = CITY_MARKETS[city_name]
		var unlock_cost: int = city_data.unlock_cost
		if cash < unlock_cost:
			message_label.text = "Для виходу на ринок %s потрібно $%s." % [city_name, _money(unlock_cost)]
			return
		cash -= unlock_cost
		_store_selected_market_state()
		unlocked_markets.append(city_name)
		selected_market = city_name
		_load_selected_market_state()
		market_tax_rate = int(city_data.tax)
		message_label.text = "Вітаємо! Ти відкрив ринок: %s, %s." % [city_name, city_data.country]
		_refresh()
		_save_game()
		return
	message_label.text = "Усі доступні ринки вже відкриті!"

func _on_pricing_strategy_selected(index: int) -> void:
	var strategies := ["manual", "market", "competitive", "premium"]
	if index < 0 or index >= strategies.size():
		return
	pricing_strategies[selected_market] = strategies[index]
	_apply_pricing_strategy()
	_store_selected_market_state()
	message_label.text = "Цінову стратегію для %s оновлено." % selected_market
	_refresh()
	_save_game()

func _apply_pricing_strategy() -> void:
	var strategy := str(pricing_strategies.get(selected_market, "manual"))
	match strategy:
		"market":
			player_price = clampi(market_price, 30, 160)
		"competitive":
			player_price = clampi(int(round(_rival_average_price())) - 5, 30, 160)
		"premium":
			player_price = clampi(maxi(market_price, int(round(_rival_average_price()))) + 5, 30, 160)

func _change_player_price(amount: int) -> void:
	# A direct price edit always returns this city to manual control.
	pricing_strategies[selected_market] = "manual"
	if is_instance_valid(pricing_strategy_option):
		pricing_strategy_option.select(0)
	var branch := _get_city_branch(selected_market)
	if bool(branch.get("open", false)):
		var prices: Dictionary = (branch.get("product_prices", {}) as Dictionary).duplicate(true)
		var current_product_price := int(prices.get(selected_recipe, PRODUCT_RECIPES[selected_recipe].suggested_price))
		prices[selected_recipe] = clampi(current_product_price + amount, 30, 250)
		branch["product_prices"] = prices
		city_branches[selected_market] = branch
		player_price = int(prices[selected_recipe])
	else:
		player_price = clampi(player_price + amount, 30, 250)
	_store_selected_market_state()
	_refresh()
	_save_game()
	message_label.text = "Ціну «%s» у магазині %s змінено на $%d." % [str(PRODUCT_RECIPES[selected_recipe].title), selected_market, player_price]

func _launch_marketing() -> void:
	const CAMPAIGN_COST := 300
	if marketing_days > 0:
		message_label.text = "Рекламна кампанія вже активна."
		return
	if cash < CAMPAIGN_COST:
		message_label.text = "Недостатньо коштів для рекламної кампанії."
		return
	cash -= CAMPAIGN_COST
	marketing_days = 3
	market_demand = mini(100, market_demand + 15)
	message_label.text = "Рекламну кампанію запущено на 3 ігрові дні."
	_refresh()
	_save_game()

func _rival_average_price() -> float:
	var total := 0.0
	for rival_name in RIVAL_NAMES:
		total += float(rival_prices.get(rival_name, MARKET_BASE_PRICE))
	return total / float(RIVAL_NAMES.size())

func _rivals_summary() -> String:
	var lines: Array[String] = []
	for rival_name in RIVAL_NAMES:
		lines.append("%s · $%d · частка %d%% · бренд %d/100" % [rival_name, int(rival_prices.get(rival_name, MARKET_BASE_PRICE)), int(rival_market_shares.get(rival_name, 0)), int(rival_brand_strength.get(rival_name, 60))])
	return "\n".join(lines) + "\nПОКУПЦІ: бюджет %d%% · середній клас %d%% · преміум %d%%" % [int(customer_segments.get("budget", 45)), int(customer_segments.get("mainstream", 40)), int(customer_segments.get("premium", 15))]

func _update_rivals() -> void:
	for rival_name in RIVAL_NAMES:
		var current_price := int(rival_prices.get(rival_name, MARKET_BASE_PRICE))
		var adjustment := randi_range(-3, 3)
		if market_demand > 80:
			adjustment += 1
		elif market_demand < 30:
			adjustment -= 1
		rival_prices[rival_name] = clampi(current_price + adjustment, 35, 140)
		var current_brand := int(rival_brand_strength.get(rival_name, 60))
		var brand_change := randi_range(-1, 2)
		if current_price <= market_price and market_demand >= 65:
			brand_change += 1
		rival_brand_strength[rival_name] = clampi(current_brand + brand_change, 35, 100)
		var current_share := int(rival_market_shares.get(rival_name, 0))
		var share_change := randi_range(-2, 2) + int(round(float(current_brand - 60) / 20.0))
		# Rivals gain share when their offer is meaningfully cheaper than ours.
		if current_price + 5 < player_price:
			share_change += 1
		elif current_price > player_price + 8:
			share_change -= 1
		rival_market_shares[rival_name] = clampi(current_share + share_change, 5, 40)
	var average_share := 0
	for rival_name in RIVAL_NAMES:
		average_share += int(rival_market_shares.get(rival_name, 0))
	market_competition = clampi(average_share / RIVAL_NAMES.size(), 5, 90)

func _update_market() -> void:
	_update_rivals()
	# Demand and competitor pressure shift the market price once per in-game day.
	var demand_shift := 0
	var season: Dictionary = _season_profile()
	if marketing_days > 0:
		market_demand = mini(100, market_demand + 5)
		marketing_days -= 1
	if market_demand >= 80:
		demand_shift = 3
	elif market_demand <= 35:
		demand_shift = -3
	var competition_shift := -2 if market_competition >= 60 else (2 if market_competition <= 20 else 0)
	var random_shift := randi_range(-2, 2)
	market_price = clampi(market_price + demand_shift + competition_shift + int(season.price) + random_shift, 40, 130)
	market_demand = clampi(market_demand + randi_range(-8, 8), 10, 100)
	market_competition = clampi(market_competition + randi_range(-5, 5), 5, 90)
	if market_price > MARKET_BASE_PRICE + 8:
		market_trend = "зростає"
	elif market_price < MARKET_BASE_PRICE - 8:
		market_trend = "падає"
	else:
		market_trend = "стабільний"

func _toggle_auto_procurement() -> void:
	auto_procurement_enabled = not auto_procurement_enabled
	message_label.text = "Автозакупівлю %s." % ("увімкнено" if auto_procurement_enabled else "вимкнено")
	_refresh()
	_save_game()

func _process_auto_procurement() -> void:
	if not auto_procurement_enabled or raw_materials > 8:
		return
	if pending_materials > 0 or pending_china_import > 0:
		return
	if raw_materials + 25 > _storage_capacity():
		return
	var supplier: Dictionary = SUPPLIERS[auto_procurement_supplier]
	var order_cost := int(supplier.price)
	if cash < order_cost:
		return
	cash -= order_cost
	pending_materials = 25
	pending_supplier = auto_procurement_supplier
	pending_material_unit_cost = float(order_cost) / 25.0
	var delay_days := 1 if randf() < float(supplier.delay_chance) else 0
	materials_arrival_day = day + int(supplier.days) + delay_days

func _toggle_branch_auto_restock() -> void:
	var enabled := not bool(branch_auto_restock.get(selected_market, false))
	branch_auto_restock[selected_market] = enabled
	message_label.text = "Автопоповнення магазину %s: %s." % [selected_market, "увімкнено" if enabled else "вимкнено"]
	_refresh()
	_save_game()

func _process_branch_auto_restock() -> void:
	# Replenish every SKU independently after sales, within the shared shelf capacity.
	for city_variant in CITY_MARKETS.keys():
		var city_name := str(city_variant)
		if not bool(branch_auto_restock.get(city_name, false)):
			continue
		var branch: Dictionary = _get_city_branch(city_name)
		if not bool(branch.get("open", false)):
			continue
		var stock := int(branch.get("stock", 0))
		var product_stock: Dictionary = (branch.get("product_stock", {"daily": stock, "premium": 0, "gift": 0}) as Dictionary).duplicate(true)
		for recipe_variant in PRODUCT_RECIPES.keys():
			var recipe_id := str(recipe_variant)
			var sku_stock := int(product_stock.get(recipe_id, 0))
			if sku_stock > 10 or int(product_inventory.get(recipe_id, 0)) < 10 or stock + 10 > 50:
				continue
			product_stock[recipe_id] = sku_stock + 10
			stock += 10
			product_inventory[recipe_id] = int(product_inventory.get(recipe_id, 0)) - 10
			finished_goods -= 10
		branch["product_stock"] = product_stock
		branch["stock"] = stock
		city_branches[city_name] = branch

func _order_materials(supplier_id: String) -> void:
	if not SUPPLIERS.has(supplier_id):
		return
	if pending_materials > 0:
		message_label.text = "У тебе вже є замовлення в дорозі."
		return
	var supplier: Dictionary = SUPPLIERS[supplier_id]
	var storage_capacity := _storage_capacity()
	if raw_materials + pending_china_import + pending_materials + 25 > storage_capacity:
		message_label.text = "Недостатньо місця. Побудуй додатковий склад або використай запаси."
		return
	var price: int = supplier.price
	if cash < price:
		message_label.text = "Недостатньо коштів для цього замовлення."
		return
	cash -= price
	pending_materials = 25
	pending_supplier = supplier_id
	pending_material_unit_cost = float(price) / 25.0
	var delay_days := 1 if randf() < float(supplier.delay_chance) else 0
	materials_arrival_day = day + int(supplier.days) + delay_days
	var delay_note := " Можлива затримка врахована." if delay_days > 0 else ""
	message_label.text = "%s: замовлення на 25 од. оформлено. Прибуття — день %d.%s" % [supplier.title, materials_arrival_day, delay_note]
	_refresh()
	_save_game()

func _hire_worker() -> void:
	const HIRING_COST := 700
	if cash < HIRING_COST:
		message_label.text = "Недостатньо коштів для найму працівника."
		return
	cash -= HIRING_COST
	workers += 1
	message_label.text = "Працівника найнято. Щоденна зарплата — $50."
	_refresh()
	_save_game()

func _hire_technician() -> void:
	const HIRING_COST := 900
	if cash < HIRING_COST:
		message_label.text = "Недостатньо коштів для найму технолога."
		return
	cash -= HIRING_COST
	technicians += 1
	message_label.text = "Технолог найнятий. Він додає 3 виробничі партії на фабрику та коштує $70/день."
	_refresh()
	_save_game()

func _hire_sales_manager() -> void:
	const HIRING_COST := 800
	if cash < HIRING_COST:
		message_label.text = "Недостатньо коштів для найму менеджера продажів."
		return
	cash -= HIRING_COST
	sales_managers += 1
	message_label.text = "Менеджер продажів найнятий. Місткість продажів +2 од./день та зарплата $60/день."
	_refresh()
	_save_game()

func _refresh_buttons() -> void:
	for kind in building_buttons:
		var button: Button = building_buttons[kind]
		var data: Dictionary = BUILDINGS[kind]
		button.disabled = cash < int(data.cost)

func _update_world() -> void:
	if is_instance_valid(world_view):
		world_view.set_buildings(buildings)
		world_view.set_plot_rows(plot_rows)
		world_view.set_workforce(workers + technicians + sales_managers)
		world_view.set_fleet(trucks)
		world_view.set_production_activity(production_today)
		world_view.set_sales_activity(sales_today)
		world_view.set_logistics_activity(pending_materials + pending_china_import + pending_export_goods + branch_shipment_units)
		world_view.set_company_brand(company_name)

func _building_count() -> int:
	var count := 0
	for kind in buildings:
		if kind != "":
			count += 1
	return count

func _money(value: int) -> String:
	var raw := str(value)
	var output := ""
	var counter := 0
	for i in range(raw.length() - 1, -1, -1):
		output = raw[i] + output
		counter += 1
		if counter % 3 == 0 and i > 0:
			output = "," + output
	return output

func _on_save_pressed() -> void:
	_save_game()
	if is_instance_valid(message_label):
		message_label.text = "Гру збережено на цьому пристрої."

func _save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("company", "name", company_name)
	config.set_value("company", "cash", cash)
	config.set_value("company", "day", day)
	config.set_value("company", "reputation", reputation)
	config.set_value("company", "raw_materials", raw_materials)
	config.set_value("production", "raw_material_unit_cost", raw_material_unit_cost)
	config.set_value("production", "pending_material_unit_cost", pending_material_unit_cost)
	config.set_value("production", "pending_china_material_unit_cost", pending_china_material_unit_cost)
	config.set_value("production", "auto_procurement_enabled", auto_procurement_enabled)
	config.set_value("production", "auto_procurement_supplier", auto_procurement_supplier)
	config.set_value("company", "finished_goods", finished_goods)
	config.set_value("production", "product_inventory", product_inventory)
	config.set_value("company", "workers", workers)
	config.set_value("company", "technicians", technicians)
	config.set_value("company", "sales_managers", sales_managers)
	config.set_value("production", "recipe_upgrade_levels", recipe_upgrade_levels)
	config.set_value("finance", "last_day_gross_revenue", last_day_gross_revenue)
	config.set_value("finance", "last_day_tax", last_day_tax)
	config.set_value("finance", "last_day_expenses", last_day_expenses)
	config.set_value("finance", "last_day_profit", last_day_profit)
	config.set_value("finance", "lifetime_revenue", lifetime_revenue)
	config.set_value("finance", "lifetime_tax", lifetime_tax)
	config.set_value("finance", "lifetime_expenses", lifetime_expenses)
	config.set_value("finance", "lifetime_profit", lifetime_profit)
	config.set_value("finance", "loan_principal", loan_principal)
	config.set_value("finance", "loan_balance", loan_balance)
	config.set_value("finance", "loan_daily_payment", loan_daily_payment)
	config.set_value("finance", "loan_days_remaining", loan_days_remaining)
	config.set_value("finance", "loan_days_total", loan_days_total)
	config.set_value("company", "pending_materials", pending_materials)
	config.set_value("company", "materials_arrival_day", materials_arrival_day)
	config.set_value("company", "pending_supplier", pending_supplier)
	config.set_value("market", "price", market_price)
	config.set_value("market", "player_price", player_price)
	config.set_value("market", "marketing_days", marketing_days)
	config.set_value("market", "demand", market_demand)
	config.set_value("market", "competition", market_competition)
	config.set_value("market", "trend", market_trend)
	config.set_value("expansion", "selected_market", selected_market)
	config.set_value("expansion", "branch_auto_restock", branch_auto_restock)
	config.set_value("expansion", "pricing_strategies", pricing_strategies)
	config.set_value("expansion", "unlocked_markets", PackedStringArray(unlocked_markets))
	config.set_value("expansion", "tax_rate", market_tax_rate)
	config.set_value("trade", "pending_export_goods", pending_export_goods)
	config.set_value("trade", "export_arrival_day", export_arrival_day)
	config.set_value("trade", "export_destination", export_destination)
	config.set_value("trade", "export_payout", export_payout)
	config.set_value("trade", "export_freight_cost", export_freight_cost)
	config.set_value("trade", "pending_china_import", pending_china_import)
	config.set_value("trade", "china_import_arrival_day", china_import_arrival_day)
	config.set_value("trade", "china_import_total_cost", china_import_total_cost)
	config.set_value("trade", "china_contract_active", china_contract_active)
	config.set_value("trade", "selected_china_supplier", selected_china_supplier)
	config.set_value("trade", "pending_china_supplier", pending_china_supplier)
	config.set_value("trade", "pending_china_quality", pending_china_quality)
	config.set_value("trade", "raw_material_quality", raw_material_quality)
	config.set_value("production", "selected_recipe", selected_recipe)
	config.set_value("production", "recipe_research_levels", recipe_research_levels)
	config.set_value("production", "factory_upgrade_level", factory_upgrade_level)
	config.set_value("production", "brand_name", brand_name)
	config.set_value("production", "brand_awareness", brand_awareness)
	config.set_value("production", "brand_campaign_days", brand_campaign_days)
	config.set_value("market", "rival_prices", rival_prices)
	config.set_value("market", "rival_market_shares", rival_market_shares)
	config.set_value("market", "rival_brand_strength", rival_brand_strength)
	config.set_value("market", "customer_segments", customer_segments)
	_store_selected_market_state()
	config.set_value("expansion", "market_states", market_states)
	config.set_value("expansion", "city_branches", city_branches)
	config.set_value("trade", "branch_shipment_destination", branch_shipment_destination)
	config.set_value("trade", "branch_shipment_product", branch_shipment_product)
	config.set_value("trade", "branch_shipment_units", branch_shipment_units)
	config.set_value("trade", "branch_shipment_arrival_day", branch_shipment_arrival_day)
	config.set_value("trade", "branch_shipment_freight", branch_shipment_freight)
	config.set_value("fleet", "trucks", trucks)
	config.set_value("fleet", "drivers", drivers)
	config.set_value("world", "buildings", PackedStringArray(buildings))
	config.set_value("world", "plot_rows", plot_rows)
	var error := config.save(SAVE_PATH)
	if error != OK and is_instance_valid(message_label):
		message_label.text = "Не вдалося зберегти гру. Код помилки: %s" % error

func _load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	company_name = str(config.get_value("company", "name", company_name))
	cash = int(config.get_value("company", "cash", cash))
	day = int(config.get_value("company", "day", day))
	reputation = int(config.get_value("company", "reputation", reputation))
	raw_materials = int(config.get_value("company", "raw_materials", raw_materials))
	raw_material_unit_cost = maxf(0.0, float(config.get_value("production", "raw_material_unit_cost", raw_material_unit_cost)))
	pending_material_unit_cost = maxf(0.0, float(config.get_value("production", "pending_material_unit_cost", pending_material_unit_cost)))
	pending_china_material_unit_cost = maxf(0.0, float(config.get_value("production", "pending_china_material_unit_cost", pending_china_material_unit_cost)))
	auto_procurement_enabled = bool(config.get_value("production", "auto_procurement_enabled", false))
	auto_procurement_supplier = str(config.get_value("production", "auto_procurement_supplier", "regional"))
	if not SUPPLIERS.has(auto_procurement_supplier):
		auto_procurement_supplier = "regional"
	finished_goods = int(config.get_value("company", "finished_goods", finished_goods))
	product_inventory = config.get_value("production", "product_inventory", {"daily": finished_goods, "premium": 0, "gift": 0})
	for recipe_id in PRODUCT_RECIPES.keys():
		product_inventory[recipe_id] = maxi(0, int(product_inventory.get(recipe_id, 0)))
	finished_goods = int(product_inventory.get("daily", 0)) + int(product_inventory.get("premium", 0)) + int(product_inventory.get("gift", 0))
	workers = int(config.get_value("company", "workers", workers))
	technicians = maxi(0, int(config.get_value("company", "technicians", 0)))
	sales_managers = maxi(0, int(config.get_value("company", "sales_managers", 0)))
	recipe_upgrade_levels = config.get_value("production", "recipe_upgrade_levels", {"daily": 0, "premium": 0, "gift": 0})
	recipe_research_levels = config.get_value("production", "recipe_research_levels", {"daily": 0, "premium": 0, "gift": 0})
	for recipe_id in PRODUCT_RECIPES.keys():
		recipe_upgrade_levels[recipe_id] = clampi(int(recipe_upgrade_levels.get(recipe_id, 0)), 0, 3)
		recipe_research_levels[recipe_id] = clampi(int(recipe_research_levels.get(recipe_id, 0)), 0, 3)
	last_day_gross_revenue = int(config.get_value("finance", "last_day_gross_revenue", 0))
	last_day_tax = int(config.get_value("finance", "last_day_tax", 0))
	last_day_expenses = int(config.get_value("finance", "last_day_expenses", 0))
	last_day_profit = int(config.get_value("finance", "last_day_profit", 0))
	lifetime_revenue = int(config.get_value("finance", "lifetime_revenue", 0))
	lifetime_tax = int(config.get_value("finance", "lifetime_tax", 0))
	lifetime_expenses = int(config.get_value("finance", "lifetime_expenses", 0))
	lifetime_profit = int(config.get_value("finance", "lifetime_profit", 0))
	loan_principal = maxi(0, int(config.get_value("finance", "loan_principal", 0)))
	loan_balance = maxi(0, int(config.get_value("finance", "loan_balance", 0)))
	loan_daily_payment = maxi(0, int(config.get_value("finance", "loan_daily_payment", 0)))
	loan_days_remaining = maxi(0, int(config.get_value("finance", "loan_days_remaining", 0)))
	loan_days_total = maxi(0, int(config.get_value("finance", "loan_days_total", 0)))
	pending_materials = int(config.get_value("company", "pending_materials", pending_materials))
	materials_arrival_day = int(config.get_value("company", "materials_arrival_day", materials_arrival_day))
	pending_supplier = str(config.get_value("company", "pending_supplier", pending_supplier))
	market_price = int(config.get_value("market", "price", market_price))
	player_price = int(config.get_value("market", "player_price", player_price))
	marketing_days = int(config.get_value("market", "marketing_days", marketing_days))
	market_demand = int(config.get_value("market", "demand", market_demand))
	market_competition = int(config.get_value("market", "competition", market_competition))
	market_trend = str(config.get_value("market", "trend", market_trend))
	selected_market = str(config.get_value("expansion", "selected_market", selected_market))
	branch_auto_restock = config.get_value("expansion", "branch_auto_restock", {})
	pricing_strategies = config.get_value("expansion", "pricing_strategies", {})
	unlocked_markets = Array(config.get_value("expansion", "unlocked_markets", PackedStringArray(["Одеса"])))
	market_tax_rate = int(config.get_value("expansion", "tax_rate", market_tax_rate))
	pending_export_goods = int(config.get_value("trade", "pending_export_goods", pending_export_goods))
	export_arrival_day = int(config.get_value("trade", "export_arrival_day", export_arrival_day))
	export_destination = str(config.get_value("trade", "export_destination", export_destination))
	export_payout = int(config.get_value("trade", "export_payout", export_payout))
	export_freight_cost = int(config.get_value("trade", "export_freight_cost", export_freight_cost))
	pending_china_import = int(config.get_value("trade", "pending_china_import", pending_china_import))
	china_import_arrival_day = int(config.get_value("trade", "china_import_arrival_day", china_import_arrival_day))
	china_import_total_cost = int(config.get_value("trade", "china_import_total_cost", china_import_total_cost))
	china_contract_active = bool(config.get_value("trade", "china_contract_active", china_contract_active))
	selected_china_supplier = str(config.get_value("trade", "selected_china_supplier", selected_china_supplier))
	pending_china_supplier = str(config.get_value("trade", "pending_china_supplier", pending_china_supplier))
	pending_china_quality = float(config.get_value("trade", "pending_china_quality", pending_china_quality))
	raw_material_quality = float(config.get_value("trade", "raw_material_quality", raw_material_quality))
	selected_recipe = str(config.get_value("production", "selected_recipe", selected_recipe))
	factory_upgrade_level = int(config.get_value("production", "factory_upgrade_level", factory_upgrade_level))
	brand_name = str(config.get_value("production", "brand_name", brand_name))
	brand_awareness = clampi(int(config.get_value("production", "brand_awareness", brand_awareness)), 0, 100)
	brand_campaign_days = maxi(0, int(config.get_value("production", "brand_campaign_days", 0)))
	if not PRODUCT_RECIPES.has(selected_recipe):
		selected_recipe = "daily"
	factory_upgrade_level = clampi(factory_upgrade_level, 0, 3)
	if not CHINA_SUPPLIERS.has(selected_china_supplier):
		selected_china_supplier = "standard"
	if not CITY_MARKETS.has(selected_market):
		selected_market = "Одеса"
	rival_prices = config.get_value("market", "rival_prices", rival_prices)
	rival_market_shares = config.get_value("market", "rival_market_shares", rival_market_shares)
	rival_brand_strength = config.get_value("market", "rival_brand_strength", rival_brand_strength)
	customer_segments = config.get_value("market", "customer_segments", customer_segments)
	market_states = config.get_value("expansion", "market_states", {})
	city_branches = config.get_value("expansion", "city_branches", {})
	branch_shipment_destination = str(config.get_value("trade", "branch_shipment_destination", ""))
	branch_shipment_product = str(config.get_value("trade", "branch_shipment_product", "daily"))
	if not PRODUCT_RECIPES.has(branch_shipment_product):
		branch_shipment_product = "daily"
	branch_shipment_units = int(config.get_value("trade", "branch_shipment_units", 0))
	branch_shipment_arrival_day = int(config.get_value("trade", "branch_shipment_arrival_day", 0))
	branch_shipment_freight = int(config.get_value("trade", "branch_shipment_freight", 0))
	trucks = maxi(0, int(config.get_value("fleet", "trucks", 0)))
	drivers = clampi(int(config.get_value("fleet", "drivers", 0)), 0, trucks)
	if branch_shipment_units > 0 and (not CITY_MARKETS.has(branch_shipment_destination) or not unlocked_markets.has(branch_shipment_destination) or not bool(city_branches.get(branch_shipment_destination, {}).get("open", false))):
		branch_shipment_destination = ""
		branch_shipment_units = 0
		branch_shipment_arrival_day = 0
		branch_shipment_freight = 0
	if market_states.is_empty():
		_store_selected_market_state()
	else:
		_load_selected_market_state()
	market_tax_rate = int(CITY_MARKETS[selected_market].tax)
	plot_rows = clampi(int(config.get_value("world", "plot_rows", 6)), 6, MAX_PLOT_ROWS)
	var saved: PackedStringArray = config.get_value("world", "buildings", PackedStringArray())
	if saved.size() >= BASE_PLOT_COUNT:
		buildings = Array(saved)
	buildings.resize(plot_rows * PLOT_COLUMNS)
	for i in range(buildings.size()):
		if buildings[i] == null:
			buildings[i] = ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
