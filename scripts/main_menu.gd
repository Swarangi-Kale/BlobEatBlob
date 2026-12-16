extends Node2D
# Root of MainMenu.tscn. Everything is built in code.

const GAME_PATH := "res://scenes/main/Main.tscn"
const UiKit := preload("res://scripts/ui_kit.gd")
const SettingsBox := preload("res://scripts/settings_box.gd")
const BACKGROUND := preload("res://scripts/background.gd")
const NPC_SCENE := preload("res://scenes/npcs/NpcBlob.tscn")

var play_btn: Button

func _ready() -> void:
	var bg := Node2D.new()
	bg.set_script(BACKGROUND)
	add_child(bg)
	_spawn_decor_blobs()
	_build_ui()

func _spawn_decor_blobs() -> void:
	for i in 14:
		var npc = NPC_SCENE.instantiate()
		var size := randi_range(1, 14)
		npc.size = size
		npc.radius = Arena.radius_for(size)
		npc.color = Color.from_hsv(randf(), 0.6, 1.0)
		npc.speed = randf_range(30.0, 70.0)
		npc.position = Vector2(
			randf_range(60.0, Arena.SIZE.x - 60.0),
			randf_range(60.0, Arena.SIZE.y - 60.0))
		add_child(npc)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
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

	box.add_child(UiKit.make_label("Blob Eat Blob", 58, Color(1.0, 0.6, 0.85)))
	box.add_child(UiKit.make_label("Eat smaller blobs. Don't get eaten.", 20, Color(1, 1, 1, 0.85)))

	play_btn = UiKit.make_button("Play")
	play_btn.pressed.connect(_play)
	box.add_child(play_btn)

	box.add_child(UiKit.make_label(_stats_text(), 20, Color(1.0, 0.9, 0.5)))
	box.add_child(UiKit.make_label(
		"Move: WASD / arrows     Pause: Esc or P     Mute: M\n" +
		"Reach size 60 to win. Spikes cost you size; bigger blobs end the run.",
		17, Color(1, 1, 1, 0.75)))
	box.add_child(SettingsBox.new())

	if not OS.has_feature("web"):
		var quit := UiKit.make_button("Quit", UiKit.SECONDARY)
		quit.pressed.connect(get_tree().quit)
		box.add_child(quit)
	play_btn.call_deferred("grab_focus")

func _stats_text() -> String:
	if Save.runs == 0:
		return "No runs yet - go eat something!"
	var s := "Best size %.1f" % Save.best_size
	if Save.best_time > 0.0:
		s += "    Fastest win %s" % Save.fmt_time(Save.best_time)
	s += "    Wins %d" % Save.wins
	return s

func _play() -> void:
	get_tree().change_scene_to_file(GAME_PATH)
