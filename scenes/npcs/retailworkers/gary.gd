extends CharacterBody2D

@export var dialogue_lines: Array[String] = [
	"Hey Andy!",
	"How's your shift going?",
	"Not very talkative today huh?",
	"Just let me know if you need anything."
]

@export var dialogue_sound := "snd_moss"

func _on_area_2d_body_entered(body):
	print("ENTER:", body.name)
	if body.name == "Player":
		body.interact_target = self

func _on_area_2d_body_exited(body):
	print("EXIT:", body.name)

	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null
		print("TARGET CLEARED")

func talk():
	Global.start_dialogue(dialogue_lines, dialogue_sound)
