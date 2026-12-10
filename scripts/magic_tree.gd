extends Node2D

@onready var door: AnimatedSprite2D = %Door
@onready var interaction: Area2D = %Interaction
@onready var door_light: GPUParticles2D = %DoorLight
@onready var door_sound: AudioStreamPlayer2D = $DoorSound
@onready var label: Label = %Label
@onready var locked_door_sound: AudioStreamPlayer2D = %LockedDoorSound

var door_opened:= false
var showing_locked := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	door.stop()
	door.frame = 0
	door_light.emitting =  false
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_near := false
	
	for body in interaction.get_overlapping_bodies():
		if not body.is_in_group("player"):
			continue
		
		player_near = true
			
		if door_opened:
			label.text="[E] Enter"
		elif not showing_locked:
			label.text = "[E] Open"
		
		if Input.is_action_just_pressed("door"):
			if door_opened:
				enter_door()
			elif body.has_key:
				open_door()
			else:
				locked_door_sound.play()
				show_locked_text()			

		break
	label.visible = player_near
	
func show_locked_text()->void:
	if showing_locked:
		return
	showing_locked = true
	label.text = "Locked! Go back, for the key!"
	
	await get_tree().create_timer(2.0).timeout
	
	showing_locked = false	
			
func open_door() -> void:
	door_opened = true
	door.play("open_door")
	door_sound.play()
	label.text = "[E] Enter"
	door_light.emitting = true

func enter_door() -> void:
	get_tree().change_scene_to_file("res://scripts/level_complete.tscn")
