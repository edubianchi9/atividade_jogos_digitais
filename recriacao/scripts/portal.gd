extends Area2D

@export_file("*.tscn") var destino: String
@export var rotulo_destino: String

var troca_pendente := false


func _ready() -> void:
	$Rotulo.text = rotulo_destino


func _ao_entrar(_corpo: Node2D) -> void:
	if troca_pendente or destino.is_empty():
		return

	troca_pendente = true
	call_deferred("_trocar_cena")


func _trocar_cena() -> void:
	var resultado := get_tree().change_scene_to_file(destino)
	if resultado != OK:
		troca_pendente = false
		push_warning("Portal: falha ao abrir %s (%s)." % [destino, error_string(resultado)])
