extends Node2D

@onready var well_done = $Well_Done
@onready var fail = $Fail
@onready var label_instrucao = $LabelInstrucao
@onready var label_contador = $LabelContador
@onready var countdown_sprite = $Countdown
@onready var c = $Area2D/Character
@onready var clock_player = $Clock
@onready var mumble_player = $Mumble
@onready var countdown_player = $Countdown_Sound

var countdown_sprite_array = [
	preload("res://microgames/countdown/ONE.png"),
	preload("res://microgames/countdown/TWO.png"),
	preload("res://microgames/countdown/THREE.png")
]

var countdown_sounds = [
	preload("res://microgames/tracks/1.ogg"),
	preload("res://microgames/tracks/2.ogg"),
	preload("res://microgames/tracks/3.ogg"),
]

var jogar = false
var countdown = 3.0
var ultimo_indice = -1
var timer_pos_original = Vector2.ZERO

var tiro_ativo = false
var desvios = 0
var meta = 3
var pos_inicial_y = 0.0
var vel_y = 0.0
const gravidade = 500.0
var no_chao = true

func _ready():
	pos_inicial_y = $Area2D.position.y
	mumble_player.stream = preload("res://microgames/tracks/mumble.mp3")
	mumble_player.volume_db = -20.0
	mumble_player.play()
	label_instrucao.text = "PULE!"
	call_deferred("gerar_instrucao")

func _process(delta):
	countdown -= delta * GameManager.velocidade
	var indice_cd = int(countdown)
	indice_cd = clamp(indice_cd, 0, 2)
	countdown_sprite.texture = countdown_sprite_array[indice_cd]
	
	if countdown <= 0:
		countdown_sprite.visible = false
		jogar = true
	
	if indice_cd != ultimo_indice:
		ultimo_indice = indice_cd
		pulsar_countdown()
		countdown_player.stream = countdown_sounds[indice_cd]
		countdown_player.play()
	
	if jogar:
		if tiro_ativo:
			$Tiro.position.x -= 400 * delta * GameManager.velocidade
			if $Tiro.position.x < -100:
				tiro_ativo = false
				desvios += 1
				label_contador.text = str(desvios) + " / " + str(meta)
				if desvios >= meta:
					passou()
				else:
					gerar_instrucao()

		vel_y += gravidade * delta
		$Area2D.position.y += vel_y * delta
		if $Area2D.position.y >= pos_inicial_y:
			$Area2D.position.y = pos_inicial_y
			vel_y = 0.0
			no_chao = true

func gerar_instrucao():
	label_instrucao.text = "PULE!"
	$Tiro.position.x = 800
	tiro_ativo = true

func _input(event):
	if not jogar:
		return
	if event.is_action_pressed("ui_accept") and no_chao:
		vel_y = -300.0
		no_chao = false

func pulsar_countdown():
	var tween = create_tween()
	tween.tween_property(countdown_sprite, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(countdown_sprite, "scale", Vector2(1.0, 1.0), 0.1)

func passou():
	well_done.visible = true
	mumble_player.stop()
	set_process(false)
	set_process_input(false)
	await get_tree().create_timer(1.5).timeout
	GameManager.passou()

func falhou():
	fail.visible = true
	mumble_player.stop()
	set_process(false)
	set_process_input(false)
	await get_tree().create_timer(1.5).timeout
	GameManager.falhou()

func _on_tiro_body_entered(body: Node2D) -> void:
	if body == c:
		falhou()

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area == $Tiro:
		falhou()
