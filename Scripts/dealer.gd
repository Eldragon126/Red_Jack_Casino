extends StaticBody2D
@export var animation : String = "right"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var choose : int = randi_range(0,1)
	print("dealer is dealer: " + str(choose))
	if choose == 1:
		$AnimatedSprite2D.animation = animation
		$AnimatedSprite2D.pause()
		$AnimatedSprite2D.set_frame_and_progress(1,0.0)
		$AnimatedSprite2D2.hide()
		$AnimatedSprite2D.show()
	else:
		$AnimatedSprite2D2.animation = animation
		$AnimatedSprite2D2.pause()
		$AnimatedSprite2D2.set_frame_and_progress(1,0.0)
		$AnimatedSprite2D.hide()
		$AnimatedSprite2D2.show()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

var DealerConversations : Array = [
	[
"Welcome to blackjack!",
"The only place where people pay me to hit them.",
"If this is your first time the goal is to get your 2 cards closer to 21 than the dealer. Aces can be 1 or 11."
	],
	[
"You want a tip for winning blackjack?",
"Don't hit on a twenty."
	],
	[
"I'm not saying I'm a magician but...",
"I might make your chips disappear.",
	],
	[
"I worked at a calender factory before this.",
"I got fired for taking a couple days off.",
"Now I just deal with it.",
	],
	[
"I love my job.",
"Mostly because people pay me to ruin their evening.",
	],
	[
"Remember, basic strategy is just a fancy term.",
"It really means blaming the book when you lose.",
	],
	[
"I never get tired of shuffling.",
	],
	[
"I'm not saying these decks are heavy but, my wrists are getting a workout.",
	],
	[
"If you're looking for a good time, you're at the right table.",
"Just don't ask me for financial advice.",
	],
	[
"Don't worry if you lose a few hands.",
"Think of it as donating to the casino's air conditioning fund.",
	]
]
func _on_chat_with_me_someones_chatting() -> void:
	DiolougeBox.is_diolouge_active = true
	DiolougeBox.all_sentences = DealerConversations[DiolougeBox.conversations_with_dealer]
	DiolougeBox.conversations_with_dealer += 1
