@tool
extends Node2D
## Open character_portrait_editor.tscn and select its root in the 2D editor.
## Inspector edits preview immediately. Save Recipe writes only the selected pair.

const FEATURES = preload("res://scripts/cosmetics/character_features.gd")
const FIELDS := [
	"head_offset", "left_eye", "left_iris_offset", "left_iris_size",
	"right_eye", "right_iris_offset", "right_iris_size", "eye_white", "iris_color",
	"left_eye_clear", "right_eye_clear", "left_skin_sample", "right_skin_sample",
]
const LANDMARK_FIELDS := ["mouth", "mouth_skin_sample", "left_cheek_scar", "right_cheek_scar", "brow_scar"]

@export_enum("Warrior", "Healer", "Rogue") var archetype: int = 0:
	set(value):
		archetype = clampi(value, 0, 2)
		_selection_changed()
@export_range(0, 2) var body: int = 0:
	set(value):
		body = clampi(value, 0, 2)
		_selection_changed()
@export_enum("Match body:-1", "Warrior:0", "Healer:1", "Rogue:2") var head_class: int = -1:
	set(value):
		head_class = clampi(value, -1, 2)
		_selection_changed()
@export_range(0, 2) var face: int = 0:
	set(value):
		face = clampi(value, 0, 2)
		_selection_changed()
@export var show_guides := true:
	set(value):
		show_guides = value
		queue_redraw()
@export_tool_button("Save selected recipe", "Save") var save_action: Callable = save_recipe
@export_tool_button("Reload selected recipe", "Reload") var reload_action: Callable = reload_recipe
# Saving the scene preserves drafts for all 81 pairs without applying them to game art.
@export_storage var drafts: Dictionary = {}

var _texture: Texture2D
var _pending := false
var _status := "Edit in the Inspector. Save selected recipe applies it to the game."


func _ready() -> void:
	_selection_changed()


func _head_kind() -> int:
	return archetype if head_class < 0 else head_class


func _key() -> String:
	# Preserve previously saved scene drafts for same-class combinations.
	if _head_kind() == archetype:
		return "%d_%d_%d" % [archetype, body, face]
	return "%d_%d_%d_%d" % [archetype, body, _head_kind(), face]


func _settings() -> Dictionary:
	if not drafts.has(_key()):
		drafts[_key()] = FEATURES.recipe(archetype, body, face, _head_kind()).duplicate(true)
	return drafts[_key()]


func _selection_changed() -> void:
	if not is_inside_tree():
		return
	_status = "Edit in the Inspector. Each combination keeps its own draft."
	notify_property_list_changed()
	_request_preview()


func _validate_property(property: Dictionary) -> void:
	if property.name == "body":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(FEATURES.BODY_NAMES[archetype])
	elif property.name == "face":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(FEATURES.FACE_NAMES[_head_kind()])


func _get_property_list() -> Array[Dictionary]:
	var properties: Array[Dictionary] = []
	# Dynamic properties are editor-only; drafts is their single stored source.
	properties.append({"name": "Portrait tuning (64px coordinates)", "type": TYPE_NIL, "usage": PROPERTY_USAGE_CATEGORY})
	for field in FIELDS:
		var type := TYPE_VECTOR2I
		if field in ["left_eye", "right_eye", "left_eye_clear", "right_eye_clear"]:
			type = TYPE_RECT2I
		elif field in ["eye_white", "iris_color"]:
			type = TYPE_COLOR
		properties.append({"name": field, "type": type, "usage": PROPERTY_USAGE_EDITOR})
	for field in LANDMARK_FIELDS:
		properties.append({"name": field, "type": TYPE_RECT2I if field == "mouth" else TYPE_VECTOR2I, "usage": PROPERTY_USAGE_EDITOR})
	return properties


func _get(property: StringName) -> Variant:
	if property in FIELDS:
		return _settings()[property]
	var index := LANDMARK_FIELDS.find(String(property))
	if index >= 0:
		return _settings().landmarks[index + 2]
	return null


