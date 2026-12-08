extends Parallax2D

@export var player:CharacterBody2D
@export var threshold:= 150.0

var start_y:=0.0
var deepest: = 0.0
var original_offset := Vector2.ZERO


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_y = player.global_position.y
	original_offset = scroll_offset


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var depth:float = maxf(0.0,minf(player.global_position.y,1500.0) - start_y -threshold)
	if depth >deepest:
		deepest = depth
	elif depth < deepest - 150.0:
		deepest = depth + 150.0
	
	scroll_offset.y = original_offset.y + deepest
