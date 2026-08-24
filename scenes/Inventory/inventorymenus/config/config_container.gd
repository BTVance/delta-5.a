extends MenuPage

@onready var heart: TextureRect = $Heart
@onready var options_vbox: VBoxContainer = $OptionsVBox

@onready var master_volume_label: Label = $OptionsVBox/MasterVolumeLabel
@onready var controls_label: Label = $OptionsVBox/ControlsLabel
@onready var simplify_vfx_label: Label = $OptionsVBox/SimplifyVFXLabel
@onready var fullscreen_label: Label = $OptionsVBox/FullscreenLabel
@onready var auto_run_label: Label = $OptionsVBox/AutoRunLabel
@onready var return_title_label: Label = $OptionsVBox/ReturnTitleLabel
@onready var back_label: Label = $OptionsVBox/BackLabel

var selected_option := 0

var master_volume := 60
var simplify_vfx := false
var fullscreen := false
var auto_run := false

var option_labels: Array[Label] = []

enum ConfigOption {
	MASTER_VOLUME,
	CONTROLS,
	SIMPLIFY_VFX,
	FULLSCREEN,
	AUTO_RUN,
	RETURN_TITLE,
	BACK
}

func _ready() -> void:
	option_labels = [
		master_volume_label,
		controls_label,
		simplify_vfx_label,
		fullscreen_label,
		auto_run_label,
		return_title_label,
		back_label
	]

func refresh() -> void:
	update_labels()
	update_selection()

func focus_page() -> void:
	heart.show()
	update_selection()

func unfocus_page() -> void:
	heart.hide()

func wants_return_to_tabs(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_up") and selected_option == 0

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_down"):
		selected_option = min(selected_option + 1, option_labels.size() - 1)
		update_selection()
		return

	if event.is_action_pressed("ui_up"):
		selected_option = max(selected_option - 1, 0)
		update_selection()
		return

	if event.is_action_pressed("ui_left"):
		adjust_option(-1)
		return

	if event.is_action_pressed("ui_right"):
		adjust_option(1)
		return

	if event.is_action_pressed("confirm"):
		activate_option()
		return

func update_labels() -> void:
	master_volume_label.text = "Master Volume        %d%%" % master_volume
	controls_label.text = "Controls"
	simplify_vfx_label.text = "Simplify VFX         %s" % ("ON" if simplify_vfx else "OFF")
	fullscreen_label.text = "Fullscreen           %s" % ("ON" if fullscreen else "OFF")
	auto_run_label.text = "Auto-Run             %s" % ("ON" if auto_run else "OFF")
	return_title_label.text = "Return to Title"
	back_label.text = "Back"

func update_selection() -> void:
	for i in option_labels.size():
		option_labels[i].modulate = Color.WHITE

	option_labels[selected_option].modulate = Color.YELLOW

	heart.show()
	heart.global_position = option_labels[selected_option].global_position + Vector2(-24, 4)

func adjust_option(direction: int) -> void:
	match selected_option:
		ConfigOption.MASTER_VOLUME:
			master_volume = clampi(master_volume + direction * 5, 0, 100)
			AudioServer.set_bus_volume_db(
				AudioServer.get_bus_index("Master"),
				linear_to_db(master_volume / 100.0)
			)

		ConfigOption.SIMPLIFY_VFX:
			simplify_vfx = !simplify_vfx

		ConfigOption.FULLSCREEN:
			fullscreen = !fullscreen
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
			)

		ConfigOption.AUTO_RUN:
			auto_run = !auto_run

	update_labels()
	update_selection()

func activate_option() -> void:
	match selected_option:
		ConfigOption.SIMPLIFY_VFX:
			simplify_vfx = !simplify_vfx

		ConfigOption.FULLSCREEN:
			fullscreen = !fullscreen
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
			)

		ConfigOption.AUTO_RUN:
			auto_run = !auto_run

		ConfigOption.RETURN_TITLE:
			Global.change_to_scene("res://scenes/menus/title_screen/title_screen.tscn")

		ConfigOption.BACK:
			var inventory := get_tree().get_first_node_in_group("inventory")
			if inventory:
				inventory.close_menu()

	update_labels()
	update_selection()
