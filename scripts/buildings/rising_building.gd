class_name RisingBuilding
extends Node3D

@export var building_id: StringName
@export var rise_height: float = 3.6
@export var rise_time: float = 2.0

var _risen: bool = false
var _pile_defs: Array[ItemDefinition] = []
var _pile_origin: Vector3 = Vector3.ZERO
var _pile_extents: Vector3 = Vector3(2.2, 0.9, 1.8)
var _pile_layer: int = 1
var _pile_seed: int = 1


func _ready() -> void:
	GameState.register_building(building_id, self)
	position.y = -rise_height
	_set_active(false)
	var zone := get_node_or_null("InteriorZone")
	if zone is InteriorZone:
		(zone as InteriorZone).building_id = building_id


func configure_pile(defs: Array[ItemDefinition], origin: Vector3, extents: Vector3, layer: int, rng_seed: int) -> void:
	_pile_defs = defs
	_pile_origin = origin
	_pile_extents = extents
	_pile_layer = layer
	_pile_seed = rng_seed


func rise() -> void:
	if _risen:
		return
	_risen = true
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", 0.0, rise_time)
	tween.finished.connect(_on_risen)


func _on_risen() -> void:
	_set_active(true)
	_spawn_pile()


func _spawn_pile() -> void:
	if _pile_defs.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _pile_seed + 17
	var cols := 20
	var rows := 12
	var per_layer := cols * rows
	var span_x := maxf(_pile_extents.x * 2.0, 0.7)
	var span_z := maxf(_pile_extents.z * 2.0, 0.7)
	var spacing_x := span_x / float(cols)
	var spacing_z := span_z / float(rows)
	var spacing_y := 0.32
	for i in _pile_defs.size():
		var layer := int(i / per_layer)
		var rem := i % per_layer
		var ix := rem % cols
		var iz := int(rem / cols)
		var offset := Vector3(
			-_pile_extents.x + (float(ix) + 0.5) * spacing_x + rng.randf_range(-0.08, 0.08),
			0.18 + float(layer) * spacing_y + rng.randf_range(-0.02, 0.05),
			-_pile_extents.z + (float(iz) + 0.5) * spacing_z + rng.randf_range(-0.08, 0.08)
		)
		var at := to_global(_pile_origin + offset)
		var item := WorldItem.spawn(_pile_defs[i], at, self, _pile_layer, false)
		item.rotation_degrees = Vector3(
			rng.randf_range(-12.0, 12.0),
			rng.randf_range(0.0, 360.0),
			rng.randf_range(-12.0, 12.0)
		)


func _set_active(active: bool) -> void:
	var zone := get_node_or_null("InteriorZone") as Area3D
	if zone != null:
		zone.monitoring = active
		zone.monitorable = active
	_toggle_collision(self, active)


func _toggle_collision(node: Node, active: bool) -> void:
	if node is CollisionObject3D and (node as CollisionObject3D).collision_layer == 0:
		return
	if node is CollisionShape3D:
		(node as CollisionShape3D).disabled = not active
	for child in node.get_children():
		_toggle_collision(child, active)
