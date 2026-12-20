extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		printerr("FAIL: ",message)
		failures += 1

func run() -> void:
	var audio := MoonAudio.new()
	root.add_child(audio)
	await process_frame
	var players: Array[AudioStreamPlayer] = [audio.music,audio.ambience]
	for player in players:
		var stream := player.stream as AudioStreamWAV
		check(stream != null,"both replaceable soundscape streams load")
		if stream == null: continue
		check(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_begin == 0 and stream.loop_end == roundi(stream.get_length()*stream.mix_rate),"compressed loops span decoded samples, not bytes")
		player.seek(stream.get_length()*0.6)
	await create_timer(0.2).timeout
	for player in players:
		check(player.playing and player.get_playback_position() > player.stream.get_length()*0.5,"both later track sections actually play")
	check(audio.music.stream != audio.ambience.stream,"ambience is not baked into or aliased to music")
	audio.apply_settings({"music":0.5,"ambience":0.5,"sfx":0.5})
	audio.play_cue("merge")
	audio.set_paused(true)
	var positions := [audio.music.get_playback_position(),audio.ambience.get_playback_position()]
	await create_timer(0.2).timeout
	for index in players.size():
		check(absf(players[index].get_playback_position()-positions[index]) < 0.05,"both loops stay paused")
	check(not audio.effects.playing and audio.effects.stream == null,"pause discards short cues instead of replaying them later")
	audio.set_paused(false)
	await create_timer(0.2).timeout
	for index in players.size():
		check(players[index].get_playback_position() > positions[index],"both loops resume advancing")
		players[index].seek(players[index].stream.get_length()-0.1)
	await create_timer(0.4).timeout
	for player in players:
		check(player.playing and player.get_playback_position() >= 0.0 and player.get_playback_position() < 1.0,"each full track wraps and continues")
		var stream := player.stream as AudioStreamWAV
		print("SOUNDSCAPE PLAYBACK: ",stream.resource_path,"; format ",stream.format,"; frames ",stream.loop_end,"; wrap ",player.get_playback_position())
	var unique: Array[int] = []
	for kind in MoonAudio.CUES:
		audio.play_cue(kind)
		var stream := audio.effects.stream as AudioStreamWAV
		check(stream != null and stream.format == AudioStreamWAV.FORMAT_16_BITS and not stream.stereo and stream.mix_rate == 22050,"valid original PCM cue: "+kind)
		if stream == null: continue
		var peak := 0
		for index in range(0,stream.data.size(),2):
			var sample := int(stream.data[index]) | (int(stream.data[index+1]) << 8)
			if sample >= 32768: sample -= 65536
			peak = maxi(peak,absi(sample))
		var signature := hash(stream.data)
		check(signature not in unique and stream.get_length() >= 0.05 and stream.get_length() <= 0.85 and peak > 0 and peak <= 8192,"distinct bounded cue with peak headroom: "+kind)
		unique.append(signature)
	# Choosing is the quietest of them, and an arrival may be the fullest.
	check(MoonAudio.CUES.keys().all(func(kind: String) -> bool: return MoonAudio.CUES[kind].level >= MoonAudio.CUES.select.level),"what happens most is what is quietest")
	# Again and again: never the same twice, quieter each time, to a floor.
	audio.heard.clear()
	var before: AudioStream = null
	var level := 100.0
	for times in 8:
		audio.heard["select"] = {"at": Time.get_ticks_msec() - 200, "times": times, "which": times}
		audio.play_cue("select")
		check(audio.effects.stream != before and audio.effects.volume_db <= level and audio.effects.volume_db >= audio.sfx_db + MoonAudio.QUIETEST - 0.01,"a repeated sound varies and steps back")
		before = audio.effects.stream
		level = audio.effects.volume_db
	check(level < audio.sfx_db - 4.0,"and ends up well behind the music")
	var cue_before := audio.effects
	audio.play_cue("select")
	check(audio.effects == cue_before and audio.effects.stream == before,"two at the same instant are one")
	audio.heard.clear()
	audio.play_cue("select")
	check(absf(audio.effects.volume_db - audio.sfx_db) < 0.01,"after some quiet it is itself again")
	check(audio.cue("craft") == audio.cue("craft"),"a sound is made once and kept")
	# Made ahead by a worker, they are the sounds they would have been.
	var ahead := MoonAudio.new()
	root.add_child(ahead)
	while not WorkerThreadPool.is_task_completed(ahead.making): await process_frame
	ahead.cue("tap")
	var same := true
	var count := 0
	for kind in MoonAudio.CUES:
		for which in MoonAudio.CUES[kind].vary.size():
			count += 1
			same = same and ahead.made.has("%s %d" % [kind,which]) and ahead.cue(kind,which).data == MoonAudio.chime(kind,which).data
	check(ahead.making == -1 and same and ahead.made.size() == count,"every chime is ready before it is needed, and unchanged")
	ahead.free()
	var hasty := MoonAudio.new()
	root.add_child(hasty)
	hasty.play_cue("arrival")
	check(hasty.effects.stream != null and hasty.effects.stream.data == MoonAudio.chime("arrival",0).data,"one needed at once does not wait for the rest")
	hasty.free()
	var started := Time.get_ticks_usec()
	for kind in MoonAudio.CUES:
		for which in MoonAudio.CUES[kind].vary.size(): audio.cue(kind,which)
	print("CUES: made in %d ms in all" % ((Time.get_ticks_usec()-started)/1000))
	for mask in 8:
		var settings := {"music":0.5 if mask&1 else 0.0,"ambience":0.5 if mask&2 else 0.0,"sfx":0.5 if mask&4 else 0.0}
		audio.apply_settings(settings)
		for entry in [[audio.music,"music"],[audio.ambience,"ambience"],[audio.effects,"sfx"]]:
			check(absf(db_to_linear(entry[0].volume_db)-settings[entry[1]]) < 0.0001,"independent music/ambience/SFX mix and mute")
		audio.heard.clear()
		if settings.sfx == 0.0:
			var previous := audio.effects.stream
			audio.play_cue("craft")
			check(audio.effects.stream == previous,"muted cue allocates no replacement stream")
	audio.apply_settings({"music":0.5,"sfx":0.5})
	check(db_to_linear(audio.ambience.volume_db) == 0.0,"legacy two-channel settings keep new ambience silent")
	before = null
	audio.stop_all()
	await create_timer(0.35).timeout
	for player in [audio.music,audio.ambience,audio.effects]:
		check(not player.playing and player.stream == null,"shutdown releases every channel")
	print("AUDIO CHECK: %d checks; %d failures; two decoded loops, six cues, eight independent mix combinations, pause/resume and shutdown" % [checks,failures])
	audio.queue_free()
	await process_frame
	quit(1 if failures else 0)
