extends CharacterBody2D

@export var dialogue_lines: Array[String] = [
	"Hello!"
]

@export var dialogue_sound := "snd_text"

func _on_talkarea_body_entered(body):
	if body.name == "Player":
		body.interact_target = self

func _on_talkarea_body_exited(body):
	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null

func talk():
	Global.start_dialogue(dialogue_lines, dialogue_sound)
