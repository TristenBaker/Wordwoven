extends Node
## Gameplay regression plus optional UI captures; never accepts words or saves profiles.

var failures := 0
var checks := 0
var capture_dir := ""


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	PlayerStats._persistence_enabled = false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-ui="):
			capture_dir = arg.trim_prefix("--capture-ui=")
	_test_combinations()
	_fixture()
	var forge: Control = load(ScenePaths.FORGE).instantiate()
	add_child(forge)
	await _frames()
	check(forge.board.get_child_count() == 3, "Three forge slots")
	var selected: Array[LetterStats] = []
	for index: int in range(3):
		selected.append(RunState.letter_inventory[index])
	forge.add_item_to_board(selected[0])
	var wrong_level := LetterStats.create_item("z", LetterStats.Element.FIRE, 9)
	RunState.letter_inventory.append(wrong_level)
	forge.add_item_to_board(wrong_level)
	check(forge.selected_items.size() == 1, "Click rejects a different level")
	for index: int in [1, 2]:
		forge.add_item_to_board(selected[index])
	check(not forge.forge_button.disabled, "Mixed letter/element trio enables forging")
	check(forge.inventory_grid.get_child_count() == RunState.letter_inventory.size() - 3,
		"Reserved ingredients disappear from loose inventory")
	await _capture("forge")
	forge.queue_free()
	await _frames()
	var bag: EquipmentOverlay = load("res://scenes/ui/equipment_overlay.tscn").instantiate()
	add_child(bag)
	bag._toggle_panel()
	await _frames()
	check(bag.slots_grid.get_child_count() == 26, "Alphabet slots remain available")
	await _capture("bag")
	bag._show_powers()
	await _frames()
	check(bag.powers_grid.get_child_count() == 6, "Owned powers group stacks into cards")
	await _capture("powers")
	bag.queue_free()
	await _frames()
	RunState.pending_victory_enemy = "Tundra Behemoth"
	RunState.pending_victory_gold = 48
	RunState.pending_victory_letter = LetterStats.create_item("r", LetterStats.Element.FIRE, 4)
	RunState.pending_relic_choices.assign(["ember_pact", "charged_verse", "prismatic_refrain"])
	var selection: Control = load(ScenePaths.POWER_SELECT).instantiate()
	add_child(selection)
	await _frames()
	await _capture("power-selection")
	selection.queue_free()
	await _frames()
	RunState.word_history.clear()
	var words := {"n": "lantern", "v": "dance", "a": "radiant", "r": "quickly"}
	for pos: String in words:
		RunState.word_history.append({"word": words[pos], "pos": pos,
			"enemy": "Tundra Behemoth", "encounter": RunState.encounter_index})
	var plain_tale := Storyteller.new().generate_for_encounter(RunState.encounter_index)
	var tale: Control = load("res://scenes/post_fight/fight_completion.tscn").instantiate()
	add_child(tale)
	await get_tree().create_timer(0.4).timeout
	check(tale.story_label.get_parsed_text() == plain_tale, "Word highlighting preserves the Mad Lib text")
	check(tale.story_label.text.count("[color=" + tale.WORD_COLOR + "]") == words.size(), "Each submitted word is highlighted once")
	check(get_viewport().get_visible_rect().encloses(tale.get_node("CenterBox/TalePanel").get_global_rect()), "Parchment tale fits the screen")
	await _capture("mad-lib")
	for index: int in range(100):
		RunState.word_history.append({"word": "lantern", "pos": "n",
			"enemy": "Tundra Behemoth", "encounter": RunState.encounter_index})
	tale.story_label.text = Storyteller.new().generate_for_encounter(RunState.encounter_index, tale.WORD_COLOR)
	await _frames()
	check(get_viewport().get_visible_rect().encloses(tale.get_node("CenterBox/TalePanel").get_global_rect()), "Long tales stay inside the parchment frame")
	check(get_viewport().get_visible_rect().encloses(tale.continue_button.get_global_rect()), "Continue stays visible for long tales")
	check(tale.story_label.get_v_scroll_bar().max_value > tale.story_label.get_v_scroll_bar().page, "Long tale scrolls within its reading area")
	tale.queue_free()
	await _frames()
	var rewards: Control = load(ScenePaths.LOOT_DROP).instantiate()
	add_child(rewards)
	await _frames()
	await _capture("rewards")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	rewards._on_reward_input(click)
	rewards._on_reward_input(click)
	await get_tree().create_timer(1.1).timeout
	check(not rewards.busy and rewards.phase == 2, "Single claim completes both reward flights")
	rewards.queue_free()
	await _frames()
	var treasure: Control = load("res://scenes/events/treasure_room.tscn").instantiate()
	add_child(treasure)
	treasure.pending_gold = 40
	treasure.pending_item = LetterStats.create_item("s", LetterStats.Element.WATER, 3)
	treasure.total_rewards = 2
	await treasure._play_reward_flash()
	await treasure._show_loot()
	await _capture("treasure")
	treasure._claim_rewards()
	await get_tree().create_timer(1.1).timeout
	check(not treasure.reward_busy, "Treasure claim finishes both animations")
	treasure.queue_free()
	await _frames()
	print("FORGE + UI: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)


func _test_combinations() -> void:
	var system := ForgeSystem.new()
	for a: int in ForgeSystem.ELEMENTS:
		for b: int in ForgeSystem.ELEMENTS:
			for c: int in ForgeSystem.ELEMENTS:
				# Repeated letters and partially matching elements were rejected before.
				var tiles: Array[LetterStats] = [LetterStats.create_item("a", a, 2),
					LetterStats.create_item("a", b, 2), LetterStats.create_item("b", c, 2)]
				var expected: Array[int] = []
				for element: int in [a, b, c]:
					if not expected.has(element):
						expected.append(element)
				if expected.size() == 3:
					expected = ForgeSystem.ELEMENTS.duplicate()
				check(system.possible_elements(tiles) == expected, "Correct element pool for %s" % str([a, b, c]))
				check(system.can_extend_rule([tiles[0], tiles[1]], tiles[2]), "Any same-level third tile fits")
				for roll: int in range(6):
					var result := system.forge(tiles, "Z")
					check(result != null and result.letter == "z" and result.level == 3,
						"Forging always upgrades and uses the drawn letter")
					check(result != null and expected.has(result.element), "Output uses an allowed element")
	var item := LetterStats.create_item("a", LetterStats.Element.FIRE, 1)
	check(system.forge([item, item, item], "a") == null, "Cannot spend the same object three times")
	check(system.forge([item, null, null], "a") == null, "Null ingredients rejected")
	check(system.forge([item], "a") == null, "Incomplete ingredients rejected")
	check(not system.can_extend_rule([item], LetterStats.create_item("b", item.element, 2)), "Different levels rejected")


func _fixture() -> void:
	RunState.start_new_run()
	RunState.equipped_letters.clear()
	RunState.letter_inventory.clear()
	for index: int in range(18):
		var tile := LetterStats.create_item("abcdefghijklmnopqrstuvwxyz"[index], ForgeSystem.ELEMENTS[index % 6], 1 + index % 4)
		RunState.equipped_letters[tile.letter] = tile
	for index: int in range(20):
		RunState.letter_inventory.append(LetterStats.create_item("abcdefghijklmnopqrstuvwxyz"[index],
			ForgeSystem.ELEMENTS[index % 6], 2 if index < 6 else 1 + index % 4))
	var power_ids: Array[String] = []
	var system := RelicSystem.new()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/relics.json"))
	for id: String in data:
		if not system.relic_info(id).is_empty():
			power_ids.append(id)
		if power_ids.size() == 6:
			break
	RunState.relics.assign(power_ids)
	RunState.relics.append(power_ids[0])


func _frames() -> void:
	for frame: int in range(4):
		await get_tree().process_frame


func _capture(name: String) -> void:
	if capture_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await _frames()
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(capture_dir)
	get_viewport().get_texture().get_image().save_png(capture_dir.path_join(name + ".png"))
