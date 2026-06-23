extends Node2D
@export var dialogue_sound := "snd_frog"

@export var dialogue_lines: Array[String] = [
	"Hey, Andy.",
	"I heard there are some cool bugs around here.",
	"Just be careful."
]

func _on_area_2d_body_entered(body):
	if body.name == "Player":
		body.interact_target = self

func _on_area_2d_body_exited(body):
	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null

	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null

func talk():
	Global.start_dialogue(dialogue_lines, dialogue_sound)
