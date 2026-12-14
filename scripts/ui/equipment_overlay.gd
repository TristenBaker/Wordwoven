class_name EquipmentOverlay
extends Control
signal talents_closed
## Reusable ARPG letter inventory. The overlay stays mounted in major gameplay
## scenes and only its panel is toggled, so opening it never changes scenes.

const ALPHABET := "abcdefghijklmnopqrstuvwxyz"
const TILE_THEME: LetterTileTheme = preload(
	"res://assets/Themes/letter_tiles/default_letter_tile_theme.tres"
)

@onready var toggle_button: TextureButton = $EquipButton
@onready var panel: PanelContainer = $EquipmentPanel
@onready var title_label: Label = $EquipmentPanel/Content/TitleRow/Title
@onready var letters_tab: Button = $EquipmentPanel/Content/TitleRow/LettersTab
@onready var powers_tab: Button = $EquipmentPanel/Content/TitleRow/PowersTab
@onready var mode_label: Label = $EquipmentPanel/Content/ModeLabel
@onready var auto_equip_row: HBoxContainer = $EquipmentPanel/Content/AutoEquipRow
@onready var auto_equip_button: Button = $EquipmentPanel/Content/AutoEquipRow/AutoEquipButton
@onready var same_element_toggle: Button = $EquipmentPanel/Content/AutoEquipRow/SameElementToggle
@onready var auto_equip_note: Label = $EquipmentPanel/Content/AutoEquipNote
@onready var equipped_label: Label = $EquipmentPanel/Content/EquippedLabel
@onready var slots_grid: GridContainer = $EquipmentPanel/Content/SlotsScroll/SlotsGrid
@onready var slots_scroll: ScrollContainer = $EquipmentPanel/Content/SlotsScroll
@onready var inventory_label: Label = $EquipmentPanel/Content/InventoryLabel
@onready var inventory_scroll: ScrollContainer = \
		$EquipmentPanel/Content/InventoryScroll
@onready var inventory_grid: GridContainer = $EquipmentPanel/Content/InventoryScroll/InventoryGrid
@onready var inventory_empty_label: Label = \
		$EquipmentPanel/Content/InventoryEmptyLabel
@onready var powers_empty_label: Label = $EquipmentPanel/Content/PowersEmptyLabel
@onready var powers_scroll: ScrollContainer = \
		$EquipmentPanel/Content/PowersScroll
@onready var powers_grid: GridContainer = \
		$EquipmentPanel/Content/PowersScroll/PowersGrid
@onready var close_button: Button = $EquipmentPanel/Content/TitleRow/CloseButton

var _showing_powers: bool = false
var _notification_dot: Panel


func _ready() -> void:
	theme = Theme.new()
	theme.default_font = MenuStyle.BODY
	theme.default_font_size = 19
	panel.add_theme_stylebox_override("panel", MenuStyle.frame(26, "bag"))
	MenuStyle.heading(title_label, 36, "bag")
	for button: Button in [letters_tab, powers_tab, close_button, auto_equip_button, same_element_toggle]:
		MenuStyle.action(button, "bag")
	for heading: Label in [equipped_label, inventory_label]:
		heading.add_theme_color_override("font_color", MenuStyle.GOLD)
	mode_label.add_theme_color_override("font_color", MenuStyle.PALETTES.bag.muted)
	powers_grid.columns = 2
	powers_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	$TalentButton.talents_closed.connect(func(): talents_closed.emit())
	toggle_button.pressed.connect(_toggle_panel)
	close_button.pressed.connect(panel.hide)
	letters_tab.pressed.connect(_show_letters)
	powers_tab.pressed.connect(_show_powers)
	auto_equip_button.toggled.connect(_set_auto_equip_enabled)
	same_element_toggle.toggled.connect(_set_auto_equip_element_lock)
	auto_equip_button.button_pressed = RunState.auto_equip_enabled
	same_element_toggle.button_pressed = RunState.auto_equip_same_element_only
	EventBus.deck_changed.connect(_refresh)
	EventBus.relic_gained.connect(_on_relic_gained)
	_notification_dot = _build_notification_dot()
	toggle_button.add_child(_notification_dot)
	$EquipmentPanel/Content/TitleRow.move_child(letters_tab, 1)
	$EquipmentPanel/Content/TitleRow.move_child(powers_tab, 2)
	$EquipmentPanel/Content/TitleRow.move_child(close_button, 3)
	panel.hide()
	_refresh()


