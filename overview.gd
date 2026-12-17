extends Control

const Visuals = preload("res://visuals.gd")
const ART = preload("res://icons/conflict.svg")
const BRAIN = preload("res://icons/brain.svg")
const ARROW = preload("res://icons/arrow.svg")
const METRICS = [preload("res://icons/check.svg"), preload("res://icons/error.svg"),
	preload("res://icons/score.svg"), preload("res://icons/clock.svg")]
const MINT = Color("83ddc8")
const MUTED = Color("adc1d2")
const WHITE = Color("f1f6fc")
const BLUE = Color("75b9f1")
const CORAL = Color("f1aca8")
var level := 0
var result := {}

func show_page(index: int, data := {}):
	level = index
	result = data
	queue_redraw()

func label(key: String, x: float, y: float, px: int, color := WHITE, width := -1):
	var align := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(get_theme_default_font(),Vector2(x,y),tr(key),align,width,px,color)

func icon(texture: Texture2D, x: float, y: float, color: Color):
	draw_texture(texture, Vector2(x,y),color)

func _draw():
	if result.is_empty():
		_intro()
	else:
		_results()

func _intro():
	icon(BRAIN, 0, 12, MINT)
	label("TRAIN",32,30,17,MINT)
	label("Color Stroop",0,91,49)
	var instructions := tr("SWITCH" if level == 2 else "GUIDE")
	draw_multiline_string(get_theme_default_font(),Vector2(2,133),instructions,
		HORIZONTAL_ALIGNMENT_LEFT,395,19,-1,MUTED)
	draw_texture_rect(ART,Rect2(508,0,228,160),false)
	draw_style_box(Visuals.box("1c3041","354c5f"),Rect2(0,193,736,122))
	label("EXAMPLE",0,231,16,MUTED,264)
	label("RED",0,279,32,BLUE,264)
	icon(ARROW,273,243,MINT)
	if level == 2:
		_example(312,198,"INK_LABEL","BLUE")
		_example(516,198,"WORD_LABEL","RED")
	else:
		_example(324,392,"INK","BLUE")

func _example(x: int, width: int, rule: String, answer: String):
	label(rule,x,231,16,MUTED,width)
	var center := x + width / 2.0
	draw_style_box(Visuals.box("223f49","508b89"),Rect2(center-86,244,172,46))
	label(answer,center-86,275,21,WHITE,172)

func _results():
	icon(BRAIN,0,10,MINT)
	label("Color Stroop",32,28,17,MINT)
	label("END",0,85,40)
	draw_style_box(Visuals.box("1c3041","354c5f"),Rect2(0,114,736,201))
	var center := Vector2(115,214)
	draw_arc(center,76,0,TAU,128,Color("3a5164"),7,true)
	if result.correct:
		draw_arc(center,76,-PI/2,-PI/2+TAU*result.accuracy/100,128,MINT,7,true)
	label("%.1f %%" % result.accuracy,15,215,27,WHITE,200)
	label("ACCURACY",15,241,16,MUTED,200)
	draw_line(Vector2(230,144),Vector2(230,285),Color("354c5f"))
	var values := [str(result.correct),str(result.incorrect),str(result.correct*10),"%.0f ms" % result.mean_ms]
	for i in 4:
		var x := 271 + (i%2)*222
		var y := 144 + (i/2)*83
		icon(METRICS[i],x,y,[MINT,CORAL,Color("ead199"),BLUE][i])
		label(["HITS","MISSES","SCORE","TIME"][i],x+32,y+17,16,MUTED)
		label(values[i],x+32,y+51,26)
