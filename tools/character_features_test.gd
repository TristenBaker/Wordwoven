extends Node

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var stats := LetterStats.create("a")
	stats.appearance_seed = 12345
	var original := CharacterFeatures.choices(stats)
	stats.level = 20
	stats.accepted_uses = 15
	check(CharacterFeatures.choices(stats) == original, "Progress does not reroll identity")
	check(CharacterFeatures.archetype(LetterStats.Element.FIRE) == 0, "Fire is a warrior")
	check(CharacterFeatures.archetype(LetterStats.Element.EARTH) == 0, "Earth is a warrior")
	check(CharacterFeatures.archetype(LetterStats.Element.WATER) == 1, "Water is a healer")
	check(CharacterFeatures.archetype(LetterStats.Element.NATURE) == 1, "Nature is a healer")
	check(CharacterFeatures.archetype(LetterStats.Element.ICE) == 2, "Ice is a rogue")
	check(CharacterFeatures.archetype(LetterStats.Element.LIGHTNING) == 2, "Lightning is a rogue")
	var hashes := {}
	for kind in 3:
		for body in 3:
			for face in 3:
				var texture := CharacterFeatures.combination(kind, body, face)
				check(texture.get_size() == Vector2(256, 256), "Every pairing has a consistent canvas")
				check(texture == CharacterFeatures.combination(kind, body, face), "Composites are cached")
				var image := texture.get_image()
				check(image.get_pixel(0, 0).a == 0, "Portrait backgrounds remain transparent")
				hashes[image.get_data().hex_encode().sha256_text()] = true
	check(hashes.size() == 27, "All 27 pairings are visually distinct")
	# Facial edits must remain inside opaque skin and above the jaw for every pairing.
	for kind in 3:
		for face in 3:
			for body in 3:
				stats.element = [LetterStats.Element.FIRE, LetterStats.Element.WATER, LetterStats.Element.ICE][kind]
				stats.body_feature = body
				stats.face_feature = face
				var landmarks := CharacterFeatures.face_landmarks(stats)
				var image := CharacterFeatures.combination(kind, body, face).get_image()
				var recipe := CharacterFeatures.recipe(kind, body, face)
				for side in ["left", "right"]:
					var eye: Rect2i = recipe[side + "_eye"]
					check(eye.size == Vector2i(3, 1), "Default eyeballs have equal dimensions")
					for x in eye.size.x:
						var at: Vector2i = (eye.position + recipe.head_offset + Vector2i(x, 0)) * 4 + Vector2i(2, 2)
						var expected: Color = recipe.iris_color if x == 1 else recipe.eye_white
						check(image.get_pixelv(at).is_equal_approx(expected), "Procedural eyes survive compositing at their exact size")
				var fresh := CharacterFeatures.recipe(kind, body, face)
				recipe.landmarks[0] = Vector2i(-99, -99)
				check(fresh.landmarks[0] != recipe.landmarks[0], "Recipes return independent mutable settings")
				for index in [0, 1, 3, 4, 5, 6]:
					var point: Vector2i = landmarks[index] * 4 + Vector2i(2, 2)
					check(image.get_pixelv(point).a == 1.0, "Face landmarks stay inside every head")
				var mouth: Rect2i = landmarks[2]
				for y in range(mouth.position.y, mouth.end.y + 1) if mouth.has_area() else []:
					for x in range(mouth.position.x, mouth.end.x):
						check(image.get_pixel(x * 4 + 2, y * 4 + 2).a == 1.0, "Mouth edits leave an opaque chin below")
	check(not CharacterFeatures.recipe(0, 0, 2).landmarks[2].has_area(), "Veteran beard is never painted over")
	# Changing the right-eye code does not redraw the left eye.
	var settings := CharacterFeatures.recipe(0, 0, 0)
	var canvas := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	canvas.fill(Color("dbaa88"))
	CharacterFeatures._draw_eyes(canvas, settings)
	var left_before := canvas.get_region(settings.left_eye).get_data()
	settings.right_eye = Rect2i(34, 17, 5, 2)
	settings.right_iris_size = Vector2i(2, 2)
	CharacterFeatures._draw_eyes(canvas, settings)
	check(canvas.get_region(settings.left_eye).get_data() == left_before, "Right eye tweaks leave the left eye unchanged")
	stats.body_feature = 2
	stats.face_feature = 1
	check(CharacterFeatures.choices(stats) == Vector2i(2, 1), "Parts can be independently selected")
	var path := "res://.godot/character_features_test.tres"
	check(ResourceSaver.save(stats, path) == OK, "Feature selections save")
	var restored := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as LetterStats
	check(CharacterFeatures.choices(restored) == Vector2i(2, 1), "Feature selections survive serialization")
	DirAccess.remove_absolute(path)
	PlayerProfile.letter_cosmetics.clear()
	LetterInspector.open_for(stats)
	var inspector := get_tree().get_first_node_in_group("letter_inspector")
	check(inspector._portrait.texture == CharacterFeatures.portrait(stats), "Inspector uses modular portrait")
	PlayerProfile.letter_cosmetics["a"] = "mage"
	LetterInspector.open_for(stats)
	check(inspector._portrait.texture == PlayerProfile.MAGE, "Custom cosmetics still override generated portraits")
	PlayerProfile.letter_cosmetics.clear()
	RunState.use_itemized_letters = false
	RunState.deck.assign([stats])
	RunState.letter_inventory.clear()
	DebugTools._refresh_profile_letters()
	DebugTools._cycle_profile_feature(true)
	check(CharacterFeatures.choices(stats) == Vector2i(0, 1), "Debug body cycling wraps without changing face")
	DebugTools._cycle_profile_feature(false)
	check(CharacterFeatures.choices(stats) == Vector2i(0, 2), "Debug face cycling leaves body unchanged")
	check(stats.accepted_uses == 15 and stats.level == 20, "Feature changes preserve progress")
	inspector.queue_free()
	print("Character feature tests: %d failures" % failures)
	get_tree().quit(1 if failures else 0)
