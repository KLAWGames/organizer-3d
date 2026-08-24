class_name PlayerController
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.2
@export var look_sensitivity: float = 0.0025

@onready var camera: Camera3D = $Camera3D
@onready var interactor: RayCast3D = $Camera3D/Interactor

var _aimed: Interactable
var _mouse_captured: bool = true


func _ready() -> void:
	add_to_group("player")
	GameState.player = self
	_set_mouse_captured(true)


func _exit_tree() -> void:
	if GameState.player == self:
		GameState.player = null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mouse"):
		_set_mouse_captured(not _mouse_captured)
		return
	if not _mouse_captured and event is InputEventMouseButton and event.pressed:
		_set_mouse_captured(true)
		return
	if _mouse_captured and event is InputEventMouseMotion:
		rotate_y(-event.relative.x * look_sensitivity)
		camera.rotate_x(-event.relative.y * look_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
	move_and_slide()
	_update_aim()

	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("drop"):
		_drop_held()


func get_prompt() -> String:
	if _aimed != null:
		return _aimed.get_prompt()
	return ""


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


func _drop_held() -> void:
	var item := Inventory.take_first_held()
	if item == null:
		GameState.toast("You aren't holding anything")
		return
	var drop_origin := global_position + Vector3(0.0, 0.6, 0.0) + (-transform.basis.z * 1.2)
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(drop_origin, drop_origin + Vector3(0.0, -4.0, 0.0))
	query.collision_mask = 1
	var hit := space.intersect_ray(query)
	var at := drop_origin
	if not hit.is_empty():
		at = hit.position + Vector3(0.0, 0.02, 0.0)
	else:
		at.y = 0.02
	var layer := GameState.LAYER_DEFAULT
	if GameState.current_interior != &"":
		layer = GameState.render_layer_for_building(GameState.current_interior)
	WorldItem.spawn(item, at, get_parent(), layer)
	GameState.toast("Dropped %s" % item.display_name)


func _set_mouse_captured(captured: bool) -> void:
	_mouse_captured = captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
