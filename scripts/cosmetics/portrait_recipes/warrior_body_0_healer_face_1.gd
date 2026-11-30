@tool
extends RefCounted
## Warrior body 0 / Healer head 1.
## All coordinates are pixels on the 64x64 portrait BEFORE head_offset.
## This recipe affects only this exact body/face combination. Restart the
## preview after editing, or call CharacterFeatures.clear_cache().

static func build() -> Dictionary:
	return {
"eye_white": Color(1, 0.95686275, 0.8745098, 1),
"head_offset": Vector2i(1, 0),
"iris_color": Color(0.25882354, 0.40784314, 0.23921569, 1),
"landmarks": [Vector2i(28, 18), Vector2i(35, 18), Rect2i(30, 23, 4, 2), Vector2i(29, 23), Vector2i(29, 21), Vector2i(35, 21), Vector2i(32, 16)],
"left_eye": Rect2i(27, 18, 3, 1),
"left_eye_clear": Rect2i(27, 18, 3, 1),
"left_iris_offset": Vector2i(1, 0),
"left_iris_size": Vector2i(1, 1),
"left_skin_sample": Vector2i(27, 20),
"right_eye": Rect2i(33, 18, 3, 1),
"right_eye_clear": Rect2i(33, 17, 3, 2),
"right_iris_offset": Vector2i(1, 0),
"right_iris_size": Vector2i(1, 1),
"right_skin_sample": Vector2i(33, 20)
}
