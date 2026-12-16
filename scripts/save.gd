extends Node
# Autoload "Save". Must be listed ABOVE "Sfx" in Project Settings > Globals > Autoload.
# Persists best scores and audio settings to user:// (IndexedDB on web).

const PATH := "user://blob_save.cfg"

var best_size := 0.0
var best_time := 0.0     # fastest win in seconds, 0.0 = no win yet
var wins := 0
var runs := 0
var music_vol := 1.0
var sfx_vol := 1.0
var muted := false

# Current run
var run_time := 0.0
var run_active := false
var peak := 0.0
var last := {}           # result of the most recent finished run

var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 0.6
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	_timer.timeout.connect(save_data)
	add_child(_timer)
	_load()

func _process(delta: float) -> void:
	if run_active:
		run_time += delta   # pausable, so time spent in the pause menu is not counted

func begin_run() -> void:
	run_time = 0.0
	peak = 0.0
	run_active = true
	last = {}

func note_size(s: float) -> void:
	peak = maxf(peak, s)

# Call once when a run ends. Later calls for the same run are ignored.
func submit(final_size: float, won: bool) -> void:
	if not run_active:
		return
	run_active = false
	peak = maxf(peak, final_size)
	runs += 1
	var r := {"won": won, "size": peak, "time": run_time, "new_size": false, "new_time": false}
	if peak > best_size:
		best_size = peak
		r.new_size = true
	if won:
		wins += 1
		if best_time <= 0.0 or run_time < best_time:
			best_time = run_time
			r.new_time = true
	last = r
	save_data()

# Folds the result into the title string shown by the existing GameOver overlay.
func title_for(base: String) -> String:
	if last.is_empty():
		return base
	if last.won:
		if last.new_time:
			return "%s - %s, new record!" % [base, fmt_time(last.time)]
		return "%s - %s (best %s)" % [base, fmt_time(last.time), fmt_time(best_time)]
	if last.new_size:
		return "%s - new best size %.1f!" % [base, best_size]
	return "%s - best size %.1f" % [base, best_size]

func fmt_time(t: float) -> String:
	return "%d:%02d" % [floori(t / 60.0), int(t) % 60]

func queue_save() -> void:
	_timer.start()

func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("scores", "best_size", best_size)
	cfg.set_value("scores", "best_time", best_time)
	cfg.set_value("scores", "wins", wins)
	cfg.set_value("scores", "runs", runs)
	cfg.set_value("audio", "music_vol", music_vol)
	cfg.set_value("audio", "sfx_vol", sfx_vol)
	cfg.set_value("audio", "muted", muted)
	cfg.save(PATH)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	best_size = cfg.get_value("scores", "best_size", 0.0)
	best_time = cfg.get_value("scores", "best_time", 0.0)
	wins = cfg.get_value("scores", "wins", 0)
	runs = cfg.get_value("scores", "runs", 0)
	music_vol = cfg.get_value("audio", "music_vol", 1.0)
	sfx_vol = cfg.get_value("audio", "sfx_vol", 1.0)
	muted = cfg.get_value("audio", "muted", false)
