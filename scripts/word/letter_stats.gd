class_name LetterStats
extends Resource
const Balance = preload("res://data/balance/tuning.gd")
## A letter in the party. Its element determines the damage it contributes,
## and each accepted use from the hand raises its level.

## Every letter has one fixed elemental attunement.
enum Element {
	FIRE,
	LIGHTNING,
	WATER,
	ICE,
	NATURE,
	EARTH,
}

## Existing modifier data remains compatible with the damage rules.
enum Modifier {
	NONE,
	## Doubles this letter's power contribution.
	KEEN,
	## Earns 1 gold when drawn into the hand.
	GILDED,
	## Adds flat bonus power on every use.
	HEAVY,
}

const VOWELS: String = preload("res://data/balance/tuning.gd").LETTER_STATS_VOWELS
const COMMON_CONSONANTS: String = preload("res://data/balance/tuning.gd").LETTER_STATS_COMMON_CONSONANTS
const UNCOMMON_CONSONANTS: String = preload("res://data/balance/tuning.gd").LETTER_STATS_UNCOMMON_CONSONANTS

# Scrabble-style base power for each letter.
const BASE_POWER: Dictionary[String, int] = preload("res://data/balance/tuning.gd").LETTER_STATS_BASE_POWER

# Additional power multiplier gained per level past 1.
const LEVEL_POWER_STEP: float = preload("res://data/balance/tuning.gd").LETTER_STATS_LEVEL_POWER_STEP

@export var letter: String = "a"
@export var level: int = 1
@export var element: Element = Element.FIRE
@export var modifier: Modifier = Modifier.NONE
# Stored on the individual resource, including duplicate letters.
@export var appearance_seed: int = randi_range(0, 2147483647)
## -1 picks a stable feature from appearance_seed; explicit indices allow authoring.
@export_range(-1, 2) var body_feature: int = -1
@export_range(-1, 2) var face_feature: int = -1
## -1 preserves the original class head; 0/1/2 select warrior/healer/rogue heads.
@export_range(-1, 2) var head_archetype: int = -1
@export var accepted_uses: int = 0
@export var best_word: String = ""
@export var best_word_damage: float = 0.0


func record_word_use(word: String, damage: float) -> void:
	accepted_uses += 1
	if best_word.is_empty() or damage > best_word_damage:
		best_word = word.to_upper()
		best_word_damage = maxf(0.0, damage)


func scar_count() -> int:
	return mini(3, int(accepted_uses / 5))


func gear_tier() -> int:
	if level >= 20:
		return 3
	if level >= 10:
		return 2
	if level >= 5:
		return 1
	return 0


func gear_name() -> String:
	return ["Traveler", "Tempered", "Veteran", "Champion"][gear_tier()]


func appearance_color() -> Color:
	return [Color("ffffff"), Color("ffe2bd"), Color("d1e8ff"),
		Color("e0ffd4"), Color("f3d4ff"), Color("ffd6d6")][appearance_seed % 6]


func history_text() -> String:
	var record := "Best word: No words cast yet"
	if not best_word.is_empty():
		record = "Best word: %s · %.1f damage" % [best_word, best_word_damage]
	return "%s\n%d uses · Battle scars: %d\n%s gear · upgrades at levels 5, 10, 20" % [
		record, accepted_uses, scar_count(), gear_name()]



static func create(new_letter: String) -> LetterStats:
	var stats: LetterStats = LetterStats.new()
	stats.letter = new_letter.to_lower()
	if VOWELS.contains(stats.letter):
		stats.element = Element.WATER
	elif COMMON_CONSONANTS.contains(stats.letter):
		stats.element = Element.FIRE
	else:
		stats.element = Element.LIGHTNING
	return stats


## Creates an itemized letter. Unlike legacy deck letters, both element and
## level are explicit item properties and do not need to follow its alphabet
## category.
static func create_item(
	new_letter: String, new_element: int, new_level: int = 1
) -> LetterStats:
	var stats: LetterStats = LetterStats.create(new_letter)
	stats.element = new_element as Element
	stats.level = maxi(1, new_level)
	return stats


