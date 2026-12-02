extends CharacterBody2D

signal derrotado

enum Estado { PARADO, PERSEGUINDO, ATACANDO, FERIDO, DERROTADO }

const JogadorArena = preload("res://scripts/jogador_arena.gd")

@export var alvo: JogadorArena
@export var velocidade := 45.0
@export var alcance_visao := 120.0
@export var alcance_ataque := 18.0
@export var intervalo_ataques := 0.6
@export_range(1, 20) var quadro_do_golpe := 5
@export_range(1, 99) var dano := 1
@export_range(1, 99) var vida_maxima := 4

var estado: Estado
var vida: int
var posicao_inicial: Vector2
var tempo_para_atacar := 0.0

@onready var visual: AnimatedSprite2D = $Visual
@onready var area_ataque: Area2D = $AreaAtaque
@onready var colisao: CollisionShape2D = $Colisao
@onready var distancia_da_area: float = absf(area_ataque.position.x)


func _ready() -> void:
	posicao_inicial = global_position
	vida = vida_maxima
	go_to_parado()


func _physics_process(delta: float) -> void:
	tempo_para_atacar = maxf(0.0, tempo_para_atacar - delta)
	match estado:
		Estado.PARADO:
			parado_state()
		Estado.PERSEGUINDO:
			perseguindo_state()

	velocity += get_gravity() * delta
	move_and_slide()


func go_to_parado() -> void:
	estado = Estado.PARADO
	velocity.x = 0.0
	visual.play(&"parado")


func parado_state() -> void:
	if not alvo_visivel():
		return
	if global_position.distance_to(alvo.global_position) > alcance_ataque:
		go_to_perseguindo()
		return
	if tempo_para_atacar == 0.0:
		go_to_atacando()


func go_to_perseguindo() -> void:
	estado = Estado.PERSEGUINDO
	visual.play(&"perseguindo")


func perseguindo_state() -> void:
	if not alvo_visivel():
		go_to_parado()
		return

	var deslocamento := alvo.global_position - global_position
	if deslocamento.length() <= alcance_ataque:
		if tempo_para_atacar == 0.0:
			go_to_atacando()
		else:
			go_to_parado()
		return

	var direcao := signf(deslocamento.x)
	olhar_para(direcao)
	velocity.x = direcao * velocidade


func go_to_atacando() -> void:
	estado = Estado.ATACANDO
	velocity.x = 0.0
	olhar_para(signf(alvo.global_position.x - global_position.x))
	visual.play(&"atacando")


func _ao_mudar_quadro() -> void:
	if estado != Estado.ATACANDO or visual.frame != quadro_do_golpe:
		return
	if is_instance_valid(alvo) and area_ataque.overlaps_body(alvo):
		alvo.levar_dano(dano)


func _ao_terminar_animacao() -> void:
	match estado:
		Estado.ATACANDO:
			tempo_para_atacar = intervalo_ataques
			go_to_parado()
		Estado.FERIDO:
			go_to_parado()
		Estado.DERROTADO:
			hide()
			derrotado.emit()


func levar_dano(quantidade: int) -> void:
	if quantidade <= 0 or estado == Estado.FERIDO or estado == Estado.DERROTADO:
		return
	vida = maxi(vida - quantidade, 0)
	velocity.x = 0.0
	if vida == 0:
		go_to_derrotado()
	else:
		go_to_ferido()


func go_to_ferido() -> void:
	estado = Estado.FERIDO
	tempo_para_atacar = intervalo_ataques
	visual.play(&"ferido")


func go_to_derrotado() -> void:
	estado = Estado.DERROTADO
	velocity = Vector2.ZERO
	colisao.set_deferred("disabled", true)
	set_physics_process(false)
	visual.play(&"derrotado")


func alvo_visivel() -> bool:
	return (
		is_instance_valid(alvo)
		and alvo.vida > 0
		and global_position.distance_to(alvo.global_position) <= alcance_visao
	)


func olhar_para(direcao: float) -> void:
	if direcao != 0.0:
		visual.flip_h = direcao < 0.0
		area_ataque.position.x = distancia_da_area * direcao


func reiniciar() -> void:
	global_position = posicao_inicial
	velocity = Vector2.ZERO
	vida = vida_maxima
	tempo_para_atacar = 0.0
	colisao.set_deferred("disabled", false)
	set_physics_process(true)
	show()
	olhar_para(-1.0)
	go_to_parado()
