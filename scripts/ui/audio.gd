class_name MoonAudio
extends Node

const MUSIC_PATH := "res://assets/audio/music/moonlit-refuge-v2.wav"
const AMBIENCE_PATH := "res://assets/audio/ambience/astral-air-v1.wav"

# Small sounds. Each is a few soft chimes: [[semitones above the cue's own
# note, when it starts], ...]. `select` is for choosing and turning pages,
# which happen most, so it is the quietest; an arrival is the fullest.
const CUES := {
	"tap": {"note": 440.0, "length": 0.10, "level": 0.10, "chimes": [[0, 0.0]], "vary": [0, 2, -3]},
	"select": {"note": 587.33, "length": 0.07, "level": 0.055, "chimes": [[0, 0.0]], "vary": [0, 2, 5, -3]},
	"page": {"note": 329.63, "length": 0.12, "level": 0.06, "chimes": [[0, 0.0], [7, 0.03]], "vary": [0, 2]},
	"merge": {"note": 659.25, "length": 0.16, "level": 0.11, "chimes": [[0, 0.0], [5, 0.05]], "vary": [0, 2, -2]},
	"craft": {"note": 523.25, "length": 0.28, "level": 0.12, "chimes": [[0, 0.0], [4, 0.06], [7, 0.12]], "vary": [0]},
	"place": {"note": 392.0, "length": 0.14, "level": 0.12, "chimes": [[0, 0.0], [12, 0.01]], "vary": [0, -2, 3]},
	"familiar": {"note": 523.25, "length": 0.18, "level": 0.11, "chimes": [[0, 0.0], [4, 0.07]], "vary": [0, 2, -3, 5]},
	"discovery": {"note": 587.33, "length": 0.5, "level": 0.12, "chimes": [[0, 0.0], [5, 0.09], [9, 0.18]], "vary": [0]},
	"arrival": {"note": 440.0, "length": 0.8, "level": 0.12, "chimes": [[0, 0.0], [5, 0.12], [9, 0.24], [12, 0.38]], "vary": [0]}}
# Sounds with more to them than a chime: files, so nothing is worked out at
# the moment they are heard (tools/create_tale_sounds.py).
const SOUNDS := {
	"stone": "res://assets/audio/tales/stone.wav",
	"lantern_bell": "res://assets/audio/tales/lantern_bell.wav",
	"spark_chimes": "res://assets/audio/tales/spark_chimes.wav",
	"hearth_note": "res://assets/audio/tales/hearth_note.wav",
	"moon_echo": "res://assets/audio/tales/moon_echo.wav",
	"water_trill": "res://assets/audio/tales/water_trill.wav",
	"meadow_notes": "res://assets/audio/tales/meadow_notes.wav"}
const RATE := 22050
# The same sound closer together than this is one sound.
const TOO_SOON := 45
# Heard again within this long, a sound steps back a little each time, to a
# floor, and recovers with quiet.
const FAMILIARITY := 1600
const QUIETER_BY := 1.6
const QUIETEST := -8.0

# The voice the newest cue is on. A few voices, so that a small sound does
# not cut a chime short.
var effects: AudioStreamPlayer
var voices: Array = []
# The player's own level for sound effects, in decibels.
var sfx_db := 0.0
# Made once each, then kept: kind and variation to stream.
var made := {}
# The chimes are worked out note by note, the fuller ones long enough to hold
# up the very moment they belong to. So a worker makes them all at the start,
# the longest first; one needed sooner is made there and then.
var making := -1
var made_ahead := {}   # the worker's alone until it has finished
var enough := [false]
var heard := {}
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var last_resident_cue := -1000

func play_resident_cue() -> void:
	var now := Time.get_ticks_msec()
	if now - last_resident_cue < 600: return
	last_resident_cue = now
	play_cue("familiar")

func stop_all() -> void:
	for player in voices + [music, ambience]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	enough[0] = true
	collect(true)
	made.clear()

func _exit_tree() -> void:
	stop_all()

# Static, so that it holds nothing but what it is given.
static func make_ahead(into: Dictionary, stop: Array) -> void:
	var kinds := CUES.keys()
	kinds.sort_custom(func(a: String, b: String) -> bool: return CUES[a].length * CUES[a].chimes.size() > CUES[b].length * CUES[b].chimes.size())
	for kind in kinds:
		for which in CUES[kind].vary.size():
			if stop[0]: return
			into["%s %d" % [kind, which]] = chime(kind, which)

