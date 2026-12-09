class_name ForgeSystem
extends RefCounted
const Balance = preload("res://data/balance/tuning.gd")
## Any three distinct tiles at one level upgrade; recognition supplies the letter.

const ELEMENTS: Array[int] = [
	LetterStats.Element.FIRE,
	LetterStats.Element.LIGHTNING,
	LetterStats.Element.WATER,
	LetterStats.Element.ICE,
	LetterStats.Element.NATURE,
	LetterStats.Element.EARTH,
]


func rules() -> Array[Dictionary]:
	return Balance.FORGE_RECIPES.duplicate(true)


func matching_rule(items: Array[LetterStats]) -> Dictionary:
	if items.size() != Balance.FORGE_INGREDIENT_COUNT:
		return {}
	var seen: Array[LetterStats] = []
	for item: LetterStats in items:
		if item == null or seen.has(item):
			return {}
		seen.append(item)
	if _all_same_level(items):
		return rules()[0]
	return {}


func can_extend_rule(selected: Array[LetterStats], candidate: LetterStats) -> bool:
	if candidate == null or selected.has(candidate) or selected.size() >= Balance.FORGE_INGREDIENT_COUNT:
		return false
	if selected.is_empty():
		return true
	for item: LetterStats in selected:
		if item.level != candidate.level:
			return false
	if selected.size() == 1:
		return true
	var completed: Array[LetterStats] = selected.duplicate()
	completed.append(candidate)
	return not matching_rule(completed).is_empty()


func next_step_text(selected: Array[LetterStats]) -> String:
	if selected.is_empty():
		return "Choose %d tiles of the same level." % Balance.FORGE_INGREDIENT_COUNT
	if selected.size() < Balance.FORGE_INGREDIENT_COUNT:
		return "%d / %d tiles · Level %d" % [selected.size(), Balance.FORGE_INGREDIENT_COUNT, selected[0].level]
	return "Ready to create a Level %d tile" % (selected[0].level + Balance.FORGE_LEVEL_GAIN)


func forge(items: Array[LetterStats], recognized_letter: String) -> LetterStats:
	var rule: Dictionary = matching_rule(items)
	var letter := recognized_letter.to_lower()
	if rule.is_empty() or letter.length() != 1 or not LetterStats.BASE_POWER.has(letter):
		return null
	var level: int = items[0].level + Balance.FORGE_LEVEL_GAIN
	var element: int = possible_elements(items).pick_random()
	return LetterStats.create_item(letter, element, level)


func possible_elements(items: Array[LetterStats]) -> Array[int]:
	var distinct: Array[int] = []
	for item: LetterStats in items:
		if not distinct.has(item.element):
			distinct.append(item.element)
	# One element stays fixed. A mixed pair chooses equally between its two
	# supplied elements. Three distinct elements can produce any element.
	return ELEMENTS.duplicate() if distinct.size() == Balance.FORGE_INGREDIENT_COUNT else distinct


func _all_same_level(items: Array[LetterStats]) -> bool:
	for item: LetterStats in items:
		if item.level != items[0].level:
			return false
	return true
