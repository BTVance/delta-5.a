extends CharacterBody2D

enum Mode {
	NPC,
	FOLLOWER
}

var mode := Mode.NPC
var follow_target: Node2D
var position_history: Array[Vector2] = []
@export var speed := 90.0
@export var follow_distance := 24.0
@export var stop_distance := 3.0

@export var dialogue_sound := "snd_moss"
@export var before_join_lines: Array[String] = [
	"Shalom.",
	"Lovely to see you this time of night.",
	"Do you want to go on an adventure?",
]

@export var after_join_lines: Array[String] = [
	"I'm already with you!"
]

@export var party_member_scene: PackedScene
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var last_direction := Vector2.DOWN

var joined := false


func _physics_process(delta):
	if mode != Mode.FOLLOWER:
		return

	if follow_target == null:
		return

	var target_direction: Vector2 = follow_target.last_direction.normalized()
	var target_position: Vector2 = follow_target.global_position - target_direction * follow_distance

	var distance := global_position.distance_to(target_position)

	if distance > stop_distance:
		var direction := global_position.direction_to(target_position)
		velocity = direction * speed
		last_direction = direction
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	update_animation(velocity.normalized())
func update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		play_idle
		return

	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			sprite.play("move_right")
		else:
			sprite.play("move_left")
	else:
		if direction.y > 0:
			sprite.play("move_down")
		else:
			sprite.play("move_up")
func play_idle() -> void:
	if abs(last_direction.x) > abs(last_direction.y):
		if last_direction.x > 0:
			sprite.play("idle_right")
		else:
			sprite.play("idle_left")
	else:
		if last_direction.y > 0:
			sprite.play("idle_down")
		else:
			sprite.play("idle_up")

func _on_area_2d_body_entered(body):
	if body.name == "Player":
		body.interact_target = self

func _on_area_2d_body_exited(body):
	if body.name == "Player" and body.interact_target == self:
		body.interact_target = null

func become_follower():
	mode = Mode.FOLLOWER
	follow_target = get_tree().get_first_node_in_group("player")

	if follow_target != null and follow_target.interact_target == self:
		follow_target.interact_target = null

	$TalkArea.monitoring = false

	# Disable physical collision
	$CollisionShape2D.disabled = true

func talk() -> void:
	if joined:
		Global.start_dialogue(after_join_lines, dialogue_sound)
		return

	if party_member_scene == null:
		Global.start_dialogue(["I want to join, but my party scene is missing."], dialogue_sound)
		return

	var member := party_member_scene.instantiate() as Character
	Global.add_party_member(member)

	joined = true
	become_follower()
	
	var lines: Array[String] = []
	lines.append_array(before_join_lines)
	lines.append("Lam joined the party!")

	Global.start_dialogue(lines, dialogue_sound)
