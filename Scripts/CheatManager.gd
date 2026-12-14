extends Node
var cheats_used : int = 0
var suspicion : float = 0
var cheats_used_this_round = []
signal cheat_purchased
signal cheat_upgraded
signal cheat_purchase_failed
#
#- First purchase: Unlock the cheat.
#- Second purchase: Cooldown decreases from 5 to 4.
#- Third purchase: Cooldown decreases from 4 to 3.
#- Fourth purchase: Cooldown decreases from 3 to 2.
#- And so on, until it reaches a minimum cooldown.
#

#dictionary of all possible cheats, what they do, their starting sus cost
# and their round cool down.
var blackjack_cheat_dictionary : Dictionary = {
	#"Name" : {
	#"Info" : ""
	#"Cooldown": 1
	#"Cost" : 100
	#Sus: 5
	"Ace up Your Sleeve" : {
		"Info" : "Gives you an Extra ace.",
		"Cooldown" : 5,
		"Cost" : 300,
		"Starting Sus" : 2.0,
		"Sus Increase" : 1.25,
		"Max Uses" : 10 #The reason it is so high is because the sus increase is also
				#high which means by the 10th use it's 13.25 sus which you can't do without a costume
	},
	"Dealers Tell" : {
		"Info" : "Tells whether the dealers facedown card is low, medium, or high.",
		"Cooldown" : 3,
		"Cost" : 250,
		"Starting Sus" : 1,
		"Sus Increase" : 0.25,
		"Max Uses" : 6
		
	},
	"Lucky Coin" : {
		"Info" : "Allows a redraw of a card while the dealer is luckily distracted.",
		"Cooldown" : 3,
		"Cost" : 500,
		"Starting Sus" : 2.5,
		"Sus Increase" : 0.75,
		"Max Uses" : 6
		
	},
	"Friendly Dealer" : {
		"Info" : "Bribe the dealer through bathroom Joe's inner circle to stand at 15 instead of 17",
		"Cooldown" : 3,
		"Cost" : 600,
		"Starting Sus" : 2,
		"Sus Increase" : 0.25,
		"Max Uses" : 7
		
	},
	"Convenient Miscount" : {
		"Info" : "You buy and sneak a little happy juice in your dealers water bottle and they miscount! Subtract 1 from your hand. Sneaky.",
		"Cooldown" : 4,
		"Cost" : 300,
		"Starting Sus" : 2,
		"Sus Increase" : 0.2,
		"Max Uses" : 5
		
	},
	"Upgraded Miscount" : {
		"Info" : "You sneak the dealer drugs... OOPSIES. Dealer miscounts. Subtract 2 to your total hand.",
		"Cooldown" : 3,
		"Cost" : 400, #after you buy the Convenient Miscount
		"Starting Sus" : 3.5, #mostly because the dealer acts off his rocker.
		"Sus Increase" : 0.4,
		"Max Uses" : 6
		
	},
	"Pocket Ace" : {
		"Info" : "Add an ace to your hand. ONCE PER TURN! Hehehe",
		"Cooldown" : 1,
		"Cost" : 3000,
		"Starting Sus" : 2,
		"Sus Increase" : 0.75,
		"Max Uses" : 5
		
	},
	"Time Travel" : {
		"Info" : "It's easy to cheat when you can rewind a bust! COMING SOON.",
		"Cooldown" : 3,
		"Cost" : 2500,
		"Starting Sus" : 2,
		"Sus Increase" : 0.4,
		"Max Uses" : 7
	},
	"Loaded Shoe" : {
		"Info" : "Mr. Bathroom Joe trains you in sleight of hand. Out of your shoe comes a ten... Every time!",
		"Cooldown" : 2,
		"Cost" : 3000,
		"Starting Sus" : 4,
		"Sus Increase" : 0.2,
		"Max Uses" : 5
		
	},
	"Grandma Knows the Owner" : {
		"Info" : "Bathroom joe's got connections. Your \"Grandma\" knows the owner.",
		"Cooldown" : 5, #The dealer has to forget
		"Cost" : 10000,
		"Starting Sus" : 4,
		"Sus Increase" : 0.1,
		"Max Uses" : 4
		
	}
	
	
}
#owned cheats contains the name of the cheat the player owns.
var owned_cheats = {
	#"Cheat" : {
		#"Uses Left" : 2,
		#"Cooldown Remaining" : 3,
		#"Used This Round" : True/False
		#"Level" : int (This tracks purchases / upgrades that reduce cooldown.
		#"Times Used" : int 
		#},
	
	
}



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func reset_round():
	pass

