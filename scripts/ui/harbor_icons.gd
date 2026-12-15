extends RefCounted

# Shared 24-unit silhouettes. Keep the counter and drag tooltip separate from the art.
const Items = preload("res://scripts/gameplay/items.gd")
const SHAPES := {
	"helmet":["", "M2 11Q2 2 12 1Q22 2 22 11V20L16 23V13H8V23L2 20Z","M10 3H14L13 11H11ZM4 9H20V11H4Z"],
	"platelegs":["","M4 2H20L22 22H14L12 10L10 22H2Z","M5 4H19V6H5ZM5 13L10 14L8 17L4 16ZM14 14L19 13L20 16L16 17Z"],
	"axe":["cf9363","M2 21L14 5L17 8L5 23ZM9 6L15 1L23 8L20 16Z","M12 6L15 3L21 9L20 13Z"],
	"pickaxe":["95b8ce","M2 20L13 7L16 10L5 23ZM3 3Q19 0 22 20L15 11L11 8Z","M8 4Q16 4 19 12L14 7Z"],
	"fishing_pole":["ffc470","M1 21Q9 4 22 1L22 15L20 15V4Q11 9 5 23Z","M18 16H23L21 21Z"],
	"bait":["f38883","M1 14Q4 3 12 9T19 3Q28 13 17 16Q13 17 9 13T6 20Z","M4 13Q6 8 10 11L7 11Z"],
	"feather":["beeae7","M2 22L5 10L9 6L10 10L12 4L22 1L20 10L14 13L19 13L16 16Z","M4 20L17 6L10 16Z"],
	"shrimp":["ffc2ac","M3 5Q17 -2 21 11Q23 21 12 21L6 23L8 16L13 17Q18 12 9 11L1 14L5 9Z","M8 5H11V8H8ZM15 6L12 10L14 11ZM20 12H17V14H20Z"],
	"skills": ["6ddab2","M2 12H7V21H2ZM9 7H15V21H9ZM17 2H22V21H17Z","M3 13H6V15H3ZM10 8H14V10H10ZM18 3H21V5H18Z"],
	"journal": ["eab568","M4 2H21Q24 7 19 8V19Q19 22 16 22H2V17H5V6Z","M8 5H18V7H8ZM8 10H16V12H8ZM8 14H14V16H8Z"],
	"bag": ["cd884b","M8 5Q12 -3 16 5L20 6L23 19L19 22H5L1 19L4 6Z","M5 8H19L17 12H14V15H10V12H7ZM6 17H18V19H6Z"],
	"armor": ["95c8e7","M2 5L8 2Q12 10 16 2L22 5L19 11L21 20L12 23L3 20L5 11Z","M7 7L12 10L17 7L12 16ZM5 17H19V19H5Z"],
	"magic": ["b898fc","M12 1L15 8L23 11L15 14L12 23L9 14L1 11L9 8Z","M12 6L15 11L12 17L9 11ZM18 1H20V5H18ZM3 17H5V21H3Z"],
	"coins": ["eeb648","M2 8Q11 1 22 8V18Q12 24 2 18Z","M4 8Q12 4 20 8Q12 12 4 8ZM4 12Q12 16 20 12V14Q12 18 4 14Z"],
	"ward": ["59cfff","M12 1L22 5L20 15L12 23L4 15L2 5Z","M12 4L12 19L17 14L19 7Z"],
	"frost": ["bda3ff","M12 1L21 12L12 23L3 12Z","M12 4L12 20L7 12Z"],
	"mend": ["63eeb6","M12 22Q-3 11 4 4Q8 1 12 6Q17 1 21 5Q26 11 12 22Z","M11 8H13V11H16V13H13V16H11V13H8V11H11Z"],
	"home": ["ffcf74","M12 1L23 12L12 23L1 12Z","M12 5L18 12H16V17H8V12H6Z"],
	"tinderbox": ["cf8556","M2 10L14 6L22 10V19L10 23L2 18Z","M3 11L10 15L21 11L14 8ZM7 7L12 1L14 3L10 8Z"],
	"log": ["b87743","M2 14L15 3Q23 2 22 11L9 22Q2 23 2 14Z","M4 15Q9 13 9 20Q4 21 4 15ZM8 13L17 5L19 6L10 14Z"],
	"raw_fish": ["68ceef","M2 16Q6 3 17 8L22 3L21 13L17 11Q12 21 2 16Z","M4 15L15 10Q11 17 4 15Z"],
	"cooked_fish": ["ff9053","M2 16Q6 3 17 8L22 3L21 13L17 11Q12 21 2 16Z","M7 11L9 9L11 14L9 16ZM12 9L14 8L16 11L14 13Z"],
	"fishing_net": ["82d3ca","M3 21L9 12Q4 2 16 2Q26 5 20 14L12 15L5 23Z","M10 6L18 13L20 11L12 4ZM10 11L17 4L19 6L12 13Z"],
	"bronze_sword": ["f8aa69","M2 20L7 15L4 11L6 10L9 12L17 3L22 2L21 8L12 15L15 19L13 20L9 17L5 22Z","M10 13L20 4L12 14Z"],
	"copper_ore": ["e88457","M1 15L7 5L16 3L23 14L17 21L6 20Z","M4 14L8 7L15 5L11 12Z"],
	"tin_ore": ["a6bed2","M1 15L7 5L16 3L23 14L17 21L6 20Z","M4 14L8 7L15 5L11 12Z"],
	"bronze_bar": ["e79957","M1 15L5 9L16 5L21 9L23 15L10 20Z","M5 10L15 7L19 9L9 13Z"],
	"air_rune": ["9ddffd","M3 13Q12 -9 21 13Q24 23 12 22Q0 23 3 13Z","M7 15L12 7L17 15L12 12Z"],
	"mind_rune": ["c199fa","M3 13Q12 -9 21 13Q24 23 12 22Q0 23 3 13Z","M6 14L12 9L18 14L12 18Z"],
	"fire_rune": ["ff8167","M3 13Q12 -9 21 13Q24 23 12 22Q0 23 3 13Z","M12 6Q21 18 12 18Q5 18 9 11L11 14Z"]
}
static var cache := {}


static func get_icon(id: String) -> Texture2D:
	if not cache.has(id):
		var key := id
		var tint := ""
		if Items.slot(id):
			key = {"chestplate":"armor","shield":"ward","sword":"bronze_sword"}.get(Items.slot(id),Items.slot(id))
			tint = Items.COLORS[Items.rank(id)-1]
		elif id in Items.LOGS:
			key = "log"
			tint = ["d6ba91","b5723d","90bf79"][Items.LOGS.find(id)]
		elif id in Items.COOKED or id in Items.HEAL:
			key = "raw_fish" if id in Items.COOKED else "cooked_fish"
			if id.ends_with("fish"):
				key = "shrimp"
			tint = {"raw_fish":"f2b5ad","cooked_fish":"ff7956","raw_herring":"76dafa",
				"raw_trout":"83e5ab","cooked_trout":"ffb441","cooked_herring":"dc8865"}[id]
		if not SHAPES.has(key):
			return null
		var art: Array = SHAPES[key].duplicate()
		if tint:
			art[0] = tint
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><path fill="#%s" stroke="#102331" d="%s"/><path fill="#fff3c6" d="%s"/></svg>' % art
		var im := Image.new()
		im.load_svg_from_string(svg, 3.0)
		im.resize(24,24,Image.INTERPOLATE_LANCZOS)
		cache[id] = ImageTexture.create_from_image(im)
	return cache[id]
