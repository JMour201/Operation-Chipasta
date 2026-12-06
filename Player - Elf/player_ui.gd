extends Control

@onready var bulletBar = $Bullet_Charges
@onready var healthBar = $Health_Bar
@onready var tempoBar = $Tempo_Charge
@onready var tempoCooldownBar = $Tempo_Cooldown
@onready var heallingBar = $Healling_Cooldown
@onready var bulletStallBar = $Bullet_Stall_Cooldown

func update_UI(bullet : float, hp : int, tempo_cooldown : float, tempo_charge : float, healling_Cool : float, bullet_Stall : int) -> void:
	bulletBar.value = bullet
	healthBar.value = hp
	tempoBar.value = tempo_charge
	tempoCooldownBar.value = ((tempo_cooldown * 10) - 100) * -1
	heallingBar.value = ((healling_Cool * 20) - 100) * -1
	bulletStallBar.value = bullet_Stall
