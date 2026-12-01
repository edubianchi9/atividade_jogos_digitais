extends "res://scripts/jogador.gd"

enum EstadoCombate { ATIVO, FERIDO, DERROTADO }

const TEMPO_FERIDO := 0.35

@export_range(1, 99) var vida_maxima := 5

var vida: int
var estado_combate := EstadoCombate.ATIVO
var tempo_ferido := 0.0

@onready var rotulo_vida: Label = $InterfaceCombate/Vida


func _ready() -> void:
	vida = vida_maxima
	super._ready()
	atualizar_vida()


func _physics_process(delta: float) -> void:
	if estado_combate == EstadoCombate.ATIVO or deve_reiniciar():
		super._physics_process(delta)
		return

	velocity.y += gravidade * delta
	move_and_slide()

	if estado_combate == EstadoCombate.FERIDO:
		tempo_ferido -= delta
		if tempo_ferido <= 0.0:
			voltar_ao_controle()


func levar_dano(quantidade: int) -> void:
	if quantidade <= 0 or estado_combate != EstadoCombate.ATIVO:
		return

	vida = maxi(vida - quantidade, 0)
	velocity.x = 0.0
	if vida == 0:
		estado_combate = EstadoCombate.DERROTADO
		visual.play(&"derrotado")
		visual.self_modulate = Color(0.62, 0.63, 0.75, 1)
	else:
		estado_combate = EstadoCombate.FERIDO
		tempo_ferido = TEMPO_FERIDO
		visual.play(&"ferido")
	atualizar_vida()


func voltar_ao_controle() -> void:
	estado_combate = EstadoCombate.ATIVO
	if estado == Estado.AGACHADO:
		go_to_agachado()
	elif is_on_floor():
		go_to_parado()
	else:
		go_to_pulando(false)


func reiniciar() -> void:
	vida = vida_maxima
	estado_combate = EstadoCombate.ATIVO
	tempo_ferido = 0.0
	visual.self_modulate = Color.WHITE
	super.reiniciar()
	atualizar_vida()


func atualizar_vida() -> void:
	rotulo_vida.text = "Vida: %d/%d" % [vida, vida_maxima]
	if vida == 0:
		rotulo_vida.text += "\nR: reiniciar"
