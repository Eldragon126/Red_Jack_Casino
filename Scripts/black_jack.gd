extends Control
var card_preload = preload("res://Nodes/card.tscn")
var cheat_button_preload = preload("res://Nodes/usable_cheat_button.tscn")
var card_back_img_preload = preload("res://Assets/SpriteSheets/Pixel Art Card Deck/Back Cards/Red.png")
var player_turn : bool = false
var round_over : bool = false
var betting_phase : bool = true
var player_natural_black_jack = false
var dealer_natural_black_jack = false
var has_cheating_round_been_called_over_yet : bool = false

###****CHEATING VARIABLES****###
var dealer_stand_value : int = 17
var player_hand_adjustment : int = 0
var dealer_hand_adjustment : int = 0
var dealer_thinks_hand_adjustment : int = 0
###**************************###


@export var number_of_decks = 1
var suits = ["Hearts", "Diamonds", "Clubs", "Spades"]
var ranks = ["2", "3", "4", "5", "6", "7", "8", "9", "10", "Jack", "Queen", "King", "Ace"]
var chip_values = [1,5,25,50,100,500,1000,5000]
var chip_preload = preload("res://Nodes/chip.tscn")
var deck = []
var player_hand = []
var dealer_hand = []
var dealer_name = "Dealer"
var player_name = "Player"
var current_bet : int = 0
var total_winnings : int = 0

const CARD_PATH = "res://Assets/SpriteSheets/Pixel Art Card Deck/%s/%s.png"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	create_chip_selection()
	add_usable_owned_cheats()
	update_money_ui()
	$ButtonContainer/NewRoundButton.hide()
	$ButtonContainer/HitButton.hide()
	$ButtonContainer/StandButton.hide()
	$OwnedCheats.hide()
	$OwnedDisguises.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func generate_deck():
	deck.clear()
	for deck_index in number_of_decks:
		for suit in suits:
			for rank in ranks: 
				var value = 0
				if rank == "Ace":
					value = 11
				elif rank in ["Jack", "Queen", "King"]:
					value = 10
				else:
					value = int(rank)
				var file_path = CARD_PATH % [suit,rank]
				deck.append({
					"suit" : suit,
					"rank" : rank,
					"value" : value,
					"texture" : load(file_path)
				})
	deck.shuffle()
	$Output.text += "\n" +  ("Shuffled " + str(number_of_decks) + " Decks.")

func calculate_hand(hand : Array) -> int:
	var total : int = 0
	var aces : int = 0
	for card in hand:
		total += card["value"]
		if card["rank"] == "Ace":
			aces += 1
	while total > 21 and aces > 0:
		total -=10
		aces -= 1
	return total

func calculate_player_hand(hand : Array) -> int:
	var total : int = 0
	var aces : int = 0
	for card in hand:
		total += card["value"]
		if card["rank"] == "Ace":
			aces += 1
	while total > 21 and aces > 0:
		total -=10
		aces -= 1
	total += player_hand_adjustment
	return total

func deal_initial_cards():
	if player_hand.size() == 0 and dealer_hand.size() == 0:
		player_hand.append(deck.pop_back())
		dealer_hand.append(deck.pop_back())
		player_hand.append(deck.pop_back())
		dealer_hand.append(deck.pop_back())
		UI_refresh()
		return
	else:
		return
func hit(hand : Array, name : String):
	if deck.is_empty():
		$Output.text += "\n" +  ("Deck is empty.")
		return
	hand.append(deck.pop_back())
	UI_refresh()
	if calculate_hand(hand) > 21:
		if name == player_name:
			$Output.text += "\n" +  ("Player Busts!")
			player_turn = false
			UI_refresh()
		else: 
			$Output.text += "\n" +  ("Dealer Busts!")
		check_winner()
		return
	if name == player_name:
		$Output.text += "\n" +  ("Player Hits!")
	else: 
		$Output.text += "\n" +  ("Dealer Hits!")
	
func stand():
	if player_turn == false or round_over:
		return
	player_turn = false
	$Output.text += "\n" +  ("Player Stands.")
	dealer_turn()
	UI_refresh()
	return
	
func dealer_turn():
	while (calculate_hand(dealer_hand) + dealer_thinks_hand_adjustment) < (dealer_stand_value):
		if deck.is_empty():
			print("Deck is Empty.")
			break
		hit(dealer_hand, dealer_name)
		
		if calculate_hand(dealer_hand) > 21:
			return
		UI_refresh()
	if calculate_hand(dealer_hand) <= 21:
		$Output.text += "\n" +  ("Dealer Stands.")
		check_winner()
		return
	else:
		return
	
