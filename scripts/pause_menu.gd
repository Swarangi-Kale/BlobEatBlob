extends CanvasLayer
# Child of Main named "PauseMenu". Esc or P toggles. Built entirely in code.

const MENU_PATH := "res://scenes/ui/MainMenu.tscn"
const UiKit := preload("res://scripts/ui_kit.gd")
const SettingsBox := preload("res://scripts/settings_box.gd")

var root: Control
var resume_btn: Button

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	root.visible = false

func _unhandled_input(event: InputEvent) -> void:
	var toggle := event.is_action_pressed("ui_cancel")
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		toggle = true
	if not toggle:
		return
	if root.visible:
		resume()
		get_viewport().set_input_as_handled()
	elif not get_tree().paused:
		var player = get_node_or_null("../PlayerBlob")
		if player and not player.is_dead:
			open()
			get_viewport().set_input_as_handled()

func open() -> void:
	root.visible = true
	get_tree().paused = true
	resume_btn.grab_focus()

func resume() -> void:
	root.visible = false
	get_tree().paused = false

func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func _to_menu() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(MENU_PATH)

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.panel_style())
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)

	box.add_child(UiKit.make_label("Paused", 48, Color(1.0, 0.6, 0.85)))
	resume_btn = UiKit.make_button("Resume")
	resume_btn.pressed.connect(resume)
	box.add_child(resume_btn)
	var restart := UiKit.make_button("Restart", UiKit.SECONDARY)
	restart.pressed.connect(_restart)
	box.add_child(restart)
	var menu := UiKit.make_button("Main menu", UiKit.SECONDARY)
	menu.pressed.connect(_to_menu)
	box.add_child(menu)
	box.add_child(SettingsBox.new())
