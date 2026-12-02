extends Node2D

const JogadorArena = preload("res://scripts/jogador_arena.gd")
const Zumbi = preload("res://scripts/zumbi.gd")

var total_zumbis := 0
var zumbis_restantes := 0

@onready var jogador: JogadorArena = $Jogador
@onready var contador: Label = $InterfaceArena/Zumbis
@onready var resultado: Panel = $InterfaceArena/Resultado
@onready var mensagem_resultado: Label = $InterfaceArena/Resultado/Mensagem


func _ready() -> void:
	for no in get_tree().get_nodes_in_group("zumbis"):
		var zumbi := no as Zumbi
		if zumbi == null or not is_ancestor_of(zumbi):
			continue
		total_zumbis += 1
		zumbi.derrotado.connect(_ao_derrotar_zumbi)
		jogador.reiniciou.connect(zumbi.reiniciar)
	jogador.derrotado.connect(_ao_derrotar_jogador)
	jogador.reiniciou.connect(_ao_reiniciar_rodada)
	_ao_reiniciar_rodada()


func _ao_derrotar_zumbi() -> void:
	zumbis_restantes -= 1
	atualizar_contador()
	if zumbis_restantes == 0 and not resultado.visible:
		jogador.encerrar_com_vitoria()
		mostrar_resultado("ARENA CONCLUÍDA", "R para jogar novamente")


func _ao_derrotar_jogador() -> void:
	mostrar_resultado("VOCÊ FOI DERROTADO", "R para tentar novamente")


func _ao_reiniciar_rodada() -> void:
	zumbis_restantes = total_zumbis
	atualizar_contador()
	resultado.hide()


func atualizar_contador() -> void:
	contador.text = "Zumbis: %d/%d" % [zumbis_restantes, total_zumbis]


func mostrar_resultado(titulo: String, instrucao: String) -> void:
	mensagem_resultado.text = "%s\n%s" % [titulo, instrucao]
	resultado.show()
