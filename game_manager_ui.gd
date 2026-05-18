extends Node2D

@onready var vida_1 = $game_manager/Vida_1
@onready var vida_2 = $game_manager/Vida_2
@onready var vida_3 = $game_manager/Vida_3


func atualizar_vidas():
	vida_1.visible = GameManager.vidas >= 1
	vida_2.visible = GameManager.vidas >= 2
	vida_3.visible = GameManager.vidas >= 3

func _ready():
	vida_1.play("default")
	vida_2.play("default")
	vida_3.play("default")
	if GameManager.proximo != "":
		$game_manager/LabelProximo.text = GameManager.proximo
	$game_manager/LabelPontos.text = "PONTOS: " + str(GameManager.pontos)
	atualizar_vidas()
	await get_tree().create_timer(2.0).timeout
	GameManager.proximo_microgame()
	
	
