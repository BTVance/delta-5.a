extends Control

@onready var text_box: RichTextLabel = $TextBox

var require_input := false

static func is_letter_or_number(p_char: int) -> bool:
	var is_letter := (p_char >= 65 and p_char <= 90) or (p_char >= 97 and p_char <= 122)
	var is_number := p_char >= 48 and p_char <= 57
	return is_letter or is_number

func hide_text() -> void:
	hide()
	text_box.visible_characters = 0
	Global.displaying_text = false

func show_text(p_text: String, p_requires_input: bool) -> void:
	show()
	print("SHOW_TEXT FIRED:", p_text)

	text_box.text = p_text
	Global.displaying_text = true
	text_box.visible_characters = 0
	require_input = p_requires_input

func _ready() -> void:
	hide()
	await get_tree().process_frame
	Global.display_text.connect(show_text)
	anchors_preset = Control.PRESET_BOTTOM_WIDE
	size = Vector2(560, 130)
	position = Vector2(40, 330)

	hide()
	Global.display_text.connect(show_text)
	print("CONNECTED TO GLOBAL")

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action("confirm") and event.is_pressed():
		if text_box.visible_ratio >= 1.0 and require_input and Global.displaying_text:
			Global.text_finished.emit()
			hide_text()

func _physics_process(_delta: float) -> void:
	if Global.displaying_text and text_box.visible_ratio < 1.0:
		text_box.visible_characters += 1
		var c := text_box.text[text_box.visible_characters - 1].to_ascii_buffer()[0]
		if is_letter_or_number(c):
			Sounds.play("snd_text")
		if text_box.visible_ratio >= 1.0 and !require_input:
			Global.displaying_text = false
			Global.text_finished.emit()
