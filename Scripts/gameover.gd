extends Control

var current_char : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$GameStats.text = "Total Cheats Used: " + str(CheatManager.cheats_used)
	$GameStats.text += "\nDisguises Used: " + str(DisguiseManager.players_costume_collection.keys().size())
	$GameStats.text += "\nTotal money earned over run: " + str(Economy.total_money_earned)
	$GameStats.text += "\nMoney Now: " + str(Economy.money)
	$ReasonForEnd.text = "Reason You Lost: "
	if Economy.money <= 0:
		$ReasonForEnd.text += "Money problems :("
	else:
		$ReasonForEnd.text += "Suspicion got cranked to 11"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func calculate_final_score():
	pass
#uses total money combined with amount of cheats uses, amount of disquises used, and suspicion level to calculate score. 
#Shows the calculations on screen so that player understands how the score was calculated.
func save_final_score():
	pass
#Simply saving a number to be loaded later.
func track_all_scores_data():
	pass
#Does a quick analisis on scores and sends it to eldensimmons1@gmail.com
#so I can compare it to all score data and tweak numbers to get people barely surviving for longer.


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
			Economy.money = 4000
			CheatManager.suspicion = 0
			DisguiseManager.current_costume = ""
			CheatManager.cheats_used = 0
			Economy.total_money_earned = 0
			CheatManager.owned_cheats.clear()
			DisguiseManager.players_costume_collection.clear()
			SceneTransition.change_scene_short("res://Nodes/start_run.tscn")
			Economy.reset_gameover_flag()
			


func _on_timer_timeout() -> void:
	if current_char >= $CenterContainer/Label.text.length():
		$Timer.paused = true
		return
	$CenterContainer/Label.text[current_char] = $CenterContainer/Label.text[current_char].to_upper()
	current_char += 1
