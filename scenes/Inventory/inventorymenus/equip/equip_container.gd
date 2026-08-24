extends MenuPage

@onready var character_label: Label = $GridContainer/CharacterPanel/CharacterLabel
@onready var portrait: TextureRect = $GridContainer/CharacterPanel/VBoxContainer/CharacterPortrait
@onready var character_info_label: Label = $GridContainer/CharacterPanel/VBoxContainer/CharacterInfoLabel

@onready var equipment_label: Label = $GridContainer/EquipmentPanel/EquipmentLabel
@onready var stats_label: Label = $GridContainer/StatsPanel/StatsLabel
@onready var weapons_label: Label = $GridContainer/WeaponsPanel/WeaponsLabel

var selected_character := 0

func refresh() -> void:
	if Global.characters.is_empty():
		character_label.text = "No party"
		equipment_label.text = ""
		stats_label.text = ""
		weapons_label.text = ""
		return

	selected_character = clampi(selected_character, 0, Global.characters.size() - 1)
	update_character_display()

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		selected_character = max(selected_character - 1, 0)
		update_character_display()
		return

	if event.is_action_pressed("ui_right"):
		selected_character = min(selected_character + 1, Global.characters.size() - 1)
		update_character_display()
		return

func wants_return_to_tabs(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_up")

func update_character_display() -> void:
	var character: Character = Global.characters[selected_character]

	character_label.text = character.title
	portrait.texture = character.icon

	character_info_label.text = "HP %d/%d" % [
		character.current_hp,
		character.get_max_hp()
	]

	equipment_label.text = "Weapon: %s\nArmor 1: %s\nArmor 2: %s" % [
		character.weapon.title if character.weapon else "None",
		character.armors[0].title if character.armors.size() > 0 and character.armors[0] else "None",
		character.armors[1].title if character.armors.size() > 1 and character.armors[1] else "None"
	]

	stats_label.text = "Attack: %d\nDefense: %d\nMagic: %d" % [
		character.get_strength(),
		character.get_defense(),
		character.get_magic()
	]

	weapons_label.text = "Weapons\nStick\nRock Sword\n???"
