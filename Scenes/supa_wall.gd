extends CharacterBody2D

var playerNode

func _ready() -> void:
	playerNode = get_parent().get_node("Player")

func _physics_process(delta: float) -> void:
	if playerNode.showKill() == 30:
		queue_free()
