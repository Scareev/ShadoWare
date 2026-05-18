extends Control

@onready var logo = $Logo

func _on_button_pressed():
	get_tree().change_scene_to_file("res://game_manager.tscn")

func _ready():
	animar_logo()

func animar_logo():
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(logo, "position", logo.position + Vector2(10, 5), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(logo, "position", logo.position - Vector2(10, 5), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
