extends Node
var money : int = 3000
var total_money_earned : int = 0
var _gameover_triggered: bool = false
var blackjack_round : bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_money(amount : int):
	money += amount
	print("Added " + str(amount) + " to players account.")
	total_money_earned += amount
	if money <= 0:
		check_busted()
	
func remove_money(amount : int) -> bool:
	if money < amount: 
		check_busted()
		print("Can't make transaction, not enough money in players account.")
		return false
	money -= amount
	print("Removed " + str(amount) + " dollars from players account.")
	check_busted()
	return true
	
func check_busted():
	if _gameover_triggered or SceneTransition.transitioning or blackjack_round:
		return
	var current_scene = get_tree().current_scene
	var is_gameover = current_scene != null and current_scene.scene_file_path == "res://Nodes/gameover.tscn"
	if money <= 0 and not is_gameover:
		_gameover_triggered = true
		SceneTransition.change_scene_long("res://Nodes/gameover.tscn")

func reset_gameover_flag():
	_gameover_triggered = false
	return
