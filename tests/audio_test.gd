extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var audio := MoonAudio.new()
	root.add_child(audio)
	await process_frame
	var failures := 0
	var unique: Array[int] = []
	var music_stream := audio.music.stream as AudioStreamWAV
	if music_stream == null or music_stream.loop_mode != AudioStreamWAV.LOOP_FORWARD or music_stream.loop_begin != 0 or music_stream.loop_end != roundi(music_stream.get_length() * music_stream.mix_rate):
		printerr("FAIL: music loop must span the decoded track, independently of compression")
		failures += 1
	if music_stream != null:
		# Seeking makes this exercise both halves and the boundary without waiting
		# a complete song. It catches an encoded-byte endpoint even in playback.
		audio.music.seek(music_stream.get_length() * 0.6)
		await create_timer(0.2).timeout
		var later_position := audio.music.get_playback_position()
		if not audio.music.playing or later_position < music_stream.get_length() * 0.5:
			printerr("FAIL: music cannot play the later section: ",later_position)
			failures += 1
		audio.music.stream_paused = true
		var paused_position := audio.music.get_playback_position()
		await create_timer(0.2).timeout
		if absf(audio.music.get_playback_position()-paused_position) > 0.05:
			printerr("FAIL: paused music advances")
			failures += 1
		audio.music.stream_paused = false
		await create_timer(0.2).timeout
		if audio.music.get_playback_position() <= paused_position:
			printerr("FAIL: resumed music does not advance")
			failures += 1
		audio.music.seek(music_stream.get_length()-0.1)
		await create_timer(0.4).timeout
		var wrapped_position := audio.music.get_playback_position()
		if not audio.music.playing or wrapped_position < 0.0 or wrapped_position > 1.0:
			printerr("FAIL: music does not wrap and keep playing: ",wrapped_position)
			failures += 1
		print("MUSIC PLAYBACK: format ",music_stream.format,"; ",music_stream.loop_end," decoded frames; later section ",later_position,"s; wrap ",wrapped_position,"s; pause/resume checked")
	audio.apply_settings({"music":0.5,"sfx":0.5})
	for kind in ["tap","merge","craft","discovery","place","familiar"]:
		audio.play_cue(kind)
		var stream := audio.effects.stream as AudioStreamWAV
		if stream == null or stream.format != AudioStreamWAV.FORMAT_16_BITS or stream.stereo or stream.mix_rate != 22050:
			printerr("FAIL: invalid original interaction audio: ",kind)
			failures += 1
			continue
		var hash_value: int = hash(stream.data)
		var duration := stream.get_length()
		var peak := 0
		for index in range(0,stream.data.size(),2):
			var sample := int(stream.data[index]) | (int(stream.data[index+1]) << 8)
			if sample >= 32768: sample -= 65536
			peak = maxi(peak,absi(sample))
		if hash_value in unique or duration < 0.05 or duration > 0.3 or peak < 1 or peak > 8192:
			printerr("FAIL: duplicate, silent, overlong or low-headroom cue: ",kind)
			failures += 1
		unique.append(hash_value)
	var previous := audio.effects.stream
	audio.apply_settings({"music":0.5,"sfx":0.0})
	audio.play_cue("merge")
	if audio.effects.stream != previous or audio.effects.volume_db > -70 or audio.music.volume_db < -10:
		printerr("FAIL: sound mute affects music or allocates another cue")
		failures += 1
	audio.apply_settings({"music":0.0,"sfx":0.5})
	if audio.music.volume_db > -70 or audio.effects.volume_db < -10:
		printerr("FAIL: music mute affects sound-effect volume")
		failures += 1
	audio.stop_all()
	await create_timer(0.1).timeout
	if audio.effects.playing or audio.music.playing or audio.effects.stream != null or audio.music.stream != null:
		printerr("FAIL: audio shutdown retains playback/streams")
		failures += 1
	print("AUDIO CHECK: %d failures; full-track music loop/playback/pause, six distinct bounded PCM cues, independent mute and shutdown" % failures)
	audio.queue_free()
	await process_frame
	quit(1 if failures else 0)