func _on_relic_gained(_power_id: String) -> void:
	_refresh()


func _toggle_panel() -> void:
	panel.visible = not panel.visible
	if panel.visible:
		RunState.mark_inventory_seen()
		_show_letters()
		_refresh()


func _refresh() -> void:
	if _notification_dot != null:
		_notification_dot.visible = RunState.has_unseen_inventory_items
	mode_label.text = "%d equipped  ·  %d loose letters" % [RunState.equipped_letters.size(), RunState.letter_inventory.size()] if RunState.use_itemized_letters \
		else "Legacy deck mode — item equipment is inactive"
	_rebuild_slots()
	_rebuild_inventory()
	_rebuild_powers()
	_refresh_tab()


func _set_auto_equip_enabled(enabled: bool) -> void:
	RunState.set_auto_equip(enabled, RunState.auto_equip_same_element_only)
	auto_equip_note.text = "New letter rewards will equip upgrades automatically." \
		if enabled else "Auto-equip is off."
	_refresh_tab()


func _set_auto_equip_element_lock(enabled: bool) -> void:
	RunState.set_auto_equip(RunState.auto_equip_enabled, enabled)
	_refresh_tab()


func _build_notification_dot() -> Panel:
	var dot := Panel.new()
	dot.set_anchors_preset(Control.PRESET_TOP_LEFT)
	dot.position = Vector2(2, 2)
	dot.size = Vector2(18, 18)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.tooltip_text = "New letter item"
	var style := StyleBoxFlat.new()
	style.bg_color = Color("e54646")
	style.border_color = Color("fff3df")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	dot.add_theme_stylebox_override("panel", style)
	return dot


func _show_letters() -> void:
	_showing_powers = false
	_refresh_tab()


func _show_powers() -> void:
	_showing_powers = true
	_refresh_tab()


func _refresh_tab() -> void:
	title_label.text = "Your Powers" if _showing_powers else "Your Letters"
	letters_tab.button_pressed = not _showing_powers
	powers_tab.button_pressed = _showing_powers
	mode_label.visible = not _showing_powers
	auto_equip_row.visible = not _showing_powers and RunState.use_itemized_letters
	auto_equip_button.button_pressed = RunState.auto_equip_enabled
	auto_equip_button.text = "✓ Auto-equip upgrades" if RunState.auto_equip_enabled \
		else "Auto-equip upgrades"
	same_element_toggle.button_pressed = RunState.auto_equip_same_element_only
	same_element_toggle.text = "✓ Same element only" if RunState.auto_equip_same_element_only \
		else "Same element only"
	auto_equip_note.visible = not _showing_powers and RunState.use_itemized_letters \
		and not auto_equip_note.text.is_empty()
	equipped_label.visible = not _showing_powers
	slots_scroll.visible = not _showing_powers
	inventory_label.visible = not _showing_powers
	inventory_scroll.visible = not _showing_powers \
		and inventory_empty_label.text.is_empty()
	inventory_empty_label.visible = not _showing_powers \
		and not inventory_empty_label.text.is_empty()
	powers_scroll.visible = _showing_powers and not RunState.relics.is_empty()
	powers_empty_label.visible = _showing_powers and RunState.relics.is_empty()


func _rebuild_slots() -> void:
	_clear(slots_grid)
	for character: String in ALPHABET:
		var item: LetterStats = RunState.equipped_letters.get(character, null)
		var button := _item_button(item, character, true)
		button.disabled = item == null or not RunState.use_itemized_letters
		if item != null:
			button.pressed.connect(_on_slot_pressed.bind(character, button))
		slots_grid.add_child(button)


