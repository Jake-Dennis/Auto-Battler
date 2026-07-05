# gear_item.gd - Simple gear with HP, ATK, DEF, and an equipment slot
class_name GearItem

var item_name: String
var rarity: String         # Common / Uncommon / Rare / Epic / Legendary
var color: Color
var slot: String           # See SLOT_ORDER below
var bonuses: Dictionary = {}  # {"hp": 25, "atk": 5, "def": 3}

const RARITY_COLORS = {
	"Common": Color(0.7, 0.7, 0.7),
	"Uncommon": Color(0.3, 0.8, 0.3),
	"Rare": Color(0.3, 0.5, 1.0),
	"Epic": Color(0.8, 0.3, 1.0),
	"Legendary": Color(1.0, 0.7, 0.1),
}

const RARITY_WEIGHTS = {"Common": 35, "Uncommon": 28, "Rare": 20, "Epic": 12, "Legendary": 5}
const RARITY_ORDER = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]

const SLOT_ORDER = [
	"head", "chest", "hands", "legs", "feet",
	"main_hand", "off_hand", "cape", "necklace", "belt",
	"ring1", "ring2", "earring1", "earring2",
]

const SLOT_LABELS = {
	"head": "Head", "chest": "Chest", "hands": "Hands", "legs": "Legs", "feet": "Feet",
	"main_hand": "Main Hand", "off_hand": "Off Hand",
	"cape": "Cape", "necklace": "Necklace", "belt": "Belt",
	"ring1": "Ring 1", "ring2": "Ring 2",
	"earring1": "Earring 1", "earring2": "Earring 2",
}

# Bonus ranges per rarity (buffed 3x for slower combat)
const BONUS_RANGES = {
	"Common":    { "hp": [12, 30], "atk": [3, 6], "def": [2, 4] },
	"Uncommon":  { "hp": [25, 50], "atk": [5, 10], "def": [4, 8] },
	"Rare":      { "hp": [40, 80], "atk": [8, 16], "def": [7, 12] },
	"Epic":      { "hp": [60, 140], "atk": [12, 24], "def": [10, 18] },
	"Legendary": { "hp": [120, 240], "atk": [20, 40], "def": [16, 28] },
}

const STAT_COUNT = {
	"Common": [1, 2], "Uncommon": [2, 3], "Rare": [2, 3],
	"Epic": [2, 4], "Legendary": [3, 4]
}

const CRAFT_COST_SHARDS = {"Common": 1, "Uncommon": 2, "Rare": 3, "Epic": 4, "Legendary": 5}
const CRAFT_COST_GOLD = {"Common": 30, "Uncommon": 60, "Rare": 100, "Epic": 160, "Legendary": 250}

const PREFIXES = [
	"Sturdy", "Swift", "Sharp", "Mighty", "Guarded", "Vicious",
	"Blessed", "Ancient", "Crystal", "Iron", "Shadow", "Flame",
	"Frost", "Storm", "Bone", "Steel", "Venom", "Savage",
	"Royal", "Warden", "Arcane", "Fallen", "Dawn", "Dusk"
]

const SUFFIX_SLOTS = {
	"Blade": "main_hand", "Sword": "main_hand", "Axe": "main_hand",
	"Mace": "main_hand", "Tome": "main_hand", "Dagger": "main_hand", "Bracer": "main_hand",
	"Shield": "off_hand",
	"Helm": "head", "Crown": "head", "Mask": "head",
	"Pauldron": "chest", "Armor": "chest", "Plate": "chest",
	"Gauntlets": "hands", "Grips": "hands",
	"Greaves": "legs", "Leggings": "legs",
	"Boots": "feet", "Sabatons": "feet",
	"Cape": "cape", "Cloak": "cape", "Mantle": "cape",
	"Amulet": "necklace", "Pendant": "necklace",
	"Belt": "belt", "Girdle": "belt", "Sash": "belt",
	"Ring": "ring1", "Band": "ring1",
	"Loop": "ring2", "Seal": "ring2",
	"Stud": "earring1", "Gem": "earring1",
	"Dangle": "earring2", "Hoop": "earring2", "Orb": "earring2",
}

const SUFFIX_LIST = [
	"Blade", "Sword", "Axe", "Mace",
	"Shield", "Tome", "Dagger",
	"Helm", "Crown", "Mask",
	"Pauldron", "Armor", "Plate",
	"Greaves", "Leggings",
	"Gauntlets", "Grips",
	"Boots", "Sabatons",
	"Amulet", "Pendant",
	"Ring", "Band", "Loop", "Seal",
	"Stud", "Gem", "Dangle", "Hoop", "Orb",
	"Cape", "Cloak", "Mantle",
	"Belt", "Girdle", "Sash",
]


static func generate(item_slot: String, item_rarity: String) -> GearItem:
	var item = GearItem.new()
	item.rarity = item_rarity
	item.color = RARITY_COLORS.get(item_rarity, Color.WHITE)
	item.slot = item_slot
	# Pick a suffix that matches this slot
	var matching = []
	for s in SUFFIX_SLOTS:
		if SUFFIX_SLOTS[s] == item_slot:
			matching.append(s)
	var suffix = matching.pick_random() if matching.size() > 0 else item_slot
	item.item_name = PREFIXES.pick_random() + " " + suffix
	item.roll_bonuses()
	return item


static func generate_random() -> GearItem:
	var rar = roll_rarity()
	var sl = SLOT_ORDER.pick_random()
	return generate(sl, rar)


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
