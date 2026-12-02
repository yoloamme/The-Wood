extends Camera2D

var shake_streght := 0.0
var original_offset: Vector2


func _ready() -> void:
	original_offset = offset


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shake_streght >0:
		offset = original_offset + Vector2(
			randf_range(-shake_streght, shake_streght),
			randf_range(-shake_streght, shake_streght)
		)
		shake_streght = move_toward(shake_streght,0, 100.0 *delta)
	
	else:
		offset = original_offset
		
func shake() -> void:
	shake_streght = 12.0
