extends Node
signal disguise_purchase_succeeded
signal disguise_purchase_failed
var current_costume : String = ""
var disguises_used_count : int = 0
var players_costume_collection : Dictionary = {
	#COSTUME_NAME : {
	# Uses Left
	#}
	
}
var costume_selection : Dictionary = {
	#COSTUME_NAME : {
	# Costume_Effectiveness_multiplier : Int between 1 and 100,
	# Description
	# Initial_Suspicion_Subtractor : between 1 and 11
	# Max Uses
	#}
	"Oversized Top Hat" : {
		"Costume Effectiveness x" : 4,
		"Description" : "Might have belonged to Abraham Lincoln.",
		"Initial_Sus_Sub" : 3,
		"Max Uses" : 5,
		"Price" : 500
	},
	"Fake Mustache" : {
		"Costume Effectiveness x" : 2,
		"Description" : "Massive just like my low taper fade.",
		"Initial_Sus_Sub" : 2,
		"Max Uses" : 4,
		"Price" : 300
	},
	"Just Glasses" : {
		"Costume Effectiveness x" : 5,
		"Description" : "Superman wore some, why don't you?",
		"Initial_Sus_Sub" : 3,
		"Max Uses" : 4,
		"Price" : 700
	},
	"Washington Wig" : {
		"Costume Effectiveness x" : 7,
		"Description" : "NOW WERE TALKING",
		"Initial_Sus_Sub" : 4,
		"Max Uses" : 7,
		"Price" : 1200
	},
	"Banana Suit" : {
		"Costume Effectiveness x" : 10,
		"Description" : "BANANANANANANANANANANANANA",
		"Initial_Sus_Sub" : 5,
		"Max Uses" : 5,
		"Price" : 1000
	},
	"Hotdog Suit" : {
		"Costume Effectiveness x" : 15,
		"Description" : "I love me some good ol' ultra processed meat.",
		"Initial_Sus_Sub" : 6,
		"Max Uses" : 3,
		"Price" : 1500
	
	},
	"SUPER SUIT" : {
		"Costume Effectiveness x" : 100,
		"Description" : "HONEY, WHERE IS MY SUPER SUIT?! (:",
		"Initial_Sus_Sub" : 11,
		"Max Uses" : 2,
		"Price" : 15000
	}
}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func can_use_costume(costume_name : String):
	if players_costume_collection.has(costume_name):
		if players_costume_collection[costume_name]["Uses Left"] > 0:
			return true
	return false

func use_costume(costume_name : String):
	if can_use_costume(costume_name):
		current_costume = costume_name
		players_costume_collection[current_costume]["Uses Left"] -= 1
		
		
func end_round_costume():
	if current_costume != null and players_costume_collection.has(current_costume) and costume_selection.has(current_costume):
		if players_costume_collection[current_costume]["Uses Left"] > 0:
			players_costume_collection[current_costume]["Uses Left"] -= 1
		else:
			print("Somehow someway the player used a costume with no uses.")
		current_costume = ""
func buy_costume(costume_name : String):
	if costume_selection.has(costume_name) and not players_costume_collection.has(costume_name):
		var amount = costume_selection[costume_name]["Price"]
		if Economy.remove_money(amount):
			print("Player took out " + str(amount) + " to buy " + costume_name)
			var uses_left = costume_selection[costume_name]["Max Uses"]
			var created_dict : Dictionary = {
				costume_name : {
					"Uses Left" : uses_left
				}
				
			}
			players_costume_collection.merge(created_dict)
			disguise_purchase_succeeded.emit()
			return true
	else:
		disguise_purchase_failed.emit()
		return false
