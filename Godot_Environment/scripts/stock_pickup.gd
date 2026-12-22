class_name StockPickup
extends StaticBody3D

@export var product_id := "soda"
@export var display_title := "Soda"
@export var pickup_amount := 6
@export var available_count := 24

func _ready() -> void:
	add_to_group("stock_pickup")
	var label := get_node_or_null("Label") as Label3D
	if label != null:
		label.visible = false

