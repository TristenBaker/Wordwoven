extends Node
const GUEST := preload("res://scripts/tavern/tavern_letter_guest.gd")
const Balance := preload("res://data/balance/tuning.gd")
var checks := 0
var failures := 0


func _ready() -> void:
	PlayerStats._persistence_enabled = false
	OS.set_environment("WORDWOVEN_RUN_ARCHIVE_DIR", "res://.tmp/tavern/visitors_" + Crypto.new().generate_random_bytes(8).hex_encode())
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)


func _click(room: TavernPanorama, button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = button.get_global_rect().get_center()
	event.pressed = true
	room._input(event)
	event.pressed = false
	room._input(event)


func _run() -> void:
	RunState.start_new_run()
	RunState.use_itemized_letters = true
	RunState.equipped_letters = {"a": LetterStats.create_item("a", LetterStats.Element.WATER, 8)}
	RunState.letter_inventory = []
	var roster := RunState.tavern_visitors_for_shop()
	check(roster.size() == 5, "Five visitors without any saved runs")
	var names := {}
	for visitor: Dictionary in roster:
		check(visitor.archived.is_empty(), "Fabricated visitors have no invented run")
		names[visitor.stats.letter] = true
	check(names.size() == 5, "Fabricated visitors have distinct letters")
	var gold_before := RunState.gold
	roster[0].gift = {"kind": "gold", "amount": 9}
	TavernVisitors.claim(roster[0])
	check(RunState.gold == gold_before + 9 and RunState.gold_earned_this_run == 9, "Money gift updates gold and run earnings")
	check(TavernVisitors.claim(roster[0]).is_empty() and RunState.gold == gold_before + 9, "Money gift cannot be claimed twice")
	check(RunState.tavern_visitors_for_shop()[0].claimed, "Gift claim survives returning to tavern")
	RunState.auto_equip_enabled = true
	RunState.auto_equip_same_element_only = false
	roster[1].gift = {"kind": "tile", "tile": LetterStats.create_item("b", LetterStats.Element.FIRE, 4)}
	TavernVisitors.claim(roster[1])
	check(RunState.equipped_letters.has("b") and RunState.equipped_letters.b.level == 4, "Tile gift uses existing auto-equip behavior")
	check(RunState.has_unseen_inventory_items, "Tile gift marks inventory notification")
	var equipped_count := RunState.equipped_letters.size()
	TavernVisitors.claim(roster[1])
	check(RunState.equipped_letters.size() == equipped_count and RunState.letter_inventory.is_empty(), "Tile gift cannot duplicate")
	RunState.completed_encounters = [1]
	roster = RunState.tavern_visitors_for_shop()
	check(roster.size() == 5 and not roster[0].claimed, "New shop phase renews roster and gifts")
	var hub: Control = load(ScenePaths.TAVERN).instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	check(hub.letter_guests.size() == 5, "Five actors spawned")
	for actor: Node2D in hub.letter_guests:
		actor.set_process(false)
		check(actor.get_parent() == hub.panorama.world, "Visitors move in panorama coordinates")
	var room: TavernPanorama = hub.panorama
	room.set_process(false) # Headless windows have no focus; still test the real hold timer.
	var guest: Node2D = hub.letter_guests[0]
	guest.visitor.gift = {"kind": "gold", "amount": 9}
	gold_before = RunState.gold
	_click(room, guest.info_button)
	check(RunState.gold == gold_before + 9, "Short click collects gift")
	check(get_tree().get_first_node_in_group("tavern_visitor_info") == null, "Short click does not open info")
	_click(room, guest.info_button)
	check(RunState.gold == gold_before + 9, "Repeated short clicks do not farm rewards")
	var held: Node2D = hub.letter_guests[1]
	held.visitor.gift = {"kind": "gold", "amount": 11}
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = held.info_button.get_global_rect().get_center()
	press.pressed = true
	room._input(press)
	var before_hold: Vector2 = held.position
	held._process(0.2)
	check(held.position == before_hold, "Held visitor stops moving")
	await get_tree().create_timer(Balance.TAVERN_VISITOR_HOLD_SECONDS + 0.1).timeout
	var info := get_tree().get_first_node_in_group("tavern_visitor_info") as TavernVisitorInfo
	check(info != null and info.visitor == held.visitor, "Holding opens visitor-specific info before release")
	check(not held.visitor.claimed and RunState.gold == gold_before + 9, "Long click never grants a gift")
	press.pressed = false
	room._input(press)
	check(not held.visitor.claimed, "Release after long click does not collect")
	var camera := room.camera
	room._process(1.0)
	check(room.camera == camera and hub._room_menu_open(), "Info locks camera")
	if info != null:
		info.queue_free()
	await get_tree().process_frame
	var dragged: Node2D = hub.letter_guests[2]
	press.position = dragged.info_button.get_global_rect().get_center()
	press.pressed = true
	room._input(press)
	var token := room._hold_token
	var motion := InputEventMouseMotion.new()
	motion.position = press.position + Vector2(35, 0)
	motion.relative = Vector2(35, 0)
	room._input(motion)
	room._open_held_actor(weakref(dragged.info_button), token)
	press.position = motion.position
	press.pressed = false
	room._input(press)
	check(not dragged.visitor.claimed and get_tree().get_first_node_in_group("tavern_visitor_info") == null, "Dragging cancels gift and hold actions")
	check(room.camera == room._clamp_camera(camera - Vector2(35, 0)), "Dragging on visitor still pans")
	hub.queue_free()
	await get_tree().process_frame
	hub = load(ScenePaths.TAVERN).instantiate()
	add_child(hub)
	await get_tree().process_frame
	check(hub.letter_guest.visitor.claimed and hub.letter_guest._gift_label.text == "Gift claimed", "Re-entering the scene preserves claimed gifts")
	gold_before = RunState.gold
	_click(hub.panorama, hub.letter_guest.info_button)
	check(RunState.gold == gold_before, "Re-entering cannot farm visitor gold")
	hub.queue_free()
	await get_tree().process_frame
	var source := LetterStats.create_item("x", LetterStats.Element.FIRE, 15)
	RunState.equipped_letters = {"x": source}
	PlayerProfile.letter_cosmetics["x"] = "mage"
	RunState.selected_biome = "forest"
	var record := RunArchive.new().record_current(RunScoring.snapshot(true))
	RunState.equipped_letters = {"a": LetterStats.create_item("a", LetterStats.Element.WATER, 8)}
	PlayerProfile.letter_cosmetics["x"] = "rogue"
	RunState.completed_encounters = [1, 2]
	roster = RunState.tavern_visitors_for_shop()
	var archived_count := 0
	for visitor: Dictionary in roster:
		if not visitor.archived.is_empty():
			archived_count += 1
			check(visitor.archived.run.id == record.id and visitor.stats.level == 15, "Archived visitor retains original run and level")
	check(archived_count == 1 and roster.size() == 5, "One archived run supplies one visitor; fabricated letters fill remaining slots")
	var saw_tile := false
	var saw_gold := false
	var valid_gifts := true
	seed(20261120)
	for attempt: int in 30:
		var sample := TavernVisitors._visitor(source, {}, "mage", 8)
		if sample.gift.kind == "tile":
			saw_tile = true
			valid_gifts = valid_gifts and sample.gift.tile.level == 8 and source.level == 15
		else:
			saw_gold = true
			valid_gifts = valid_gifts and sample.gift.amount >= Balance.TAVERN_VISITOR_GOLD_MIN and sample.gift.amount <= Balance.TAVERN_VISITOR_GOLD_MAX
	check(saw_tile and saw_gold and valid_gifts, "Gift rolls include gold and downgraded progress-capped tiles without changing original")
	hub = load(ScenePaths.TAVERN).instantiate()
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	guest = hub.letter_guest
	check(guest.cosmetic == PlayerProfile.cosmetic_resource("mage"), "Returning visitor keeps archived cosmetic")
	for actor: Node2D in hub.letter_guests:
		actor.set_process(false)
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture-visitors="):
			await RenderingServer.frame_post_draw
			check(get_viewport().get_texture().get_image().save_png(argument.get_slice("=", 1)) == OK, "Visitor group preview saved")
	guest._open_information()
	await get_tree().process_frame
	await get_tree().process_frame
	info = get_tree().get_first_node_in_group("tavern_visitor_info") as TavernVisitorInfo
	check(info != null and info.visitor.archived.run.id == record.id, "Info retains run provenance")
	if info != null:
		for argument: String in OS.get_cmdline_user_args():
			if argument.begins_with("--capture-info="):
				await RenderingServer.frame_post_draw
				check(get_viewport().get_texture().get_image().save_png(argument.get_slice("=", 1)) == OK, "Visitor history preview saved")
		for button: Button in info.find_children("*", "Button", true, false):
			if button.text == "View Original Loadout":
				button.pressed.emit()
				break
		await get_tree().process_frame
		var original := get_tree().get_first_node_in_group("run_archive_overlay") as RunArchiveOverlay
		check(original != null and original._record.id == record.id, "History page opens original loadout")
		check(not guest.visitor.claimed, "Viewing history and original loadout never claims a gift")
		check(get_tree().get_first_node_in_group("tavern_visitor_info") == null, "Original loadout replaces history page")
	print("TAVERN VISITORS TEST: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures else 0)
