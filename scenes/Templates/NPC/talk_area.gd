extends Area2D

@export var npc_owner: Node

func _on_body_entered(body):
	if body.name == "Player":
		body.interact_target = get_parent()
func _on_body_exited(body):
	if body.name == "Player" and body.interact_target == get_parent():
		body.interact_target = null