func _rebuild_inventory() -> void:
	_clear(inventory_grid)
	inventory_empty_label.text = ""
	inventory_scroll.show()
	if not RunState.use_itemized_letters:
		_show_inventory_empty(
			"Switch on itemized letters mode to manage equipped letter items."
		)
		return
	if RunState.letter_inventory.is_empty():
		_show_inventory_empty(
			"No loose letter items yet. Defeat monsters to find them."
		)
		return
	inventory_grid.columns = 6
	for item: LetterStats in RunState.letter_inventory:
		var button := _item_button(item, item.letter, false)
		button.pressed.connect(_on_inventory_pressed.bind(item, button))
		inventory_grid.add_child(button)


func _show_inventory_empty(message: String) -> void:
	inventory_scroll.hide()
	inventory_empty_label.text = message


func _rebuild_powers() -> void:
	_clear(powers_grid)
	if RunState.relics.is_empty():
		return
	var power_system: RelicSystem = RelicSystem.new()
	var counts: Dictionary[String, int] = {}
	for power_id: String in RunState.relics:
		counts[power_id] = counts.get(power_id, 0) + 1
	for power_id: String in counts:
		var info: Dictionary = power_system.relic_info(power_id)
		var button := OwnedPowerCard.new()
		var color: Color = power_system.quality_color(power_id)
		powers_grid.add_child(button)
		button.present(info, counts[power_id], power_system.quality_name(power_id), color)


func _item_button(item: LetterStats, slot_letter: String, is_slot: bool) -> Button:
	var button := LetterInfoButton.new()
	button.custom_minimum_size = Vector2(72, 78) if is_slot else Vector2(150, 94)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 15 if is_slot else 16)
	if item == null:
		button.text = "%s\n—" % slot_letter.to_upper()
		button.tooltip_text = "Empty %s equipment slot" % slot_letter.to_upper()
		button.add_theme_stylebox_override("normal", _empty_style())
		button.add_theme_stylebox_override("disabled", _empty_style())
		button.add_theme_color_override("font_disabled_color", MenuStyle.MUTED)
		return button
	button.set_letter_stats(item)
	button.gui_input.connect(_on_item_gui_input.bind(button, item))
	button.add_theme_color_override("font_color", TILE_THEME.letter_color)
	button.add_theme_stylebox_override("normal", _item_style(item))
	var hover := _item_style(item)
	hover.bg_color = hover.bg_color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	MenuStyle.letter_face(button, item, is_slot)
	return button


func _item_style(item: LetterStats) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = TILE_THEME.fill_for(item.element)
	style.border_color = TILE_THEME.fill_for(item.element).lightened(0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	return style


func _empty_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("21180f")
	style.border_color = Color("7e6744")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	return style


func _on_item_gui_input(
	event: InputEvent, button: Button, item: LetterStats
) -> void:
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event
	if mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	if mouse_event.pressed:
		var token: int = Time.get_ticks_msec()
		button.set_meta("letter_press_token", token)
		get_tree().create_timer(0.45).timeout.connect(
			_open_item_inspector_if_still_held.bind(weakref(button), item, token)
		)
		return
	button.remove_meta("letter_press_token")


func _open_item_inspector_if_still_held(
	button_ref: WeakRef, item: LetterStats, token: int
) -> void:
	var button := button_ref.get_ref() as Button
	if button == null or not button.is_inside_tree() or button.is_queued_for_deletion():
		return
	if int(button.get_meta("letter_press_token", -1)) != token:
		return
	button.set_meta("suppress_letter_action", true)
	LetterInspector.open_for(item)


func _on_inventory_pressed(item: LetterStats, button: Button) -> void:
	if _consume_inspector_press(button):
		return
	_equip(item)


func _on_slot_pressed(letter: String, button: Button) -> void:
	if _consume_inspector_press(button):
		return
	_unequip(letter)


func _consume_inspector_press(button: Button) -> bool:
	if not button.get_meta("suppress_letter_action", false):
		return false
	button.remove_meta("suppress_letter_action")
	return true


func _equip(item: LetterStats) -> void:
	RunState.equip_letter_item(item)


func _unequip(letter: String) -> void:
	RunState.unequip_letter(letter)


func _clear(container: Container) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
