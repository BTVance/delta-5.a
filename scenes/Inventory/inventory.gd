extends Control

enum MenuFocus {
	TABS,
	PAGE
}

@onready var title_label: Label = $TitleLabel
@onready var money_label: Label = $MoneyLabel

@onready var item_menu: MenuPage = $MainPanel/ItemMenu
@onready var equip_menu: MenuPage = $MainPanel/EquipMenu
@onready var magic_menu: MenuPage = $MainPanel/MagicMenu
@onready var config_menu: MenuPage = $MainPanel/ConfigMenu

@onready var item_icon: TextureRect = $TopTabs/ItemDark
@onready var equip_icon: TextureRect = $TopTabs/EquipDark
@onready var magic_icon: TextureRect = $TopTabs/MagicDark
@onready var config_icon: TextureRect = $TopTabs/ConfigDark

@export var item_selected: Texture2D
@export var item_dark: Texture2D
@export var equip_selected: Texture2D
@export var equip_dark: Texture2D
@export var magic_selected: Texture2D
@export var magic_dark: Texture2D
@export var config_selected: Texture2D
@export var config_dark: Texture2D

@onready var menus: Array[MenuPage] = [
	item_menu,
	equip_menu,
	magic_menu,
	config_menu
]

@onready var shell_heart: TextureRect = $Heart

func get_selected_tab_node() -> TextureRect:
	match selected_tab:
		0: return item_icon
		1: return equip_icon
		2: return magic_icon
		3: return config_icon
	return item_icon

func move_shell_heart_to_tab() -> void:
	var tab := get_selected_tab_node()
	shell_heart.show()
	shell_heart.global_position = tab.global_position + Vector2(6, 22)

var selected_tab := 0
var menu_focus := MenuFocus.TABS

func _ready() -> void:
	hide()
	update_tab()

func open_menu() -> void:
	show()
	Global.player_locked = true
	money_label.text = "G$ %d" % Global.money
	menu_focus = MenuFocus.TABS
	update_tab()

func close_menu() -> void:
	hide()
	Global.player_locked = false
	menus[selected_tab].unfocus_page()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		if visible:
			close_menu()
		else:
			open_menu()
		return

	if !visible:
		return

	if event.is_action_pressed("cancel"):
		close_menu()
		return

	if menu_focus == MenuFocus.TABS:
		if event.is_action_pressed("ui_right"):
			selected_tab = min(selected_tab + 1, 3)
			update_tab()
			return

		if event.is_action_pressed("ui_left"):
			selected_tab = max(selected_tab - 1, 0)
			update_tab()
			return

		if event.is_action_pressed("ui_down") or event.is_action_pressed("confirm"):
			menu_focus = MenuFocus.PAGE
			menus[selected_tab].focus_page()
			return

	else:
		if menus[selected_tab].wants_return_to_tabs(event):
			menu_focus = MenuFocus.TABS
			menus[selected_tab].unfocus_page()
			update_tab_icons()
			return

		menus[selected_tab].handle_input(event)

func update_tab() -> void:
	update_tab_icons()

	for menu in menus:
		menu.hide()
		menu.unfocus_page()

	menus[selected_tab].show()
	menus[selected_tab].refresh()

	match selected_tab:
		0:
			title_label.text = "ITEM"
		1:
			title_label.text = "EQUIP"
		2:
			title_label.text = "MAGIC"
		3:
			title_label.text = "CONFIG"

func update_tab_icons() -> void:
	item_icon.texture = item_selected if selected_tab == 0 else item_dark
	equip_icon.texture = equip_selected if selected_tab == 1 else equip_dark
	magic_icon.texture = magic_selected if selected_tab == 2 else magic_dark
	config_icon.texture = config_selected if selected_tab == 3 else config_dark

	if menu_focus == MenuFocus.TABS:
		move_shell_heart_to_tab()
	else:
		shell_heart.hide()
