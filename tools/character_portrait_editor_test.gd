extends Node

const EDITOR = preload("res://tools/character_portrait_editor.gd")

class TestEditor extends EDITOR:
	func recipe_path() -> String:
		return "res://.godot/portrait_editor_test_recipe.gd"

var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var editor := TestEditor.new()
	add_child(editor)
	await get_tree().process_frame
	# Every head class is selectable with every body, using the same renderer as play.
	var seen := {}
	var stats := LetterStats.create("a")
	PlayerProfile.letter_cosmetics.clear()
	for kind in 3:
		for body_index in 3:
			for head_kind in 3:
				for face_index in 3:
					editor.archetype = kind
					editor.body = body_index
					editor.head_class = head_kind
					editor.face = face_index
					await get_tree().process_frame
					stats.element = [LetterStats.Element.FIRE, LetterStats.Element.WATER, LetterStats.Element.ICE][kind]
					stats.body_feature = body_index
					stats.face_feature = face_index
					stats.head_archetype = head_kind
					var runtime := CharacterFeatures.portrait(stats)
					check(runtime.get_image().get_data() == editor._texture.get_image().get_data(), "All 81 editor previews match gameplay")
					var script := GDScript.new()
					script.source_code = FileAccess.get_file_as_string(CharacterFeatures.recipe_script(kind, body_index, face_index, head_kind).resource_path)
					check(script.reload() == OK, "Saved recipe compiles from disk")
					var saved := CharacterFeatures.render_recipe(kind, body_index, face_index, script.call("build"), head_kind)
					check(saved.get_image().get_data() == runtime.get_image().get_data(), "Gameplay uses settings saved on disk")
					seen[editor._key()] = true
	check(seen.size() == 81, "All 81 combinations have distinct draft keys")
	stats.head_archetype = 2
	var stats_path := "res://.godot/portrait_editor_stats.tres"
	check(ResourceSaver.save(stats, stats_path) == OK, "Cross-class head selection saves")
	var restored_stats := ResourceLoader.load(stats_path, "", ResourceLoader.CACHE_MODE_IGNORE) as LetterStats
	check(restored_stats.head_archetype == 2, "Cross-class head selection survives reload")
	DirAccess.remove_absolute(stats_path)
	LetterInspector.open_for(stats)
	var inspector := get_tree().get_first_node_in_group("letter_inspector")
	check(inspector._portrait.texture == CharacterFeatures.portrait(stats), "In-game inspector uses selected saved recipe")
	inspector.queue_free()
	var tavern := preload("res://scripts/tavern/character_portrait.gd").new()
	check(tavern.texture_for(stats) == CharacterFeatures.portrait(stats), "Tavern uses selected saved recipe")
	tavern.free()
	editor.archetype = 0
	editor.body = 0
	editor.head_class = -1
	editor.face = 0
	await get_tree().process_frame
	var original := editor._texture.get_image().get_data()
	var cached := CharacterFeatures.combination(0, 0, 0)
	check(CharacterFeatures.reload_saved_recipe(0, 0, 0) == OK, "Saved script reloads into runtime")
	check(CharacterFeatures.combination(0, 0, 0) != cached, "Reload invalidates old portrait cache")
	var game_original := CharacterFeatures.combination(0, 0, 0).get_image().get_data()
	var offset: Vector2i = editor.get("head_offset")
	editor.set("head_offset", offset + Vector2i(2, 0))
	await get_tree().process_frame
	check(editor._texture.get_image().get_data() != original, "Inspector head offset updates the preview")
	check(CharacterFeatures.combination(0, 0, 0).get_image().get_data() == game_original, "Draft does not mutate game recipe or cache")
	var eye: Rect2i = editor.get("right_eye")
	eye.size.x += 1
	editor.set("right_eye", eye)
	editor.face = 1
	check(editor.get("head_offset") == CharacterFeatures.recipe(0, 0, 1).head_offset, "Selection loads an independent recipe")
	editor.face = 0
	check(editor.get("right_eye") == eye, "Switching back preserves the draft")
	# Save/reload exercise a temporary recipe, never the user's authored scripts.
	var file := FileAccess.open(editor.recipe_path(), FileAccess.WRITE)
	var recipe_script: Script = CharacterFeatures.RECIPES[0][0][0]
	file.store_string(FileAccess.get_file_as_string(recipe_script.resource_path))
	file.close()
	editor.save_recipe()
	check(editor._status.begins_with("Saved"), "Save writes valid GDScript")
	editor.set("head_offset", Vector2i(-10, 0))
	editor.reload_recipe()
	check(editor.get("head_offset") == offset + Vector2i(2, 0), "Reload restores saved head placement")
	check(editor.get("right_eye") == eye, "Save/reload preserves independent eye sizing")
	var scene := PackedScene.new()
	check(scene.pack(editor) == OK, "Editor drafts can be packed into a scene")
	var restored := scene.instantiate()
	check(restored.drafts == editor.drafts, "Saving scene preserves all combination drafts")
	restored.free()
	DirAccess.remove_absolute(editor.recipe_path())
	if "--preview" in OS.get_cmdline_user_args():
		editor.head_class = 1
		editor.face = 1
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.godot/portrait_editor_preview.png")
	editor.queue_free()
	print("Character portrait editor tests: %d failures" % failures)
	get_tree().quit(1 if failures else 0)
