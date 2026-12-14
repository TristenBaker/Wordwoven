class_name TavernVisitorInfo
extends Control
## Visitor provenance and gifts, with no invented historical combat statistics.
const THEME := preload("res://assets/Themes/WordWoven_Button_Theme.tres")
const FRAME := preload("res://assets/Themes/encounters/information_panel.tres")
var visitor: Dictionary = {}


static func open_for(data: Dictionary) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree.get_first_node_in_group("tavern_visitor_info") != null:
		return
	var panel := TavernVisitorInfo.new()
	panel.visitor = data
	tree.root.add_child(panel)


func _ready() -> void:
	add_to_group("tavern_visitor_info")
	z_index = 500
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.025, 0.04, 0.8)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(630, 0)
	panel.add_theme_stylebox_override("panel", FRAME)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var archived: Dictionary = visitor.archived
	var title := _label("RETURNED LETTER" if not archived.is_empty() else "TAVERN WANDERER", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	var hero := HBoxContainer.new()
	hero.add_theme_constant_override("separation", 20)
	content.add_child(hero)
	var stats: LetterStats = visitor.stats
	var cosmetic := PlayerProfile.cosmetic_resource(String(visitor.cosmetic))
	if cosmetic == null:
		cosmetic = PlayerProfile.default_combat_cosmetic(stats.element)
	var portrait := TextureRect.new()
	portrait.texture = cosmetic.portrait
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(120, 120)
	hero.add_child(portrait)
	var identity := _label("%s · %s\n%s\n%s level: %d" % [stats.letter.to_upper(), stats.element_name_text(), cosmetic.display_name,
		"Original" if not archived.is_empty() else "Visitor", stats.level], 25)
	identity.size_flags_horizontal = SIZE_EXPAND_FILL
	var card := LetterTooltip.new()
	identity.add_theme_color_override("font_color", card._element_color(stats.element))
	card.free()
	hero.add_child(identity)
	content.add_child(HSeparator.new())
	if archived.is_empty():
		content.add_child(_label("A tavern-born wanderer.\nThis visitor has no previous run record.", 19))
	else:
		var run: Dictionary = archived.run
		var summary: Dictionary = run.summary
		content.add_child(_label("%s · %s\nFinished %s\nScore %d · %s" % [summary.get("mode", "Story"),
			"Victory" if summary.get("victory", false) else "Defeat", RunArchiveOverlay._date(float(run.finished_at)),
			int(summary.get("score", 0)), summary.get("biome", "Unknown")], 19))
	content.add_child(HSeparator.new())
	content.add_child(_label("GIFT %s\n%s" % ["COLLECTED" if visitor.claimed else "AVAILABLE", TavernVisitors.gift_text(visitor)], 22))
	content.add_child(_label("Short-click this visitor to collect. Hold to view their story." if not visitor.claimed else "This visitor has already given you a gift this shop phase.", 17))
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 14)
	content.add_child(actions)
	if not archived.is_empty():
		_button(actions, "View Original Loadout", func():
			RunArchiveOverlay.open_in(get_tree().root, archived.run, archived.tile)
			queue_free())
	_button(actions, "Close", queue_free)


func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", preload("res://assets/Fonts/Junicode.ttf"))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("ebd5ad"))
	return label


func _button(parent: Node, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.theme = THEME
	button.theme_type_variation = &"WordWovenActionButton"
	button.text = text
	button.custom_minimum_size = Vector2(140, 42)
	button.pressed.connect(callback)
	parent.add_child(button)
