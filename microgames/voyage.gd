extends Node2D

@onready var well_done = $Well_Done
@onready var fail = $Fail
@onready var timer_sprite = $Control/Timer_Sprite
@onready var label_instrucao = $Control/LabelInstrucao
@onready var label_contador = $Control/LabelContador
@onready var countdown_sprite = $Countdown
@onready var estrelas = $Estrelas
@onready var espaco = $"Espaço"
@onready var c = $Character
@onready var clock_player = $Clock
@onready var mumble_player = $Mumble
@onready var jump_player = $Jump_Sound
@onready var countdown_player = $Countdown_Sound

var timer_sprites = [
	preload("res://microgames/timer/6-6.png"),
	preload("res://microgames/timer/5-6.png"),
	preload("res://microgames/timer/4-6.png"),
	preload("res://microgames/timer/3-6.png"),
	preload("res://microgames/timer/2-6.png"),
	preload("res://microgames/timer/1-6.png"),
	preload("res://microgames/timer/0-6.png"),
]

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

var meta = 30     
var contador = 0
var tempo = 5.0  

# -- VARIAVEIS DO PULO -- #
var vel_y = 0.0
const gravidade = 500.0
var forca_pulo = -150.0  
var pos_inicial_y = 0.0

var ultimo_indice = -1 # <-- esqueci :P
var timer_pos_original = Vector2.ZERO # <-- POSIÇAO DO TIMER
var ultimo_indice_timer = -1 # <-- SFX

var jump_pitch = 1.0

func _ready():
	jump_player.stream = preload("res://microgames/tracks/jump.ogg")
	clock_player.stream = preload("res://microgames/tracks/clock.mp3")
	mumble_player.stream = preload("res://microgames/tracks/mumble.mp3")
	mumble_player.volume_db = -80.0
	mumble_player.play()
	timer_pos_original = timer_sprite.position
	timer_sprite.texture = timer_sprites[0]
	label_instrucao.text = "APERTE ESPAÇO!"
	label_contador.text = "0 / " + str(meta)
	pos_inicial_y = c.position.y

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
		tremer_timer()
		tempo -= delta * GameManager.velocidade
		var indice = int((1.0 - (tempo / 5.0)) * 6)
		indice = clamp(indice, 0, 6)
		timer_sprite.texture = timer_sprites[indice]
	
		estrelas.position.y += 150 * delta * GameManager.velocidade
		espaco.position.y += 50 * delta * GameManager.velocidade
		
		vel_y += gravidade * delta * GameManager.velocidade
		c.position.y += vel_y * delta * GameManager.velocidade
		if c.position.y >= pos_inicial_y:
			c.position.y = pos_inicial_y
			vel_y = 0.0
			
		# clock
		if indice != ultimo_indice_timer:
			ultimo_indice_timer = indice
			clock_player.pitch_scale = 1.0 + ((1.0 - (tempo / 5.0)) * 1.0)
			clock_player.play()
		# mumble aumentando volume
		var progresso = 1.0 - (tempo / 5.0)
		mumble_player.volume_db = lerp(-20.0, 6.0, progresso)
			
	if indice_cd != ultimo_indice:
		ultimo_indice = indice_cd
		pulsar_countdown()
	if tempo <= 0:
		falhou()

func _input(event):
	if event.is_action_pressed("ui_accept") and jogar == true:
		jump_player.pitch_scale = jump_pitch
		jump_player.play()
		jump_pitch += 0.05
		var tween = create_tween()
		tween.tween_property(c, "rotation_degrees", 15.0, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(c, "rotation_degrees", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		vel_y = forca_pulo
		contador += 1
		label_contador.text = str(contador) + " / " + str(meta)
		
		if contador >= meta:
			passou()

func pulsar_countdown():
	var tween = create_tween()
	tween.tween_property(countdown_sprite, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(countdown_sprite, "scale", Vector2(1.0, 1.0), 0.1)

func tremer_timer():
	var intensidade = (1.0 - (tempo / 5.0)) * 5.0
	var tween = create_tween()
	tween.tween_property(timer_sprite, "position", timer_pos_original + Vector2(randf_range(-intensidade, intensidade), randf_range(-intensidade, intensidade)), 0.05)
	tween.tween_property(timer_sprite, "position", timer_pos_original, 0.05)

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