## Called once after this letter resolves an accepted use.
func gain_use_level() -> void:
	level += Balance.LETTER_LEVELS_PER_USE


## Power this letter contributes when used in a word.
func power() -> float:
	var base: int = BASE_POWER.get(letter, 1)
	var level_bonus: float = 1.0 + LEVEL_POWER_STEP * float(level - 1)
	var amount: float = float(base) * level_bonus
	if modifier == Modifier.HEAVY:
		amount += Balance.HEAVY_POWER
	if modifier == Modifier.KEEN:
		amount *= Balance.KEEN_MULTIPLIER
	return amount


## Short label such as "R Lv2 Fire" for tooltips and shops.
func describe() -> String:
	var text: String = "%s Lv%d %s" % [
		letter.to_upper(), level, element_name_text()
	]
	if modifier != Modifier.NONE:
		text += " [" + modifier_name_text() + "]"
	return text


func element_name_text() -> String:
	return Element.keys()[element].capitalize()


func effect_text() -> String:
	return "%s damage" % element_name_text()


func throughput_text() -> String:
	var base: int = BASE_POWER.get(letter, 1)
	var level_multiplier: float = 1.0 + LEVEL_POWER_STEP * float(level - 1)
	var element_multiplier := DamageCalculator.elemental_potency_multiplier(
		element_name_text().to_lower()
	)
	var text := "Damage: %d base × %.2f level × %.2f active elemental potency = %.1f %s per use." % [
		base, level_multiplier, element_multiplier,
		power() * element_multiplier, element_name_text(),
	]
	text += " Before word bonuses and enemy affinity."
	if modifier == Modifier.HEAVY:
		text += " Heavy adds +4 before elemental effects."
	elif modifier == Modifier.KEEN:
		text += " Keen doubles the final tile contribution."
	return text


func element_detail_text() -> String:
	var powers := RelicSystem.new()
	match element:
		Element.FIRE:
			var burn := powers.total_effect("fire_burn_ratio")
			return "Fire hits deal direct damage%s." % (
				" and Burn for %.0f%% of that hit" % (burn * 100.0) if burn > 0.0 else ""
			)
		Element.LIGHTNING:
			var echo := powers.total_effect("lightning_echo_chance")
			return "Lightning hits deal direct damage%s." % (
				" with %.0f%% echo chance; echoes can echo again" % (echo * 100.0) if echo > 0.0 else ""
			)
		Element.WATER:
			var heal := powers.total_effect("water_heal_ratio")
			return "Water hits deal direct damage%s." % (
				" and heal %.0f%% of damage" % (heal * 100.0) if heal > 0.0 else ""
			)
		Element.ICE:
			var reduction := powers.total_effect("ice_retaliation_reduction")
			return "Ice hits deal direct damage%s." % (
				" and reduce next retaliation by %d" % int(reduction) if reduction > 0.0 else ""
			)
		Element.NATURE:
			var poison := powers.total_effect("nature_poison_ratio")
			return "Nature hits deal direct damage%s." % (
				" and Poison for %.0f%% of that hit" % (poison * 100.0) if poison > 0.0 else ""
			)
		Element.EARTH:
			var guard := powers.total_effect("earth_guard")
			return "Earth hits deal direct damage%s." % (
				" and grant %d Guard" % int(guard) if guard > 0.0 else ""
			)
	return "Elemental damage shaped by your selected powers."


func information_tooltip() -> String:
	var lines: Array[String] = [
		letter.to_upper(),
		element_name_text().to_upper(),
		"Level: %d" % level,
		"",
		element_detail_text(),
		throughput_text(),
		"",
		"Affected by powers:",
	]
	var power_system: RelicSystem = RelicSystem.new()
	var power_ids: Array[String] = power_system.affecting_power_ids(element)
	if power_ids.is_empty():
		lines.append("• None selected yet")
	else:
		for power_id: String in power_ids:
			var info: Dictionary = power_system.relic_info(power_id)
			lines.append("• %s ×%d" % [
				info.get("name", power_id), RunState.relics.count(power_id)
			])
	return "\n".join(lines)


func modifier_name_text() -> String:
	return Modifier.keys()[modifier].capitalize()
