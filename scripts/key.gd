extends Area2D

@onready var label: Label = %Label
@onready var key_sound: AudioStreamPlayer2D = %KeySound

var collected := false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.hide()
	playing_floating_animation()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_near := false
	
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			player_near = true
			
			if Input.is_action_just_pressed("door"):
				body.has_key = true
				key_sound.play()
				await  key_sound.finished
				queue_free()
				return
				
	label.visible = player_near


func playing_floating_animation()-> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	var sprite_2D := get_node("AnimatedSprite2D")
	var target_position := Vector2(0.0, 5.0)
	var duration := randf_range(0.8, 1.2)
	
	tween.tween_property(sprite_2D, "position", target_position, duration)
	tween.tween_property(sprite_2D, "position", -target_position, duration)
	tween.set_loops()
