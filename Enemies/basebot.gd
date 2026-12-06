extends CharacterBody2D

@onready var raycast = $PlayerDir
@onready var flash = $FlashTimer

@export var bullet = preload("res://Scenes/Bullet.tscn")

var playerNode
var theWorld = false
var bullet_cooldown = 1.0

const SPEED = 400.0


var previousHP = 0


func _ready() -> void:
	playerNode = get_parent().get_parent().get_node("Player")
	previousHP = get_meta("health")
	raycast.force_raycast_update()

func _physics_process(delta: float) -> void:
	raycast.target_position = raycast.to_local(playerNode.global_position)
	raycast.force_raycast_update()
	
	theWorld = get_parent().get_parent().get_meta("world_frozen")
	
	if theWorld == true:
		bullet_cooldown = get_meta("reactionTime")
	
	
	if get_meta("health") <= 0.0:
		queue_free()
		playerNode.killedRobot()
	
	if get_meta("health") != previousHP:
		modulate = Color("ca293a")
		previousHP = get_meta("health")
		flash.start(0.1)
		bullet_cooldown = get_meta("reactionTime")
	
	
	if raycast.is_colliding() and theWorld == false:
		if raycast.get_collider().name == "Player" and bullet_cooldown <= 0.0:
			
			var newBul = bullet.instantiate()
			
			get_parent().get_parent().get_node("Bullets").add_child(newBul)
			var bullet_pos = global_position
			var bullet_dir = global_position.direction_to(playerNode.global_position)
	
			newBul.name = "Mike " 
			newBul.set_meta("Damage", 20)
			newBul.set_meta("Player_Owned", false)
			newBul.setup(bullet_pos, bullet_dir)
			
			bullet_cooldown = get_meta("firerate")
	
	
	if raycast.is_colliding():
		if raycast.get_collider().name == "Player":
			bullet_cooldown = clamp(bullet_cooldown - delta, 0.0, 100.0)
	
	move_and_slide()


func _on_flash_timer_timeout() -> void:
	modulate = Color("ffffff")
