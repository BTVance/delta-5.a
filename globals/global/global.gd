extends Node

# Stores scene and current position 

var return_scene := ""
var return_position := Vector2.ZERO
var andy_scene := preload("res://fighters/characters/andy/andy.tscn")
#Save stuff
var current_save_slot := -1
var player_name := "ANDY"
enum {
	FIGHT, ACT, ITEM, SPARE, DEFEND
}



const YELLOW := Color("#ffff00")
const GREEN := Color("#00ff00")
const CENTER := Vector2(308.0, 171.0)

signal display_text(p_text: String, p_requires_input: bool)
signal text_finished

var displaying_text := false
var player_locked := false
var characters: Array[Character] = []
var chosen_monsters : Array[Monster] = []
var items: Array[Item] = []
var soulState : SoulState = SoulState.new()

var current_battle : Battle

# The current chapter number affects how much money is earned from a battle.
var chapter := 2
var money := 0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	process_mode = Node.PROCESS_MODE_ALWAYS
	setup_default_party()
func _unhandled_input(p_event: InputEvent) -> void:
	if p_event is InputEventKey and p_event.is_pressed():
		if p_event.is_action("toggle_fullscreen"):
			if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func get_opening_line() -> String:
	var lines := PackedStringArray()
	
	for monster: Monster in current_battle.monsters:
		var line := monster.get_opening_line()
		if line != "":
			lines.append(monster.get_opening_line())
	
	if lines.is_empty():
		if Global.monsters.size() == 1:
			return "  * You encountered a monster!"
		return "  * You encountered some monsters!"
	return lines[randi_range(0, lines.size() - 1)]

func get_idle_line() -> String:
	var lines := PackedStringArray()
	
	for monster: Monster in current_battle.monsters:
		if monster == null:
			continue
		var line := monster.get_idle_line()
		if line != "":
			lines.append(monster.get_idle_line())
	
	if lines.is_empty():
		if current_battle.monsters.size() == 1:
			return "  * The battle goes on..."
	return lines[randi_range(0, lines.size() - 1)]

func delete_item(p_item: int) -> void:
	items.pop_at(p_item)

func add_item(item: Item) -> void:
	if item == null:
		print("Tried to add null item")
		return

	items.append(item)
	print("Added item:", item)
	print("Inventory size:", items.size())

func change_to_scene(p_scene_path: String, p_fade := true) -> void:
	if p_fade:
		PostProcessing.fade_out()
		get_tree().paused = true
		await PostProcessing.fade_finished
		get_tree().change_scene_to_file(p_scene_path)
		PostProcessing.fade_in()
		await PostProcessing.fade_finished
		get_tree().paused = false
	else:
		get_tree().change_scene_to_file(p_scene_path)

func wait_time(p_time: float) -> Signal:
	return get_tree().create_timer(p_time).timeout

func set_heart_state(type : SoulType, dir : Direction = null) -> void:
	if (type == soulState.type && dir == soulState.direction):
		return
	soulState.set_type(type, false)
	if dir != null:
		soulState.set_rotation(dir, false)
	else:
		soulState.set_rotation(type.get_default_direction(), false)
	soulState.emit_changed()


# Handles how the heart looks in menus.
class SoulState extends Resource:
	@export var type : SoulType = SoulType.RED
	@export var direction : Direction = Direction.SOUTH
	
	func set_type(new_type : SoulType, should_emit_signal : bool = true) -> SoulState:
		if type == new_type:
			return
		type = new_type
		if should_emit_signal:
			emit_changed()
		return self
	
	func set_rotation(dir : Direction, should_emit_signal : bool = true) -> SoulState:
		if dir == direction:
			return
		direction = dir
		if should_emit_signal:
			emit_changed()
		return self
	
	func reset_type() -> SoulState:
		set_type(SoulType.RED)
		return self
	
	func reset_rotation() -> SoulState:
		if type.is_monster_soul:
			set_rotation(Direction.NORTH)
		else:
			set_rotation(Direction.SOUTH)
		return self
	
	func reset_properties() -> SoulState:
		reset_type()
		reset_rotation()
		return self
# Overworld dialogue controller
var dialogue_lines: Array[String] = []
var dialogue_index := 0

var current_dialogue_sound := "snd_text"
func start_dialogue(lines: Array[String], sound_name := "snd_text") -> void:
	player_locked = true
	current_dialogue_sound = sound_name

	dialogue_lines = lines
	dialogue_index = 0
	show_next_line()

func show_next_line() -> void:
	if dialogue_index >= dialogue_lines.size():
		player_locked = false
		displaying_text = false
		text_finished.emit()
		return

	display_text.emit(dialogue_lines[dialogue_index], true)
	dialogue_index += 1
#party setup
func setup_default_party():
	if characters.is_empty():
		var andy := andy_scene.instantiate()
		characters.append(andy)

#money storage
func add_money(amount: int):
	money += amount

func spend_money(amount: int):
	money = max(0, money - amount)
	
#add party member
func add_party_member(character: Character) -> void:
	if character == null:
		return

	for existing in characters:
		if existing.title == character.title:
			return

	characters.append(character)
#save
const SAVE_PATH := "user://save.json"

func save_game() -> void:
	var player := get_tree().get_first_node_in_group("player")

	var save_data := {
		"scene": get_tree().current_scene.scene_file_path,
		"player_position": {
			"x": player.global_position.x,
			"y": player.global_position.y
		},
		"money": money,
		"chapter": chapter
	}


	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(save_data))
	file.close()

	print("GAME SAVED:", save_data)
func get_save_path(slot: int) -> String:
	return "user://save_%d.json" % slot
