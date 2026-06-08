extends Area2D

const SLIME_BATTLE := preload("res://fighters/monsters/slime/slime.tscn")

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("ENTERED:", body.name)

	if not body.is_in_group("player"):
		print("NOT PLAYER")
		return

	print("START BATTLE")

	Global.chosen_monsters = [
		SLIME_BATTLE.instantiate()
	]

	Global.change_to_scene("res://scenes/battle/battle.tscn")
#Global.change_to_scene("res://scenes/battle/battle.tscn")
