class_name RisingBuilding
extends Node3D

@export var building_id: StringName
@export var rise_height: float = 3.6
@export var rise_time: float = 2.0

var _risen: bool = false
var _shell_meshes: Array[MeshInstance3D] = []
var _shell_materials: Array[StandardMaterial3D] = []


func _ready() -> void:
	GameState.register_building(building_id, self)
	position.y = -rise_height
	_set_active(false)
	var zone := get_node_or_null("InteriorZone")
	if zone is InteriorZone:
		(zone as InteriorZone).building_id = building_id


func register_shell(mesh: MeshInstance3D, material: StandardMaterial3D) -> void:
	_shell_meshes.append(mesh)
	_shell_materials.append(material)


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


func set_shell_transparent(transparent: bool) -> void:
	var alpha := 0.25 if transparent else 1.0
	var tween := create_tween()
	tween.set_parallel(true)
	for mat in _shell_materials:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tween.tween_property(mat, "albedo_color:a", alpha, 0.35)


func _set_active(active: bool) -> void:
	var zone := get_node_or_null("InteriorZone") as Area3D
	if zone != null:
		zone.monitoring = active
		zone.monitorable = active
	_toggle_collision(self, active)


func _toggle_collision(node: Node, active: bool) -> void:
	if node is CollisionShape3D:
		(node as CollisionShape3D).disabled = not active
	for child in node.get_children():
		_toggle_collision(child, active)
