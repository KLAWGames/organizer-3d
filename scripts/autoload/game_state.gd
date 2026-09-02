extends Node

signal toasted(text: String)
signal interior_changed(building_id: StringName)

const LAYER_DEFAULT := 1
const LAYER_WORLD := 2
const LAYER_HOUSE_01 := 3
const LAYER_HOUSE_02 := 4

const PHYS_WORLD := 1
const PHYS_INTERACT := 2
const PHYS_ITEMS := 4

var buildings: Dictionary = {}
var current_interior: StringName = &""
var world_environment: WorldEnvironment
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


func enter_interior(building_id: StringName) -> void:
	if current_interior == building_id:
		return
	current_interior = building_id
	interior_changed.emit(building_id)


func exit_interior(building_id: StringName) -> void:
	if current_interior != building_id:
		return
	current_interior = &""
	interior_changed.emit(&"")


func render_layer_for_building(building_id: StringName) -> int:
	if building_id == &"house_01":
		return LAYER_HOUSE_01
	if building_id == &"house_02":
		return LAYER_HOUSE_02
	return LAYER_WORLD
