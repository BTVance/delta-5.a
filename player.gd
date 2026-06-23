extends CharacterBody2D

@export var speed := 100.0

@onready var sprite := $AnimatedSprite2D

var last_direction := Vector2.DOWN

var interact_target = null

var position_history: Array[Vector2] = []


func _physics_process(_delta):
	position_history.push_front(global_position)

	if position_history.size() > 60:
		position_history.pop_back()
	
	if Global.player_locked:
		velocity = Vector2.ZERO
		play_idle()
		move_and_slide()
		return
	var direction := Vector2.ZERO

	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")

	if direction != Vector2.ZERO:
		last_direction = direction
		direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()

	update_animation(direction)


func update_animation(direction: Vector2):
	if direction == Vector2.ZERO:
		play_idle()
		return

	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			sprite.play("walk_right")
		else:
			sprite.play("walk_left")
	else:
		if direction.y > 0:
			sprite.play("walk_down")
		else:
			sprite.play("walk_up")


func play_idle():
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
			
		
func _unhandled_input(event):
	if event.is_action_pressed("confirm"):
		if Global.displaying_text:
			Global.show_next_line()
			return

		if interact_target:
			interact_target.talk()
