extends Area2D

@export_range(1, 99) var dano := 2


func _ao_entrar(corpo: Node2D) -> void:
	if corpo.has_method("levar_dano"):
		corpo.levar_dano(dano)
