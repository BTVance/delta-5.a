extends Node2D

@export var speed := 95.0
@export var turn_speed := 6.0

var velocity := Vector2.ZERO
var soul: Node2D

func _ready() -> void:
	soul = Global.current_battle.get_node("Soul")

	$Pellet.position = Vector2(
		randf_range(-50.0, 50.0),
		randf_range(-50.0, 50.0)
	)

func _physics_process(delta: float) -> void:
	if soul == null:
		return

	var target_direction: Vector2 = $Pellet.global_position.direction_to(soul.global_position)

	velocity = velocity.lerp(target_direction * speed, turn_speed * delta)
	$Pellet.global_position += velocity * delta
