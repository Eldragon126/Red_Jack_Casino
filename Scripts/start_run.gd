extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	SceneTransition.change_scene_long("res://Nodes/casino.tscn")


func _on_credits_pressed() -> void:
	SceneTransition.change_scene_short("res://Nodes/credits.tscn")


func _on_settings_pressed() -> void:
	SceneTransition.change_scene_short("res://Nodes/settings.tscn")
