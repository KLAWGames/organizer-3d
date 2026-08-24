class_name WorldItem
extends Interactable

@export var definition: ItemDefinition
@export var render_layer: int = 1


func _ready() -> void:
	super._ready()
	add_to_group("world_item")
	if get_node_or_null("CollisionShape3D") == null:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.45, 0.45, 0.45)
		shape.shape = box
		shape.position.y = 0.22
		add_child(shape)
	if definition != null and get_node_or_null("Visual") == null:
		add_child(ItemVisual.make(definition, "Visual"))
	ItemVisual.set_layers(self, render_layer)


func get_prompt() -> String:
	var item_name := definition.display_name if definition != null else "item"
	return "Pick up %s" % item_name


func interact(player: Node) -> void:
	if definition == null:
		return
	if not Inventory.add(definition):
		return
	GameState.toast("Picked up %s" % definition.display_name)
	if player != null and player.has_method("clear_aim"):
		player.clear_aim()
	queue_free()


static func spawn(def: ItemDefinition, at: Vector3, parent: Node, layer: int = GameState.LAYER_DEFAULT) -> WorldItem:
	var item := WorldItem.new()
	item.definition = def
	item.render_layer = layer
	parent.add_child(item)
	item.global_position = at
	return item
