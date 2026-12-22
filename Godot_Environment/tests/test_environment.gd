extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://scenes/galactic_mart.tscn") as PackedScene
	if not _require(packed_scene != null, "Main scene should load."):
		return

	var scene := packed_scene.instantiate()
	root.add_child(scene)
	await process_frame

	if not _require(scene.get_node_or_null("StoreLayout/Locations/Entrance") != null, "Entrance waypoint is missing."):
		return
	if not _require(scene.get_node_or_null("StoreLayout/Locations/ShelfArea") != null, "ShelfArea waypoint is missing."):
		return
	if not _require(scene.get_node_or_null("StoreLayout/Locations/Checkout") != null, "Checkout waypoint is missing."):
		return

	var player := scene.get_node_or_null("StoreOwner") as CharacterBody3D
	if not _require(player != null and player.get_node_or_null("CollisionShape3D") != null, "Player collision is missing."):
		return

	var displays := get_nodes_in_group("stocked_display")
	if not _require(displays.size() == 6, "Expected six stocked displays."):
		return

	var gondola := scene.get_node("StoreLayout/Fixtures/GondolaLeft") as StockedDisplay
	var product_visuals := gondola.get_node("StockProductVisuals")
	var stock_before := gondola.stock_count
	gondola.add_stock(5)
	await process_frame
	if not _require(gondola.stock_count == stock_before + 5, "Restocking should increase the stock count."):
		return
	if not _require(product_visuals.get_child_count() == gondola.max_visual_products, "Restocking should fill the visible product row."):
		return

	var layout := scene.get_node("LayoutMode")
	var clear_position := bool(layout.call(
		"_is_valid_placement",
		Vector3(0.0, 0.0, 1.0),
		0.0,
		gondola
	))
	var outside_position := bool(layout.call(
		"_is_valid_placement",
		Vector3(4.0, 0.0, 0.0),
		0.0,
		gondola
	))
	var overlapping_position := bool(layout.call(
		"_is_valid_placement",
		Vector3(1.35, 0.0, -0.75),
		0.0,
		gondola
	))
	var checkout_position := bool(layout.call(
		"_is_valid_placement",
		Vector3(2.35, 0.0, 2.15),
		0.0,
		gondola
	))

	if not _require(clear_position, "A clear in-store grid position should be accepted."):
		return
	if not _require(not outside_position, "Placement outside the store should be rejected."):
		return
	if not _require(not overlapping_position, "Overlapping another display should be rejected."):
		return
	if not _require(not checkout_position, "Overlapping the checkout should be rejected."):
		return

	print("Galactic Mart smoke tests passed.")
	quit(0)


func _require(condition: bool, message: String) -> bool:
	if condition:
		return true

	push_error(message)
	quit(1)
	return false
