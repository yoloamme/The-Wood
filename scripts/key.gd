extends Area2D

@onready var label: Label = %Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_near := false
	
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			player_near = true
			
			if Input.is_action_just_pressed("door"):
				body.has_key = true
				queue_free()
				return
	label.visible = player_near