# Takes what the worker made, once it has finished.
func collect(wait: bool = false) -> void:
	if making < 0 or not (wait or WorkerThreadPool.is_task_completed(making)): return
	WorkerThreadPool.wait_for_task_completion(making)
	making = -1
	made.merge(made_ahead)
	made_ahead = {}

func _ready() -> void:
	making = WorkerThreadPool.add_task(make_ahead.bind(made_ahead, enough), false, "Chimes")
	for index in 3:
		var voice := AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)
	effects = voices[0]
	music = AudioStreamPlayer.new()
	ambience = AudioStreamPlayer.new()
	add_child(music)
	add_child(ambience)
	start_loop(music, MUSIC_PATH)
	start_loop(ambience, AMBIENCE_PATH)

func start_loop(player: AudioStreamPlayer, path: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Missing soundscape track: " + path)
		return
	var track := load(path) as AudioStreamWAV
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_begin = 0
	# WAV imports may use QOA/ADPCM; encoded bytes are not decoded samples.
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	player.stream = track
	player.play()

func set_paused(paused: bool) -> void:
	for player in [music, ambience]:
		player.stream_paused = paused
	if paused:
		# A short interface cue should not resume long after its action.
		for voice in voices:
			voice.stop()
			voice.stream = null

func apply_settings(settings: Dictionary) -> void:
	sfx_db = linear_to_db(float(settings.sfx))
	for voice in voices: voice.volume_db = sfx_db
	music.volume_db = linear_to_db(float(settings.music))
	ambience.volume_db = linear_to_db(float(settings.get("ambience", 0.0)))

static func known(kind: String) -> bool:
	return CUES.has(kind) or SOUNDS.has(kind)

# `shade` makes one telling of a sound quieter (below 0) or fuller, in decibels.
func play_cue(kind: String = "tap", shade: float = 0.0) -> void:
	if sfx_db < -70:
		return
	if not known(kind): kind = "tap"
	var now := Time.get_ticks_msec()
	var last: Dictionary = heard.get(kind, {"at": -100000, "times": 0, "which": -1})
	var since: int = now - int(last.at)
	if since < TOO_SOON: return
	var times: int = int(last.times) + 1 if since < FAMILIARITY else 0
	# Steps through its variations, so it is never the same twice running.
	var which: int = posmod(int(last.which) + 1, CUES[kind].vary.size()) if CUES.has(kind) else 0
	heard[kind] = {"at": now, "times": times, "which": which}
	var voice: AudioStreamPlayer = voices[0]
	for other in voices:
		if not other.playing:
			voice = other
			break
		if other.get_playback_position() > voice.get_playback_position(): voice = other
	effects = voice
	voice.stream = cue(kind, which)
	voice.volume_db = sfx_db + maxf(-QUIETER_BY * times, QUIETEST) + shade
	voice.play()

func cue(kind: String, which: int = 0) -> AudioStreamWAV:
	var key := "%s %d" % [kind, which]
	collect()
	if made.has(key): return made[key]
	if SOUNDS.has(kind):
		made[key] = load(SOUNDS[kind])
		return made[key]
	made[key] = chime(kind, which)
	return made[key]

static func chime(kind: String, which: int) -> AudioStreamWAV:
	var shape: Dictionary = CUES[kind]
	var total: int = int(float(shape.length) * RATE)
	var mixed := PackedFloat32Array()
	mixed.resize(total)
	for chime in shape.chimes:
		var frequency: float = float(shape.note) * pow(2.0, (float(chime[0]) + float(shape.vary[which])) / 12.0)
		var start := int(float(chime[1]) * RATE)
		var length: float = float(total - start) / RATE
		for index in range(start, total):
			var time := float(index - start) / RATE
			# A quick, rounded start, then a bell's fall to nothing.
			var envelope := minf(time / 0.006, 1.0) * exp(-time * 3.2 / length) * (1.0 - time / length)
			var tone := sin(TAU * frequency * time) * 0.82 + sin(TAU * frequency * 2.0 * time) * 0.13 * exp(-time * 22.0) + sin(TAU * frequency * 3.01 * time) * 0.05 * exp(-time * 40.0)
			mixed[index] += tone * envelope
	var samples := PackedByteArray()
	samples.resize(total * 2)
	var level: float = float(shape.level) / (1.0 + 0.25 * (shape.chimes.size() - 1))
	for index in total: samples.encode_s16(index * 2, int(clampf(mixed[index] * level, -0.25, 0.25) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	return stream
