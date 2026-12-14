extends CharacterBody2D
var is_npc_talking = false
var speed = 50

var direction = Vector2.ZERO

var sprite_frames = SpriteFrames.new()
var NPCnumber
func _ready() -> void:
	NPCnumber = randi_range(1,30)
	var path_to_sprite = "res://Assets/SpriteSheets/2D Top Down Pixel Art Characters/0" + str(NPCnumber).pad_zeros(2) + ".png"
	var sprite = load(path_to_sprite) as Texture2D
	$sprite.sprite_frames = create_animations(sprite)
	
	#I have each sprite in it's correct file, now all I need to do is import it in the correct way
func create_animations(texture: Texture2D) -> SpriteFrames:
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	var directions = ["down", "left", "right", "up"]
	for row in range(4):
		frames.add_animation(directions[row])
		frames.set_animation_speed(directions[row], 4.0)
		frames.set_animation_loop(directions[row], true)
		for column in [0,1,2,1]:
				var atlas = AtlasTexture.new()
				atlas.atlas = texture
				atlas.region = Rect2(column * 20, row * 32, 20, 32)
				frames.add_frame(directions[row], atlas)
	return frames
	
	
func _process(delta: float) -> void:
	velocity = direction * speed
	move_and_slide()


func _on_timer_timeout() -> void:
	if is_npc_talking:
		return
	direction = [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT].pick_random()
	if direction ==  Vector2.ZERO:
		$sprite.pause()
		$sprite.set_frame_and_progress(1,0.0)
	else:
		$sprite.play({
		Vector2.UP : "up",
		Vector2.DOWN : "down",
		Vector2.RIGHT : "right",
		Vector2.LEFT : "left"
		}[direction])
	$Timer.wait_time = randi_range(2,5)


var ArrayofRandomConversations : Array = [
	#["This","Is","The","End"],
	[
	"I jumped over a candle once.",
	"Wouldn't recommend it",
	"It burned me so bad!",
	"To cope I just decided to gamble."
	],
	[
"Why did the gambler bring a ladder to the casino?",
"He heard the stakes were high",
	],
	[
"They say one in every seven friends has a gambling addiction.",
"My money's on Dave."
	],
	[
"My friend's poker game is getting out of hand.",
"Last night he bet his new-born son in a tense moment.",
"I thought to myself, “I’ve got aces; I might have to raise him.",
	],
	[
"What do you call a professional poker player who broke up with his girlfriend?",
"Homeless."
	],
	[
"I'm addicted to gambling.",
"I named my daughter Betty.",
"...",
"Yeah."
	],

	[
"What does a gambling addict call heaven?",
"Par-a-dice."
	],

	[
"Well, here I am!",
"What are you're other two wishes?"
	],
	[
"Are you the internet?",
"Because I'm feeling a connection."
	],

	[
"You're the milk carton to my oreo.",
	],

	[
"I'm not happy, Bob.",
"Not happy."
	],

	[
"Are you a loan?",
"Because you got my interest."
	],
	[
"Want a raisin?",
"No?",
"How about a date?"
	],

	[
"I love chatting with people!"
	],

	[
"You want to hear a funny story?",
"I thought you would.",
"Anyway, my friend Arthur went to a casino once.",
"He had a brand new strategy and was ready to win BIG!",
"Arthur walked straight past the blackjack tables and even the roulette wheels.",
"He went to the slot machines, coming up to a shiny looking one.",
"Pulling out a twenty dollar bill, he pushed it into the slot.",
"Then, he pulled the lever.",
"Suddenly, a soda dropped into the tray at the bottom.",
"He said, \"Jackpot!\"",
"Then, I told him it was a vending machine."
	],

	[
"I tried to make a fortune playing roulette but...",
"...the whole plan just went around in circles."
	],

	[
"I'd tell you a poker pun but...",
"I just can't deal with the pressure."
	],
	[
"I used to work at a card factory.",
"I lost my job because I couldn't shuffle my priorities."
	],
	[
"I once knew a pirate.",
"He was a really good poker player.",
"Mostly because he knew how to handle a full deck.",
	],
	[
"I tried playing poker with some cows.",
"The steaks have never been higher.",
	],
	[
"Never let a dog play poker.",
"They always wag their tale when they get a good hand."
	],
	[
"I bought a home slot machine to practice.",
"Now my living room is the only place where the house always wins.",
	],
	[
"My wallet goes on a strict diet every time I come here.",
	],
	[
"This is a magical place.",
"Time disappears almost as fast as my paycheck.",
	],
	[
"I entered into an origami tournament in Vegas.",
"Unfortunately, I folded right away."
	],
	[
"Casinos never put clocks on the wall.",
"Nobody wants to watch their retirement fund tick away in real time.",
	],
	[
"Slot machines are great listeners.",
"They sit there and take everything you have.",
	],
	[
"Once I went to a casino for ghosts.",
"It was pretty boring.",
"They only played at the boo-lette table.",
	],
	[
"I told the cashier I wanted to cash out my dignity.",
"She said I was way below the table minimum."
	],
	[
"Free drinks at the casino are actually the most expensive beverages you'll ever order.",
	],
	[
"I lost five hundred dollars here.",
"But guess what? I'm celebrating!",
"I won ten dollars back!"
	]


]
func _on_chat_with_me_someones_chatting() -> void:
	DiolougeBox.is_diolouge_active = true
	DiolougeBox.all_sentences = ArrayofRandomConversations.pick_random()
	$Timer.paused = true
	direction = Vector2.ZERO
	is_npc_talking = true
	


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_npc_talking = false
		$Timer.paused = false
