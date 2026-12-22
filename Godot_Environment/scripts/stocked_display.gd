class_name StockedDisplay
extends Node3D

@export var display_title := "Shelf"
@export var model_scene: PackedScene
@export var product_scene: PackedScene
@export var footprint := Vector2(1.0, 1.0)
@export var collision_height := 1.8
@export var stock_count := 3
@export var label_offset := Vector3(0.0, 2.2, 0.0)
@export var product_origin := Vector3(-0.25, 1.2, 0.25)
@export var product_spacing := Vector3(0.16, 0.0, 0.0)
@export var row_offset := Vector3(0.0, 0.0, -0.24)
@export var product_scale := 1.0
@export var product_id := "soda"
@export var products_per_row := 6
@export var max_rows := 2
@export var max_visual_products := 12

var _collision_body: StaticBody3D
var _stock_label: Label3D
var _product_container: Node3D


func _ready() -> void:
	add_to_group("stocked_display")
	_create_fixture_model()
	_create_collision()
	_create_stock_label()
	_create_product_container()
	_refresh_stock_display()


func get_footprint_at(yaw_degrees: float) -> Vector2:
	var quarter_turns := int(roundf(yaw_degrees / 90.0))
	if abs(quarter_turns) % 2 == 1:
		return Vector2(footprint.y, footprint.x)
	return footprint


func set_layout_selected(is_selected: bool) -> void:
	if is_instance_valid(_collision_body):
		_collision_body.collision_layer = 0 if is_selected else 1


func add_stock(amount: int = 5) -> void:
	if amount <= 0:
		push_error("Stock additions must be a positive amount.")
		return

	stock_count = mini(stock_count + amount, products_per_row * max_rows)
	_refresh_stock_display()


func add_matching_stock(item_id: String, amount: int) -> int:
	if item_id != product_id or amount <= 0:
		return 0
	var accepted := mini(amount, products_per_row * max_rows - stock_count)
	if accepted > 0:
		stock_count += accepted
		_refresh_stock_display()
	return accepted


func _create_fixture_model() -> void:
	if model_scene == null:
		push_error("No fixture model is configured for %s." % name)
		return

	var model := model_scene.instantiate() as Node3D
	if model == null:
		push_error("Fixture model root must be a Node3D for %s." % name)
		return

	model.name = "FixtureModel"
	add_child(model)


func _create_collision() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "FixtureCollision"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 1
	add_child(_collision_body)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(footprint.x, collision_height, footprint.y)
	shape.shape = box
	shape.position.y = collision_height * 0.5
	_collision_body.add_child(shape)


func _create_stock_label() -> void:
	_stock_label = Label3D.new()
	_stock_label.name = "StockLabel"
	_stock_label.position = label_offset
	_stock_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_stock_label.font_size = 30
	_stock_label.pixel_size = 0.006
	_stock_label.outline_size = 8
	_stock_label.modulate = Color(0.55, 0.95, 1.0, 1.0)
	add_child(_stock_label)


func _create_product_container() -> void:
	_product_container = Node3D.new()
	_product_container.name = "StockProductVisuals"
	add_child(_product_container)


func _refresh_stock_display() -> void:
	if _stock_label != null:
		_stock_label.text = "%s\nStock: %d/%d" % [display_title, stock_count, products_per_row * max_rows]

	if _product_container == null:
		return

	for child in _product_container.get_children():
		child.queue_free()

	if stock_count == 0:
		return
	if product_scene == null:
		push_error("No product model is configured for %s." % name)
		return

	var shown_count := mini(stock_count, mini(max_visual_products, products_per_row * max_rows))
	for index in range(shown_count):
		var product := product_scene.instantiate() as Node3D
		if product == null:
			push_error("Product model root must be a Node3D for %s." % name)
			return

		product.name = "StockProduct_%d" % index
		var row: int = floori(float(index) / float(products_per_row))
		var column: int = index % products_per_row
		product.position = product_origin + product_spacing * column + row_offset * row
		product.scale = Vector3.ONE * product_scale
		_product_container.add_child(product)
