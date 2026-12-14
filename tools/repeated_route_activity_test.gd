extends Node
## Exercise successive rooms through the same selection/activation flow as the map.

const Events = preload("res://scripts/encounters/tundra_events.gd")
var failures: int = 0


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	# Keep the harness alive while exercising real map -> event -> map changes.
	get_tree().current_scene = null
	PlayerStats._persistence_enabled = false
	for activity: String in ["ice_fishing", "treasure_chest", "frozen_traveler", "hangman", "lore_room"]:
		_test_repeated_activity(activity)
	for activity: String in ["treasure_chest", "frozen_traveler", "hangman"]:
		_test_repeated_activity(activity, true)
	_test_combat_backgrounds()
	if not WordNet.is_ready:
		await WordNet.loading_finished
	await _test_late_map_transitions()
	print("Repeated route activities: %d failures" % failures)
	get_tree().quit(1 if failures else 0)


func _test_combat_backgrounds() -> void:
	RunState.start_new_run()
	RunState.selected_biome = "tundra"
	# Exercise the actual combat selector without starting combat or its timers.
	var combat: Control = load(ScenePaths.COMBAT).instantiate()
	combat.background = combat.get_node("Background")
	for encounter: int in [1, 6, 7, 8, 12, 13, 100, 1000]:
		RunState.encounter_index = encounter
		combat._randomize_background()
		var backdrop: Texture2D = combat.background.texture
		check(backdrop != null, "Fight %d always has a background" % encounter)
		check(backdrop == combat.tundra_backgrounds[posmod(encounter - 1, combat.tundra_backgrounds.size())],
			"Long expeditions reuse the available Tundra sequence")
	RunState.run_mode = RunState.RunMode.ENDLESS
	RunState.encounter_index = 1000
	for roll: int in range(20):
		combat._randomize_background()
		check(combat.background.texture != null, "Endless retains a valid randomized background")
	combat.free()


func _test_repeated_activity(activity: String, late_run: bool = false) -> void:
	RunState.start_new_run()
	RunState.selected_biome = "tundra"
	RunState.initialize_tundra_route(7319)
	if late_run:
		# Generated expeditions may have more regular fights than the legacy
		# fixed-length run. Fight six is not the boss on these maps.
		RunState.encounter_index = RunState.ENCOUNTERS_PER_RUN + 1
		for encounter: int in range(1, RunState.encounter_index):
			RunState.completed_encounters.append(encounter)
	var first: String = RunState.route_start_key
	check(RunState.select_route_node(first), "Opening fight is selectable")
	RunState.activate_pending_route_node()
	RunState.complete_current_route_node()
	# Give two connected generated rooms the same activity. Keep their graph
	# identities and edges: duplicate activity types must remain separate visits.
	var room: String = String(RunState.route_edges[first][0])
	for visit: int in range(2):
		RunState.route_nodes[room].content_id = activity
		RunState.route_nodes[room].node_type = "letter_reward" if activity == "ice_fishing" else "treasure"
		check(RunState.select_route_node(room), "%s visit %d is selectable" % [activity, visit + 1])
		check(RunState.activate_pending_route_node(), "Selected room activates")
		var begun := false
		match activity:
			"ice_fishing": begun = RunState.begin_fishing_route(room)
			"lore_room": begun = RunState.begin_lore_room(room)
			_: begun = RunState.begin_optional_encounter(activity, room)
		check(begun, "%s visit %d opens instead of stranding the map" % [activity, visit + 1])
		if not begun:
			return
		match activity:
			"ice_fishing":
				check(RunState.choose_fishing_hole(visit), "Each fishing room permits a cast")
				check(not RunState.choose_fishing_hole(2), "One cast per room")
			"lore_room":
				check(RunState.finish_lore_room(), "Each lore room can finish")
			"hangman":
				RunState.optional_encounters[activity] = {"won": false}
			_:
				var progress: Dictionary = Events.progress(activity)
				check(progress.words.is_empty(), "New room starts with fresh puzzle progress")
				progress.words.append("fixture")
				check(not Events.complete(activity, true).is_empty(), "Each event can settle")
				check(Events.complete(activity, true).is_empty(), "Same event cannot settle twice")
		RunState.finish_route_activity()
		check(RunState.route_completed_keys.has(room), "Finished room is completed")
		check(not RunState.select_route_node(room), "Completed room cannot be selected again")
		# A stale room callback must not reopen or reset a completed room.
		check(not RunState._route_key_is_active(room), "Completed room rejects stale activity entry")
		check(RunState.pending_route_activity.is_empty(), "Completion clears pending activity")
		check(RunState.pending_optional_encounter.is_empty(), "Completion clears optional encounter origin")
		room = String(RunState.route_edges[room][0])


