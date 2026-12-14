class_name MenuStyle
extends RefCounted
## Shared presentation for inventory, crafting, and reward panels.

const FRAME = preload("res://assets/Themes/encounters/information_panel.tres")
const BODY = preload("res://assets/Fonts/Junicode.ttf")
const TITLE = preload("res://assets/Fonts/BLKCHCRY.TTF")
const BUTTONS = preload("res://assets/Themes/WordWoven_Button_Theme.tres")
const GOLD := Color("e3c483")
const INK := Color("0b1422")
const TEXT := Color("eee5d3")
const MUTED := Color("aab9ca")
const PALETTES := {
	"forge": {"heading": Color("f48b70"), "text": Color("f1e4df"), "muted": Color("bba7a1"), "background": Color("141314"), "surface": Color("231f20"), "hover": Color("382829")},
	"bag": {"heading": Color("e3c483"), "text": Color("f2e5cd"), "muted": Color("c5b499"), "background": Color("21170f"), "surface": Color("302217"), "hover": Color("483322")},
	"powers": {"heading": Color("eeeeef"), "text": Color("e4e4e8"), "muted": Color("ababB2"), "background": Color("09090b"), "surface": Color("141416"), "hover": Color("27272b")},
	"parchment": {"heading": Color("70501e"), "text": Color("3a2b1d"), "muted": Color("796241"), "background": Color("ddc89f"), "surface": Color("edddb8"), "hover": Color("f8eaca")},
}
const PALETTE_FRAMES := {
	"forge": preload("res://assets/Themes/palettes/forge/frame.svg"),
	"bag": preload("res://assets/Themes/palettes/bag/frame.svg"),
	"powers": preload("res://assets/Themes/palettes/powers/frame.svg"),
	"parchment": preload("res://assets/Themes/palettes/parchment/frame.svg"),
}
const PALETTE_BUTTONS := {
	"forge": [preload("res://assets/Themes/palettes/forge/normal.svg"), preload("res://assets/Themes/palettes/forge/hover.svg"), preload("res://assets/Themes/palettes/forge/pressed.svg"), preload("res://assets/Themes/palettes/forge/disabled.svg")],
	"bag": [preload("res://assets/Themes/palettes/bag/normal.svg"), preload("res://assets/Themes/palettes/bag/hover.svg"), preload("res://assets/Themes/palettes/bag/pressed.svg"), preload("res://assets/Themes/palettes/bag/disabled.svg")],
	"powers": [preload("res://assets/Themes/palettes/powers/normal.svg"), preload("res://assets/Themes/palettes/powers/hover.svg"), preload("res://assets/Themes/palettes/powers/pressed.svg"), preload("res://assets/Themes/palettes/powers/disabled.svg")],
	"parchment": [preload("res://assets/Themes/palettes/parchment/normal.svg"), preload("res://assets/Themes/palettes/parchment/hover.svg"), preload("res://assets/Themes/palettes/parchment/pressed.svg"), preload("res://assets/Themes/palettes/parchment/disabled.svg")],
}


static func frame(inset: float = 22.0, palette: String = "default") -> StyleBoxTexture:
	var style: StyleBoxTexture = FRAME.duplicate()
	style.set_content_margin_all(inset)
	if PALETTE_FRAMES.has(palette):
		style.texture = PALETTE_FRAMES[palette]
	return style


static func surface(accent: Color = GOLD, highlighted: bool = false, palette: String = "default") -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1b2d43") if highlighted else Color("101e30")
	if PALETTES.has(palette):
		style.bg_color = PALETTES[palette]["hover" if highlighted else "surface"]
	style.border_color = Color(accent, 0.85 if highlighted else 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(12)
	return style


static func heading(label: Label, font_size: int = 32, palette: String = "default") -> void:
	label.add_theme_font_override("font", TITLE)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", PALETTES[palette].heading if PALETTES.has(palette) else GOLD)


static func action(button: Button, palette: String = "default") -> void:
	button.theme = BUTTONS
	button.theme_type_variation = &"WordWovenActionButton"
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not PALETTE_BUTTONS.has(palette):
		return
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		# Controls may be styled before entering the tree (the forge is built
		# dynamically). Read the source theme directly instead of tree fallback.
		var style: StyleBoxTexture = BUTTONS.get_stylebox(state, &"WordWovenActionButton").duplicate()
		var index := 0 if state == "normal" else 1 if state == "hover" else 3 if state == "disabled" else 2
		style.texture = PALETTE_BUTTONS[palette][index]
		style.modulate_color = Color(1.12, 1.12, 1.12) if state == "hover" else Color.WHITE
		button.add_theme_stylebox_override(state, style)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = PALETTES[palette].heading
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(3)
	focus.set_expand_margin_all(2)
	button.add_theme_stylebox_override("focus", focus)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, PALETTES[palette].text)
	button.add_theme_color_override("font_disabled_color", PALETTES[palette].muted)
	if palette == "parchment":
		button.add_theme_constant_override("outline_size", 0)


static func letter_face(button: Button, item: LetterStats, compact: bool) -> void:
	var letter := Label.new()
	letter.text = item.letter.to_upper()
	letter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	letter.offset_bottom = -24
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.add_theme_font_override("font", BODY)
	letter.add_theme_font_size_override("font_size", 28 if compact else 36)
	letter.add_theme_color_override("font_color", TEXT)
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(letter)
	var level := Label.new()
	level.text = "Lv %d" % item.level
	level.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	level.offset_top = -25
	level.offset_bottom = -3
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.add_theme_font_override("font", BODY)
	level.add_theme_font_size_override("font_size", 15)
	level.add_theme_color_override("font_color", TEXT)
	level.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(level)
