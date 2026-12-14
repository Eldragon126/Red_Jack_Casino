extends Control

var current_char : int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
			SceneTransition.change_scene_short("res://Nodes/start_run.tscn")


func _on_timer_timeout() -> void:
	if current_char >= $CenterContainer/Credits.text.length():
		$Timer.paused = true
		return
	$CenterContainer/Credits.text[current_char] = $CenterContainer/Credits.text[current_char].to_upper()
	current_char += 1
