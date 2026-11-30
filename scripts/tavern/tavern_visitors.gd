class_name TavernVisitors
extends RefCounted
## A shop-phase roster with fixed, one-time gifts. Does not modify old archives.
const Balance := preload("res://data/balance/tuning.gd")


static func create_roster() -> Array[Dictionary]:
	var visitors: Array[Dictionary] = []
	var records := RunArchive.new().entries()
	records.shuffle()
	var highest := 1
	var owned := RunState.combat_letters().duplicate()
	owned.append_array(RunState.letter_inventory)
	for tile: LetterStats in owned:
		highest = maxi(highest, tile.level)
	# Prefer different past runs, rather than filling the room from a single run.
	for run: Dictionary in records:
		if run.equipped_letters.is_empty():
			continue
		var saved: Dictionary = run.equipped_letters.pick_random().duplicate(true)
		var stats := RunArchive.letter_from_record(saved)
		visitors.append(_visitor(stats, {"run": run, "tile": saved, "stats": stats}, String(saved.get("cosmetic", "")), highest))
		if visitors.size() == Balance.TAVERN_VISITOR_COUNT:
			return visitors
	while visitors.size() < Balance.TAVERN_VISITOR_COUNT:
		var letters := "abcdefghijklmnopqrstuvwxyz"
		for visitor: Dictionary in visitors:
			letters = letters.replace(visitor.stats.letter, "")
		var character := letters.substr(randi_range(0, letters.length() - 1), 1)
		var stats := LetterStats.create_item(character, randi_range(0, LetterStats.Element.size() - 1), randi_range(1, highest))
		var cosmetic: String = PlayerProfile.COSMETIC_RESOURCES.keys().pick_random()
		visitors.append(_visitor(stats, {}, cosmetic, highest))
	return visitors


static func _visitor(stats: LetterStats, archived: Dictionary, cosmetic: String, highest: int) -> Dictionary:
	var gift: Dictionary
	if randf() < Balance.TAVERN_VISITOR_TILE_CHANCE:
		var item := stats.duplicate(true) as LetterStats
		item.level = maxi(1, mini(highest, stats.level - Balance.TAVERN_VISITOR_LEVEL_LOSS))
		gift = {"kind": "tile", "tile": item}
	else:
		gift = {"kind": "gold", "amount": randi_range(Balance.TAVERN_VISITOR_GOLD_MIN, Balance.TAVERN_VISITOR_GOLD_MAX)}
	return {"stats": stats, "archived": archived, "cosmetic": cosmetic, "gift": gift, "claimed": false}


static func claim(visitor: Dictionary) -> Dictionary:
	if visitor.is_empty() or visitor.claimed:
		return {}
	# Mark first: inventory/gold signals cannot re-enter and duplicate the gift.
	visitor.claimed = true
	var gift: Dictionary = visitor.gift
	if gift.kind == "gold":
		RunState.add_gold(int(gift.amount))
	else:
		RunState.add_letter_item(gift.tile.duplicate(true) as LetterStats)
	return gift


static func gift_text(visitor: Dictionary) -> String:
	var gift: Dictionary = visitor.gift
	if gift.kind == "gold":
		return "%d gold" % int(gift.amount)
	var tile: LetterStats = gift.tile
	return "%s · %s · Level %d" % [tile.letter.to_upper(), tile.element_name_text(), tile.level]
