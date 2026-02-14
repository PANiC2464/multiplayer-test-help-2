extends Node

var lobby_id = 0

func _process(delta: float) -> void:
	Steam.run_callbacks()
