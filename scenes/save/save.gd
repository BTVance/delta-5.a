extends Area2D

@export var save_id := "save_point_01"
var player_nearby := false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_nearby = true
		body.interact_target = self

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_nearby = false
		if body.interact_target == self:
			body.interact_target = null

func talk():
	Global.save_game()
	Global.start_dialogue(["Game saved."], "snd_text")
