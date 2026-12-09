extends CharacterBody2D


@onready var animated_sprite: AnimatedSprite2D = %AnimatedSprite2D
@onready var jump_timer: Timer = %JumpTimer


@export var speed:= 300
@export var jump_velocity := -650.0
@export var high_jump_velocity := -850.0
@export var max_health := 6



@onready var footsteps: AudioStreamPlayer = %Footsteps
@onready var jump_sound: AudioStreamPlayer = %JumpSound
@onready var push_sound: AudioStreamPlayer = %PushSound
@onready var laugh_sound: AudioStreamPlayer = %LaughSound
@onready var sword_sound: AudioStreamPlayer = %SwordSound

@onready var sword_hitbox: Area2D = %SwordHitbox


var is_attacking:= false
var is_hurt :=false
var gravity := 980.0
var boost_count := 0

var health:= 6
var heal_delay := 5.0
var heal_timer := 0.0

var preparing_jump := false
var pending_jump_velocity := 0.0
var was_in_air := false
var is_pushing:= false
var is_pushing_hard := false
var pendning_animation = ""

var has_key :=false


signal player_died
signal health_changed(current_health:int)

func _ready()-> void:
	add_to_group("player")
	print("player group", get_groups())
	floor_snap_length = 8.0
	platform_floor_layers = 1
	platform_on_leave= CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING

func _physics_process(delta: float) -> void:
	if health < max_health and health > 0:
		heal_timer += delta
		
		if heal_timer >= heal_delay:
			health += 1
			health_changed.emit(health)
			heal_timer = heal_delay - 1.0
			
	if Input.is_action_just_pressed("laugh"):
		laugh_sound.play()
		
	if Input.is_action_just_pressed("attack") and not is_attacking and not preparing_jump:
		attack()
	if not is_on_floor():
		velocity.y +=gravity * delta
	
	is_pushing = false
	
	
	if is_on_floor() and not preparing_jump:
		boost_count = 0 
		pendning_animation = "jump"
		
	if Input.is_action_just_pressed("jump") and is_on_floor() and not preparing_jump:
		velocity.y = jump_velocity
		animated_sprite.play("jump")
		jump_sound.play()
		was_in_air = true
		
	
	elif Input.is_action_just_pressed("high_jump") and boost_count < 2 and not preparing_jump:
		boost_count += 1
		start_jump(high_jump_velocity, "high_jump")
		
		
	if preparing_jump:
		velocity.x = 0.0
	else:
		var direction := Input.get_axis("move_left", "move_right")
		velocity.x = direction * speed


	move_and_slide()
	
	var is_walking :bool = (
		is_on_floor()
		and abs(velocity.x) > 0.1
		and not preparing_jump
	)
	
	if is_walking:
		if not footsteps.playing:
			footsteps.play()
	else:
		if footsteps.playing:
			footsteps.stop()
			
	
	for i in get_slide_collision_count():
		var collsion := get_slide_collision(i)
		var body:=collsion.get_collider()
		
		if body is RigidBody2D:
			var push_direction := Input.get_axis("move_left", "move_right")
			
			if push_direction !=0:
				body.apply_central_force(Vector2(push_direction * 1000.0, 0))
				is_pushing = true
				
				if Input.is_action_just_pressed("push") and not is_pushing_hard:
					body.apply_central_impulse(Vector2(push_direction*350.0,0))
					animated_sprite.play("push")
					push_sound.play()
					
					is_pushing = true
				if not push_sound.playing:
					push_sound.play()
					
	if not is_pushing and push_sound.playing:
		push_sound.stop()
	
	if is_hurt:
		pass
	elif is_attacking:
		pass
	elif is_pushing_hard:
		pass			
	elif preparing_jump:
		pass
		
	elif is_on_floor() and was_in_air:
		animated_sprite.play("land")
		animated_sprite.set_frame_and_progress(0, 0.0)
		
	elif  is_on_floor() and animated_sprite.animation == "land" and animated_sprite.is_playing():
		if animated_sprite.is_playing():
				pass
			
	elif not is_on_floor():
		animated_sprite.play(pendning_animation)
	
	elif is_pushing:
		animated_sprite.play("push")
	
	elif abs(velocity.x) > 0.1:
		animated_sprite.play("run")
	else:
		animated_sprite.play("idle_01")
	
	was_in_air = not is_on_floor()
	
	if velocity.x != 0:
		animated_sprite.flip_h = velocity.x <0
	
	
	if global_position.y > 2500:
		player_died.emit()
		set_physics_process(false)

func start_jump(jump_speed:float, animation_name: String)-> void:
	preparing_jump = true
	pending_jump_velocity = jump_speed
	pendning_animation = animation_name
	
	animated_sprite.play(animation_name)
	jump_timer.start()
	
func _on_jump_timer_timeout()->void:
	velocity.y = pending_jump_velocity
	preparing_jump = false
	jump_sound.play()
	
func attack() -> void:
	is_attacking = true
	animated_sprite.play("sword")
	sword_sound.play()
	
	sword_hitbox.monitoring = true
	
	await get_tree().physics_frame
	for area in sword_hitbox.get_overlapping_areas():
		if area.has_method("take_damage"):
			area.take_damage(1)
	await animated_sprite.animation_finished
	sword_hitbox.monitoring = false
	
	is_attacking = false
	
func take_hit() ->void:
	if is_hurt:
		return
		
	is_hurt = true
	health -=1
	heal_timer = 0.0
	health_changed.emit(health)
	if health <=0:
		player_died.emit()
		set_physics_process(false)
		return
	
	$Camera2D.shake()
	
	for i in range(4):
		animated_sprite.visible=false
		await get_tree().create_timer(0.08).timeout
		
		animated_sprite.visible = true
		await get_tree().create_timer(0.08).timeout
		
	is_hurt = false 
	
func play_push_animaton()->void:
	is_pushing_hard  = true
	animated_sprite.play("push")
	
	await animated_sprite.animation_finished
	is_pushing_hard = false
