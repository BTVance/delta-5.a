extends Node2D
@export var dialogue_sound := "snd_frog"

@export var dialogue_lines: Array[String] = [
	"Hello, traveler.",
	"The weather is nice today.",
	"Good luck on your journey."
]

func _on_area_2d_body_entered(body):
	print("ENTER:", body.name)
	if body.name == "Player":
		body.interact_target = self

func _on_area_2d_body_exited(body):
	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null
	print("EXIT:", body.name)

	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null
		print("TARGET CLEARED")

func talk():
	Global.start_dialogue(dialogue_lines, dialogue_sound)

func _ready():
	print("NPC READY")
