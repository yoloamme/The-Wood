extends CanvasLayer

@onready var restart_button: Button = %RestartButton
@onready var meny_button: Button = %MenyButton
@onready var game_over_sound: AudioStreamPlayer = %GameOverSound

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	
	restart_button.process_mode = Node.PROCESS_MODE_ALWAYS
	restart_button.pressed.connect(_on_restart_pressed)
	
 
func show_game_over()-> void:
	show()
	game_over_sound.play()
	get_tree().paused = true
	
func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_meny_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scripts/start_menu.tscn")
