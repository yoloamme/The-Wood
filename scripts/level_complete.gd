extends Control

@onready var explotion: GPUParticles2D = $Explotion
@onready var explotion_2: GPUParticles2D = $Explotion2
@onready var explotion_3: GPUParticles2D = $Explotion3
@onready var explotion_4: GPUParticles2D = $Explotion4
@onready var explotion_5: GPUParticles2D = $Explotion5
@onready var explotion_6: GPUParticles2D = $Explotion6
@onready var explotion_7: GPUParticles2D = $Explotion7

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_explotion()

func play_explotion()->void:
	explotion.restart()
	
	await get_tree().create_timer(0.8).timeout
	explotion_2.restart()
	
	await get_tree().create_timer(0.5).timeout
	explotion_3.restart()
	await get_tree().create_timer(0.3).timeout
	explotion_4.restart()

	await get_tree().create_timer(0.7).timeout
	explotion_5.restart()	
	await get_tree().create_timer(0.2).timeout
	explotion_6.restart()
	await get_tree().create_timer(0.9).timeout
	explotion_7.restart()

func _on_play_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scripts/side_way_level_01.tscn")



func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scripts/start_menu.tscn")


func _on_next_level_button_pressed() -> void:
	pass # Replace with function body.
	
	
