extends CanvasLayer
var previous_scene : Node
var temporary_scene : Node
var transitioning : bool = false
@export var fade : ColorRect
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func change_scene_long(scene_path: String):
	if fade == null:
		return
	transitioning = true
	fade.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0,3)
	await tween.finished
	get_tree().change_scene_to_file(scene_path)
	var tween2 = create_tween()
	tween2.tween_property(fade, "modulate:a",0.0,1)
	await tween2.finished
	transitioning = false
	return

func change_scene_short(scene_path: String):
	if fade == null:
		return
	transitioning = true
	fade.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0,1)
	await tween.finished
	get_tree().change_scene_to_file(scene_path)
	var tween2 = create_tween()
	tween2.tween_property(fade, "modulate:a",0.0,0.5)
	await tween2.finished
	transitioning = false
	return

func enter_temporary_scene(scene_path : String):
	if fade == null:
		return
	transitioning = true
	fade.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0,1)
	await tween.finished
	previous_scene = get_tree().current_scene
	previous_scene.find_child("CanvasLayer", true, false).hide()
	
	previous_scene.hide()
	previous_scene.process_mode = Node.PROCESS_MODE_DISABLED
	

	
	
	temporary_scene = load(scene_path).instantiate()
	get_tree().root.add_child(temporary_scene)
	get_tree().current_scene = temporary_scene
	
	var old_camera = previous_scene.find_child("Camera2D", true, false)
	if old_camera:
		old_camera.enabled = false
	var tween2 = create_tween()
	tween2.tween_property(fade, "modulate:a",0.0,0.5)
	await tween2.finished
	transitioning = false
	return
	
	
func return_to_previous_scene():
	if fade == null:
		return
	fade.modulate.a = 0.0
	transitioning = true
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0,1)
	await tween.finished
	if temporary_scene != null:
		temporary_scene.queue_free()
	previous_scene.show()
	previous_scene.find_child("CanvasLayer", true,false).show()
	previous_scene.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().current_scene = previous_scene
	
	var old_camera = previous_scene.find_child("Camera2D", true, false)
	if old_camera:
		old_camera.enabled = true
	var tween2 = create_tween()
	tween2.tween_property(fade, "modulate:a",0.0,0.5)
	await tween2.finished
	transitioning = false
	return
	