func check_winner():
	if round_over:
		Economy.check_busted()
		return
	round_over = true
	Economy.check_busted()
	if not has_cheating_round_been_called_over_yet:
		CheatManager.finish_cheating_round()
		has_cheating_round_been_called_over_yet = true
	player_turn = false
	var Player_H_V = calculate_player_hand(player_hand)
	var Dealer_H_V = calculate_hand(dealer_hand)
	if Player_H_V > 21:
		$Output.text += "\n" +  ("DEALER WINS")
	elif Dealer_H_V > 21:
		$Output.text += "\n" +  ("PLAYER WINS")
		Economy.add_money(current_bet * 2)
	elif Dealer_H_V > Player_H_V:
		$Output.text += "\n" +  ("DEALER WINS")
		if dealer_natural_black_jack:
			pass
		else:
			pass
	elif Dealer_H_V < Player_H_V:
		$Output.text += "\n" +  ("PLAYER WINS")
		if player_natural_black_jack:
			Economy.add_money(int(current_bet * 2.5))
			$Output.text += "\n" +  ("Natural black jack too! x2.5")
			print("Transfered " + str(int(current_bet * 2.5)) + " to player account.")
		else:
			Economy.add_money(current_bet * 2)
			print("Transfered " + str(current_bet * 2) + " to player account.")
	else:
		$Output.text += "\n" +  ("ITS A TIE!")
		Economy.add_money(current_bet)
		print("Transfered " + str(current_bet) + " to player account.")
	update_money_ui()
	UI_refresh()

func start_round():
	
	dealer_stand_value = 17
	player_turn = false
	player_natural_black_jack = false
	dealer_natural_black_jack = false
	round_over = false
	betting_phase = false
	has_cheating_round_been_called_over_yet = false
	dealer_hand_adjustment = 0
	dealer_thinks_hand_adjustment = 0
	player_hand.clear()
	dealer_hand.clear()
	player_turn = true
	deck.clear()
	$Output.text = ""
	$Output.text = "Suspicion level: " + str(CheatManager.suspicion)
	generate_deck()
	deal_initial_cards()
	$DealerHandBox.show()
	$PlayerHandBox.show()
	$OwnedDisguises.hide()
	#check for natural blackjack
	UI_refresh()
	update_money_ui()
	if player_hand.size() == 2 and calculate_player_hand(player_hand) == 21:
		player_natural_black_jack = true
	if dealer_hand.size() == 2 and calculate_hand(dealer_hand) == 21:
		dealer_natural_black_jack = true
	if player_natural_black_jack or dealer_natural_black_jack:
		check_winner()
		player_turn = false
		UI_refresh()
	else:
		#Play as usual
		return

func UI_refresh():
	for child in $DealerHandBox.get_children():
		child.queue_free()
	for child in $PlayerHandBox.get_children():
		child.queue_free()
	for card in player_hand:
		var i = card_preload.instantiate()
		i.texture = card["texture"]
		$PlayerHandBox.add_child(i)
	for f in dealer_hand.size():
		var card = dealer_hand[f]
		var i = card_preload.instantiate()
		if f == 1 and not round_over:
			i.texture = card_back_img_preload
		else:
			i.texture = card["texture"]
		$DealerHandBox.add_child(i)
	if not player_turn:
		$ButtonContainer/HitButton.hide()
		$ButtonContainer/StandButton.hide()
	else:
		$ButtonContainer/HitButton.show()
		$ButtonContainer/StandButton.show()
	if betting_phase or not round_over:
		$ButtonContainer/NewRoundButton.hide()
	else:
		$ButtonContainer/NewRoundButton.show()
	
	if $OwnedCheats.visible:
		$OwnedCheats/GridContainer.mouse_filter = MOUSE_FILTER_STOP
	else:
		$OwnedCheats/GridContainer.mouse_filter = MOUSE_FILTER_IGNORE
		
	
	
	


func _on_hit_button_pressed() -> void:
	if calculate_player_hand(player_hand) >= 21 or not player_turn or round_over:
		stand()
		pass
	else:
		hit(player_hand,player_name)


func _on_stand_button_pressed() -> void:
	stand()


func _on_new_round_button_pressed() -> void:
	if round_over:
		betting_phase = true
		$ChipSelection.show()
		$ButtonContainer/Bet_Finished.show()
		$DealerHandBox.hide()
		$PlayerHandBox.hide()
		$OwnedDisguises.hide()
		DisguiseManager.current_costume = ""
		current_bet = 0
		Economy.blackjack_round = false
		Economy.check_busted()
		UI_refresh()
		update_money_ui()
		


