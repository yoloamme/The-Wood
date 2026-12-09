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
		if body.is_in_group("player"):
			player_near = true
			
		if door_opened:
			label.text="[E] Enter"
		elif body.has_key:
			label.text="[E] Open"
		else:
			label.text = "You need Key"			

		if Input.is_action_just_pressed("door"):
				if door_opened:
					enter_door()
				elif body.has_key:
					open_door()
		break
	label.visible = player_near
					
func open_door() -> void:
	door_opened = true
	door.play("open_door")
	door_sound.play()
	label.text = "[E] Enter"
	door_light.emitting = true

func enter_door() -> void:
	get_tree().change_scene_to_file("res://scripts/level_complete.tscn")
