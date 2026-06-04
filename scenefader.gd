extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect

var tween: Tween

func _ready():
	fade_rect.modulate.a = 0.0


func fade_to_black(duration := 1.0) -> void:
	_kill_tween()

	fade_rect.visible = true
	fade_rect.modulate.a = 0.0

	tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished


func fade_from_black(duration := 1.0) -> void:
	_kill_tween()

	fade_rect.modulate.a = 1.0

	tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween.finished


func fade_and_change_scene(path: String, duration := 1.0) -> void:
	await fade_to_black(duration)
	get_tree().change_scene_to_file(path)
	await fade_from_black(duration)


func _kill_tween():
	if tween and tween.is_running():
		tween.kill()
