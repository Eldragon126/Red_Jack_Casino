extends Node
var is_diolouge_active : bool = false
var speaker_name : String = "Jack be Nimble"
var all_sentences : Array= []
var conversations_with_joe : int = 0
var conversations_with_dealer : int = 0
var current_sentence_in_array : int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_diolouge_active: 
		$Panel.show()
		$Panel/VBoxContainer.mouse_filter = 0
	else:
		$Panel.hide()
		$Panel/VBoxContainer.mouse_filter = 2
		all_sentences = []
		$Panel/VBoxContainer/Dialouge.text = ""


func _on_next_pressed() -> void:
	if $Panel/VBoxContainer/Dialouge.text == "":
		$Panel/VBoxContainer/Next.text = "Start"
	else:
		$Panel/VBoxContainer/Next.text = "Next"
	if current_sentence_in_array < all_sentences.size():
		$Panel/VBoxContainer/Dialouge.text = all_sentences[current_sentence_in_array]
		current_sentence_in_array += 1
		
	else:
		current_sentence_in_array = 0
		all_sentences = []
		is_diolouge_active = false
