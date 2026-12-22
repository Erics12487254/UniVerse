class_name StoreOwnerController
extends CharacterBody3D

@export var walk_speed := 4.0
@export var mouse_sensitivity := 0.0025
@export var interaction_distance := 3.0

@onready var camera: Camera3D = $Camera3D
@onready var interaction_hint: Label = $"../HUD/InteractionHint"
@onready var inventory_panel: Control = $"../HUD/InventoryPanel"
@onready var inventory_list: Label = $"../HUD/InventoryPanel/InventoryMargin/InventoryContent/InventoryList"
@onready var help_panel: Control = $"../HUD/Panel"

var layout_mode_active := false
var _look_pitch := 0.0
var inventory: Array[String] = []
var inventory_open := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.current = true
	_update_inventory_ui()


func _physics_process(delta: float) -> void:
	if layout_mode_active:
		velocity = Vector3.ZERO
		return
	if inventory_open:
		velocity = Vector3.ZERO
		return

	var input_direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_direction.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_direction.x += 1.0

	if input_direction.length_squared() > 1.0:
		input_direction = input_direction.normalized()

	var move_direction := global_basis * Vector3(input_direction.x, 0.0, input_direction.y)
	velocity.x = move_direction.x * walk_speed
	velocity.z = move_direction.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 9.8 * delta

	move_and_slide()
	_update_interaction_hint()


func _unhandled_input(event: InputEvent) -> void:
	if layout_mode_active:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_look_pitch = clampf(
			_look_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(-80.0),
			deg_to_rad(80.0)
		)
		camera.rotation.x = _look_pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		if key_event.keycode == KEY_E:
			_toggle_inventory()
			get_viewport().set_input_as_handled()
		elif key_event.keycode == KEY_F:
			_interact_with_target()
			get_viewport().set_input_as_handled()
		elif key_event.keycode == KEY_Q:
			help_panel.visible = not help_panel.visible
			get_viewport().set_input_as_handled()
		elif key_event.keycode == KEY_ESCAPE:
			inventory_open = false
			inventory_panel.visible = false
			help_panel.visible = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_viewport().set_input_as_handled()
		elif key_event.keycode == KEY_V:
			_toggle_mouse_capture()
			get_viewport().set_input_as_handled()
	elif (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
		and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
		and not inventory_open
	):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()


func set_layout_mode(is_active: bool, recapture_mouse: bool = true) -> void:
	layout_mode_active = is_active
	velocity = Vector3.ZERO
	if is_active:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif recapture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _toggle_mouse_capture() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _toggle_inventory() -> void:
	inventory_open = not inventory_open
	inventory_panel.visible = inventory_open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if inventory_open else Input.MOUSE_MODE_CAPTURED
	_update_inventory_ui()


func _update_inventory_ui() -> void:
	var lines := ["Capacity: %d / 6" % inventory.size(), ""]
	if inventory.is_empty():
		lines.append("Empty")
	else:
		for index in range(6):
			if index < inventory.size():
				lines.append("Slot %d: %s" % [index + 1, inventory[index].capitalize()])
			else:
				lines.append("Slot %d: Empty" % [index + 1])
	inventory_list.text = "\n".join(lines)


func _update_interaction_hint() -> void:
	var target := _get_aimed_target()
	if target == null:
		interaction_hint.visible = false
		return
	if target is StockPickup:
		var pickup := target as StockPickup
		if inventory.size() >= 6:
			interaction_hint.text = "Inventory full (6/6)"
		else:
			interaction_hint.text = "F: Pick up 1 %s | Available: %d | Inventory: %d/6" % [pickup.display_title, pickup.available_count, inventory.size()]
	else:
		var display := target as StockedDisplay
		var matching_items := inventory.count(display.product_id)
		if matching_items == 0:
			interaction_hint.text = "Shelf needs %s | Inventory: %d/6" % [display.product_id.capitalize(), inventory.size()]
		else:
			interaction_hint.text = "F: Restock %s with 1 item | Stock: %d/%d" % [display.display_title, display.stock_count, display.products_per_row * display.max_rows]
	interaction_hint.visible = true


func _interact_with_target() -> void:
	var target := _get_aimed_target()
	if target is StockPickup:
		var pickup := target as StockPickup
		if inventory.size() < 6 and pickup.available_count > 0:
			inventory.append(pickup.product_id)
			pickup.available_count -= 1
			_update_inventory_ui()
		_update_interaction_hint()
		return
	if not target is StockedDisplay:
		return
	var display := target as StockedDisplay
	var item_index := inventory.find(display.product_id)
	if item_index < 0:
		_update_interaction_hint()
		return
	var accepted := display.add_matching_stock(display.product_id, 1)
	if accepted > 0:
		inventory.remove_at(item_index)
		_update_inventory_ui()
	_update_interaction_hint()


func _get_aimed_target() -> Node:
	var ray_start := camera.global_position
	var ray_end := ray_start - camera.global_basis.z * interaction_distance
	var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end, 1)
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return null

	var collider := result["collider"] as Node
	while collider != null:
		if collider is StockedDisplay or collider is StockPickup:
			return collider
		collider = collider.get_parent()
	return null
