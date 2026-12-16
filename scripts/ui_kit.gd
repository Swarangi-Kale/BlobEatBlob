extends RefCounted
# Shared UI helpers. Use via:  const UiKit := preload("res://scripts/ui_kit.gd")

const PANEL_BG := Color(0.12, 0.10, 0.25, 0.93)
const ACCENT := Color(0.95, 0.40, 0.72)
const SECONDARY := Color(0.36, 0.40, 0.78)

static func panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL_BG
	s.set_corner_radius_all(28)
	s.set_border_width_all(3)
	s.border_color = Color(1, 1, 1, 0.25)
	s.set_content_margin_all(28)
	return s

static func button_style(color: Color, focused := false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(26)
	s.set_content_margin_all(12)
	if focused:
		s.set_border_width_all(3)
		s.border_color = Color.WHITE
	return s

static func make_button(text: String, color := ACCENT) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 54)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", button_style(color))
	b.add_theme_stylebox_override("hover", button_style(color.lightened(0.15)))
	b.add_theme_stylebox_override("pressed", button_style(color.darkened(0.15)))
	b.add_theme_stylebox_override("focus", button_style(color.lightened(0.15), true))
	return b

static func make_label(text: String, font_size: int, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("outline_size", 6)
	return l
