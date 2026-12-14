extends CharacterBody2D
@onready var sprite = $sprite
@export var movement_speed : float = 180
var character_direction : Vector2

func _process(delta: float) -> void:
	update_player_screen()
	display_costume()
	
func _physics_process(delta):
	character_direction.x = Input.get_axis("left", "right")
	character_direction.y = Input.get_axis("up", "down")
	
	if character_direction:
		character_direction = character_direction.normalized()
		velocity = character_direction * movement_speed
		update_animation()
	else:
		velocity = velocity.move_toward(Vector2.ZERO, movement_speed)
		sprite.pause()
		sprite.frame = 1
		
	move_and_slide()

func update_animation():
	if character_direction.x > 0:
		sprite.play("rightWalk")
		$Costumes.play("right")
		$Costumes.pause()
	elif character_direction.x < 0:
		sprite.play("leftWalk")
		$Costumes.play("left")
		$Costumes.pause()
	elif character_direction.y > 0:
		sprite.play("downWalk")
		$Costumes.play("down")
		$Costumes.pause()
	elif character_direction.y < 0:
		sprite.play("upWalk")
		$Costumes.play("up")
		$Costumes.pause()

func update_player_screen():
	$CanvasLayer/ProgressBar.value = snappedf(CheatManager.suspicion, 0.01)
	$CanvasLayer/SusLvl.text = "Sus Level: " + str(snappedf(CheatManager.suspicion, 0.01))
	
	if CheatManager.suspicion > 5:
		$CanvasLayer/SusLvl.text += "!"
		$CanvasLayer/ProgressBar.modulate = "ff9179"
		$CanvasLayer/SusLvl.modulate = "ffa7ff"
	if CheatManager.suspicion > 7:
		$CanvasLayer/SusLvl.text += "!!"
		$CanvasLayer/SusLvl.modulate = "ff5366"
		$CanvasLayer/ProgressBar.modulate = "cf1400"
	if CheatManager.suspicion > 10:
		$CanvasLayer/SusLvl.text += "!!!"
		$CanvasLayer/SusLvl.modulate = "ff5322"
		$CanvasLayer/ProgressBar.modulate = "7c0000"
	
	$CanvasLayer/Cash.text = "CASH $" + str(Economy.money)
	if Economy.money < 100:
		$CanvasLayer/Cash.modulate = "3a0000"
	elif Economy.money < 200:
		$CanvasLayer/Cash.modulate = "7c0000"
	elif Economy.money < 300:
		$CanvasLayer/Cash.modulate = "cf1400"
	elif Economy.money < 500:
		$CanvasLayer/Cash.modulate = "ff6752"
	
	
const COSTUME_FRAMES := {
	"Banana Suit": 0,
	"Hotdog Suit": 1,
	"Just Glasses": 2,
	"SUPER SUIT": 3,
	"Oversized Top Hat": 4,
	"Washington Wig": 5
}
func display_costume():
	var active:= DisguiseManager.current_costume
	if active == "" or active == null or not COSTUME_FRAMES.has(active):
		$Costumes.hide()
		$Costumes.pause()
		$Costumes.stop()
		return
	$Costumes.show()
	$Costumes.frame = COSTUME_FRAMES[active]
