extends Button

# Original 20-pixel badges. Large shapes and single-pixel highlights stay legible at 2x.
const ART := {
	"Attack": ["b8d8e6","M4 14L14 2H19V7L7 16Z","M6 14L16 3H18L8 14Z","M1 17L5 13L2 10L4 9L11 16L9 18L7 15L3 19Z"],
	"Hitpoints": ["da3931","M2 4H4V2H8L10 5L13 2H17V4H19V10L10 19L1 10V5Z","M3 6L5 4H7V6H5V9H3Z","M5 10H8L10 7L12 12L13 10H16V11H14L12 14L10 10L9 11H5Z"],
	"Mining": ["90aab8","M1 3L7 1L14 5L19 12V18L12 9L6 5Z","M3 3L7 2L13 5L17 12L11 6Z","M1 17L14 3L16 5L3 19Z"],
	"Defence": ["719add","M1 3L10 1L19 3L17 13L10 19L3 13Z","M3 5L9 3V16L5 12Z","M9 4H11V8H15V10H11V15H9V10H5V8H9Z"],
	"Fishing": ["56bddd","M1 13L4 8L9 6L10 3L13 6L16 5L19 1L18 8L20 11L15 10L10 15L4 16Z","M3 14L13 10L9 14Z","M5 10H7V12H5ZM9 15L13 13L12 18Z"],
	"Smithing": ["8996a9","M1 5H19L17 10H14L12 13L16 16V18H5V16L8 13L6 10H4Z","M2 6H18V8H4Z","M8 10H12V11H8ZM7 16H14V17H7Z"],
	"Magic": ["7389ee","M10 0L13 6L20 8L15 12L16 19L10 15L4 19L5 12L0 8L7 6Z","M10 3L11 9L3 8L8 7Z","M10 6L12 10L10 13L8 10Z"],
	"Cooking": ["ab6950","M3 7H17L19 14L16 19H4L1 14Z","M4 9H6L5 14L7 17H5L3 14ZM7 6L6 3L8 0L8 4L9 6ZM12 6L11 3L14 1L13 4L14 6Z","M2 7H18V9H2ZM7 13H13V15H7Z"],
	"Woodcutting": ["4ba24e","M1 9L3 5L6 4L7 1H13L15 5L19 7V12L14 14H5L1 12Z","M3 9L5 6H8V8ZM8 5L9 3H12L13 5Z","M6 19L9 16V13L5 10L9 11L10 7L11 12L15 9L12 14V17L14 19Z"],
	"Firemaking": ["f25722","M1 14L5 8L6 11L9 5L8 0L14 5L15 10L18 7L19 14L15 19H5Z","M7 17L10 12L13 17Z","M4 14L8 12L12 6L12 11L16 14L14 18H6Z"]
}

var level := 1
var current := 1
var badge: ImageTexture


func _init(skill: String) -> void:
	name = skill
	custom_minimum_size = Vector2(78,58)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_NONE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var data: Array = ART[skill]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"><path fill="#%s" stroke="#1b1612" d="%s"/><path fill="#fff7df" d="%s"/><path fill="#efb84e" stroke="#422212" stroke-width=".5" d="%s"/></svg>' % data
	var image := Image.new()
	image.load_svg_from_string(svg)
	badge = ImageTexture.create_from_image(image)
	for state in ["normal","hover","pressed","hover_pressed","focus"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())


func update_values(rank: int, value: int, xp: int, remaining: int) -> void:
	level = rank
	current = value
	var next := "Maximum level" if rank == 99 else "%d XP to level %d" % [remaining, rank+1]
	tooltip_text = "%s  ·  level %d\n%d XP\n%s" % [name,rank,xp,next]
	queue_redraw()


func number(value: int, at: Vector2) -> void:
	var font := get_theme_font("font")
	for offset in [Vector2(1,2),Vector2.ZERO]:
		draw_string(font,at+offset,str(value),HORIZONTAL_ALIGNMENT_CENTER,24,17,Color.BLACK if offset.y else Color("ffeb55"))


func _draw() -> void:
	var frame := Rect2(Vector2.ZERO,size)
	draw_rect(frame,Color("221c16"))
	draw_rect(frame.grow(-1),Color("a08a68") if is_hovered() else Color("867357"))
	draw_rect(Rect2(Vector2(3,3),size-Vector2(4,4)),Color("392e22"))
	draw_rect(frame.grow(-3),Color("71614a") if is_hovered() else Color("564934"))
	var x := size.x-46
	var y := floorf(size.y/2)
	var side := minf(38,x-5)
	draw_texture_rect(badge,Rect2(Vector2(5,y-side/2),Vector2.ONE*side),false)
	draw_line(Vector2(x+5,y+12),Vector2(x+34,y-11),Color("211910"),3)
	draw_line(Vector2(x+5,y+11),Vector2(x+34,y-12),Color("cbba93"),1)
	number(current,Vector2(x-2,y-1))
	number(level,Vector2(x+17,y+16))
