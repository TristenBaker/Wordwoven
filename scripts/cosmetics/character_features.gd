@tool
class_name CharacterFeatures
extends RefCounted
## Modular portrait parts. Atlas cells are composited at matching neck anchors.
## Runtime animations remain authored SpriteFrames; these parts are portraits.

const BODY_NAMES := [
	["Steel defender", "Leather vanguard", "Bronze sentinel"],
	["Emerald cleric", "Traveling apothecary", "Moss pilgrim"],
	["Plum infiltrator", "Charcoal scout", "Midnight duelist"],
]
const FACE_NAMES := [
	["Auburn browband", "Curls and circlet", "Silver veteran"],
	["Braided herbalist", "Freckled copper", "White curls"],
	["Swept hair and hood", "Textured bandana", "Silver sidecut"],
]
const CLASS_NAMES := ["Warrior", "Healer", "Rogue"]
const ATLAS_PATHS := [
	"res://art/party/features/warrior_parts_v3.png",
	"res://art/party/features/healer_parts_v3.png",
	"res://art/party/features/rogue_parts_v3.png",
]
# Per-sheet neck locations measured in the original atlas coordinates.
const BODY_NECK_Y := [230, 210, 230]
const FACE_NECK_Y := [875, 823, 887]
const ROW_SPLIT := [550, 550, 580]
const PORTRAIT_PIXEL_SIZE := 64
# One independent procedural recipe for every class/body/face pairing.
const RECIPES := [
	[
		[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_face_2.gd")],
	],
	[
		[preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_face_2.gd")],
	],
	[
		[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_face_2.gd")],
		[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_face_2.gd")],
	],
]


# Body class -> head class -> body -> face. Same-class entries retain all
# existing authored files and saved identities; cross-class pairs have own recipes.
const HEAD_RECIPES := [
	[
		RECIPES[0],
		[
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_healer_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_healer_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_healer_face_2.gd")],
		],
		[
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_0_rogue_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_1_rogue_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/warrior_body_2_rogue_face_2.gd")],
		],
	],
	[
		[
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_warrior_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_warrior_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_warrior_face_2.gd")],
		],
		RECIPES[1],
		[
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_0_rogue_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_1_rogue_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_rogue_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_rogue_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/healer_body_2_rogue_face_2.gd")],
		],
	],
	[
		[
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_warrior_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_warrior_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_warrior_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_warrior_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_warrior_face_2.gd")],
		],
		[
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_0_healer_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_1_healer_face_2.gd")],
			[preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_healer_face_0.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_healer_face_1.gd"), preload("res://scripts/cosmetics/portrait_recipes/rogue_body_2_healer_face_2.gd")],
		],
		RECIPES[2],
	],
]


static func head_archetype(stats: LetterStats) -> int:
	return archetype(stats.element) if stats.head_archetype < 0 else clampi(stats.head_archetype, 0, 2)


static func recipe_script(kind: int, body: int, face: int, head_kind: int = -1) -> GDScript:
	kind = clampi(kind, 0, 2)
	head_kind = kind if head_kind < 0 else clampi(head_kind, 0, 2)
	return HEAD_RECIPES[kind][head_kind][clampi(body, 0, 2)][clampi(face, 0, 2)]


static func recipe(kind: int, body: int, face: int, head_kind: int = -1) -> Dictionary:
	return recipe_script(kind, body, face, head_kind).call("build")


## Save uses this to refresh the actual preloaded script, not just its texture.
static func reload_saved_recipe(kind: int, body: int, face: int, head_kind: int = -1) -> Error:
	var script := recipe_script(kind, body, face, head_kind)
	script.source_code = FileAccess.get_file_as_string(script.resource_path)
	var error := script.reload(true)
	if error == OK:
		clear_cache()
	return error


static func face_landmarks(stats: LetterStats) -> Array:
	var selected := choices(stats)
	var settings := recipe(archetype(stats.element), selected.x, selected.y, head_archetype(stats))
	var points: Array = settings.landmarks
	var offset: Vector2i = settings.head_offset
	# Expression brows follow the independently editable eye rectangles.
	for side in 2:
		var eye: Rect2i = settings["left_eye" if side == 0 else "right_eye"]
		points[side] = eye.position + Vector2i(eye.size.x / 2, 0)
	for i in points.size():
		if points[i] is Rect2i:
			var rect: Rect2i = points[i]
			rect.position += offset
			points[i] = rect
		else:
			points[i] += offset
	return points


static func clear_cache() -> void:
	_textures.clear()


static var _textures: Dictionary = {}


static func archetype(element: int) -> int:
	match element:
		LetterStats.Element.FIRE, LetterStats.Element.EARTH:
			return 0
		LetterStats.Element.LIGHTNING, LetterStats.Element.ICE:
			return 2
	return 1


static func choices(stats: LetterStats) -> Vector2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = stats.appearance_seed
	var body := rng.randi_range(0, 2)
	var face := rng.randi_range(0, 2)
	if stats.body_feature >= 0:
		body = clampi(stats.body_feature, 0, 2)
	if stats.face_feature >= 0:
		face = clampi(stats.face_feature, 0, 2)
	return Vector2i(body, face)


static func description(stats: LetterStats) -> String:
	var kind := archetype(stats.element)
	var selected := choices(stats)
	return "%s · %s" % [BODY_NAMES[kind][selected.x], FACE_NAMES[head_archetype(stats)][selected.y]]


static func portrait(stats: LetterStats) -> Texture2D:
	var selected := choices(stats)
	return combination(archetype(stats.element), selected.x, selected.y, head_archetype(stats))


static func combination(kind: int, body: int, face: int, head_kind: int = -1) -> Texture2D:
	kind = clampi(kind, 0, 2)
	body = clampi(body, 0, 2)
	face = clampi(face, 0, 2)
	head_kind = kind if head_kind < 0 else clampi(head_kind, 0, 2)
	var key := Vector4i(kind, body, face, head_kind)
	if _textures.has(key):
		return _textures[key]
	var texture := render_recipe(kind, body, face, recipe(kind, body, face, head_kind), head_kind)
	_textures[key] = texture
	return texture


## Uncached render for editor drafts; does not change live game recipes.
static func render_recipe(kind: int, body: int, face: int, settings: Dictionary, head_kind: int = -1) -> Texture2D:
	kind = clampi(kind, 0, 2)
	body = clampi(body, 0, 2)
	face = clampi(face, 0, 2)
	var atlas: Texture2D = load(ATLAS_PATHS[kind])
	var source := atlas.get_image()
	var result := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var split: int = ROW_SPLIT[kind]
	var body_image := source.get_region(Rect2i(body * 512, 0, 512, split))
	body_image.resize(225, roundi(split * 225.0 / 512.0), Image.INTERPOLATE_NEAREST)
	result.blend_rect(body_image, Rect2i(Vector2i.ZERO, body_image.get_size()),
		Vector2i(16, 104 - roundi(BODY_NECK_Y[kind] * 225.0 / 512.0)))
	head_kind = kind if head_kind < 0 else clampi(head_kind, 0, 2)
	var head_atlas: Texture2D = load(ATLAS_PATHS[head_kind])
	var head_split: int = ROW_SPLIT[head_kind]
	var face_image := head_atlas.get_image().get_region(Rect2i(face * 512, head_split, 512, 1024 - head_split))
	face_image.resize(184, roundi((1024 - head_split) * 184.0 / 512.0), Image.INTERPOLATE_NEAREST)
	var head := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	head.blend_rect(face_image, Rect2i(Vector2i.ZERO, face_image.get_size()),
		Vector2i(36, 108 - roundi((FACE_NECK_Y[head_kind] - head_split) * 184.0 / 512.0)))
	head.resize(PORTRAIT_PIXEL_SIZE, PORTRAIT_PIXEL_SIZE, Image.INTERPOLATE_NEAREST)
	_draw_eyes(head, settings)
	# Unify the separately scaled parts on one coarse pixel grid. Nearest
	# sampling preserves hard pixels when the portrait is enlarged in the UI.
	result.resize(PORTRAIT_PIXEL_SIZE, PORTRAIT_PIXEL_SIZE, Image.INTERPOLATE_NEAREST)
	result.blend_rect(head, Rect2i(Vector2i.ZERO, head.get_size()), settings.head_offset)
	# Pixel silhouettes use a binary alpha edge, avoiding a faint matte from
	# the source atlas when displayed over bright snow or dark UI panels.
	for y in PORTRAIT_PIXEL_SIZE:
		for x in PORTRAIT_PIXEL_SIZE:
			var pixel := result.get_pixel(x, y)
			pixel.a = 1.0 if pixel.a >= 0.5 else 0.0
			result.set_pixel(x, y, pixel)
	result.resize(256, 256, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(result)


static func _draw_eyes(head: Image, settings: Dictionary) -> void:
	# Draw after downsampling: unequal atlas pixels cannot change eyeball size.
	# Sampling both cheeks before painting keeps either eye independent.
	var left_skin := head.get_pixelv(Vector2i(settings.left_skin_sample).clamp(Vector2i.ZERO, head.get_size() - Vector2i.ONE))
	var right_skin := head.get_pixelv(Vector2i(settings.right_skin_sample).clamp(Vector2i.ZERO, head.get_size() - Vector2i.ONE))
	for side in ["left", "right"]:
		var eye: Rect2i = settings[side + "_eye"]
		head.fill_rect(settings[side + "_eye_clear"], left_skin if side == "left" else right_skin)
		head.fill_rect(eye, settings.eye_white)
		var iris := Rect2i(eye.position + settings[side + "_iris_offset"], settings[side + "_iris_size"])
		head.fill_rect(iris.intersection(eye), settings.iris_color)
