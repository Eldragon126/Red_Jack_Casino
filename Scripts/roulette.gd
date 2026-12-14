extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if SceneTransition.previous_scene != null:
			SceneTransition.return_to_previous_scene()
		else:
			SceneTransition.change_scene_short("res://Nodes/casino.tscn")
