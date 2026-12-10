extends Node2D

@export var play_intro := false

@onready var player: CharacterBody2D = $Player
@onready var portal: Node2D = $Portal
@onready var player_intro: AnimatedSprite2D = $PlayerIntro

@onready var intro_camera: Camera2D = %IntroCamera
@onready var player_camera: Camera2D = $Player/Camera2D
@onready var quest_label: Label = %QuestLabel
@onready var controls_label: Label = %ControlsLabel
@onready var health_ui: CanvasLayer = $HealthUI

@onready var portal_sound: AudioStreamPlayer = %PortalSound
@onready var landing_sound: AudioStreamPlayer = %LandingSound

func _ready() -> void:
	quest_label.hide()
	controls_label.hide()
	health_ui.hide()
	
	if not play_intro:
		intro_camera.enabled = false
		player_camera.make_current()
		
		player.show()
		player.set_physics_process(true)
		player.set_process_input(true)
		health_ui.show()
		
		player_intro.hide()
		portal.hide()
		return
	
	intro_camera.enabled = true
	intro_camera.make_current()
	player.hide()
	player.set_physics_process(false)
	player.set_process_input(false)
	
	
	player_intro.hide()
	portal.hide()
	
	await get_tree().create_timer(1.0).timeout
	
	portal.show()
	portal.get_node("AnimatedSprite2D").play("portal_open")
	portal_sound.play()
	
	await get_tree().create_timer(0.3).timeout
	player_intro.show()
	player_intro.stop()
	player_intro.frame = 0
	player_intro.play("PlayerIntro")
	
	await get_tree().create_timer(0.6).timeout
	landing_sound.play()
	
	await player_intro.animation_finished
	
	
	player_intro.hide()
	player.show()
	show_quest_text()
	
	var tween = create_tween()
	tween.set_parallel(
		
	)
	tween.tween_property(
		intro_camera, "global_position", player_camera.global_position,1.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(
	intro_camera, "zoom", player_camera.zoom,1.2
).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	await tween.finished
	
	
	player_camera.offset = intro_camera.offset
	
	
	player_camera.position_smoothing_enabled = true
	player_camera.position_smoothing_speed = 2.0
	player_camera.make_current()
	
	player.set_physics_process(true)
	player.set_process_input(true)
	health_ui.show()
	
	


func _on_player_player_died() -> void:
	$GameOver.show_game_over()
	
func show_quest_text() ->void:
	quest_label.modulate.a = 0.0
	controls_label.modulate.a = 0.0
	
	quest_label.show()
	controls_label.show()
	
	
	var tween = create_tween()
	tween.tween_property(quest_label, "modulate:a", 1.0, 0.5)
	await get_tree().create_timer(0.5).timeout
	
	var controls_tween = create_tween()
	controls_tween.tween_property(controls_label, "modulate:a", 1.0, 0.5)
	
	await  controls_tween.finished
	await get_tree().create_timer(3.0).timeout
	
	tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(quest_label, "modulate:a", 0.0, 0.8)
	
	await tween.finished
	quest_label.hide()
	await get_tree().create_timer(7.0).timeout
	
	tween = create_tween()
	tween.tween_property(controls_label, "modulate:a", 0.0, 0.8)
	
	await tween.finished
	quest_label.hide()
	controls_label.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
