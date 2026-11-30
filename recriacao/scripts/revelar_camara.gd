extends Area2D

@export var parede_falsa: TileMapLayer


func _ao_entrar(_corpo: Node2D) -> void:
	parede_falsa.hide()


func _ao_sair(_corpo: Node2D) -> void:
	parede_falsa.show()
