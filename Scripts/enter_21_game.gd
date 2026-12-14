extends Area2D

@export var is_roulette = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Button.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	print("Something entered.")
	if body.is_in_group("player"):
		print("That somethign was the player.")
		$Button.show()
		$Button.disabled = false
		


func _on_body_exited(body: Node2D) -> void:
	print("Something exited.")
	if body.is_in_group("player"):
		print("That somethign was the player.")
		$Button.hide()
		$Button.disabled = true


func _on_button_pressed() -> void:
	if is_roulette:
		SceneTransition.enter_temporary_scene("res://Nodes/roulette.tscn")
	else:
		SceneTransition.enter_temporary_scene("res://Nodes/black_jack.tscn")
