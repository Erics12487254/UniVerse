extends CanvasLayer

@onready var status_label: Label = $Panel/Margin/Content/Status
@onready var start_button: Button = $Panel/Margin/Content/Controls/StartButton
@onready var pause_button: Button = $Panel/Margin/Content/Controls/PauseButton
@onready var reset_button: Button = $Panel/Margin/Content/Controls/ResetButton


func _ready() -> void:
	start_button.pressed.connect(_start_scene)
	pause_button.pressed.connect(_pause_scene)
	reset_button.pressed.connect(_reset_scene)
	_set_status(false)


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	if key_event.keycode == KEY_SPACE:
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_R:
		_reset_scene()
		get_viewport().set_input_as_handled()
	elif get_tree().paused and key_event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
	elif get_tree().paused and key_event.keycode == KEY_V:
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)
		get_viewport().set_input_as_handled()


func _start_scene() -> void:
	get_tree().paused = false
	_set_status(false)


func _pause_scene() -> void:
	get_tree().paused = true
	_set_status(true)


func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	_set_status(get_tree().paused)


func _reset_scene() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _set_status(is_paused: bool) -> void:
	status_label.text = "ENVIRONMENT PAUSED" if is_paused else "ENVIRONMENT ACTIVE"
