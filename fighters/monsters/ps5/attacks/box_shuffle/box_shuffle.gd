extends Node2D

@export var min_spawn_time := 0.25
@export var max_spawn_time := 0.45
@export var spawn_y := -75.0
@export var min_x := -70.0
@export var max_x := 70.0

var time_til_box := 0.1

func _physics_process(delta: float) -> void:
	time_til_box -= delta

	if time_til_box <= 0.0:
		time_til_box = randf_range(min_spawn_time, max_spawn_time)

		var new_box: Pellet = $BaseBox.duplicate()
		new_box.visible = true
		new_box.position = Vector2(randf_range(min_x, max_x), spawn_y)
		add_child(new_box)
