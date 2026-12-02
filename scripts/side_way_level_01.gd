extends Node2D


@onready var player: CharacterBody2D = $Player
@onready var portal: Node2D = $Portal
@onready var player_intro: AnimatedSprite2D = $PlayerIntro

@onready var intro_camera: Camera2D = %IntroCamera
@onready var player_camera: Camera2D = $Player/Camera2D

func _ready() -> void:
	intro_camera.make_current()
	player.hide()
	player.set_physics_process(false)
	player.set_process_input(false)
	
	player_intro.hide()
	portal.hide()
	
	await get_tree().create_timer(1.0).timeout
	
	portal.show()
	portal.get_node("AnimatedSprite2D").play("portal_open")
	
	await get_tree().create_timer(0.3).timeout
	player_intro.show()
	player_intro.play("PlayerIntro")
	
	await player_intro.animation_finished
	
	player_intro.hide()
	player.show()
	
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


func _on_player_player_died() -> void:
	$GameOver.show_game_over()
