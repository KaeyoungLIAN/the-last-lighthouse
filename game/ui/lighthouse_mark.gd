extends Control
## Engraved marks shared by the keeper's log, instrument panels and sea charts.
enum Kind { SEAL, LOCATION, OIL, HEALTH, COURSE, GAUGE, COVER_FRAME, CHEVRON, BOOK, CAMP, ARENA, CREST }
var kind: Kind = Kind.SEAL
var accent := Color("#dfb77e")
const PEARL := Color("#f5e8c9")
const DEEP := Color("#19363d")
const PATINA := Color("#8eb1a5")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if kind == Kind.SEAL:
		custom_minimum_size = Vector2(90, 65)

func _draw() -> void:
	var c := size * .5
	match kind:
		Kind.SEAL:
			_draw_seal()
		Kind.COVER_FRAME:
			_draw_cover_frame()
		Kind.LOCATION:
			rose(self, c, minf(size.x,size.y)*.43, accent)
		Kind.COURSE:
			var t := PackedVector2Array([c+Vector2(-8,5), c+Vector2(2,1), c+Vector2(8,-7)])
			draw_polyline(t, accent, 1.7, true)
			draw_circle(t[0], 2.4, PATINA)
			draw_circle(t[2], 3.0, DEEP)
			draw_arc(t[2], 2.4, 0, TAU, 16, accent, 1.5, true)
		Kind.BOOK:
			for side in [-1.,1.]:
				draw_colored_polygon(PackedVector2Array([c+Vector2(side,-4),c+Vector2(side*7,-6),c+Vector2(side*7,3),c+Vector2(side,5)]),accent)
		Kind.CAMP:
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-7),c+Vector2(7,5),c+Vector2(-7,5)]),PEARL)
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-1),c+Vector2(3,5),c+Vector2(-3,5)]),DEEP)
		Kind.ARENA, Kind.CREST:
			draw_arc(c,5.5,0,TAU,24,accent,1.4,true)
			if kind == Kind.CREST: draw_circle(c,3.6,accent)
		Kind.HEALTH:
			var heart := PackedVector2Array()
			for delta in [Vector2(-7,-2),Vector2(-5,-5),Vector2(-2,-5),Vector2(0,-3),Vector2(2,-5),Vector2(5,-5),Vector2(7,-2),Vector2(6,1),Vector2(0,7),Vector2(-6,1)]:
				heart.append(c + delta)
			draw_colored_polygon(heart, PATINA)
			draw_line(c+Vector2(-4,0),c+Vector2(-2,-2),PEARL,1,true)
		Kind.OIL:
			draw_polyline(PackedVector2Array([c+Vector2(-4,-4),c+Vector2(-2,-8),c+Vector2(2,-8),c+Vector2(4,-4)]),accent,1.2,true)
			draw_colored_polygon(PackedVector2Array([c+Vector2(-5,-3),c+Vector2(5,-3),c+Vector2(4,5),c+Vector2(-4,5)]),accent)
			draw_line(c+Vector2(-6,-3),c+Vector2(6,-3),PEARL,1.5,true)
			draw_line(c+Vector2(-4,7),c+Vector2(4,7),accent,1.5,true)
			draw_line(c+Vector2(-2,-1),c+Vector2(-2,3),DEEP,1.1,true)
		Kind.GAUGE:
			for i in range(1,10):
				var x := roundf(size.x*i/10.0)
				draw_line(Vector2(x,0),Vector2(x,size.y*(1.0 if i==5 else .55)),Color("#18383bac"),1)
		Kind.CHEVRON:
			var tip := c+Vector2(6,0)
			draw_line(c+Vector2(-7,0),tip,accent,1.5,true)
			draw_polyline(PackedVector2Array([c+Vector2(1,-5),tip,c+Vector2(1,5)]),accent,1.5,true)

static func rose(canvas: CanvasItem, c: Vector2, radius: float, pigment: Color) -> void:
	canvas.draw_arc(c,radius*.67,0,TAU,32,Color(pigment,.67),1,true)
	for i in 4:
		var direction := Vector2.UP.rotated(i*PI*.5)
		var side := direction.orthogonal()*radius*.18
		var end := c+direction*radius*(1.0 if i==0 else .8)
		canvas.draw_colored_polygon(PackedVector2Array([c-side,end,c]),pigment)
		canvas.draw_colored_polygon(PackedVector2Array([c,end,c+side]),PATINA.darkened(.29))
	canvas.draw_circle(c, radius*.11, PEARL)

func _draw_seal() -> void:
	var c := Vector2(32,32)
	draw_circle(c,29,Color("#18363cda"))
	draw_arc(c,28,0,TAU,72,accent,1.3,true)
	draw_arc(c,24.8,0,TAU,72,Color(accent,.57),.85,true)
	for i in 24:
		var n := Vector2.UP.rotated(i*TAU/24)
		draw_line(c+n*25.6,c+n*(28 if i%3==0 else 26.8),accent,1,true)
	draw_colored_polygon(PackedVector2Array([c+Vector2(-3,-5),c+Vector2(3,-5),c+Vector2(6,10),c+Vector2(-6,10)]),PEARL)
	draw_colored_polygon(PackedVector2Array([c+Vector2(-4,2),c+Vector2(4,-1),c+Vector2(4.8,3),c+Vector2(-5,6)]),PATINA.darkened(.21))
	draw_rect(Rect2(c+Vector2(-4,-11),Vector2(8,5)),accent,false,1.4)
	draw_colored_polygon(PackedVector2Array([c+Vector2(-7,-11),c+Vector2(0,-17),c+Vector2(7,-11)]),accent)
	for side in [-1.,1.]:
		draw_line(c+Vector2(side*6,-9),c+Vector2(side*17,-12),Color(accent,.76),1,true)
		draw_line(c+Vector2(side*6,-8),c+Vector2(side*15,-7),Color(accent,.53),1,true)
	for j in 2:
		var line:=PackedVector2Array()
		for i in 16:
			line.append(c+Vector2(-13+i*1.72,13+j*3.0+sin(i*.69+j)*1.12))
		draw_polyline(line,PATINA,1.1,true)
	var right := minf(size.x-2,275)
	draw_line(Vector2(73,37),Vector2(right,37),Color(accent,.58),1,true)
	draw_line(Vector2(74,32),Vector2(116,32),accent,1,true)
	for i in range(0,13):
		var px := 76+i*5
		draw_line(Vector2(px,37),Vector2(px,37+(4 if i%3==0 else 2)),Color(accent,.56),1,true)

func _draw_cover_frame() -> void:
	var inset := 17.0
	for sx in [-1.,1.]:
		for sy in [-1.,1.]:
			var c := Vector2(inset if sx>0 else size.x-inset,inset if sy>0 else size.y-inset)
			var pigment := Color(accent,.63)
			draw_polyline(PackedVector2Array([c+Vector2(sx*34,0),c,c+Vector2(0,sy*32)]),pigment,1,true)
			draw_line(c+Vector2(4*sx,4*sy),c+Vector2(9*sx,4*sy),pigment,1.5,true)
			draw_line(c+Vector2(4*sx,4*sy),c+Vector2(4*sx,9*sy),pigment,1.5,true)
