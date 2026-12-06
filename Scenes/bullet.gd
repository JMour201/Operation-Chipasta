extends Node2D


@onready var death_timer = $Death_Timer
@onready var sprite = $AnimatedSprite2D
@onready var ray = $RayCast2D

var mainDirection = Vector2(1,1)
var mainSpeed = 1100.0

var worldFrozen


func setup(bullet_pos :Vector2, bullet_dir : Vector2) -> void:
	mainDirection = bullet_dir.normalized()
	rotation = mainDirection.angle()
	global_position = bullet_pos
	death_timer.start(15)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	worldFrozen = get_parent().get_parent().get_meta("world_frozen")
	rotation = mainDirection.angle()
	
	if worldFrozen:
		return
	
	if get_meta("frozen"):
		return
	
	global_position += mainDirection * mainSpeed * delta * get_meta("Damage_Boost")
	
	if ray.is_colliding():
		if ray.get_collider().name == "TileMap":
			queue_free()


func _on_death_timer_timeout() -> void:
	die()


func _Bullet_Hit(area: Area2D) -> void:
	if get_meta("frozen") or worldFrozen:
		return
	
	if area.name == "Bullet Hitbox":
		return
	
	var A = area.get_parent()
	
	if area.name == "Robot Hitbox" and get_meta("Player_Owned") == true:
		A.set_meta("health", A.get_meta("health") - (get_meta("Damage") * get_meta("Damage_Boost")))
		die()
	
	if area.name == "Player Hitbox" and get_meta("Player_Owned") == false:
		A.set_meta("health", A.get_meta("health") - get_meta("Damage"))
		die()


func parried_bullet(newDirection : Vector2) -> void:
	mainDirection = newDirection
	set_meta("Player_Owned", true)
	set_meta("Damage_Boost", get_meta("Damage_Boost") + 0.3)
	sprite.play("Power")


func die() -> void:
	queue_free()