func _test_late_map_transitions() -> void:
	RunState.start_new_run()
	RunState.selected_biome = "tundra"
	RunState.initialize_tundra_route(7319)
	var opening: String = RunState.route_start_key
	RunState.select_route_node(opening)
	RunState.activate_pending_route_node()
	RunState.complete_current_route_node()
	var fishing_key: String = String(RunState.route_edges[opening][0])
	var chest_key: String = String(RunState.route_edges[fishing_key][0])
	RunState.route_nodes[fishing_key].content_id = "ice_fishing"
	RunState.route_nodes[fishing_key].node_type = "letter_reward"
	RunState.route_nodes[chest_key].content_id = "treasure_chest"
	RunState.route_nodes[chest_key].node_type = "treasure"
	RunState.encounter_index = RunState.ENCOUNTERS_PER_RUN + 1
	for encounter: int in range(1, RunState.encounter_index):
		if not RunState.completed_encounters.has(encounter):
			RunState.completed_encounters.append(encounter)
	for tutorial_id: String in ["ice_fishing_holes", "ice_fishing_words", "tundra_treasure_chest"]:
		PlayerProfile.mark_session_tutorial_seen(tutorial_id)
	get_tree().change_scene_to_file(ScenePaths.ENCOUNTER_SELECT)
	await _frames()
	_click_room(fishing_key)
	await _frames()
	var fishing: Node = get_tree().current_scene
	check(fishing.scene_file_path == ScenePaths.ICE_FISHING, "Map button opens fishing after six fights")
	if fishing.scene_file_path != ScenePaths.ICE_FISHING:
		return
	fishing.hole_one_button.pressed.emit()
	await _frames()
	check(fishing._state == fishing.FishingState.FISHING, "Fishing challenge starts from hole button")
	fishing._on_word_timer_timeout()
	fishing.return_button.pressed.emit()
	await _frames()
	check(RunState.route_completed_keys.has(fishing_key), "Returning from fishing completes its room")
	_click_room(chest_key)
	await _frames()
	var chest: Node = get_tree().current_scene
	check(chest.scene_file_path == ScenePaths.TUNDRA_EVENT, "Map button opens treasure after six fights")
	if chest.scene_file_path != ScenePaths.TUNDRA_EVENT:
		return
	check(chest.encounter_id == "treasure_chest", "Late event stays open instead of bouncing to blocked map")
	chest.skip.pressed.emit()
	await _frames()
	chest.continue_button.pressed.emit()
	await _frames()
	check(RunState.route_completed_keys.has(chest_key), "Late treasure completes through its actual UI")
	var available: int = 0
	for key: String in RunState.route_nodes:
		if RunState.route_key_available(key):
			available += 1
	check(available > 0, "Next route unlocks after late treasure")


func _click_room(route_key: String) -> void:
	var map: Node = get_tree().current_scene
	for button: Button in map.route_map._buttons:
		var data: Dictionary = map.route_map._button_nodes[button]
		if String(data.get("route_key", "")) == route_key:
			check(not button.disabled, "Room button is enabled: " + route_key)
			button.pressed.emit()
			return
	check(false, "Map contains room button: " + route_key)


func _frames() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

