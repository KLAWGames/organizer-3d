extends Node

signal changed
signal pickup_failed
signal toasted(text: String)

var slot_count: int = 1
var slots: Array = []


func _ready() -> void:
	_resize_slots()


func set_slot_count(n: int) -> void:
	slot_count = maxi(1, n)
	_resize_slots()
	changed.emit()


func _resize_slots() -> void:
	while slots.size() < slot_count:
		slots.append(null)
	if slots.size() > slot_count:
		slots.resize(slot_count)


func can_pickup() -> bool:
	for slot in slots:
		if slot == null:
			return true
	return false


func add(item: ItemDefinition) -> bool:
	if item == null:
		return false
	for i in slots.size():
		if slots[i] == null:
			slots[i] = item
			changed.emit()
			return true
	pickup_failed.emit()
	toasted.emit("Hands full")
	return false


func remove_first(id: StringName) -> ItemDefinition:
	for i in slots.size():
		var item: ItemDefinition = slots[i]
		if item != null and item.id == id:
			slots[i] = null
			changed.emit()
			return item
	return null


func take_first_held() -> ItemDefinition:
	for i in slots.size():
		var item: ItemDefinition = slots[i]
		if item != null:
			slots[i] = null
			changed.emit()
			return item
	return null


func first_held() -> ItemDefinition:
	for slot in slots:
		if slot != null:
			return slot
	return null


func held_items() -> Array[ItemDefinition]:
	var result: Array[ItemDefinition] = []
	for slot in slots:
		if slot != null:
			result.append(slot)
	return result
