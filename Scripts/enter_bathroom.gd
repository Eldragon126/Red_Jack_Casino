extends Area2D
@export var enter : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Button.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if enter: $Button.text = "Enter Restroom"
	else: $Button.text = "Exit Restroom"
	if body.is_in_group("player"):
		$Button.show()
		$Button.disabled = false
		print("Bathroom button can be pressed.")

func _on_body_exited(body: Node2D) -> void:
	print("Something exited.")
	if body.is_in_group("player"):
		print("That somethign was the player.")
		$Button.hide()
		$Button.disabled = true
		


func _on_button_pressed() -> void:
	if enter:
		SceneTransition.enter_temporary_scene("res://Nodes/bathroom_black_market.tscn")
	elif not enter and SceneTransition.previous_scene != null:
		SceneTransition.return_to_previous_scene()
	elif not enter:
		SceneTransition.change_scene_short("res://Nodes/casino.tscn")


func _on_button_focus_entered() -> void:
	print("Focus entered on exit bathroom button.")