func create_chip_selection():
	for value in chip_values:
		if value <= Economy.money:
			var chip = chip_preload.instantiate()
			chip.value = value
			chip.texture_normal = load("res://Assets/SpriteSheets/Chips/" + str(value) + ".png")
			chip.pressed.connect(_on_chip_pressed.bind(chip))
			$ChipSelection.add_child(chip)
			
func _on_chip_pressed(chip):
	if chip.value <= Economy.money:
		Economy.blackjack_round = true
	if Economy.remove_money(chip.value):
		current_bet += chip.value
		$Output.text = "\nBet " + str(current_bet)
	update_money_ui()

func update_money_ui():
	for child in $ChipSelection.get_children():
		child.visible = child.value <= Economy.money
	$TotalMoney.text = "Money: $" + str(Economy.money)
	$Bet.text = "Bet: $" + str(current_bet)


func _on_bet_finished_pressed() -> void:
	if current_bet <= 0:
		$Output.text += "\nYou must place a bet."
		return
	$ChipSelection.hide()
	$ButtonContainer/Bet_Finished.hide()
	start_round()

func _unhandled_key_input(event: InputEvent) -> void:
	if not round_over and Economy.money > 0 and event.is_action_pressed("ui_cancel") and not event.is_echo():
		print("You can't leave during a round.")
		$Output.text += "\nYou can't leave during a round."
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if SceneTransition.previous_scene != null:
			SceneTransition.return_to_previous_scene()
			Economy.blackjack_round = false
		else:
			SceneTransition.change_scene_short("res://Nodes/casino.tscn")
			Economy.blackjack_round = false


func _on_cheat_pressed() -> void:
	add_usable_owned_cheats()
	if $OwnedCheats/GridContainer.get_children().size() > 1: #because "back" is already in there.
		$OwnedCheats.show()
		$OwnedCheats/GridContainer.show()
		$OwnedCheats/GridContainer.mouse_filter = MOUSE_FILTER_STOP
		UI_refresh()
	else:
		$Output.text += "\nYou don't have any cheats.\n I hear good ol' bathroom Joe can help you out. (;"
	

func add_usable_owned_cheats():
	for child in $OwnedCheats/GridContainer.get_children():
		if child.name == "Back": pass
		else: child.queue_free()
	for i in CheatManager.owned_cheats.keys():
		if CheatManager.can_use_blackjack_cheat(i):
			var cheat_button = cheat_button_preload.instantiate()
			cheat_button.text = i
			$OwnedCheats/GridContainer.add_child(cheat_button)
			cheat_button.pressed.connect(_on_cheat_button_pressed.bind(cheat_button))
			if can_activate_cheat(i):
				cheat_button.show()
			else:
				cheat_button.hide()
		
		
		
func _on_cheat_button_pressed(cheat_button):
	print("Cheat button pressed : " + cheat_button.text)
	if cheat_button.text != null and CheatManager.owned_cheats.has(cheat_button.text):
		if can_activate_cheat(cheat_button.text):
			CheatManager.activate_blackjack_cheat(cheat_button.text)
			add_usable_owned_cheats()
			apply_cheat_effect(cheat_button.text)
			print("Applied cheat")
			$Output.text += "\nSuspicion level: " + str(CheatManager.suspicion)
			$Output.text += "\nCooldown Reset: " + str(CheatManager.blackjack_cheat_dictionary[cheat_button.text]["Cooldown"]) + " rounds"
			$Output.text += "\nUses Left: " + str(CheatManager.owned_cheats[cheat_button.text]["Uses Left"])
			
		else:
			print("Didn't apply cheat.")

func _on_back_on_owned_cheats_pressed() -> void:
	$OwnedCheats.hide()
	UI_refresh()
	add_usable_owned_cheats()

