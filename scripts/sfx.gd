extends Node
# Autoload "Sfx" (listed AFTER "Save"). Pooled one-shots, looping music,
# "Music" and "SFX" buses created at runtime, volume and mute control.

signal mute_changed(on: bool)

const SOUNDS := {
	"eat": preload("res://audio/eat.wav"),
	"hurt": preload("res://audio/hurt.wav"),
	"die": preload("res://audio/die.wav"),
	"win": preload("res://audio/win.wav"),
}
# Base level per sound (dB). Tune by ear.
const LEVEL_DB := {
	"eat": -6.0,
	"hurt": -3.0,
	"die": -3.0,
	"win": -4.0,
}
const MUSIC := preload("res://audio/music.wav")
const MUSIC_DB := -10.0   # keep whatever value you chose
const POOL := 10
# Eating in quick succession climbs a C-major pentatonic scale (semitones).
const COMBO_STEPS := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]
const COMBO_WINDOW := 1.2

var players: Array[AudioStreamPlayer] = []
var next := 0
var combo := 0
var combo_left := 0.0
var music: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # keep playing while paused / on game over
	_make_bus("Music")
	_make_bus("SFX")
	_apply_bus("Music", Save.music_vol)
	_apply_bus("SFX", Save.sfx_vol)
	AudioServer.set_bus_mute(0, Save.muted)

	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	music.bus = "Music"
	music.stream = MUSIC
	music.volume_db = MUSIC_DB
	add_child(music)
	music.finished.connect(music.play)   # fallback if the WAV loop flag isn't picked up
	#music.play()

func _process(delta: float) -> void:
	combo_left -= delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		toggle_mute()

# --- settings API (used by the menus) ---

func set_music_volume(v: float) -> void:
	Save.music_vol = v
	_apply_bus("Music", v)
	Save.queue_save()

func set_sfx_volume(v: float) -> void:
	Save.sfx_vol = v
	_apply_bus("SFX", v)
	Save.queue_save()

func set_muted(on: bool) -> void:
	Save.muted = on
	AudioServer.set_bus_mute(0, on)
	mute_changed.emit(on)
	Save.queue_save()

func toggle_mute() -> void:
	set_muted(not Save.muted)

func _make_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, bus_name)
	AudioServer.set_bus_send(i, "Master")

func _apply_bus(bus_name: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(i, v <= 0.001)

# --- playback ---

func play(sound: String, pitch := 1.0, extra_db := 0.0) -> void:
	var p := players[next]
	next = (next + 1) % POOL
	p.stream = SOUNDS[sound]
	p.pitch_scale = pitch * randf_range(0.98, 1.02)
	p.volume_db = LEVEL_DB[sound] + extra_db
	p.play()

func eat() -> void:
	if combo_left > 0.0:
		combo = mini(combo + 1, COMBO_STEPS.size() - 1)
	else:
		combo = 0
	combo_left = COMBO_WINDOW
	play("eat", pow(2.0, COMBO_STEPS[combo] / 12.0))
