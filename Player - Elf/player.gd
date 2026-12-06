extends CharacterBody2D

@onready var Dash_Timer = $Dash_Timer
@onready var Player_UI = $Camera2D/PlayerUi



var SPEED := 600.0
var ACCELERATION := 4000.0
var FRICTION := 2000.0

var DASH_DISTANCE := 100.0
var DASH_SPEED := 3000.0
var dash_cooldown := 0.0
var dash_time_left := 0.0
var dash_direction := Vector2.RIGHT
var last_move_direction := Vector2.RIGHT


var shoot_cooldown = 0.0
var bullet_charges = 100.0
var healling_cooldown = 0.0

var stockpiled_tempo_cooldown = 0.0
var tempo_cooldown = 0.0
var tempo_charges = 100.0
var worldFrozen = false

var fart_charges = 100.0

var canDash = true
var canMove = true
var healling = false

var slash_cooldown = 0.0

var global_delta := 0.0

var kill_count = 0



func _physics_process(delta: float) -> void:
	global_delta = delta
	
	# Input Handling
	var moving := Input.get_vector("Left","Right","Up","Down")
	var slashing = Input.is_action_pressed("Attack")
	var shooting = Input.is_action_just_pressed("Shoot")
	var Input_dashing = Input.is_action_just_pressed("Dash")
	var tempo = Input.is_action_just_pressed("Tempo")
	var heal_press = Input.is_action_just_pressed("Heal")
	var heal_release = Input.is_action_just_released("Heal")
	
	
	if get_meta("health") <= 0.0:
		canMove = false
		canDash = false
	
	
	worldFrozen = get_parent().get_meta("world_frozen")
	
	The_World()
	
	# Moving
	Player_Movement(moving)
	
	
	
	# Slashing
	if slashing:
		ORA_ORA_ORA_ORA_ORA()
	
	
	
	# Healing
	if heal_press and tempo_charges > 10.0 and healling_cooldown <= 0.0:
		healling = true
	
	if healling == true and tempo_charges > 0.0:
		set_meta("health", get_meta("health") + 4)
		tempo_charges -= 3
	
	if (tempo_charges <= 0.0 or heal_release or get_meta("health") >= 100.0) and healling:
		healling = false
		healling_cooldown = 5.0
	
	
	# Shooting
	if shooting and shoot_cooldown <= 0.0:
		Shoot_Bullet()
		shoot_cooldown = 0.15
	
	
	
	# Tempo
	if tempo and tempo_cooldown <= 0.0 and worldFrozen == false:
		Start_The_World()
	elif tempo and worldFrozen == true:
		Resume_The_World()
	
	if tempo_charges <= 0.0 and worldFrozen:
		Resume_The_World()
	
	
	
	# Start the dash.
	if Input_dashing and canDash == true:
		Start_Dash()
	
	# During dash.
	if dash_time_left > 0.0:
		dash_time_left -= delta
		velocity = dash_direction * DASH_SPEED
		FRICTION = 10000.0
	
	
	
	
	
	# Cooldowns
	dash_cooldown = clamp(dash_cooldown - delta, 0, 100.0)
	shoot_cooldown = clamp(shoot_cooldown - delta, 0, 100.0)
	slash_cooldown = clamp(slash_cooldown - delta, 0, 100.0)
	bullet_charges = clamp(bullet_charges + 0.3, 0, 100.0)
	
	if worldFrozen == false:
		fart_charges = clamp(fart_charges + (delta * 2), 0.0, 100.0)
		healling_cooldown = clamp(healling_cooldown - delta, 0, 100.0)
		bullet_charges = clamp(bullet_charges + 0.4, 0, 100.0)
		tempo_cooldown = clamp(tempo_cooldown - delta, 0, 100.0)
		tempo_charges = clamp(tempo_charges + 0.3, 0, 100.0)
	
	
	Player_UI.update_UI(bullet_charges, get_meta("health"), tempo_cooldown, tempo_charges, healling_cooldown, fart_charges)
	move_and_slide()




func ORA_ORA_ORA_ORA_ORA() -> void:
	
	if slash_cooldown > 0.0:
		return
	
	
	var slash = preload("res://Scenes/Slash.tscn").instantiate()
	
	add_child(slash)
	var slash_dir = global_position.direction_to(get_global_mouse_position())
	var slash_pos = global_position
	
	slash.name = "Trevor " 
	slash.set_meta("damage", 20)
	slash.setup(slash_pos, slash_dir)
	
	slash_cooldown = 0.3





func Shoot_Bullet() -> void:
	if bullet_charges < 35.0:
		return
	
	bullet_charges -= 35.0
	
	var bullet = preload("res://Scenes/Bullet.tscn").instantiate()
	
	get_parent().get_node("Bullets").add_child(bullet)
	var bullet_pos = global_position
	var bullet_dir = global_position.direction_to(get_global_mouse_position())
	
	bullet.name = "Johnny " 
	bullet.set_meta("Damage", 20)
	bullet.set_meta("Player_Owned", true)
	bullet.setup(bullet_pos, bullet_dir)




func Start_The_World() -> void:
	get_parent().set_meta("world_frozen", true)
	stockpiled_tempo_cooldown = 0.0


func The_World() -> void:
	if worldFrozen == false:
		return
	
	stockpiled_tempo_cooldown += 0.02
	tempo_charges -= 0.4


func Resume_The_World() -> void:
	print(stockpiled_tempo_cooldown)
	tempo_cooldown = 5 + stockpiled_tempo_cooldown
	get_parent().set_meta("world_frozen", false)



func Start_Dash() -> void:
	if dash_time_left <= 0.0 and dash_cooldown <= 0.0:
		dash_direction = global_position.direction_to(get_global_mouse_position())
		dash_time_left = DASH_DISTANCE / DASH_SPEED
		FRICTION = 2000.0
		dash_cooldown = 0.6
		canMove = false
		Dash_Timer.start(0.3)


func Player_Movement(moving : Vector2) -> void:
	if canMove == false:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * global_delta)
		return
	
	var target_velocity = moving * SPEED
	
	if moving != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, ACCELERATION * global_delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * global_delta)


func hitRobot() -> void:
	bullet_charges += 10.0

func killedRobot() -> void:
	fart_charges += 20.0
	kill_count += 1

func _on_dash_timer_timeout() -> void:
	canMove = true

func _on_fart_aura_area_entered(area: Area2D) -> void:
	if area.name == "Bullet Hitbox" and fart_charges >= 50 and tempo_charges >= 20.0:
		if area.get_parent().get_meta("Player_Owned") == true:
			return
		
		area.get_parent().set_meta("frozen", true)
		fart_charges -= 50
		tempo_charges -= 20.0
		
		await get_tree().create_timer(0.5).timeout
		
		area.get_parent().set_meta("frozen", false)


func showKill() -> int:
	return kill_count
