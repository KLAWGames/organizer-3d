class_name PlayerController
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.2
@export var look_sensitivity: float = 0.0025
@export var default_fov: float = 75.0
@export var zoom_fov: float = 38.0

@onready var camera: Camera3D = $Camera3D
@onready var interactor: RayCast3D = $Camera3D/Interactor

var _aimed: Interactable
var _mouse_captured: bool = false
var _skip_interact: bool = false
var _inspecting: bool = false
var _hand_anchor: Node3D
var _inspect_anchor: Node3D
var _held_visual: Node3D
var _shove_area: Area3D
var _throwing: bool = false
var _throw_charge: float = 0.0
const THROW_CHARGE_TIME := 1.15
const THROW_MIN_SPEED := 4.0
const THROW_MAX_SPEED := 22.0
const HAND_REST := Vector3(0.28, -0.20, -0.48)
const HAND_DISPLAY := 0.20
const INSPECT_DISPLAY := 0.26


func _ready() -> void:
	add_to_group("player")
	GameState.player = self
	_hand_anchor = Node3D.new()
	_hand_anchor.name = "HandAnchor"
	_hand_anchor.position = HAND_REST
	camera.add_child(_hand_anchor)
	_inspect_anchor = Node3D.new()
	_inspect_anchor.name = "InspectAnchor"
	_inspect_anchor.position = Vector3(0.0, -0.02, -1.05)
	camera.add_child(_inspect_anchor)
	Inventory.changed.connect(_refresh_held_visual)
	collision_layer = GameState.PHYS_WORLD
	collision_mask = GameState.PHYS_WORLD
	camera.fov = default_fov
	_build_shove_area()
	call_deferred("_set_mouse_captured", true)


func _exit_tree() -> void:
	if GameState.player == self:
		GameState.player = null


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mouse"):
		if _throwing:
			_cancel_throw()
			get_viewport().set_input_as_handled()
			return
		if _inspecting:
			_end_inspect()
			_set_mouse_captured(false)
		else:
			_set_mouse_captured(not _mouse_captured)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("drop") and _mouse_captured:
		_begin_throw()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_released("drop"):
		_release_throw()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("inspect") and _mouse_captured:
		if not _throwing:
			_begin_inspect()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_released("inspect"):
		_end_inspect()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed:
		if not _mouse_captured:
			_set_mouse_captured(true)
			_skip_interact = true
			get_viewport().set_input_as_handled()
			return
	if _mouse_captured and event is InputEventMouseMotion:
		var look_scale := camera.fov / default_fov if default_fov > 0.001 else 1.0
		if _inspecting and _held_visual != null:
			_held_visual.rotate_y(-event.relative.x * 0.01)
			_held_visual.rotate_x(-event.relative.y * 0.01)
		else:
			rotate_y(-event.relative.x * look_sensitivity * look_scale)
			camera.rotate_x(-event.relative.y * look_sensitivity * look_scale)
			camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	elif Input.is_action_just_pressed("jump") and not _inspecting:
		velocity.y = jump_velocity

	if _inspecting:
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
		if direction != Vector3.ZERO:
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed)
			velocity.z = move_toward(velocity.z, 0.0, move_speed)
	move_and_slide()
	_shove_bodies()
	if _throwing:
		_throw_charge = clampf(_throw_charge + delta / THROW_CHARGE_TIME, 0.0, 1.0)
		_hand_anchor.position = HAND_REST.lerp(Vector3(0.08, -0.12, -0.32), _throw_charge)
	_update_zoom(delta)
	if _inspecting or _throwing:
		return
	_update_aim()

	if _skip_interact:
		_skip_interact = false
	elif Input.is_action_just_pressed("interact"):
		_try_interact()


func get_prompt() -> String:
	if _throwing:
		return "Hold to charge  ·  release Q to throw  ·  Esc cancel"
	if _inspecting:
		return "Release F to stop inspecting"
	if _aimed != null:
		return _aimed.get_prompt()
	return ""


func is_throw_aiming() -> bool:
	return _throwing


func throw_power() -> float:
	return _throw_charge


func clear_aim() -> void:
	if _aimed != null:
		_aimed.set_highlighted(false)
	_aimed = null


func _update_aim() -> void:
	var next: Interactable = null
	if interactor.is_colliding():
		var collider := interactor.get_collider()
		if collider is Interactable:
			next = collider
	if next == _aimed:
		return
	if _aimed != null:
		_aimed.set_highlighted(false)
	_aimed = next
	if _aimed != null:
		_aimed.set_highlighted(true)