func add_suspicion(amount : float):
	suspicion += amount
	check_busted()
	print("Success! Added suspicion.")
	
func check_busted() -> void:
	if Economy._gameover_triggered or SceneTransition.transitioning:
		return
	var current_scene := get_tree().current_scene
	var is_gameover := current_scene != null and current_scene.scene_file_path == "res://Nodes/gameover.tscn"
	if suspicion >= 11.0 and not is_gameover:
		Economy._gameover_triggered = true
		print("BUSTED!")
		SceneTransition.change_scene_long("res://Nodes/gameover.tscn")
func can_use_blackjack_cheat(cheat_name : String):
	if owned_cheats.has(cheat_name):
		if owned_cheats[cheat_name]["Cooldown Remaining"] <= 0:
			if owned_cheats[cheat_name]["Used This Round"] == false:
				if owned_cheats[cheat_name]["Uses Left"] > 0:
					return true
	return false
				
	
func activate_blackjack_cheat(cheat_name : String):
	if can_use_blackjack_cheat(cheat_name):
		owned_cheats[cheat_name]["Used This Round"] = true
		owned_cheats[cheat_name]["Cooldown Remaining"] = blackjack_cheat_dictionary[cheat_name]["Cooldown"]
		var base_sus = blackjack_cheat_dictionary[cheat_name]["Starting Sus"]
		var previous_uses = (blackjack_cheat_dictionary[cheat_name]["Max Uses"] - 
			owned_cheats[cheat_name]["Uses Left"])
		var sus_increase = blackjack_cheat_dictionary[cheat_name]["Sus Increase"]
		if DisguiseManager.current_costume != "":
			var divider = DisguiseManager.costume_selection[DisguiseManager.current_costume]["Costume Effectiveness x"]
			add_suspicion((base_sus + (previous_uses * sus_increase)) / divider)
			DisguiseManager.end_round_costume()
		else: add_suspicion((base_sus + (previous_uses * sus_increase)))
		owned_cheats[cheat_name]["Uses Left"] -= 1
		owned_cheats[cheat_name]["Times Used"] += 1
		cheats_used += 1
		
		
		
func finish_cheating_round():
	for i in owned_cheats:
		if owned_cheats[i]["Used This Round"] == true:
			owned_cheats[i]["Used This Round"] = false
		else:
			if owned_cheats[i]["Cooldown Remaining"] > 0:
				owned_cheats[i]["Cooldown Remaining"] -= 1
		

func buy_blackjack_cheat(cheat_name):
	if blackjack_cheat_dictionary.has(cheat_name):
		var amount = blackjack_cheat_dictionary[cheat_name]["Cost"]
		if Economy.remove_money(amount):
			if owned_cheats.has(cheat_name):
				if Economy.remove_money(owned_cheats[cheat_name]["Level"] * 100):
					owned_cheats[cheat_name]["Level"] += 1
					owned_cheats[cheat_name]["Uses Left"] += int(blackjack_cheat_dictionary[cheat_name]["Max Uses"] / 2)
					print("Upgraded cheat: " + cheat_name + " to level " + str(owned_cheats[cheat_name]["Level"]))
					cheat_upgraded.emit()
				else:
					print("You can't afford an upgrade.")
					return false
					cheat_purchase_failed.emit()
				
			else:
				print("Bought new cheat. " + cheat_name)
				cheat_purchased.emit()
				var created_dict : Dictionary = {
					cheat_name : {
						"Uses Left" : blackjack_cheat_dictionary[cheat_name]["Max Uses"],
						"Cooldown Remaining" : 0,
						"Used This Round" : false,
						"Level" : 0,
						"Times Used" : 0
					}
				}
				owned_cheats.merge(created_dict)
			return true
		else:
			print("You don't have much money.")
			cheat_purchase_failed.emit()
			return false
