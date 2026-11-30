extends Control
## Shared portrait equipment and tile insignia; never changes combat power.
var stats: LetterStats
var tile_mode := false
var history_only := false

func _ready() -> void:
	resized.connect(queue_redraw)

func _draw() -> void:
	if stats == null:
		return
	if history_only:
		_draw_battle_history()
		return
	var tier := stats.gear_tier()
	var metal: Color = [Color("96704e"), Color("a9bdc9"), Color("e5bd62"), Color("e5d6ff")][tier]
	var cloth := stats.appearance_color().darkened(0.35)
	var w := size.x
	var h := size.y
	if tile_mode:
		# A personal cloth tab, rank studs, and edge scratches leave the glyph clear.
		draw_rect(Rect2(w * 0.15, h * 0.08, w * 0.13, h * 0.12), cloth)
		for i in range(tier + 1):
			draw_circle(Vector2(w * 0.35 + i * w * 0.1, h * 0.89), w * 0.025, metal)
		for i in range(stats.scar_count()):
			var start := Vector2(w * 0.78 + i * w * 0.045, h * 0.18)
			draw_line(start, start + Vector2(-w * 0.06, h * 0.13), Color("d94b50"), 2.0)
		return
	# Small metal rank fittings preserve the authored clothing and silhouette.
	# Pixel-sized shadow/highlight steps match the detailed sprite materials.
	var fitting_size := maxf(1.0, minf(w, h) / 128.0)
	for i in range(tier + 1):
		var at := Vector2(w * 0.5 + (i - tier * 0.5) * fitting_size * 4, h * 0.49)
		draw_rect(Rect2(at, Vector2.ONE * fitting_size * 2), metal.darkened(0.5))
		draw_rect(Rect2(at, Vector2.ONE * fitting_size), metal.lightened(0.15))
	if tier == 3:
		var jewel := Vector2(w * 0.5, h * 0.52)
		draw_rect(Rect2(jewel, Vector2.ONE * fitting_size * 2), Color("284b6b"))
		draw_rect(Rect2(jewel, Vector2.ONE * fitting_size), Color("9dd6df"))
	_draw_battle_history()


func _draw_battle_history() -> void:
	var count := stats.scar_count()
	if count == 0:
		return
	var portrait := get_parent() as TextureRect
	var source_size := Vector2(256, 256)
	if portrait != null and portrait.texture != null:
		source_size = portrait.texture.get_size()
	var fit := minf(size.x / source_size.x, size.y / source_size.y)
	var drawn_size := source_size * fit
	var origin := (size - drawn_size) * 0.5
	var unit := drawn_size / 256.0
	var custom := not PlayerProfile.cosmetic_for_letter(stats.letter).is_empty()
	if not custom:
		_draw_expression(origin, unit, count)
	for mark in CharacterScars.marks(stats):
		var anchor: Vector2 = CharacterScars.ANCHORS[mark.site]
		if custom and int(mark.site) < 3:
			anchor.y *= 0.7
		elif not custom:
			anchor = (Vector2(CharacterFeatures.face_landmarks(stats)[4 + int(mark.site)]) + Vector2(0.5, 0.5)) * 4.0
		CharacterScars.draw_mark(self, mark, origin + anchor * unit, minf(unit.x, unit.y))


func _draw_expression(origin: Vector2, unit: Vector2, severity: int) -> void:
	var landmarks := CharacterFeatures.face_landmarks(stats)
	var image := CharacterFeatures.portrait(stats).get_image()
	var mouth: Rect2i = landmarks[2]
	var dark := Color("493237")
	# Work on the same pixel grid as the portrait. Only replace the authored
	# mouth; never cover the nose, chin outline, or the veteran's beard.
	if mouth.has_area():
		var sample: Vector2i = landmarks[3]
		var skin := image.get_pixelv(sample * 4 + Vector2i(2, 2))
		_face_pixel_rect(origin, unit, Rect2(mouth), skin)
		for x in mouth.size.x:
			var edge := x == 0 or x == mouth.size.x - 1
			var drop := 1 if severity >= 2 and edge else 0
			_face_pixel_rect(origin, unit, Rect2(Vector2(mouth.position + Vector2i(x, drop)), Vector2.ONE), dark)
	# Fit brows to each eye instead of drawing thick lines through the pupils.
	# Keep the original eye whites, irises and jaw silhouette at every stage.
	for side in 2:
		var eye: Vector2i = landmarks[side]
		for x in 3:
			var inner := x == (2 if side == 0 else 0)
			var drop := 1 if severity >= 2 and inner else 0
			_face_pixel_rect(origin, unit, Rect2(Vector2(eye + Vector2i(x - 1, -2 + drop)), Vector2.ONE), dark)
		if severity == 3:
			_face_pixel_rect(origin, unit, Rect2(Vector2(eye + Vector2i(-1, 2)), Vector2(2, 1)), Color(0.25, 0.16, 0.18, 0.25))


func _face_pixel_rect(origin: Vector2, unit: Vector2, rect: Rect2, color: Color) -> void:
	draw_rect(Rect2(origin + rect.position * 4.0 * unit, rect.size * 4.0 * unit), color)
