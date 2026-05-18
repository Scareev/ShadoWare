extends Node

var microgames = [
	"res://microgames/voyage.tscn",
	"res://microgames/dodge.tscn",
]
var vidas = 3
var pontos = 0
var velocidade = 1.0

var proximo = ""

func atualizar_velocidade_musica():
	var nivel = int(pontos / 3)
	var pitch = 1.0 + (nivel**2 * 0.02) + (nivel * 0.05)
	velocidade = pitch
	MusicPlayer.get_node("AudioStreamPlayer2D").pitch_scale = pitch

func proximo_microgame():
	if microgames.is_empty():
		return
	proximo = microgames.pick_random()
	get_tree().change_scene_to_file(proximo)
	print("O CLAUDE É HORRIVEL")

func passou():
	pontos += 1
	atualizar_velocidade_musica()
	get_tree().change_scene_to_file("res://game_manager.tscn")

func falhou():
	vidas -= 1
	if vidas <= 0:
		game_over()
	else:
		get_tree().change_scene_to_file("res://game_manager.tscn")

func game_over():
	print("game over! pontos: ", pontos)
