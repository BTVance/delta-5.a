extends Control

@onready var items_vbox: VBoxContainer = $ItemsVBox
@onready var description_label: Label = $DescriptionLabel

var selected_index := 0

func refresh_items() -> void:
	for child in items_vbox.get_children():
		child.queue_free()

	for item in Global.items:
		if item == null:
			continue

		var label := Label.new()
		label.text = item.name
		items_vbox.add_child(label)

	selected_index = 0
	update_selection()

func move_selection(direction: int) -> void:
	if items_vbox.get_child_count() == 0:
		description_label.text = "No items."
		return

	selected_index = clampi(selected_index + direction, 0, items_vbox.get_child_count() - 1)
	update_selection()

func update_selection() -> void:
	for i in items_vbox.get_child_count():
		var label := items_vbox.get_child(i) as Label
		label.modulate = Color.YELLOW if i == selected_index else Color.WHITE

	if Global.items.is_empty():
		description_label.text = "No items."
	else:
		description_label.text = Global.items[selected_index].short_description