func apply_cheat_effect(cheat_name : String):
	match cheat_name:
		"Ace up Your Sleeve": 
			if draw_specific_card("Ace", player_hand):
				$Output.text += "\nA sneaky ace up your sleeve"
			else:
				$Output.text += "\nNo Aces in the Deck to sneak up your sleeve"
			UI_refresh()
		"Dealers Tell": 
			var val = dealer_hand[1]["value"]
			if 2 <= val and val <= 6 : $Output.text += "\nDealer's Facedown LOW (2-6)"
			elif 7 <= val and val <= 9 : $Output.text += "\nDealer's Facedown MEDIUM (7-9)"
			elif 10 <= val and val <= 11 : $Output.text += "\nDealer's Facedown HIGH (10/11)"
			else: $Output.text += "\nDealer's Facedown ... Your informant failed you."
		"Lucky Coin":
			deck.push_front(player_hand.pop_back())
			hit(player_hand, "Player")
			deck.shuffle()
			UI_refresh()
			$Output.text += "\nThe dealer is *luckly* distracted.\n You get a redraw!"
		"Friendly Dealer": 
			dealer_stand_value = 15
			$Output.text += "\nBathroom Joe has got Connections ...\n Dealer hits until past 16 instead of 17 (sixseven)"
		"Convenient Miscount":
			dealer_thinks_hand_adjustment = min(-1,dealer_thinks_hand_adjustment)
			$Output.text += "\nYou snuck a little happy juice into your dealers drink.\n He miscounts! \nHe thinks he has 1 less than he actually does.."
		"Upgraded Miscount":
			dealer_thinks_hand_adjustment = min(-3,dealer_thinks_hand_adjustment)
			$Output.text += "\nYou sneak sleepy drugs into the dealer's drink\n He miscounts!\n He thinks he has 3 less than he actually does. \nSubtract 2 from his hand."
		"Pocket Ace":
			if draw_specific_card("Ace", player_hand):
				$Output.text += "\nFrom out of your pocket comes... An ACE!"
			else:
				$Output.text += "\nUh Oh. You ran out of aces!"
			UI_refresh()
		"Time Travel":
			print("Coming soon!")
		"Loaded Shoe":
			if draw_specific_card("10", deck):
				$Output.text += "\nA ten, A ten, give me a ten!\nYou snuck a 10 on top of the deck.\nDo you draw it or does the dealer?"
			else:
				$Output.text += "\nNo tens :( Pretty sad aint it"
			UI_refresh()
		"Grandma Knows the Owner":
			$Output.text += "\n" +  ("PLAYER WINS")
			Economy.add_money(current_bet * 2)
			round_over = true
			UI_refresh()
			
		
		
		
	
func can_activate_cheat(cheat_name):
	match cheat_name:
		"Ace up Your Sleeve": 
			#During Player Turn
			if player_turn and deck_has_rank("Ace"):
				return true
			return false
		"Dealers Tell": 
			#During Player Turn
			if player_turn:
				return true
			return false
		"Lucky Coin":
			#During Player Turn
			#After Drawing a card
			if player_hand.size() > 2 and player_turn and deck.size() > 2:
				return true
			return false
		"Friendly Dealer": 
			#During Player Turn
			#Before Dealer Acts
			if player_turn:
				return true
			return false
		"Convenient Miscount":
			#During Player Turn
			if player_turn:
				return true
			return false
		"Upgraded Miscount":
			#During Player Turn
			if player_turn:
				return true
			return false
		"Pocket Ace":
			#During Player Turn
			if player_turn and deck_has_rank("Ace"):
				return true
			return false
		"Time Travel":
			#After Player Busts
			if not player_turn and calculate_player_hand(player_hand) > 21:
				return true
			return false
		"Loaded Shoe":
			#During Player Turn
			if player_turn and deck_has_rank("10"):
				return true
			return false
		"Grandma Knows the Owner":
			#Any Time
			return true

func draw_specific_card(rank, target_hand):
	for i in range(deck.size()):
		if deck[i]["rank"] == rank:
			target_hand.append(deck.pop_at(i))
			return true
	return false
		
func deck_has_rank(rank):
	for i in range(deck.size()):
		if deck[i]["rank"] == rank:
			return true
	return false


func _on_disguise_button_pressed() -> void:
	add_usable_costumes()
	$OwnedDisguises.show()


func _on_back_on_owned_disguise_pressed() -> void:
	add_usable_costumes()
	
	$OwnedDisguises.hide()

func _on_costume_button_pressed(costume_button):
	print("Costume button pressed : " + costume_button.text)
	if costume_button.text != null and DisguiseManager.players_costume_collection.has(costume_button.text):
		if DisguiseManager.current_costume != costume_button.text:
			DisguiseManager.use_costume(costume_button.text)
			add_usable_costumes()
			print("Applied Costume")
			$Output.text += "\nApplied Costume for Current Round."
			$Output.text += "\nUses Left: " + str(DisguiseManager.costume_selection[costume_button.text]["Uses Left"])
		else:
			print("Didn't apply cheat.")

func add_usable_costumes():
	for child in $OwnedDisguises/GridContainer.get_children():
		if child.name == "Back": pass
		else: child.queue_free()
	for i in DisguiseManager.players_costume_collection.keys():
		if DisguiseManager.can_use_costume(i):
			var costume_button = cheat_button_preload.instantiate()
			costume_button.text = i
			$OwnedDisguises/GridContainer.add_child(costume_button)
			costume_button.pressed.connect(_on_costume_button_pressed.bind(costume_button))
			if DisguiseManager.current_costume != costume_button.text:
				costume_button.show()
			else:
				costume_button.hide()
