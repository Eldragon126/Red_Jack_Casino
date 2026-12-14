extends CharacterBody2D
#welcome to bathroom joe's brain.

var BathroomJoeConversations : Array = [
	#["","",""],
	[
		"Hey there, pal!",
		"You wanna know something cool?",
		"This, here, is the black market run by your buddy, Bathroom Joe.",
		"Buy as many cheats and disguises as you want.",
		"Just go into the stall!",
		"...",
		"I have connections."
	],
	[
		"I got a tip for you, pal.",
		"When you use the cheats, others might get suspicsious.",
		"Make sure to wear the disguises too.",
	],
	[
		"Cheating is always the way to go.",
		"As long as you don't get caught."
	],
	[
		"My favorite disguise is the top hat."
	],
	[
		"My friend came in here once.",
		"He thought he had a royal flush until he realized he was in the bathroom."

	],
	[
		"I've got a foolproof way to beat the house here.",
		"Mostly because I'm hiding in the bathroom until this place closes."

	],
	[
		"This is the only room in the casino where you don't have to tip the dealer."
	],
	[
		"I think this buisness will go down the drain soon."
	]
]
func _on_chat_with_me_someones_chatting() -> void:
	DiolougeBox.is_diolouge_active = true
	DiolougeBox.all_sentences = BathroomJoeConversations[DiolougeBox.conversations_with_joe]
	DiolougeBox.conversations_with_joe += 1
