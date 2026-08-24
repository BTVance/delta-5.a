extends Pellet

@export var fall_speed := 95.0
@export var acceleration := 80.0
@export var despawn_y := 80.0

func _ready() -> void:
	if !visible:
		return

func _physics_process(delta: float) -> void:
	if !visible:
		return

	fall_speed += acceleration * delta
	position.y += fall_speed * delta

	if position.y >= despawn_y:
		queue_free()
