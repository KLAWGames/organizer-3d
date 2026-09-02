class_name WorldItem
extends Interactable

@export var definition: ItemDefinition
@export var render_layer: int = 1
@export var start_frozen: bool = false

var _thrown: bool = false
var _disturbed: bool = false
var _disturb_time: float = 0.0
const PILE_SLIDE_MAX := 0.32
const PILE_SPIN_MAX := 2.4
const DISTURB_SLIDE_MAX := 1.45
const DISTURB_SPIN_MAX := 7.0
const THROW_SETTLE_SPEED := 1.1
const DISTURB_KNOCK_SPEED := 0.55


func _ready() -> void:
	super._ready()
	add_to_group("world_item")
	if definition != null and get_node_or_null("Visual") == null:
		add_child(ItemVisual.make(definition, "Visual"))
	_setup_collision()
	_apply_physics()
	ItemVisual.set_layers(self, render_layer)


func get_prompt() -> String:
	var item_name := definition.display_name if definition != null else "item"
	return "Pick up %s" % item_name


func interact(player: Node) -> void:
	if definition == null:
		return
	freeze = true
	if not Inventory.add(definition):
		freeze = start_frozen
		_apply_physics()
		return
	GameState.toast("Picked up %s" % definition.display_name)
	if player != null and player.has_method("clear_aim"):
		player.clear_aim()
	queue_free()


static func spawn(def: ItemDefinition, at: Vector3, parent: Node, layer: int = GameState.LAYER_DEFAULT, frozen: bool = false) -> WorldItem:
	var item := WorldItem.new()
	item.definition = def
	item.render_layer = layer
	item.start_frozen = frozen
	parent.add_child(item)
	item.global_position = at
	return item


func _setup_collision() -> void:
	var existing := get_node_or_null("CollisionShape3D") as CollisionShape3D
	var visual := get_node_or_null("Visual")
	var size := ItemVisual.fitted_size(visual) if visual != null else Vector3(ItemVisual.CELL, ItemVisual.CELL, ItemVisual.CELL)
	size.x = maxf(size.x, 0.1)
	size.y = maxf(size.y, 0.1)
	size.z = maxf(size.z, 0.1)
	if existing == null:
		existing = CollisionShape3D.new()
		existing.name = "CollisionShape3D"
		add_child(existing)
	var box := BoxShape3D.new()
	box.size = size
	existing.shape = box
	existing.position = Vector3(0.0, size.y * 0.5, 0.0)


func _apply_physics() -> void:
	mass = 0.85
	continuous_cd = false
	can_sleep = true
	gravity_scale = 1.0
	_apply_pile_material()
	if start_frozen:
		freeze = true
		freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		collision_layer = GameState.PHYS_INTERACT
		collision_mask = 0
	else:
		freeze = false
		collision_layer = GameState.PHYS_INTERACT | GameState.PHYS_ITEMS
		collision_mask = GameState.PHYS_WORLD | GameState.PHYS_ITEMS


func is_in_flight() -> bool:
	return _thrown


func disturb() -> void:
	if freeze or _thrown:
		return
	_disturbed = true
	_disturb_time = 1.1
	linear_damp = 1.7
	angular_damp = 1.4
	if physics_material_override != null:
		physics_material_override.bounce = 0.02
		physics_material_override.friction = 0.72


func apply_launch(launch_velocity: Vector3) -> void:
	_thrown = true
	_disturbed = false
	linear_damp = 0.12
	angular_damp = 0.35
	if physics_material_override != null:
		physics_material_override.bounce = 0.08
		physics_material_override.friction = 0.8
	linear_velocity = launch_velocity
	angular_velocity = Vector3(randf_range(-8.0, 8.0), randf_range(-5.0, 5.0), randf_range(-8.0, 8.0))


func _apply_pile_material() -> void:
	_thrown = false
	_disturbed = false
	_disturb_time = 0.0
	linear_damp = 3.6
	angular_damp = 3.2
	var phys := physics_material_override
	if phys == null:
		phys = PhysicsMaterial.new()
		physics_material_override = phys
	phys.bounce = 0.0
	phys.friction = 0.92


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if freeze:
		return
	var floor_y := 0.0
	var parent := get_parent()
	if parent is Node3D:
		floor_y = (parent as Node3D).global_position.y
	var xf := state.transform
	if xf.origin.y < floor_y:
		xf.origin.y = floor_y
		state.transform = xf
	var vel := state.linear_velocity
	if _thrown:
		if vel.length() < THROW_SETTLE_SPEED and xf.origin.y <= floor_y + 0.45:
			_apply_pile_material()
		else:
			return
	if not _disturbed and vel.length() > DISTURB_KNOCK_SPEED:
		disturb()
	if _disturbed:
		_disturb_time -= state.step
		if _disturb_time <= 0.0 and vel.length() < 0.4:
			_apply_pile_material()
	var slide_max := DISTURB_SLIDE_MAX if _disturbed else PILE_SLIDE_MAX
	var spin_max := DISTURB_SPIN_MAX if _disturbed else PILE_SPIN_MAX
	var rise_max := 1.15 if _disturbed else 0.0
	vel.y = minf(vel.y, rise_max)
	var slide := Vector3(vel.x, 0.0, vel.z)
	if slide.length() > slide_max:
		slide = slide.normalized() * slide_max
	state.linear_velocity = Vector3(slide.x, vel.y, slide.z)
	var spin := state.angular_velocity
	if spin.length() > spin_max:
		state.angular_velocity = spin.normalized() * spin_max
