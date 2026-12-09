extends CanvasLayer


@export var heart_full: CompressedTexture2D
@export var heart_halv: CompressedTexture2D
@export var heart_tomt: CompressedTexture2D
@onready var hearts= %Hearts.get_children()

@export var damage_overlay: TextureRect
@onready var warning_timer: Timer = %WarningTimer



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	damage_overlay.hide()
	warning_timer.wait_time = 0.5
	warning_timer.timeout.connect(_on_warning_timer_timeout)
	
	var player = get_tree().get_first_node_in_group("player")
	
	if player:
		player.health_changed.connect(update_health)
		update_health(player.health)
		
func update_health(health: int) -> void:
	for i in range (hearts.size()):
		var remaining = health - i * 2
		
		if remaining >=2:
			hearts[i].texture = heart_full
		elif remaining == 1:
			hearts[i].texture = heart_halv
		else:
			hearts[i].texture = heart_tomt
	if  health <=2 and health>0:
		if warning_timer.is_stopped():
			warning_timer.start()
	else:
		warning_timer.stop()
		damage_overlay.hide()
			
			


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_warning_timer_timeout() -> void:
	damage_overlay.visible = not damage_overlay.visible
