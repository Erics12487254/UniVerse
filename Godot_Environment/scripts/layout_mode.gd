extends Node

const SAFE_STORE_EDGE := 6.3
const GRID_SIZE := 1.0
const CHECKOUT_CENTER := Vector2(2.35, 2.15)
const CHECKOUT_SIZE := Vector2(2.1, 0.75)
const BLOCKER_CLEARANCE := 0.08

@onready var player: StoreOwnerController = $"../StoreOwner"
@onready var mode_status: Label = $"../HUD/Panel/Margin/Content/ModeStatus"

var _active := false
var _selected_display: StockedDisplay
var _original_transform := Transform3D.IDENTITY
var _previously_captured_mouse := true
var _placement_valid := false


func _ready() -> void:
	add_to_group("layout_mode_controller")
	_set_mode_status("LAYOUT: OFF")


func _process(_delta: float) -> void:
	if not _active or _selected_display == null:
		return

	_move_selected_to_mouse()
	_update_selected_status()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		if key_event.keycode == KEY_L:
			if _active:
				_exit_layout_mode()
			else:
				_enter_layout_mode()
			get_viewport().set_input_as_handled()
			return

		if _active and key_event.keycode == KEY_ESCAPE:
			if _selected_display != null:
				_cancel_placement()
			else:
				_exit_layout_mode()
			get_viewport().set_input_as_handled()
			return

		if _active and _selected_display != null:
			if key_event.keycode == KEY_Q:
				_rotate_selected(-90.0)
				get_viewport().set_input_as_handled()
			elif key_event.keycode == KEY_E:
				_rotate_selected(90.0)
				get_viewport().set_input_as_handled()
	elif _active and event is InputEventMouseButton and event.pressed:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if _selected_display == null:
				_select_display()
			else:
				_confirm_placement()
			get_viewport().set_input_as_handled()
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT and _selected_display != null:
			_cancel_placement()
			get_viewport().set_input_as_handled()


func _enter_layout_mode() -> void:
	_previously_captured_mouse = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_active = true
	player.set_layout_mode(true)
	_set_mode_status("LAYOUT: click a shelf or display to move it")


func _exit_layout_mode() -> void:
	if _selected_display != null:
		_cancel_placement()

	_active = false
	player.set_layout_mode(false, _previously_captured_mouse)
	_set_mode_status("LAYOUT: OFF")


func _select_display() -> void:
	var collider := _raycast_collider()
	while collider != null and not collider is StockedDisplay:
		collider = collider.get_parent()

	if collider == null:
		_set_mode_status("LAYOUT: click a shelf or display to select it")
		return

	_selected_display = collider as StockedDisplay
	_original_transform = _selected_display.transform
	_selected_display.set_layout_selected(true)
	_move_selected_to_mouse()
	_update_selected_status()


func _move_selected_to_mouse() -> void:
	var floor_point := _get_floor_point()
	if absf(floor_point.x) > 5000.0:
		return

	var grid_position := Vector3(
		roundf(floor_point.x / GRID_SIZE) * GRID_SIZE,
		0.0,
		roundf(floor_point.z / GRID_SIZE) * GRID_SIZE
	)
	_selected_display.global_position = grid_position
	_placement_valid = _is_valid_placement(
		grid_position,
		_selected_display.rotation_degrees.y,
		_selected_display
	)


func _rotate_selected(degrees: float) -> void:
	_selected_display.rotation_degrees.y = wrapf(
		_selected_display.rotation_degrees.y + degrees,
		0.0,
		360.0
	)
	_move_selected_to_mouse()


func _confirm_placement() -> void:
	_move_selected_to_mouse()
	if not _placement_valid:
		_update_selected_status()
		return

	_selected_display.set_layout_selected(false)
	var placed_title := _selected_display.display_title
	_selected_display = null
	_set_mode_status("LAYOUT: placed %s. Select another display or press L." % placed_title)


func _cancel_placement() -> void:
	_selected_display.transform = _original_transform
	_selected_display.set_layout_selected(false)
	_selected_display = null
	_set_mode_status("LAYOUT: placement cancelled")


func _update_selected_status() -> void:
	if _selected_display == null:
		return

	var message := "VALID - click places" if _placement_valid else "BLOCKED - wall or overlap"
	_set_mode_status("LAYOUT: %s | %s" % [_selected_display.display_title, message])


func _is_valid_placement(position: Vector3, yaw_degrees: float, display: StockedDisplay) -> bool:
	var size := display.get_footprint_at(yaw_degrees)
	var half_size := size * 0.5
	if (
		position.x - half_size.x < -SAFE_STORE_EDGE
		or position.x + half_size.x > SAFE_STORE_EDGE
		or position.z - half_size.y < -SAFE_STORE_EDGE
		or position.z + half_size.y > SAFE_STORE_EDGE
	):
		return false

	if _rectangles_overlap(
		Vector2(position.x, position.z),
		size,
		CHECKOUT_CENTER,
		CHECKOUT_SIZE
	):
		return false

	for node in get_tree().get_nodes_in_group("stocked_display"):
		var other := node as StockedDisplay
		if other == display:
			continue
		if _rectangles_overlap(
			Vector2(position.x, position.z),
			size,
			Vector2(other.global_position.x, other.global_position.z),
			other.get_footprint_at(other.rotation_degrees.y)
		):
			return false

	return true


func _rectangles_overlap(
	center_a: Vector2,
	size_a: Vector2,
	center_b: Vector2,
	size_b: Vector2
) -> bool:
	var required_separation := (size_a + size_b) * 0.5 + Vector2.ONE * BLOCKER_CLEARANCE
	return (
		absf(center_a.x - center_b.x) < required_separation.x
		and absf(center_a.y - center_b.y) < required_separation.y
	)


func _raycast_collider() -> Node:
	var camera := player.camera
	var ray_start := camera.project_ray_origin(get_viewport().get_mouse_position())
	var ray_end := ray_start + camera.project_ray_normal(get_viewport().get_mouse_position()) * 40.0
	var query := PhysicsRayQueryParameters3D.create(ray_start, ray_end, 1)
	var result: Dictionary = get_viewport().get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return null
	return result["collider"] as Node


func _get_floor_point() -> Vector3:
	var camera := player.camera
	var mouse_position := get_viewport().get_mouse_position()
	var ray_start := camera.project_ray_origin(mouse_position)
	var ray_direction := camera.project_ray_normal(mouse_position)
	if absf(ray_direction.y) < 0.0001:
		return Vector3(10000.0, 0.0, 10000.0)

	var distance := -ray_start.y / ray_direction.y
	if distance < 0.0:
		return Vector3(10000.0, 0.0, 10000.0)
	return ray_start + ray_direction * distance


func _set_mode_status(message: String) -> void:
	mode_status.text = message
