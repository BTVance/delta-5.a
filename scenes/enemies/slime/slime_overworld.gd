extends Area2D

@export var enemy_scene := "res://fighters/monsters/slime/slime.tscn"

func _on_body_entered(body):
	if body.name != "Player":
		return

	GameManager.return_scene_path = get_tree().current_scene.scene_file_path
	GameManager.player_position = body.global_position
	GameManager.enemy_scene = enemy_scene

	await SceneFader.fade_to_black()

	get_tree().change_scene_to_file(
		"res://scenes/battle/battle_scene.tscn"
	)
