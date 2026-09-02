class_name Shelf
extends Node3D

signal completed

@export var grants_key: bool = true
@export var completes_slice: bool = false

var slots: Array[ShelfSlot] = []
var _done: bool = false


func register_slot(slot: ShelfSlot) -> void:
	slots.append(slot)
	slot.filled_changed.connect(_on_slot_filled)


func _on_slot_filled() -> void:
	if _done:
		return
	for slot in slots:
		if not slot.filled:
			return
	_done = true
	if grants_key:
		_grant_key()
	if completes_slice:
		GameState.toast("The house is in order")
	completed.emit()


func _grant_key() -> void:
	var key := ItemCatalog.make_key()
	if Inventory.add(key):
		GameState.toast("You got a key")
		return
	var lip := global_transform.origin + global_transform.basis.z * 0.45 + Vector3(0.0, 0.2, 0.0)
	var parent := get_parent()
	if parent == null:
		parent = self
	var layer := GameState.LAYER_DEFAULT
	var building := get_parent()
	if building is RisingBuilding:
		layer = GameState.render_layer_for_building((building as RisingBuilding).building_id)
	WorldItem.spawn(key, lip, parent, layer, true)
	GameState.toast("A key sits on the shelf")
