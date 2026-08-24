extends Node2D

const SAVE_COUNT := 3

@export var first_scene := "res://scenes/introscene/introscene.tscn"

@onready var slots: Array[Panel] = [
	$Slot1,
	$Slot2,
	$Slot3
]

@onready var heart: Sprite2D = $Heart
@onready var name_entry: Control = $NameEntry
@onready var line_edit: LineEdit = $NameEntry/LineEdit

var selected_slot := 0
var entering_name := false


func _ready() -> void:
	name_entry.hide()
	refresh_slots()
	update_heart()


func _unhandled_input(event: InputEvent) -> void:
	if entering_name:
		if event.is_action_pressed("confirm"):
			create_new_file()
			return

		if event.is_action_pressed("cancel"):
			entering_name = false
			name_entry.hide()
			return

		return

	if event.is_action_pressed("ui_down"):
		selected_slot = min(selected_slot + 1, SAVE_COUNT - 1)
		update_heart()
		return

	if event.is_action_pressed("ui_up"):
		selected_slot = max(selected_slot - 1, 0)
		update_heart()
		return

	if event.is_action_pressed("confirm"):
		if save_exists(selected_slot):
			load_file(selected_slot)
		else:
			start_name_entry()
		return


func update_heart() -> void:
	heart.position = slots[selected_slot].position + Vector2(24, 34)


func save_exists(slot: int) -> bool:
	return FileAccess.file_exists(Global.get_save_path(slot))


func refresh_slots() -> void:
	for i in SAVE_COUNT:
		var slot := slots[i]
		var name_label: Label = slot.get_node("NameLabel")
		var info_label: Label = slot.get_node("InfoLabel")

		if save_exists(i):
			var data := load_save_data(i)
			name_label.text = data.get("player_name", "UNKNOWN")
			info_label.text = "G$ %d" % data.get("money", 0)
		else:
			name_label.text = "[EMPTY]"
			info_label.text = "-------------"


func start_name_entry() -> void:
	entering_name = true
	name_entry.show()
	line_edit.text = ""
	line_edit.grab_focus()


func create_new_file() -> void:
	var entered_name := line_edit.text.strip_edges()

	if entered_name == "":
		entered_name = "ANDY"

	var save_data := {
		"player_name": entered_name,
		"scene": first_scene,
		"money": 0,
		"chapter": 1,
		"items": [],
		"party": ["Andy"],
		"flags": {}
	}

	var file := FileAccess.open(Global.get_save_path(selected_slot), FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))
	file.close()

	Global.current_save_slot = selected_slot
	Global.player_name = entered_name
	Global.money = 0
	Global.chapter = 1

	get_tree().change_scene_to_file(first_scene)


func load_save_data(slot: int) -> Dictionary:
	var file := FileAccess.open(Global.get_save_path(slot), FileAccess.READ)
	var text := file.get_as_text()
	file.close()

	var data = JSON.parse_string(text)

	if data is Dictionary:
		return data

	return {}


func load_file(slot: int) -> void:
	var data := load_save_data(slot)

	Global.current_save_slot = slot
	Global.player_name = data.get("player_name", "ANDY")
	Global.money = data.get("money", 0)
	Global.chapter = data.get("chapter", 1)

	get_tree().change_scene_to_file(data.get("scene", first_scene))
