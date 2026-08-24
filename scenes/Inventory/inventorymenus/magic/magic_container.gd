extends MenuPage

@onready var spells_grid: GridContainer = $SpellsGrid
@onready var description_label: Label = $DescriptionLabel
@onready var heart: TextureRect = $Heart

var selected_character := 0
var selected_spell := 0
var spell_labels: Array[Label] = []
var visible_spells: Array[Spell] = []

func refresh() -> void:
	clear_spells()

	if Global.characters.is_empty():
		description_label.text = "No party."
		heart.hide()
		return

	selected_character = clampi(selected_character, 0, Global.characters.size() - 1)

	var character: Character = Global.characters[selected_character]
	visible_spells = character.get_spells()

	for spell in visible_spells:
		if spell == null:
			continue

		var label := Label.new()
		label.text = spell.title if "title" in spell else "Spell"
		spells_grid.add_child(label)
		spell_labels.append(label)

	selected_spell = 0
	update_selection()

func clear_spells() -> void:
	for child in spells_grid.get_children():
		child.queue_free()

	spell_labels.clear()
	visible_spells.clear()

func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		selected_character = max(selected_character - 1, 0)
		refresh()
		return

	if event.is_action_pressed("ui_right"):
		selected_character = min(selected_character + 1, Global.characters.size() - 1)
		refresh()
		return

	if event.is_action_pressed("ui_down"):
		move_selection(1)
		return

	if event.is_action_pressed("ui_up"):
		move_selection(-1)
		return

func wants_return_to_tabs(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_up") and selected_spell == 0

func focus_page() -> void:
	update_selection()

func unfocus_page() -> void:
	heart.hide()

func move_selection(direction: int) -> void:
	if spell_labels.is_empty():
		return

	selected_spell = clampi(selected_spell + direction, 0, spell_labels.size() - 1)
	update_selection()

func update_selection() -> void:
	if spell_labels.is_empty():
		description_label.text = "No magic."
		heart.hide()
		return

	for i in spell_labels.size():
		spell_labels[i].modulate = Color.WHITE

	spell_labels[selected_spell].modulate = Color.YELLOW

	heart.show()
	heart.global_position = spell_labels[selected_spell].global_position + Vector2(-22, 2)

	var spell = visible_spells[selected_spell]
	description_label.text = spell.description if "description" in spell else ""
