class_name ShelfSlot
extends Interactable

signal filled_changed

var required: ItemDefinition
var filled: bool = false
var render_layer: int = 1

var _target: Node3D


func _ready() -> void:
	super._ready()
	add_to_group("shelf_slot")
	if get_node_or_null("CollisionShape3D") == null:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var cell := ItemVisual.CELL
		box.size = Vector3(cell + 0.08, cell + 0.08, cell + 0.08)
		shape.shape = box
		shape.position.y = cell * 0.5
		add_child(shape)
	_show_target()


func get_prompt() -> String:
	if filled or required == null:
		return ""
	var held := Inventory.first_held()
	if held != null and held.matches(required):
		return "Place %s" % required.display_name
	return "Needs %s" % required.display_name


func interact(_player: Node) -> void:
	if filled:
		return
	if required == null:
		return
	var held := Inventory.first_held()
	if held == null:
		GameState.toast("Needs %s" % required.display_name)
		return
	if not held.matches(required):
		GameState.toast("It doesn't go there")
		return
	Inventory.take_first_held()
	_place_match()


func _show_target() -> void:
	if _target != null:
		_target.queue_free()
		_target = null
	if required == null:
		return
	_target = ItemVisual.make(required, "Target")
	add_child(_target)
	ItemVisual.set_layers(_target, render_layer)


func _place_match() -> void:
	filled = true
	GameState.toast("Placed %s" % required.display_name)
	filled_changed.emit()
