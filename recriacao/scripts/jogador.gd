extends CharacterBody2D

enum Estado { PARADO, ANDANDO, PULANDO, AGACHADO }

const MAX_PULOS := 2
const ALTURA_AGACHADO := 8.0

@export var velocidade := 150.0
@export var impulso_pulo := 280.0
@export var gravidade := 1000.0
@export var limite_queda := 256.0

var ponto_inicial: Vector2
var pulos_restantes := MAX_PULOS
var estado: Estado

@onready var visual: AnimatedSprite2D = $Visual
@onready var rotulo_estado: Label = $Interface/Estado
@onready var colisao: CollisionShape2D = $Colisao
@onready var forma: RectangleShape2D = colisao.shape as RectangleShape2D
@onready var altura_em_pe: float = forma.size.y


func _ready() -> void:
	ponto_inicial = global_position
	visual.animation_changed.connect(atualizar_rotulo_estado)
	go_to_parado()
	atualizar_rotulo_estado()


func _physics_process(delta: float) -> void:
	if deve_reiniciar():
		reiniciar()
		return

	if is_on_floor():
		pulos_restantes = MAX_PULOS

	velocity.y += gravidade * delta
	var direcao := Input.get_axis("esquerda", "direita")
	match estado:
		Estado.PARADO:
			parado_state(direcao)
		Estado.ANDANDO:
			andando_state(direcao)
		Estado.PULANDO:
			pulando_state(direcao)
		Estado.AGACHADO:
			agachado_state(direcao)

	if estado == Estado.AGACHADO:
		direcao = 0.0
	velocity.x = direcao * velocidade
	if direcao != 0.0:
		visual.flip_h = direcao < 0.0

	move_and_slide()


func deve_reiniciar() -> bool:
	return global_position.y > limite_queda or Input.is_action_just_pressed("reiniciar")


func reiniciar() -> void:
	global_position = ponto_inicial
	velocity = Vector2.ZERO
	pulos_restantes = MAX_PULOS
	go_to_parado()


func go_to_parado() -> void:
	estado = Estado.PARADO
	ajustar_altura(altura_em_pe)
	visual.play(&"parado")


func parado_state(direcao: float) -> void:
	if not is_on_floor():
		go_to_pulando(false)
		pulando_state(direcao)
		return
	if Input.is_action_pressed("agachar"):
		go_to_agachado()
		return
	if Input.is_action_just_pressed("pular"):
		go_to_pulando(true)
		return
	if direcao != 0.0:
		go_to_andando()
		return


func go_to_andando() -> void:
	estado = Estado.ANDANDO
	visual.play(&"andando")


func andando_state(direcao: float) -> void:
	if not is_on_floor():
		go_to_pulando(false)
		pulando_state(direcao)
		return
	if direcao == 0.0 or Input.is_action_pressed("agachar"):
		go_to_parado()
		parado_state(direcao)
		return
	if Input.is_action_just_pressed("pular"):
		go_to_pulando(true)
		return


func go_to_pulando(com_impulso: bool) -> void:
	estado = Estado.PULANDO
	if com_impulso:
		aplicar_pulo()
	atualizar_pose_no_ar()


func pulando_state(direcao: float) -> void:
	if is_on_floor():
		go_to_parado()
		parado_state(direcao)
		return
	if Input.is_action_just_pressed("pular") and pulos_restantes > 0:
		aplicar_pulo()
	atualizar_pose_no_ar()


func go_to_agachado() -> void:
	estado = Estado.AGACHADO
	ajustar_altura(ALTURA_AGACHADO)
	visual.play(&"agachado")


func agachado_state(direcao: float) -> void:
	if Input.is_action_pressed("agachar"):
		return

	var deslocamento := Vector2.UP * (altura_em_pe - ALTURA_AGACHADO)
	if not test_move(global_transform, deslocamento):
		go_to_parado()
		parado_state(direcao)
		return


func aplicar_pulo() -> void:
	velocity.y = -impulso_pulo
	pulos_restantes -= 1


func atualizar_pose_no_ar() -> void:
	var pose := &"pulando" if velocity.y < 0.0 else &"caindo"
	if visual.animation != pose:
		visual.play(pose)


func atualizar_rotulo_estado() -> void:
	rotulo_estado.text = "Estado: %s" % String(visual.animation).capitalize()


func ajustar_altura(altura: float) -> void:
	forma.size.y = altura
	colisao.position.y = -altura * 0.5
