extends Node

signal toasted(text: String)
signal interior_changed(building_id: StringName)

const LAYER_DEFAULT := 1
const LAYER_WORLD := 2
const LAYER_HOUSE_01 := 3
const LAYER_HOUSE_02 := 4

var buildings: Dictionary = {}
var current_interior: StringName = &""
var world_environment: WorldEnvironment
var default_environment: Environment
var interior_environment: Environment
var player: CharacterBody3D


func _ready() -> void:
	Inventory.toasted.connect(func(text: String) -> void:
		toast(text)
	)


func register_building(id: StringName, building: Node) -> void:
	buildings[id] = building


func rise_building(id: StringName) -> void:
	var building: Node = buildings.get(id)
	if building != null and building.has_method("rise"):
		building.rise()
		toast("Something rises from the ground")


func toast(text: String) -> void:
	toasted.emit(text)


func register_world_environment(env_node: WorldEnvironment) -> void:
	world_environment = env_node
	default_environment = env_node.environment
	interior_environment = Environment.new()
	interior_environment.background_mode = Environment.BG_COLOR
	interior_environment.background_color = Color(0.01, 0.01, 0.02)
	interior_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	interior_environment.ambient_light_color = Color(0.18, 0.18, 0.2)
	interior_environment.ambient_light_energy = 0.7
	interior_environment.tonemap_mode = Environment.TONE_MAPPER_ACES


func enter_interior(building_id: StringName) -> void:
	if current_interior == building_id:
		return
	current_interior = building_id
	_apply_interior_look(true, building_id)
	interior_changed.emit(building_id)


func exit_interior(building_id: StringName) -> void:
	if current_interior != building_id:
		return
	current_interior = &""
	_apply_interior_look(false, building_id)
	interior_changed.emit(&"")


func _apply_interior_look(inside: bool, building_id: StringName) -> void:
	if player == null:
		return
	var camera: Camera3D = player.get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		return
	if inside:
		camera.cull_mask = _interior_cull_mask(building_id)
		if world_environment != null:
			world_environment.environment = interior_environment
	else:
		camera.cull_mask = 0xFFFFF
		if world_environment != null:
			world_environment.environment = default_environment
	var building: Node = buildings.get(building_id)
	if building != null and building.has_method("set_shell_transparent"):
		building.set_shell_transparent(inside)


func _interior_cull_mask(building_id: StringName) -> int:
	var house_layer := LAYER_HOUSE_01 if building_id == &"house_01" else LAYER_HOUSE_02
	return (1 << (LAYER_DEFAULT - 1)) | (1 << (house_layer - 1))


func render_layer_for_building(building_id: StringName) -> int:
	if building_id == &"house_01":
		return LAYER_HOUSE_01
	if building_id == &"house_02":
		return LAYER_HOUSE_02
	return LAYER_WORLD
