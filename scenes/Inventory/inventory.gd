extends Control
#Item tab
@onready var cursor: TextureRect = $Heart
@onready var item_container: Control = $MainPanel/ItemContainer
@onready var item_list: ItemList = $MainPanel/ItemContainer/ItemList
@onready var description_label: Label = $MainPanel/ItemContainer/DescriptionLabel

@onready var title_label: Label = $TitleLabel
@onready var equip_container: Control = $MainPanel/EquipContainer
@onready var magic_container: Control = $MainPanel/MagicContainer
@onready var config_container: Control = $MainPanel/ConfigContainer
#TopTabs
@onready var item_icon: TextureRect = $TopTabs/ItemDark
@onready var equip_icon: TextureRect = $TopTabs/EquipDark
@onready var magic_icon: TextureRect = $TopTabs/MagicDark
@onready var config_icon: TextureRect = $TopTabs/ConfigDark

@onready var use_label: Label = $MainPanel/ItemContainer/ActionTabs/UseLabel
@onready var toss_label: Label = $MainPanel/ItemContainer/ActionTabs/TossLabel
@onready var key_label: Label = $MainPanel/ItemContainer/ActionTabs/KeyLabel

#Money
@onready var money_label: Label = $MoneyLabel
#TopTabs
@export var item_selected: Texture2D
@export var item_dark: Texture2D

@export var equip_selected: Texture2D
@export var equip_dark: Texture2D

@export var magic_selected: Texture2D
@export var magic_dark: Texture2D

@export var config_selected: Texture2D
@export var config_dark: Texture2D

@onready var portrait: TextureRect = $MainPanel/EquipContainer/GridContainer/CharacterPanel/VBoxContainer/CharacterPortrait

var item_mode := 0

enum ItemMode {
	USE,
	TOSS,
	KEY
}

enum MenuFocus {
	TOP_TABS,
	ITEM_ACTIONS,
	ITEM_LIST
}

var menu_focus := MenuFocus.ITEM_ACTIONS

var selected_item := 0

var selected_tab := 0
func _ready():
	hide()
	update_tabs()

func open_menu():
	show()
	Global.player_locked = true

	money_label.text = "G$ %d" % Global.money

	refresh_items()

func close_menu():
	hide()
	Global.player_locked = false


func refresh_items():
	item_list.clear()

	for item in Global.items:

		if item == null:
			continue

		item_list.add_item(item.name)
func move_cursor_to(node: Control) -> void:
	cursor.global_position = node.global_position + Vector2(-22, 4)
	cursor.show()

func _unhandled_input(event):
	if event.is_action_pressed("menu"):
		if visible:
			close_menu()
		else:
			open_menu()
		return

	if not visible:
		return

	if event.is_action_pressed("cancel"):
		close_menu()
		return

	if menu_focus == MenuFocus.TOP_TABS:
		if event.is_action_pressed("ui_right"):
			selected_tab = min(selected_tab + 1, 3)
			update_tabs()
			return

		if event.is_action_pressed("ui_left"):
			selected_tab = max(selected_tab - 1, 0)
			update_tabs()
			return

		if event.is_action_pressed("ui_down"):
			menu_focus = MenuFocus.ITEM_ACTIONS if selected_tab == 0 else MenuFocus.TOP_TABS
			update_focus_visuals()
			return

	elif menu_focus == MenuFocus.ITEM_ACTIONS:
		if event.is_action_pressed("ui_right"):
			item_mode = wrapi(item_mode + 1, 0, 3)
			update_item_mode()
			return

		if event.is_action_pressed("ui_left"):
			item_mode = wrapi(item_mode - 1, 0, 3)
			update_item_mode()
			return

		if event.is_action_pressed("ui_up"):
			menu_focus = MenuFocus.TOP_TABS
			update_focus_visuals()
			return

		if event.is_action_pressed("ui_down"):
			menu_focus = MenuFocus.ITEM_LIST
			update_focus_visuals()
			return

	elif menu_focus == MenuFocus.ITEM_LIST:
		if event.is_action_pressed("ui_up"):
			selected_item = max(selected_item - 1, 0)
			item_list.select(selected_item)
			update_item_description(selected_item)
			return

		if event.is_action_pressed("ui_down"):
			selected_item = min(selected_item + 1, item_list.item_count - 1)
			item_list.select(selected_item)
			update_item_description(selected_item)
			return

