class_name Pillar
extends Interactable

enum State { LOCKED, READY, USED }

@export var definition: PillarDefinition

var state: State = State.LOCKED

@onready var _light: MeshInstance3D = $Light
@onready var _button: MeshInstance3D = $Button


func _ready() -> void:
	super._ready()
	_refresh_light()


func get_prompt() -> String:
	match state:
		State.USED:
			return "Already used"
		State.READY:
			return "Press button"
		_:
			return "Needs a key"


func interact(_player: Node) -> void:
	match state:
		State.USED:
			GameState.toast("Already used")
		State.READY:
			_press()
		State.LOCKED:
			_try_unlock()


func _try_unlock() -> void:
	var held := Inventory.first_held()
	if held == null or not held.is_key:
		GameState.toast("Needs a key")
		return
	Inventory.take_first_held()
	state = State.READY
	_refresh_light()
	GameState.toast("Unlocked")


func _press() -> void:
	state = State.USED
	_refresh_light()
	if definition != null:
		GameState.rise_building(definition.unlocks_building_id)


func _refresh_light() -> void:
	if _light == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match state:
		State.LOCKED:
			mat.albedo_color = Color(0.85, 0.12, 0.1)
			mat.emission_enabled = true
			mat.emission = Color(0.9, 0.1, 0.08)
			mat.emission_energy_multiplier = 1.4
		State.READY:
			mat.albedo_color = Color(0.2, 0.85, 0.28)
			mat.emission_enabled = true
			mat.emission = Color(0.15, 0.9, 0.25)
			mat.emission_energy_multiplier = 1.4
		State.USED:
			mat.albedo_color = Color(0.25, 0.25, 0.25)
	_light.material_override = mat
	if _button != null:
		var button_mat := StandardMaterial3D.new()
		button_mat.albedo_color = Color(0.75, 0.22, 0.2) if state != State.USED else Color(0.35, 0.35, 0.35)
		_button.material_override = button_mat