func _try_interact() -> void:
	if _aimed == null:
		return
	_aimed.interact(self)


func _begin_throw() -> void:
	if _throwing:
		return
	if Inventory.first_held() == null:
		GameState.toast("You aren't holding anything")
		return
	_end_inspect()
	_throwing = true
	_throw_charge = 0.0
	clear_aim()


func _release_throw() -> void:
	if not _throwing:
		return
	var power := throw_power()
	var launch := _throw_velocity(power)
	var origin := _throw_origin()
	_end_throw_aim()
	var item := Inventory.take_first_held()
	if item == null:
		return
	var layer := GameState.LAYER_DEFAULT
	if GameState.current_interior != &"":
		layer = GameState.render_layer_for_building(GameState.current_interior)
	var world_item := WorldItem.spawn(item, origin, get_parent(), layer, false)
	world_item.apply_launch(launch)


func _cancel_throw() -> void:
	if not _throwing:
		return
	_end_throw_aim()


func _end_throw_aim() -> void:
	_throwing = false
	_throw_charge = 0.0
	_hand_anchor.position = HAND_REST


func _throw_origin() -> Vector3:
	return camera.global_position + (-camera.global_transform.basis.z * 0.85) + Vector3(0.0, -0.05, 0.0)


func _throw_velocity(power: float) -> Vector3:
	var speed := lerpf(THROW_MIN_SPEED, THROW_MAX_SPEED, power)
	return -camera.global_transform.basis.z * speed


func _shove_bodies() -> void:
	if _shove_area == null:
		return
	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if horiz.length() < 0.25:
		return
	var walk := horiz.normalized()
	for collider in _shove_area.get_overlapping_bodies():
		if not (collider is RigidBody3D):
			continue
		var body := collider as RigidBody3D
		if body.freeze:
			continue
		if body is WorldItem:
			var item := body as WorldItem
			if item.is_in_flight():
				continue
			item.disturb()
		var away := body.global_position - global_position
		away.y = 0.0
		if away.length_squared() < 0.0004:
			away = walk
		else:
			away = away.normalized()
		var slide := (walk * 0.4 + away * 0.6).normalized() * 1.05
		body.linear_velocity = Vector3(slide.x, maxf(body.linear_velocity.y, 0.45), slide.z)
		body.angular_velocity = Vector3(
			walk.z * 4.5 + randf_range(-1.5, 1.5),
			randf_range(-2.0, 2.0),
			-walk.x * 4.5 + randf_range(-1.5, 1.5)
		)


func _update_zoom(delta: float) -> void:
	var want := zoom_fov if Input.is_action_pressed("zoom") and not _inspecting else default_fov
	camera.fov = lerpf(camera.fov, want, clampf(delta * 10.0, 0.0, 1.0))


func _build_shove_area() -> void:
	_shove_area = Area3D.new()
	_shove_area.name = "ShoveArea"
	_shove_area.collision_layer = 0
	_shove_area.collision_mask = GameState.PHYS_ITEMS
	_shove_area.monitoring = true
	_shove_area.monitorable = false
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	_shove_area.add_child(shape)
	add_child(_shove_area)


func _refresh_held_visual() -> void:
	if _held_visual != null:
		_held_visual.queue_free()
		_held_visual = null
	var held := Inventory.first_held()
	if held == null:
		_cancel_throw()
		_end_inspect()
		return
	_held_visual = ItemVisual.make(held, "Held")
	var parent := _inspect_anchor if _inspecting else _hand_anchor
	parent.add_child(_held_visual)
	_apply_held_scale()


func _begin_inspect() -> void:
	if _inspecting or Inventory.first_held() == null or _held_visual == null:
		return
	_inspecting = true
	clear_aim()
	_held_visual.reparent(_inspect_anchor)
	_held_visual.position = Vector3.ZERO
	_held_visual.rotation = Vector3.ZERO
	_apply_held_scale()


func _end_inspect() -> void:
	if not _inspecting:
		return
	_inspecting = false
	if _held_visual != null and is_instance_valid(_held_visual):
		_held_visual.reparent(_hand_anchor)
		_held_visual.position = Vector3.ZERO
		_held_visual.rotation = Vector3.ZERO
		_apply_held_scale()


func _apply_held_scale() -> void:
	if _held_visual == null:
		return
	var meters := INSPECT_DISPLAY if _inspecting else HAND_DISPLAY
	_held_visual.scale = Vector3.ONE * (meters / ItemVisual.CELL)


func _set_mouse_captured(captured: bool) -> void:
	_mouse_captured = captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
