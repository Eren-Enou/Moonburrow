class_name MoonAudio
extends Node

const MUSIC_PATH := "res://assets/audio/music/moonlit-refuge-v2.wav"
const AMBIENCE_PATH := "res://assets/audio/ambience/astral-air-v1.wav"

var effects: AudioStreamPlayer
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var last_resident_cue := -1000

func play_resident_cue() -> void:
	var now := Time.get_ticks_msec()
	if now - last_resident_cue < 600: return
	last_resident_cue = now
	play_cue("familiar")

func stop_all() -> void:
	for player in [effects, music, ambience]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null

func _exit_tree() -> void:
	stop_all()

func _ready() -> void:
	effects = AudioStreamPlayer.new()
	music = AudioStreamPlayer.new()
	ambience = AudioStreamPlayer.new()
	add_child(effects)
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
		effects.stop()
		effects.stream = null

func apply_settings(settings: Dictionary) -> void:
	effects.volume_db = linear_to_db(float(settings.sfx))
	music.volume_db = linear_to_db(float(settings.music))
	ambience.volume_db = linear_to_db(float(settings.get("ambience", 0.0)))

func play_cue(kind: String = "tap") -> void:
	if effects.volume_db < -70:
		return
	var frequency: float = {"tap": 440.0, "merge": 660.0, "craft": 784.0, "discovery": 880.0, "place": 392.0, "familiar": 523.25}.get(kind, 520.0)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	var length: float = {"discovery": 0.22, "place": 0.12, "familiar": 0.16}.get(kind, 0.09)
	for i in int(length * 22050):
		var time := float(i) / 22050.0
		var envelope := sin(PI * time / length) * exp(-time * 10.0)
		var tone := sin(TAU * frequency * time)
		if kind == "place":
			tone = tone * 0.8 + sin(TAU * frequency * time * 2.0) * 0.2
		elif kind == "familiar":
			tone = sin(TAU * frequency * time * (1.0 + 0.08 * time / length)) * 0.8 + sin(TAU * frequency * time * 1.5) * 0.2
		var amplitude := tone * envelope * 0.13
		var sample := int(amplitude * 32767)
		samples.append(sample & 255)
		samples.append((sample >> 8) & 255)
	stream.data = samples
	effects.stream = stream
	effects.play()
