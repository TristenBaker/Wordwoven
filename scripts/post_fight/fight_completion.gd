extends Control
## First step after a fight: the bard retells the encounter before rewards.

const WORD_COLOR := "#9b3225"

@onready var title_label: Label = $CenterBox/TalePanel/Content/Title
@onready var story_label: RichTextLabel = \
		$CenterBox/TalePanel/Content/Story
@onready var continue_button: Button = \
		$CenterBox/TalePanel/Content/ContinueButton


func _ready() -> void:
	if RunState.pending_victory_enemy.is_empty():
		get_tree().change_scene_to_file(ScenePaths.TAVERN)
		return
	_style_parchment()
	# Fade in from the black the combat scene faded out to.
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)
	title_label.text = "%s Defeated" % RunState.pending_victory_enemy
	var bard: Storyteller = Storyteller.new()
	story_label.text = bard.generate_for_encounter(
		RunState.encounter_index, WORD_COLOR
	)
	continue_button.pressed.connect(_open_power_select)
	continue_button.grab_focus()


func _style_parchment() -> void:
	$CenterBox/TalePanel.add_theme_stylebox_override("panel", MenuStyle.frame(34, "parchment"))
	$CenterBox/TalePanel.custom_minimum_size = Vector2(900, 570)
	MenuStyle.heading(title_label, 42, "parchment")
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	$CenterBox/TalePanel/Content/Eyebrow.add_theme_color_override("font_color", MenuStyle.PALETTES.parchment.muted)
	story_label.add_theme_color_override("default_color", MenuStyle.PALETTES.parchment.text)
	story_label.add_theme_font_override("bold_font", preload("res://assets/Fonts/Junicode-Bold.ttf"))
	story_label.add_theme_font_size_override("normal_font_size", 25)
	story_label.add_theme_font_size_override("bold_font_size", 25)
	story_label.add_theme_constant_override("line_separation", 7)
	story_label.fit_content = false
	story_label.scroll_active = true
	story_label.custom_minimum_size.y = 240
	story_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	MenuStyle.action(continue_button, "parchment")


func _open_power_select() -> void:
	get_tree().change_scene_to_file(ScenePaths.POWER_SELECT)
