extends Node3D

const SmokeRunnerScript := preload("res://scripts/dev/smoke_runner.gd")


func _ready() -> void:
	var env := $WorldEnvironment as WorldEnvironment
	GameState.register_world_environment(env)
	if OS.get_cmdline_user_args().has("--smoke"):
		var runner := SmokeRunnerScript.new()
		runner.name = "SmokeRunner"
		add_child(runner)
	else:
		GameState.toast("Click the window, pick up the key on the table")
