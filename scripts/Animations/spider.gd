extends Area2D

@export var max_health :=3 
@export var speed := 50.0
@export var chase_speed:=200
@export var move_distance :=150.0
@export var show_attack_hint := false

var start_x := 0.0
var direction := 1
var current_health := 3
var target: CharacterBody2D = null

@onready var health_bar: ProgressBar = %HealthBar
@onready var attack_area: Area2D = %AttackArea
@onready var attack_label: Label = %AttackLabel
@onready var detection_sound: AudioStreamPlayer2D = %DetectionSound
@onready var attack_sound: AudioStreamPlayer2D = %AttackSound
@onready var ground_point: RayCast2D = %GroundPoint


var is_attacking := false


func _ready() -> void:
	current_health = max_health
	health_bar.max_value = max_health
	health_bar.value = current_health
	start_x = position.x
	attack_label.hide()

func take_damage(amount:int) -> void:
	current_health -= amount
	health_bar.value = current_health
	
	if current_health <=0:
		queue_free()


func _process(delta: float) -> void:
	ground_point.position.x = direction * 35
	ground_point.force_raycast_update()
	if not ground_point.is_colliding():
		direction *=-1
		position.x += direction * speed * delta
		return
		
		
	if target !=null and is_instance_valid(target):
		var distance := target.global_position.x - global_position.x
		
		if abs(distance) > 35 and not is_attacking:
			direction =int(sign(distance))
			position.x += direction * chase_speed * delta
	
	else:
		if not is_attacking:
			position.x+= direction * speed *delta
			if abs(position.x-start_x) >= move_distance:
				direction *=-1
	
	$AnimatedSprite2D.flip_h = direction > 0
	
	if not is_attacking:
		for body in attack_area.get_overlapping_bodies():
			if body.has_method("take_hit"):
				attack_player(body)
				break


func _on_detaction_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		target = body
		detection_sound.play()
		
		if show_attack_hint:
			attack_label.show()


func _on_detaction_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		start_x = position.x
		direction = 1
		detection_sound.stop()
		attack_label.hide()


func attack_player(player:Node2D) ->void:
	if is_attacking:
		return
		
	is_attacking = true
	$AnimatedSprite2D.play("attack")
	attack_sound.play()
	
	await $AnimatedSprite2D.animation_finished
	
	if is_instance_valid(player) and attack_area.overlaps_body(player):
		if player.has_method("take_hit"):
			player.take_hit()
			
	$AnimatedSprite2D.play("walking")
	await get_tree().create_timer(1.0).timeout
		
	is_attacking = false

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("take_hit"):
		attack_player(body)


func _on_damage_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_hit()
