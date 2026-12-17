extends CenterContainer

const Game = preload("res://game.gd")
const LOCALES = ["ca","es","en"]
const PALETTE = ["ff595e","50a6ff","46da93","ffe451","c38aff","ff942e"]
@onready var overview = $Body/Overview
@onready var level = $Body/Options/Level
@onready var language = $Body/Options/Language
@onready var action = $Body/Options/Action
@onready var cue = $Body/Cue
@onready var stimulus = $Body/Stimulus
@onready var choices = $Body/Choices
@onready var summary = $Body/Summary
@onready var progress = $Body/Progress
var game := Game.new()
var running := false
var generation := 0

const UI = preload("res://play/kit.gd")
var heading: Control
var counters: Control
var progress_strip: Control

func _ready():
	_register_odoo()
	preload("res://visuals.gd").apply(self)
	heading = UI.layer($Body/Options,54,0)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.draw.connect(_draw_heading)
	counters = UI.layer($Body,64)
	counters.custom_minimum_size.x = 736
	progress_strip = UI.layer($Body,20,2)
	progress_strip.draw.connect(_draw_progress)
	stimulus.add_theme_stylebox_override("normal",UI.box(Color("1a2a3a"),UI.LINE,22,6))
	stimulus.custom_minimum_size.y = 158
	stimulus.draw.connect(_draw_frame)
	cue.custom_minimum_size.y = 44
	cue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for name_key in Game.LEVELS: level.add_icon_item(preload("res://icons/level.svg"),name_key)
	for title in ["Català","Español","English"]: language.add_icon_item(preload("res://icons/globe.svg"),title)
	level.tooltip_text = "DIFFICULTY"
	language.tooltip_text = "LANGUAGE"
	language.select(maxi(0, LOCALES.find(OS.get_locale_language())))
	language.item_selected.connect(_preview)
	level.item_selected.connect(_preview)
	action.pressed.connect(_toggle)
	for i in Game.COLORS.size():
		var button := Button.new()
		UI.card(button,18)
		button.custom_minimum_size = Vector2(230,62)
		button.add_theme_font_size_override("font_size",20)
		button.text = Game.COLORS[i]
		button.pressed.connect(_answer.bind(i))
		choices.add_child(button)
	_preview()

func _preview(_index = 0):
	TranslationServer.set_locale(LOCALES[language.selected])
	_show_game(false)
	action.text = "START"
	overview.show_page(level.selected)

func _show_game(active: bool):
	overview.visible = !active
	level.visible = not active
	language.visible = not active
	progress.hide()
	summary.hide()
	for control in [heading,progress_strip,counters,choices,cue,stimulus]:
		control.visible = active
	preload("res://visuals.gd").action_style(action, active)

func _toggle():
	generation += 1
	running = !running
	level.disabled = running
	language.disabled = running
	if running:
		_show_game(true)
		game.start(level.selected, LOCALES[language.selected], Time.get_ticks_usec())
		action.text = "FINISH"
		choices.columns = 3 if game.level == 2 else 2
		for button in choices.get_children():
			button.visible = button.get_index() < choices.columns * 2
		_next(generation)
	else:
		var now := Time.get_ticks_usec()
		var data := game.metrics(now)
		game.finish(now)
		_preview()
		if data.total:
			overview.show_page(level.selected, data)

func _update_scores():
	var r := game.results
	UI.metrics(counters,[[UI.STEP,tr("TRIALS"),"%d / %d" % [game.answers.size(),Game.SIZE]],[UI.SCORE,tr("SCORE"),r.correct*10],[UI.HIT,tr("HITS"),r.correct],[UI.MISS,tr("MISSES"),r.incorrect]])
	progress_strip.queue_redraw()

func _draw_heading():
	heading.draw_texture_rect(UI.LOGO,Rect2(0,6,42,42),false,UI.MUTED)
	UI.text(heading,"Color Stroop",55,35,25)
	UI.text(heading,tr(Game.LEVELS[level.selected]),270,34,17,UI.MUTED)

func _draw_progress():
	var pitch := progress_strip.size.x/Game.SIZE
	for i in Game.SIZE:
		var color := UI.MUTED if i<game.answers.size() else UI.LINE
		if i == game.answers.size(): color = UI.INK
		progress_strip.draw_style_box(UI.box(color,color,3),Rect2(i*pitch,7,pitch-5,6))

func _draw_frame():
	# Both sides are identical, irrespective of the word, rule or ink.
	for side in [-1,1]:
		var x: float = stimulus.size.x/2 + side*(stimulus.size.x/2-24)
		for y in [-12,0,12]:
			stimulus.draw_circle(Vector2(x,stimulus.size.y/2+y),2,Color("50657a"))

func _next(token: int):
	var trial: Dictionary = game.trials[game.answers.size()]
	cue.text = trial.rule.to_upper()
	stimulus.text = ""
	UI.clear_feedback(cue)
	_update_scores()
	await get_tree().create_timer(0.85 if game.level == 2 else 0.45).timeout
	if token != generation: return
	stimulus.add_theme_color_override("font_color", Color(PALETTE[trial.ink]))
	stimulus.text = Game.COLORS[trial.word]
	await RenderingServer.frame_post_draw
	if token == generation: game.onset = Time.get_ticks_usec()

func _answer(index: int):
	if game.onset < 0: return
	var correct := game.answer(index, Time.get_ticks_usec())
	if game.answers.size() == Game.SIZE:
		_toggle()
		return
	var token := generation
	stimulus.text = ""
	cue.text = "RIGHT" if correct else "WRONG"
	UI.feedback(cue,correct)
	_update_scores()
	await get_tree().create_timer(0.35).timeout
	if token == generation: _next(token)

var odoo_callback

func _register_odoo():
	if OS.has_feature("web"):
		var browser := JavaScriptBridge.get_interface("window")
		if browser.registerCognitiveSessionFinisher != null:
			odoo_callback = JavaScriptBridge.create_callback(_finish_odoo)
			browser.registerCognitiveSessionFinisher(odoo_callback)

func _finish_odoo(_args: Array):
	if running: _toggle()
