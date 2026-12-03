extends Control
## Намальовані векторні іконки (потреби, інструменти будівництва).

var kind := "star"
var bg := Color("5ac85a")
var fg := Color.WHITE
var round_bg := true


static func make(k: String, sz: float, bgc: Color, fgc := Color.WHITE, rb := true) -> Control:
	var ic: Variant = (load("res://scripts/icon.gd") as GDScript).new()
	ic.kind = k
	ic.bg = bgc
	ic.fg = fgc
	ic.round_bg = rb
	ic.custom_minimum_size = Vector2(sz, sz)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic as Control


func _line(a: Vector2, b: Vector2, w: float) -> void:
	draw_line(a, b, fg, w, true)


func _draw() -> void:
	var s := minf(size.x, size.y)
	if s <= 1.0:
		s = minf(custom_minimum_size.x, custom_minimum_size.y)
	var c := size * 0.5
	if round_bg:
		draw_circle(c, s * 0.5, bg)
		draw_arc(c, s * 0.5 - 1.0, 0, TAU, 28, Color(1, 1, 1, 0.9), 2.0, true)
	else:
		draw_rect(Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), bg)
	var u := s / 10.0
	var w := maxf(u * 0.9, 1.6)
	match kind:
		"energy":
			# літера Z
			_line(c + Vector2(-2.4, -2.6) * u, c + Vector2(2.4, -2.6) * u, w)
			_line(c + Vector2(2.4, -2.6) * u, c + Vector2(-2.4, 2.6) * u, w)
			_line(c + Vector2(-2.4, 2.6) * u, c + Vector2(2.4, 2.6) * u, w)
		"hunger":
			# виделка й ніж
			_line(c + Vector2(-1.8, -3.0) * u, c + Vector2(-1.8, 3.2) * u, w)
			_line(c + Vector2(-2.8, -3.0) * u, c + Vector2(-2.8, -0.6) * u, w * 0.7)
			_line(c + Vector2(-0.8, -3.0) * u, c + Vector2(-0.8, -0.6) * u, w * 0.7)
			_line(c + Vector2(-2.8, -0.6) * u, c + Vector2(-0.8, -0.6) * u, w * 0.7)
			_line(c + Vector2(2.0, -3.0) * u, c + Vector2(2.0, 3.2) * u, w)
			draw_colored_polygon(PackedVector2Array([c + Vector2(2.0, -3.0) * u, c + Vector2(3.2, -1.0) * u, c + Vector2(2.0, 0.6) * u]), fg)
		"hygiene":
			var pts := PackedVector2Array([c + Vector2(0, -3.6) * u, c + Vector2(2.6, 0.6) * u, c + Vector2(1.6, 2.8) * u, c + Vector2(-1.6, 2.8) * u, c + Vector2(-2.6, 0.6) * u])
			draw_colored_polygon(pts, fg)
		"fun":
			draw_arc(c, 3.2 * u, 0, TAU, 20, fg, w * 0.8, true)
			draw_circle(c + Vector2(-1.2, -0.9) * u, u * 0.5, fg)
			draw_circle(c + Vector2(1.2, -0.9) * u, u * 0.5, fg)
			draw_arc(c + Vector2(0, 0.2) * u, 1.8 * u, 0.3, PI - 0.3, 10, fg, w * 0.7, true)
		"social":
			draw_circle(c + Vector2(-1.4, -0.8) * u, 2.2 * u, fg)
			draw_circle(c + Vector2(1.6, 1.0) * u, 2.0 * u, Color(fg.r, fg.g, fg.b, 0.7))
		"comfort":
			draw_rect(Rect2(c + Vector2(-3.4, -0.6) * u, Vector2(6.8, 2.6) * u), fg)
			draw_rect(Rect2(c + Vector2(-2.8, -2.8) * u, Vector2(5.6, 2.0) * u), Color(fg.r, fg.g, fg.b, 0.75))
			_line(c + Vector2(-2.8, 2.0) * u, c + Vector2(-2.8, 3.2) * u, w)
			_line(c + Vector2(2.8, 2.0) * u, c + Vector2(2.8, 3.2) * u, w)
		"star":
			var sp := PackedVector2Array()
			for k in 10:
				var r := 3.8 * u if k % 2 == 0 else 1.6 * u
				var a := -PI / 2.0 + float(k) * PI / 5.0
				sp.append(c + Vector2(cos(a), sin(a)) * r)
			draw_colored_polygon(sp, fg)
		"hand":
			for dx in [-2.4, -0.8, 0.8, 2.4]:
				_line(c + Vector2(dx, -3.4) * u, c + Vector2(dx, 0.4) * u, w * 0.8)
			draw_circle(c + Vector2(0, 1.6) * u, 2.8 * u, fg)
		"room":
			draw_rect(Rect2(c + Vector2(-3.4, -3.0) * u, Vector2(6.8, 6.0) * u), fg, false, w)
		"wall":
			draw_rect(Rect2(c + Vector2(-4.0, -1.0) * u, Vector2(8.0, 2.0) * u), fg)
			_line(c + Vector2(-1.0, -1.0) * u, c + Vector2(-1.0, 1.0) * u, 1.0)
		"floor":
			for k in 3:
				_line(c + Vector2(-3.4, -2.4 + 2.4 * float(k)) * u, c + Vector2(3.4, -2.4 + 2.4 * float(k)) * u, w * 0.6)
			for k in 3:
				_line(c + Vector2(-2.4 + 2.4 * float(k), -3.4) * u, c + Vector2(-2.4 + 2.4 * float(k), 3.4) * u, w * 0.6)
		"wallh":
			draw_rect(Rect2(c + Vector2(-3.4, -3.4) * u, Vector2(1.6, 6.8) * u), fg)
			_line(c + Vector2(0.4, -3.0) * u, c + Vector2(0.4, 3.0) * u, w * 0.7)
			_line(c + Vector2(0.4, -3.0) * u, c + Vector2(-0.6, -2.0) * u, w * 0.7)
			_line(c + Vector2(0.4, -3.0) * u, c + Vector2(1.4, -2.0) * u, w * 0.7)
			_line(c + Vector2(0.4, 3.0) * u, c + Vector2(-0.6, 2.0) * u, w * 0.7)
			_line(c + Vector2(0.4, 3.0) * u, c + Vector2(1.4, 2.0) * u, w * 0.7)
		"plat":
			draw_rect(Rect2(c + Vector2(-3.6, 0.4) * u, Vector2(7.2, 2.6) * u), fg)
			draw_rect(Rect2(c + Vector2(-1.8, -1.8) * u, Vector2(5.4, 2.2) * u), fg)
			draw_rect(Rect2(c + Vector2(0.0, -3.6) * u, Vector2(3.6, 1.8) * u), fg)
		"door":
			draw_rect(Rect2(c + Vector2(-2.2, -3.6) * u, Vector2(4.4, 7.2) * u), fg, false, w)
			draw_circle(c + Vector2(1.0, 0.4) * u, u * 0.5, fg)
		"window":
			draw_rect(Rect2(c + Vector2(-3.0, -3.0) * u, Vector2(6.0, 6.0) * u), fg, false, w)
			_line(c + Vector2(0, -3.0) * u, c + Vector2(0, 3.0) * u, w * 0.6)
			_line(c + Vector2(-3.0, 0) * u, c + Vector2(3.0, 0) * u, w * 0.6)
		"column":
			draw_rect(Rect2(c + Vector2(-1.2, -3.0) * u, Vector2(2.4, 6.0) * u), fg)
			draw_rect(Rect2(c + Vector2(-2.4, -3.8) * u, Vector2(4.8, 1.0) * u), fg)
			draw_rect(Rect2(c + Vector2(-2.4, 2.8) * u, Vector2(4.8, 1.0) * u), fg)
		"arch":
			_line(c + Vector2(-2.8, 3.6) * u, c + Vector2(-2.8, -0.4) * u, w)
			_line(c + Vector2(2.8, 3.6) * u, c + Vector2(2.8, -0.4) * u, w)
			draw_arc(c + Vector2(0, -0.4) * u, 2.8 * u, PI, TAU, 14, fg, w, true)
		"paint":
			draw_rect(Rect2(c + Vector2(-3.2, -3.4) * u, Vector2(5.0, 2.8) * u), fg)
			_line(c + Vector2(1.8, -2.0) * u, c + Vector2(3.0, -2.0) * u, w * 0.7)
			_line(c + Vector2(3.0, -2.0) * u, c + Vector2(3.0, 0.4) * u, w * 0.7)
			_line(c + Vector2(3.0, 0.4) * u, c + Vector2(0.0, 0.4) * u, w * 0.7)
			_line(c + Vector2(0.0, 0.4) * u, c + Vector2(0.0, 3.4) * u, w)
		"roof":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-4.2, 0.8) * u, c + Vector2(0, -3.6) * u, c + Vector2(4.2, 0.8) * u]), fg)
			draw_rect(Rect2(c + Vector2(-2.8, 0.8) * u, Vector2(5.6, 2.8) * u), fg)
		"erase":
			_line(c + Vector2(-3.0, -3.0) * u, c + Vector2(3.0, 3.0) * u, w)
			_line(c + Vector2(3.0, -3.0) * u, c + Vector2(-3.0, 3.0) * u, w)
		"undo":
			draw_arc(c + Vector2(0.4, 0.4) * u, 3.0 * u, PI, TAU + 1.2, 16, fg, w, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-3.6, -0.4) * u, c + Vector2(-1.0, -0.4) * u, c + Vector2(-2.6, -3.0) * u]), fg)
		"play":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-2.6, -3.8) * u, c + Vector2(3.8, 0) * u, c + Vector2(-2.6, 3.8) * u]), fg)
		"dots":
			for dx in [-3.0, 0.0, 3.0]:
				draw_circle(c + Vector2(dx, 0) * u, 1.1 * u, fg)
		"plumbob":
			var top := c + Vector2(0, -4.6) * u
			var bot := c + Vector2(0, 4.6) * u
			var lf := c + Vector2(-2.8, 0) * u
			var rt := c + Vector2(2.8, 0) * u
			draw_colored_polygon(PackedVector2Array([top, lf, c + Vector2(0, 0.6) * u]), Color("7be04a"))
			draw_colored_polygon(PackedVector2Array([top, rt, c + Vector2(0, 0.6) * u]), Color("4cbf2a"))
			draw_colored_polygon(PackedVector2Array([bot, lf, c + Vector2(0, 0.6) * u]), Color("3fae25"))
			draw_colored_polygon(PackedVector2Array([bot, rt, c + Vector2(0, 0.6) * u]), Color("2e9418"))
		"mirror":
			draw_rect(Rect2(c + Vector2(-2.6, -3.8) * u, Vector2(5.2, 7.6) * u), fg, false, w)
			_line(c + Vector2(-1.0, 1.6) * u, c + Vector2(1.2, -1.4) * u, w * 0.6)
		"clock":
			draw_arc(c, 3.6 * u, 0, TAU, 20, fg, w, true)
			_line(c, c + Vector2(0, -2.4) * u, w * 0.8)
			_line(c, c + Vector2(1.8, 0.6) * u, w * 0.8)
		"sconce":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-1.4, -3.0) * u, c + Vector2(1.4, -3.0) * u, c + Vector2(2.8, 1.0) * u, c + Vector2(-2.8, 1.0) * u]), fg)
			draw_rect(Rect2(c + Vector2(-0.5, 1.0) * u, Vector2(1.0, 2.6) * u), fg)
		"picture":
			draw_rect(Rect2(c + Vector2(-3.6, -2.8) * u, Vector2(7.2, 5.6) * u), fg, false, w)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-2.6, 1.8) * u, c + Vector2(-0.6, -0.8) * u, c + Vector2(0.8, 1.0) * u, c + Vector2(1.6, 0.0) * u, c + Vector2(2.8, 1.8) * u]), fg)
		"curtain":
			draw_rect(Rect2(c + Vector2(-3.8, -3.6) * u, Vector2(7.6, 0.9) * u), fg)
			draw_rect(Rect2(c + Vector2(-3.4, -2.7) * u, Vector2(2.6, 6.2) * u), fg)
			draw_rect(Rect2(c + Vector2(0.8, -2.7) * u, Vector2(2.6, 6.2) * u), fg)
		"house":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4.0) * u, c + Vector2(4.2, -0.2) * u, c + Vector2(-4.2, -0.2) * u]), fg)
			draw_rect(Rect2(c + Vector2(-3.0, -0.2) * u, Vector2(6.0, 4.0) * u), fg)
			draw_rect(Rect2(c + Vector2(-0.8, 1.4) * u, Vector2(1.6, 2.4) * u), bg if bg.a > 0.5 else Color("3d9bff"))
		"hammer":
			_line(c + Vector2(-3.4, 3.6) * u, c + Vector2(1.0, -1.0) * u, w * 1.1)
			draw_rect(Rect2(c + Vector2(-0.6, -3.6) * u, Vector2(4.6, 2.4) * u), fg)
		"bag":
			draw_rect(Rect2(c + Vector2(-3.4, -1.4) * u, Vector2(6.8, 5.2) * u), fg)
			draw_arc(c + Vector2(0, -1.4) * u, 1.9 * u, PI, TAU, 10, fg, w * 0.8, true)
		"pin":
			draw_circle(c + Vector2(0, -1.0) * u, 2.8 * u, fg)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-2.3, 0.4) * u, c + Vector2(2.3, 0.4) * u, c + Vector2(0, 4.0) * u]), fg)
		"menu":
			for k in 3:
				_line(c + Vector2(-3.2, -2.6 + 2.6 * float(k)) * u, c + Vector2(3.2, -2.6 + 2.6 * float(k)) * u, w)
		"person":
			draw_circle(c + Vector2(0, -2.0) * u, 1.9 * u, fg)
			draw_arc(c + Vector2(0, 4.2) * u, 3.8 * u, PI, TAU, 12, fg, w * 1.4, true)
		"people":
			draw_circle(c + Vector2(-1.8, -1.8) * u, 1.6 * u, fg)
			draw_circle(c + Vector2(2.2, -1.4) * u, 1.4 * u, Color(fg.r, fg.g, fg.b, 0.75))
			draw_arc(c + Vector2(-1.8, 4.0) * u, 3.0 * u, PI, TAU, 10, fg, w * 1.3, true)
			draw_arc(c + Vector2(2.4, 4.0) * u, 2.4 * u, PI, TAU, 10, Color(fg.r, fg.g, fg.b, 0.75), w * 1.2, true)
		"briefcase":
			draw_rect(Rect2(c + Vector2(-3.8, -1.8) * u, Vector2(7.6, 5.4) * u), fg)
			draw_arc(c + Vector2(0, -1.8) * u, 1.6 * u, PI, TAU, 10, fg, w * 0.8, true)
		"plus":
			_line(c + Vector2(-3.0, 0) * u, c + Vector2(3.0, 0) * u, w * 1.2)
			_line(c + Vector2(0, -3.0) * u, c + Vector2(0, 3.0) * u, w * 1.2)
		_:
			draw_circle(c, 2.0 * u, fg)
