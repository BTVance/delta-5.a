extends MenuPage

enum ItemMode {
	USE,
	TOSS,
	KEY
}

@onready var use_label: Label = $ActionTabs/UseLabel
@onready var toss_label: Label = $ActionTabs/TossLabel
@onready var key_label: Label = $ActionTabs/KeyLabel
@onready var items_grid: GridContainer = $ItemsGrid
@onready var description_label: Label = $DescriptionLabel
@onready var heart: TextureRect = $Heart

var mode := ItemMode.USE
var selected_item := 0
var item_labels: Array[Label] = []

func refresh() -> void:
	clear_items()

	for item in Global.items:
		if item == null:
			continue

		var label := Label.new()
		label.text = item.name
		items_grid.add_child(label)
		item_labels.append(label)

	selected_item = 0
	update_mode()
	update_selection()

func focus_page() -> void:
	heart.show()
	update_selection()

func unfocus_page() -> void:
	heart.hide()

func wants_return_to_tabs(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_up") and selected_item == 0

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		mode = wrapi(mode - 1, 0, 3)
		update_mode()
		return

	if event.is_action_pressed("ui_right"):
		mode = wrapi(mode + 1, 0, 3)
		update_mode()
		return

	if event.is_action_pressed("ui_down"):
		move_selection(1)
		return

	if event.is_action_pressed("ui_up"):
		move_selection(-1)
		return

func move_selection(direction: int) -> void:
	if item_labels.is_empty():
		return

	selected_item = clampi(selected_item + direction, 0, item_labels.size() - 1)
	update_selection()

func clear_items() -> void:
	for child in items_grid.get_children():
		child.queue_free()

	item_labels.clear()

func update_mode() -> void:
	use_label.modulate = Color.YELLOW if mode == ItemMode.USE else Color.WHITE
	toss_label.modulate = Color.YELLOW if mode == ItemMode.TOSS else Color.WHITE
	key_label.modulate = Color.YELLOW if mode == ItemMode.KEY else Color.WHITE

func update_selection() -> void:
	if item_labels.is_empty():
		description_label.text = "No items."
		heart.hide()
		return

	for i in item_labels.size():
		item_labels[i].modulate = Color.WHITE

	item_labels[selected_item].modulate = Color.YELLOW

	heart.show()
	heart.global_position = item_labels[selected_item].global_position + Vector2(-22, 2)

	var item = Global.items[selected_item]
	description_label.text = item.short_description if item != null else ""
