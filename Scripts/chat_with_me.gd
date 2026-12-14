extends Area2D
signal someones_chatting

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$".".hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_chat_pressed() -> void:
	someones_chatting.emit()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		$".".show()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		$".".hide()