func _set(property: StringName, value: Variant) -> bool:
	if property in FIELDS:
		_settings()[property] = value
	else:
		var index := LANDMARK_FIELDS.find(String(property))
		if index < 0:
			return false
		_settings().landmarks[index + 2] = value
	_status = "Draft changed. Save selected recipe to apply; save scene to keep drafts."
	_request_preview()
	return true


func _request_preview() -> void:
	if not is_inside_tree() or _pending:
		return
	_pending = true
	_refresh_preview.call_deferred()


func _refresh_preview() -> void:
	_pending = false
	_texture = FEATURES.render_recipe(archetype, body, face, _settings(), _head_kind())
	queue_redraw()


func recipe_path() -> String:
	var recipe_script: Script = FEATURES.recipe_script(archetype, body, face, _head_kind())
	return recipe_script.resource_path


func save_recipe() -> void:
	var path := recipe_path()
	var original := FileAccess.get_file_as_string(path)
	var marker := original.find("static func build()")
	if marker < 0:
		_status = "Cannot save: recipe has no build() function."
		queue_redraw()
		return
	# Keep the recipe's identifying comments, replace only its settings function.
	var source := original.left(marker) + "static func build() -> Dictionary:\n\treturn " + var_to_str(_settings()) + "\n"
	var validation := GDScript.new()
	validation.source_code = source
	if validation.reload() != OK:
		_status = "Cannot save: generated recipe did not compile."
		queue_redraw()
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_status = "Cannot write recipe: %s" % error_string(FileAccess.get_open_error())
		queue_redraw()
		return
	file.store_string(source)
	file.close()
	# Recompile the preloaded runtime recipe immediately, so subsequent
	# portrait requests cannot rebuild using an old build() implementation.
	var saved_script := FEATURES.recipe_script(archetype, body, face, _head_kind())
	if path == saved_script.resource_path:
		var error := FEATURES.reload_saved_recipe(archetype, body, face, _head_kind())
		if error != OK:
			_status = "Saved, but runtime reload failed: %s" % error_string(error)
			queue_redraw()
			return
	if Engine.is_editor_hint():
		EditorInterface.get_resource_filesystem().scan()
	_status = "Saved %s. New game runs use these settings." % path.get_file()
	queue_redraw()


func reload_recipe() -> void:
	# Read disk directly, so Reload also picks up changes made in a code editor.
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(recipe_path())
	if script.reload() != OK:
		_status = "Cannot reload: fix the recipe's script error first."
		queue_redraw()
		return
	drafts[_key()] = script.call("build").duplicate(true)
	_status = "Reloaded selected recipe; its draft was discarded."
	notify_property_list_changed()
	_request_preview()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, 1088, 640), Color("171b26"))
	draw_string(font, Vector2(16, 28), "%s / %s / %s" % [FEATURES.CLASS_NAMES[archetype], FEATURES.BODY_NAMES[archetype][body], FEATURES.FACE_NAMES[_head_kind()][face]], HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_string(font, Vector2(16, 58), "Full portrait                                      Face close-up · cyan = eyeballs, gold = mouth", HORIZONTAL_ALIGNMENT_LEFT, -1, 17)
	if _texture != null:
		draw_texture_rect(_texture, Rect2(16, 80, 512, 512), false)
		draw_texture_rect_region(_texture, Rect2(560, 80, 512, 512), Rect2(64, 0, 128, 128))
		if show_guides:
			var settings := _settings()
			for field in ["left_eye", "right_eye", "mouth"]:
				var rect: Rect2i = settings.landmarks[2] if field == "mouth" else settings[field]
				if not rect.has_area():
					continue
				rect.position += Vector2i(settings.head_offset)
				var color := Color("f0c66b") if field == "mouth" else Color("62d9f5")
				draw_rect(Rect2(Vector2(16, 80) + Vector2(rect.position) * 8, Vector2(rect.size) * 8), color, false, 1)
				draw_rect(Rect2(Vector2(560, 80) + (Vector2(rect.position) - Vector2(16, 0)) * 16, Vector2(rect.size) * 16), color, false, 1)
	draw_string(font, Vector2(16, 620), _status, HORIZONTAL_ALIGNMENT_LEFT, 1060, 16)
