extends Node2D

@onready var door: AnimatedSprite2D = %Door
@onready var interaction: Area2D = %Interaction
@onready var door_light: GPUParticles2D = %DoorLight
@onready var door_sound: AudioStreamPlayer2D = $DoorSound
@onready var label: Label = %Label

var door_opened:= false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	door.stop()
	door.frame = 0
	door_light.emitting =  false
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_near := false
	for body in interaction.get_overlapping_bodies():
		if body is CharacterBody2D:
			player_near = true
			break
	label.visible = player_near
	if Input.is_action_just_pressed("door"):
		for body in interaction.get_overlapping_bodies():
			if body is CharacterBody2D:
				if not door_opened:
					open_door()
				else:
					enter_door()
					break
					
func open_door() -> void:
	door_opened = true
	door.play("open_door")
	door_sound.play()
	label.text = "[E] Enter"
	door_light.emitting = true

func enter_door() -> void:
	print("jallarå")
	get_tree().change_scene_to_file("res://scripts/level_complete.tscn")
