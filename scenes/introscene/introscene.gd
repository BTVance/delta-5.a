extends Node2D

@onready var animation_player = $AnimationPlayer

func _ready():
	await run_intro()
	
	await SceneFader.fade_to_black()
	get_tree().change_scene_to_file("res://scenes/overworld/overworld.tscn")


func run_intro():
	animation_player.play("fall")
	await animation_player.animation_finished