func update_focus_visuals() -> void:
	update_item_mode()

	match menu_focus:
		MenuFocus.TOP_TABS:
			match selected_tab:
				0: move_cursor_to(item_icon)
				1: move_cursor_to(equip_icon)
				2: move_cursor_to(magic_icon)
				3: move_cursor_to(config_icon)

		MenuFocus.ITEM_ACTIONS:
			match item_mode:
				ItemMode.USE: move_cursor_to(use_label)
				ItemMode.TOSS: move_cursor_to(toss_label)
				ItemMode.KEY: move_cursor_to(key_label)

		MenuFocus.ITEM_LIST:
			var selected_rect := item_list.get_item_rect(selected_item)
			cursor.global_position = item_list.global_position + selected_rect.position + Vector2(-22, 2)
	
func update_item_mode() -> void:
	use_label.modulate = Color.YELLOW if item_mode == ItemMode.USE else Color.WHITE
	toss_label.modulate = Color.YELLOW if item_mode == ItemMode.TOSS else Color.WHITE
	key_label.modulate = Color.YELLOW if item_mode == ItemMode.KEY else Color.WHITE

func update_menu_content():
	item_container.hide()
	equip_container.hide()
	magic_container.hide()
	config_container.hide()

	match selected_tab:
		0:
			title_label.text = "ITEMS"
			show_items()

		1:
			title_label.text = "EQUIP"
			show_equipment()

		2:
			title_label.text = "MAGIC"
			magic_container.show()

		3:
			title_label.text = "CONFIG"
			config_container.show()
			
func update_tabs():
	item_icon.texture = item_selected if selected_tab == 0 else item_dark
	equip_icon.texture = equip_selected if selected_tab == 1 else equip_dark
	magic_icon.texture = magic_selected if selected_tab == 2 else magic_dark
	config_icon.texture = config_selected if selected_tab == 3 else config_dark
	update_menu_content()
	
#Inventory Item Logic 
func show_items():
	item_container.show()
	refresh_items()

	selected_item = 0
	menu_focus = MenuFocus.ITEM_ACTIONS

	update_item_mode()
	update_focus_visuals()

	if item_list.item_count > 0:
		item_list.select(selected_item)
		update_item_description(selected_item)
	else:
		description_label.text = "No items."


func _on_item_list_item_selected(index: int) -> void:
	update_item_description(index)
	
func update_item_description(index: int) -> void:
	if index < 0 or index >= Global.items.size():
		description_label.text = ""
		return

	var item = Global.items[index]

	if item == null:
		description_label.text = ""
		return

	description_label.text = item.short_description

func show_equipment():
	equip_container.show()

	var character := Global.characters[0]

	$MainPanel/EquipContainer/GridContainer/CharacterPanel/CharacterLabel.text = character.title

	$MainPanel/EquipContainer/GridContainer/EquipmentPanel/EquipmentLabel.text = \
		"Weapon: %s\nArmor 1: %s\nArmor 2: %s" % [
			character.weapon.title if character.weapon else "None",
			character.armors[0].title if character.armors.size() > 0 and character.armors[0] else "None",
			character.armors[1].title if character.armors.size() > 1 and character.armors[1] else "None"
		]

	$MainPanel/EquipContainer/GridContainer/StatsPanel/StatsLabel.text = \
		"Attack: %d\nDefense: %d\nMagic: %d" % [
			character.get_strength(),
			character.get_defense(),
			character.get_magic()
		]

	$MainPanel/EquipContainer/GridContainer/WeaponsPanel/WeaponsLabel.text = "Weapons\nStick\nRock Sword\n???"
	
	portrait.texture = character.icon
