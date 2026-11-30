@tool
extends RefCounted
## Plum infiltrator / Textured bandana.
## All coordinates are pixels on the 64x64 portrait BEFORE head_offset.
## This recipe affects only this exact body/face combination. Restart the
## preview after editing, or call CharacterFeatures.clear_cache().

static func build() -> Dictionary:
	return {
		"head_offset": Vector2i(2, 0),
		# Erase only the old eye pixels, then draw each eye independently.
		"left_eye_clear": Rect2i(27, 19, 3, 1),
		"right_eye_clear": Rect2i(33, 19, 3, 1),
		"left_skin_sample": Vector2i(27, 21),
		"right_skin_sample": Vector2i(33, 21),
		"left_eye": Rect2i(27, 19, 3, 1),
		"right_eye": Rect2i(33, 19, 3, 1),
		"left_iris_offset": Vector2i(1, 0),
		"right_iris_offset": Vector2i(1, 0),
		"left_iris_size": Vector2i(1, 1),
		"right_iris_size": Vector2i(1, 1),
		"eye_white": Color("fff4df"),
		"iris_color": Color("302731"),
		# Eye centers, mouth, skin sample, cheek scars and brow scar.
		"landmarks": [Vector2i(28, 19), Vector2i(35, 19), Rect2i(30, 24, 3, 2), Vector2i(29, 24), Vector2i(28, 22), Vector2i(35, 22), Vector2i(32, 17)],
	}
