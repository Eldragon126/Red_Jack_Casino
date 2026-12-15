extends Node2D
var cheat_row_scene_preload = preload("res://Nodes/Row.tscn")
@onready var cheats_list = $CanvasLayer/BlackMarketMenu/Container/Cheats/VBoxContainer
@onready var disguises_list = $CanvasLayer/BlackMarketMenu/Container/Disguises/VBoxContainer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasLayer.hide()
	build_cheat_list()
	build_disguise_list()
	
	CheatManager.cheat_purchased.connect(build_cheat_list)
	CheatManager.cheat_upgraded.connect(build_cheat_list)
	DisguiseManager.disguise_purchase_succeeded.connect(build_disguise_list)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if $CanvasLayer.visible == false:
		$CanvasLayer/BlackMarketMenu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		$CanvasLayer/BlackMarketMenu.mouse_filter = Control.MOUSE_FILTER_STOP
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if SceneTransition.previous_scene != null:
			SceneTransition.return_to_previous_scene()
		else:
			SceneTransition.change_scene_short("res://Nodes/casino.tscn")

func build_cheat_list():
	var path = cheats_list.get_children()
	for child in path:
		child.queue_free()
	for cheat_name in CheatManager.blackjack_cheat_dictionary.keys():
		var cheat_data: Dictionary = CheatManager.blackjack_cheat_dictionary[cheat_name]
		var row = cheat_row_scene_preload.instantiate()
		row.get_node("HBoxContainer/NameLabel").text = cheat_name
		row.get_node("HBoxContainer/InfoLabel").text = cheat_data["Info"] + "\nCooldown: " + str(cheat_data["Cooldown"]) + " (rounds)"+ "\nUses: " + str(cheat_data["Max Uses"]) + "\nSuspicion + " + str(cheat_data["Starting Sus"]) + "\nSus Addition Per Use: " + str(cheat_data["Sus Increase"])
		row.get_node("HBoxContainer/BuyButton").text = "Buy $" + str(cheat_data["Cost"])
		if CheatManager.owned_cheats.has(cheat_name):
			row.get_node("HBoxContainer/BuyButton").text = "Upgrade $" + str(cheat_data["Cost"]) + "+ lvl * 100"
		row.get_node("HBoxContainer/BuyButton").pressed.connect(_on_buy_cheat_pressed.bind(cheat_name))
		cheats_list.add_child(row)
		
		

func _on_buy_cheat_pressed(cheat_name):
	CheatManager.buy_blackjack_cheat(cheat_name)
	build_cheat_list()

func build_disguise_list():
	var path = disguises_list.get_children()
	for child in path:
		child.queue_free()
	for costume_name in DisguiseManager.costume_selection.keys():
		var data : Dictionary = DisguiseManager.costume_selection[costume_name]
		var row = cheat_row_scene_preload.instantiate()
		
		row.get_node("HBoxContainer/NameLabel").text = costume_name
		row.get_node("HBoxContainer/InfoLabel").text = data["Description"] + "\nSuspicion Subtractor: " + str(data["Initial_Sus_Sub"]) + "(per use)" + "\nUses: " + str(data["Max Uses"])
		
		var buy_btn : Button = row.get_node("HBoxContainer/BuyButton")
		if DisguiseManager.players_costume_collection.has(costume_name):
			buy_btn.disabled = true
			buy_btn.text = "Owned"
		else:
			buy_btn.text = str(data["Price"])
			buy_btn.pressed.connect(_on_buy_disguise_pressed.bind(costume_name))
		disguises_list.add_child(row)
func _on_buy_disguise_pressed(costume_name: String) -> void:
	DisguiseManager.buy_costume(costume_name)
	DisguiseManager.use_costume(costume_name)


func _on_show_market_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		$CanvasLayer.show()



func _on_show_market_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		$CanvasLayer.hide()
