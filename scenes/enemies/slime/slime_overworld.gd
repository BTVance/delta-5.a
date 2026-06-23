extends Area2D

const SLIME_BATTLE := preload("res://fighters/monsters/slime/slime.tscn")
const BATTLE_SCENE := "res://scenes/battle/battle.tscn"

@export var speed := 45.0
@export var aggro_range := 96.0

var player: Node2D
var battle_started := false

func _ready():
	body_entered.connect(_on_body_entered)
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if battle_started:
		return

	if player == null:
		return

	var distance := global_position.distance_to(player.global_position)

	if distance <= aggro_range:
		var direction := global_position.direction_to(player.global_position)
		global_position += direction * speed * delta


func _on_body_entered(body):
	print("ENTERED:", body.name)

	if not body.is_in_group("player"):
		print("NOT PLAYER")
		return

	start_battle()

func start_battle():
	if battle_started:
		return

	battle_started = true

	Global.chosen_monsters.clear()
	Global.chosen_monsters.append(SLIME_BATTLE.instantiate())

	Global.return_scene = get_tree().current_scene.scene_file_path
	

	Global.change_to_scene(BATTLE_SCENE)

	Global.chosen_monsters = [
		SLIME_BATTLE.instantiate()
	]

	Global.change_to_scene("res://scenes/battle/battle.tscn")
#Global.change_to_scene("res://scenes/battle/battle.tscn")
