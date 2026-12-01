extends CharacterBody2D

const MAX_PULOS := 2
const ALTURA_AGACHADO := 8.0

@export var velocidade := 150.0
@export var impulso_pulo := 280.0
@export var gravidade := 1000.0
@export var limite_queda := 256.0

var ponto_inicial: Vector2
var pulos_restantes := MAX_PULOS
var agachado := false

@onready var visual: AnimatedSprite2D = $Visual
@onready var colisao: CollisionShape2D = $Colisao
@onready var forma: RectangleShape2D = colisao.shape as RectangleShape2D
@onready var altura_em_pe: float = forma.size.y


func _ready() -> void:
	ponto_inicial = global_position


func _physics_process(delta: float) -> void:
	if global_position.y > limite_queda or Input.is_action_just_pressed("reiniciar"):
		global_position = ponto_inicial
		velocity = Vector2.ZERO
		pulos_restantes = MAX_PULOS
		definir_agachado(false)
		return

	if is_on_floor():
		pulos_restantes = MAX_PULOS

	var quer_agachar := Input.is_action_pressed("agachar")
	if not agachado and quer_agachar and is_on_floor():
		definir_agachado(true)
	elif agachado and not quer_agachar:
		var deslocamento := Vector2.UP * (altura_em_pe - ALTURA_AGACHADO)
		if not test_move(global_transform, deslocamento):
			definir_agachado(false)

	var direcao := 0.0 if agachado else Input.get_axis("esquerda", "direita")
	velocity.x = direcao * velocidade
	if direcao != 0.0:
		visual.flip_h = direcao < 0.0

	velocity.y += gravidade * delta
	if not agachado and Input.is_action_just_pressed("pular") and pulos_restantes > 0:
		velocity.y = -impulso_pulo
		pulos_restantes -= 1

	move_and_slide()


func definir_agachado(novo_estado: bool) -> void:
	agachado = novo_estado
	var altura := ALTURA_AGACHADO if agachado else altura_em_pe
	forma.size.y = altura
	colisao.position.y = -altura * 0.5
	visual.play(&"agachado" if agachado else &"parado")
