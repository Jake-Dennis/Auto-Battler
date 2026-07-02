# gear_item.gd - Simple gear with HP, ATK, DEF, and an equipment slot
class_name GearItem

var item_name: String
var rarity: String         # Common / Magic / Rare / Epic
var color: Color
var slot: String           # head / chest / weapon / accessory / feet
var bonuses: Dictionary = {}  # {"hp": 25, "atk": 5, "def": 3}

const RARITY_COLORS = {
	"Common": Color(0.7, 0.7, 0.7),
	"Magic": Color(0.3, 0.6, 1.0),
	"Rare": Color(1.0, 0.8, 0.2),
	"Epic": Color(0.8, 0.3, 1.0),
}

const RARITY_WEIGHTS = {"Common": 50, "Magic": 30, "Rare": 15, "Epic": 5}

const PREFIXES = [
	"Sturdy", "Swift", "Sharp", "Mighty", "Guarded", "Vicious",
	"Blessed", "Ancient", "Crystal", "Iron", "Shadow", "Flame",
	"Frost", "Storm", "Bone", "Steel", "Venom", "Savage"
]

# Suffix → slot mapping
const SUFFIX_SLOTS = {
	"Helm": "head", "Crown": "head",
	"Pauldron": "chest", "Cape": "chest",
	"Bracer": "weapon", "Blade": "weapon",
	"Ring": "accessory", "Amulet": "accessory", "Talisman": "accessory", "Signet": "accessory", "Belt": "accessory",
	"Boots": "feet", "Greaves": "feet",
}

const SUFFIX_LIST = [
	"Helm", "Crown",
	"Pauldron", "Cape",
	"Bracer", "Blade",
	"Ring", "Amulet", "Talisman", "Signet", "Belt",
	"Boots", "Greaves",
]

const SLOT_LABELS = {
	"head": "Head", "chest": "Chest", "weapon": "Weapon",
	"accessory": "Accessory", "feet": "Feet"
}

# Bonus ranges per rarity
const BONUS_RANGES = {
	"Common": { "hp": [8, 20], "atk": [1, 3], "def": [1, 2] },
	"Magic":  { "hp": [18, 40], "atk": [3, 6], "def": [2, 4] },
	"Rare":   { "hp": [35, 70], "atk": [5, 10], "def": [4, 7] },
	"Epic":   { "hp": [60, 120], "atk": [8, 16], "def": [6, 12] },
}

const STAT_COUNT = { "Common": [1, 1], "Magic": [1, 2], "Rare": [2, 2], "Epic": [2, 3] }


static func generate_random() -> GearItem:
	var item = GearItem.new()
	item.rarity = roll_rarity()
	item.color = RARITY_COLORS.get(item.rarity, Color.WHITE)

	# Pick a suffix (determines slot) and a prefix (adjective)
	var suffix = SUFFIX_LIST.pick_random()
	item.slot = SUFFIX_SLOTS[suffix]
	item.item_name = PREFIXES.pick_random() + " " + suffix

	item.roll_bonuses()
	return item


static func roll_rarity() -> String:
	var total = 0
	for w in RARITY_WEIGHTS.values():
		total += w
	var roll = randi() % total
	var accumulated = 0
	for r in RARITY_WEIGHTS.keys():
		accumulated += RARITY_WEIGHTS[r]
		if roll < accumulated:
			return r
	return "Common"


func roll_bonuses():
	var count_range = STAT_COUNT.get(rarity, [1, 1])
	var count = count_range[0] + (randi() % (count_range[1] - count_range[0] + 1))
	var ranges = BONUS_RANGES.get(rarity, {})
	var possible_stats = ranges.keys()
	possible_stats.shuffle()

	for i in range(min(count, possible_stats.size())):
		var stat = possible_stats[i]
		var range_vals = ranges[stat]
		var val = range_vals[0] + (randi() % (range_vals[1] - range_vals[0] + 1))
		bonuses[stat] = val


func get_bonus_description() -> String:
	var lines: Array[String] = []
	for stat in bonuses:
		var val = bonuses[stat]
		match stat:
			"hp": lines.append("+%d HP" % val)
			"atk": lines.append("+%d ATK" % val)
			"def": lines.append("+%d DEF" % val)
	return "\n".join(lines)
