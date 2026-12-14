class_name OwnedPowerCard
extends Button
## Compact collection card. One hover target; child art/text never blocks input.

const PowerCard = preload("res://scripts/post_fight/power_choice_card.gd")
var _details := ""


func present(info: Dictionary, stacks: int, quality: String, rarity: Color) -> void:
	custom_minimum_size = Vector2(0, 180)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	theme = LetterTooltip.transparent_shell_theme()
	focus_mode = Control.FOCUS_NONE
	for state: String in ["normal", "pressed", "disabled", "hover"]:
		add_theme_stylebox_override(state, MenuStyle.surface(rarity, state == "hover", "bag"))
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 10)
	margin.add_child(content)
	var header := HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("separation", 12)
	content.add_child(header)
	var element: String = str(info.get("effect", "")).get_slice("_", 0)
	var accent: Color = PowerCard.COLORS.get(element, MenuStyle.GOLD)
	if element in ElementArt.ELEMENTS:
		var emblem := ElementArt.image(element)
		emblem.custom_minimum_size = Vector2(48, 48)
		header.add_child(emblem)
	else:
		var emblem := Label.new()
		emblem.text = "✦"
		emblem.custom_minimum_size = Vector2(48, 48)
		emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		emblem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		emblem.add_theme_font_size_override("font_size", 32)
		emblem.add_theme_color_override("font_color", MenuStyle.GOLD)
		emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		header.add_child(emblem)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(titles)
	var name_label := Label.new()
	name_label.text = str(info.get("name", "Power"))
	name_label.add_theme_font_override("font", MenuStyle.BODY)
	name_label.add_theme_font_size_override("font_size", 23)
	name_label.add_theme_color_override("font_color", MenuStyle.TEXT)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titles.add_child(name_label)
	var subtitle := Label.new()
	subtitle.text = "%s · %s" % [quality, element.capitalize() if element in ElementArt.ELEMENTS else "Universal"]
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", rarity)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titles.add_child(subtitle)
	var count := Label.new()
	count.text = "×%d" % stacks
	count.add_theme_font_size_override("font_size", 26)
	count.add_theme_color_override("font_color", MenuStyle.GOLD)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(count)
	var effect := RichTextLabel.new()
	effect.bbcode_enabled = true
	effect.fit_content = true
	effect.scroll_active = false
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	effect.add_theme_font_override("normal_font", MenuStyle.BODY)
	effect.add_theme_font_size_override("normal_font_size", 19)
	effect.add_theme_color_override("default_color", MenuStyle.TEXT)
	effect.text = PowerCard.colored_description(str(info.get("description", "")), accent)
	content.add_child(effect)
	_details = "[b]%s[/b]\n[color=#%s]%s · %d stacks[/color]\n\n%s" % [
		info.get("name", "Power"), rarity.to_html(false), quality, stacks, effect.text,
	]
	tooltip_text = str(info.get("name", "Power"))


func _make_custom_tooltip(_for_text: String) -> Object:
	var panel := LetterTooltip.new()
	panel.add_theme_stylebox_override("panel", panel._panel_style())
	var description := RichTextLabel.new()
	description.custom_minimum_size.x = 360
	description.bbcode_enabled = true
	description.fit_content = true
	description.scroll_active = false
	description.add_theme_font_override("normal_font", MenuStyle.BODY)
	description.add_theme_font_size_override("normal_font_size", 19)
	description.text = _details
	panel.add_child(description)
	return panel
