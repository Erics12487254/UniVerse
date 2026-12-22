extends Node3D

const FLOOR_TILE: PackedScene = preload("res://assets/models/floor_white.glb")
const WALL_PANEL: PackedScene = preload("res://assets/models/wall_band.glb")

@onready var floor_root: Node3D = $GeneratedGeometry/Floor
@onready var walls_root: Node3D = $GeneratedGeometry/Walls


func _ready() -> void:
	_build_floor()
	_build_walls()
	_build_stockyard()


func _build_stockyard() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "StockyardGround"
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(13.0, 0.1, 6.0)
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.18, 0.23, 0.29)
	ground.material_override = ground_material
	ground.position = Vector3(0.0, -0.05, 9.5)
	add_child(ground)
	var body := StaticBody3D.new()
	body.name = "StockyardFloorCollision"
	body.position = Vector3(0.0, -0.06, 9.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(13.0, 0.12, 6.0)
	shape.shape = box
	body.add_child(shape)
	add_child(body)


func _build_floor() -> void:
	for x in range(-6, 7):
		for z in range(-6, 7):
			_place_model(floor_root, FLOOR_TILE, "FloorTile_%d_%d" % [x, z], Vector3(x, 0.0, z))

	var floor_body := StaticBody3D.new()
	floor_body.name = "WalkableFloor"
	floor_body.position.y = -0.06
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(13.0, 0.12, 13.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_root.add_child(floor_body)


func _build_walls() -> void:
	for x in range(-6, 7):
		_add_wall_panel("BackWall_%d" % x, Vector3(x, 0.0, -6.5))

	for z in range(-6, 7):
		_add_wall_panel("LeftWall_%d" % z, Vector3(-6.5, 0.0, z), true)
		_add_wall_panel("RightWall_%d" % z, Vector3(6.5, 0.0, z), true)

	for x in [-6, -5, -4, -3, 3, 4, 5, 6]:
		_add_wall_panel("FrontWall_%d" % x, Vector3(x, 0.0, 6.5))


func _add_wall_panel(node_name: String, position: Vector3, is_side_wall: bool = false) -> void:
	var yaw_degrees := 90.0 if is_side_wall else 0.0
	_place_model(walls_root, WALL_PANEL, node_name, position, yaw_degrees)

	var wall_body := StaticBody3D.new()
	wall_body.name = "%s_Collision" % node_name
	wall_body.position = position
	wall_body.rotation_degrees.y = yaw_degrees
	var wall_shape := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(1.0, 3.2, 0.19)
	wall_shape.shape = wall_box
	wall_shape.position.y = 1.6
	wall_body.add_child(wall_shape)
	walls_root.add_child(wall_body)


func _place_model(
	parent: Node3D,
	packed_scene: PackedScene,
	node_name: String,
	position: Vector3,
	yaw_degrees: float = 0.0
) -> void:
	var model := packed_scene.instantiate() as Node3D
	if model == null:
		push_error("Expected a Node3D root for model: %s" % node_name)
		return

	model.name = node_name
	model.position = position
	model.rotation_degrees.y = yaw_degrees
	parent.add_child(model)
