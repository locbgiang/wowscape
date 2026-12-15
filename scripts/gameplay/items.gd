extends RefCounted

# Keep the original three IDs so existing bags, loot and bank balances still work.
const LOGS := ["log", "oak_log", "willow_log"]
const COOKED := {"raw_fish":"cooked_fish", "raw_herring":"cooked_herring", "raw_trout":"cooked_trout"}
const HEAL := {"cooked_fish":3, "cooked_herring":5, "cooked_trout":7}
const CATCH := {
	"shrimp": {"tool":"fishing_net", "supply":"", "raw":"raw_fish", "xp":10},
	"herring": {"tool":"fishing_pole", "supply":"bait", "raw":"raw_herring", "xp":20},
	"trout": {"tool":"fishing_pole", "supply":"feather", "raw":"raw_trout", "xp":30},
}
const TOOLS := {"axe":0, "pickaxe":0, "fishing_net":5, "fishing_pole":8, "bait":1, "feather":1}
const USE := {"axe":"Chop ash, oak and willow.", "pickaxe":"Mine copper and tin.",
	"fishing_net":"Catch shrimp.", "fishing_pole":"Use bait for herring or feathers for trout.",
	"bait":"One per herring. Carry a fishing pole.", "feather":"One per trout. Carry a fishing pole."}
const TIERS := ["bronze","iron","steel"]
const COLORS := ["e69a58","aeb6ca","70cffa"]
const PARTS := {"helmet":8, "chestplate":16, "platelegs":12, "shield":8, "sword":10}

static func label(item: String) -> String:
	match item:
		"log": return "Ash Log"
		"raw_fish": return "Raw Shrimp"
		"cooked_fish": return "Cooked Shrimp"
		_: return item.capitalize()


static func slot(item: String) -> String:
	var pair := item.split("_")
	if pair.size() == 2 and pair[0] in TIERS and pair[1] in PARTS:
		return pair[1]
	return ""


static func rank(item: String) -> int:
	return TIERS.find(item.get_slice("_",0)) + 1


static func price(item: String) -> int:
	if item in TOOLS:
		return TOOLS[item]
	var part := slot(item)
	return PARTS[part] * rank(item) if part != "" else -1


static func extras() -> Array:
	var ids := ["air_rune", "mind_rune", "fire_rune", "copper_ore", "tin_ore", "bronze_bar",
		"oak_log","willow_log","raw_herring","cooked_herring","raw_trout","cooked_trout"]
	for tool in TOOLS:
		if tool != "fishing_net":
			ids.append(tool)
	for tier in TIERS:
		for part in PARTS:
			var item: String = tier + "_" + part
			if item != "bronze_sword":
				ids.append(item)
	return ids
