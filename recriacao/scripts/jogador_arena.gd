extends "res://scripts/jogador.gd"

signal reiniciou
signal derrotado

enum EstadoCombate { ATIVO, ATACANDO, FERIDO, DERROTADO, CONCLUIDO }

const TEMPO_FERIDO := 0.35
const QUADRO_DO_GOLPE := 6

@export_range(1, 99) var vida_maxima := 5
@export_range(1, 99) var dano_do_golpe := 2

var vida: int
var estado_combate := EstadoCombate.ATIVO
var tempo_ferido := 0.0
var escala_vertical_em_pe: float

@onready var rotulo_vida: Label = $InterfaceCombate/Vida
@onready var barra_vida: ProgressBar = $InterfaceCombate/BarraVida
@onready var area_golpe: Area2D = $AreaGolpe
@onready var distancia_da_area: float = absf(area_golpe.position.x)


func _ready() -> void:
	vida = vida_maxima
	escala_vertical_em_pe = visual.scale.y
	visual.animation_changed.connect(atualizar_escala_da_pose)
	visual.frame_changed.connect(_ao_mudar_quadro)
	visual.animation_finished.connect(_ao_terminar_animacao)
	super._ready()
	atualizar_vida()


func _physics_process(delta: float) -> void:
	if deve_reiniciar():
		super._physics_process(delta)
		return

	if estado_combate == EstadoCombate.ATIVO:
		if is_on_floor() and estado != Estado.AGACHADO and Input.is_action_just_pressed("atacar"):
			go_to_atacando()
		else:
			super._physics_process(delta)
			return

	velocity.y += gravidade * delta
	move_and_slide()

	if estado_combate == EstadoCombate.FERIDO:
		tempo_ferido -= delta
		if tempo_ferido <= 0.0:
			voltar_ao_controle()


func levar_dano(quantidade: int) -> void:
	if quantidade <= 0 or estado_combate not in [EstadoCombate.ATIVO, EstadoCombate.ATACANDO]:
		return

	vida = maxi(vida - quantidade, 0)
	velocity.x = 0.0
	if vida == 0:
		estado_combate = EstadoCombate.DERROTADO
		visual.play(&"derrotado")
	else:
		estado_combate = EstadoCombate.FERIDO
		tempo_ferido = TEMPO_FERIDO
		visual.play(&"ferido")
	atualizar_vida()
	if vida == 0:
		derrotado.emit()


func go_to_atacando() -> void:
	estado_combate = EstadoCombate.ATACANDO
	velocity.x = 0.0
	var direcao := Input.get_axis("esquerda", "direita")
	if direcao != 0.0:
		visual.flip_h = direcao < 0.0
	area_golpe.position.x = -distancia_da_area if visual.flip_h else distancia_da_area
	visual.play(&"atacando")


func _ao_mudar_quadro() -> void:
	if estado_combate != EstadoCombate.ATACANDO or visual.frame != QUADRO_DO_GOLPE:
		return
	for corpo in area_golpe.get_overlapping_bodies():
		if corpo.has_method("levar_dano"):
			corpo.levar_dano(dano_do_golpe)


func _ao_terminar_animacao() -> void:
	if estado_combate == EstadoCombate.ATACANDO:
		voltar_ao_controle()


func voltar_ao_controle() -> void:
	estado_combate = EstadoCombate.ATIVO
	if estado == Estado.AGACHADO:
		go_to_agachado()
	elif is_on_floor():
		go_to_parado()
	else:
		go_to_pulando(false)


func encerrar_com_vitoria() -> void:
	estado_combate = EstadoCombate.CONCLUIDO
	velocity.x = 0.0
	go_to_parado()


func reiniciar() -> void:
	vida = vida_maxima
	estado_combate = EstadoCombate.ATIVO
	tempo_ferido = 0.0
	super.reiniciar()
	atualizar_vida()
	reiniciou.emit()


func atualizar_escala_da_pose() -> void:
	visual.scale.y = escala_vertical_em_pe * (0.5 if visual.animation == &"agachado" else 1.0)


func atualizar_vida() -> void:
	rotulo_vida.text = "Vida: %d/%d" % [vida, vida_maxima]
	barra_vida.max_value = vida_maxima
	barra_vida.value = vida
