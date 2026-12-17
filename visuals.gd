extends RefCounted

static func box(fill: String, border: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(border)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


static func apply(control: Control) -> void:
	var theme := Theme.new()
	theme.default_font_size = 18
	theme.default_font = preload("res://fonts/DejaVuSans.ttf")
	theme.set_color("font_color", "Label", Color("e4ebf3"))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var fill: String = {"normal": "334657", "hover": "40576b", "pressed": "293c4d", "disabled": "283947"}[state]
		theme.set_stylebox(state, "Button", box(fill, "526779"))
		theme.set_color("font_" + state + "_color", "Button", Color("edf3f8"))
	theme.set_color("font_color", "Button", Color("edf3f8"))
	var focus := box("334657", "a8c8df")
	focus.bg_color.a = 0.0
	focus.set_border_width_all(2)
	theme.set_stylebox("focus", "Button", focus)
	theme.set_stylebox("normal", "LineEdit", box("223340", "526779"))
	theme.set_stylebox("focus", "LineEdit", focus)
	theme.set_color("font_color", "LineEdit", Color("edf3f8"))
	control.theme = theme
	for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		var source: String = "pressed" if state == "hover_pressed" else state
		theme.set_stylebox(state,"OptionButton",theme.get_stylebox(source,"Button"))
	theme.set_constant("h_separation","OptionButton",12)
	theme.set_constant("arrow_margin","OptionButton",16)
	theme.set_constant("h_separation","Button",10)
	for state in ["background","fill"]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("33495c" if state == "background" else "76cbb9")
		bar.set_corner_radius_all(3)
		theme.set_stylebox(state,"ProgressBar",bar)

static func action_style(button: Button, active: bool):
	button.icon = null if active else preload("res://icons/play.svg")
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_constant_override("h_separation",10)
	for state in ["normal","hover","pressed","hover_pressed"]:
		var color_name: String = "font_color" if state == "normal" else "font_" + state + "_color"
		if active:
			button.remove_theme_stylebox_override(state)
			button.remove_theme_color_override(color_name)
		else:
			var fill := "83ddc8" if state == "normal" else ("a1ead9" if state == "hover" else "6ac4b2")
			button.add_theme_stylebox_override(state,box(fill,fill))
			button.add_theme_color_override(color_name,Color("102934"))
