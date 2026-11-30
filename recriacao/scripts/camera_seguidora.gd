extends Camera2D

@export var alvo: Node2D


func _ready() -> void:
	acompanhar_alvo()


func _physics_process(_delta: float) -> void:
	acompanhar_alvo()


func acompanhar_alvo() -> void:
	global_position = alvo.global_position
