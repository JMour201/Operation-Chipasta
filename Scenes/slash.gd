extends Node2D

@onready var sprites = $AnimatedSprite2D

var mainDirection

func setup(pos : Vector2, dir : Vector2) -> void:
	global_position = pos
	mainDirection = dir.normalized()
	rotation = mainDirection.angle()
	
	sprites.play("default")





func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()


func _on_slash_hitbox_area_entered(area: Area2D) -> void:
	
	if area.name == "Bullet Hitbox":
		if get_parent().get_parent().get_meta("world_frozen") == false and area.get_parent().get_meta("frozen") == false:
			return
		
		var dir = area.get_parent().global_position.direction_to(get_global_mouse_position())
		area.get_parent().parried_bullet(dir)
		return
	
	
	var A = area.get_parent()
	
	if area.name == "Robot Hitbox":
		A.set_meta("health", A.get_meta("health") - get_meta("damage"))
		get_parent().hitRobot()
		return
