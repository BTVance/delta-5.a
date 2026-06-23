extends CharacterBody2D

@export var dialogue_lines: Array[String] = [
	"Hey Andy!",
	"Going on another adventure?",
	"Just make sure to pack enough rocks <3"
]

@export var dialogue_sound := "snd_moss"

@export var rock_candy: Item
var gave_item := false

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

	if !gave_item:
		Global.add_item(rock_candy)

		var lines := dialogue_lines.duplicate()
		lines.append("You received a Rock Candy!")

		Global.start_dialogue(lines, dialogue_sound)
		gave_item = true
	else:
		Global.start_dialogue([
			"I already gave you my Rock Candy."
		], dialogue_sound)
