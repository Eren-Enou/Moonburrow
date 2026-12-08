extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var audio := MoonAudio.new()
	root.add_child(audio)
	await process_frame
	var failures := 0
	var unique: Array[int] = []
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
	print("AUDIO CHECK: %d failures; six distinct bounded PCM cues, independent mute and shutdown" % failures)
	audio.queue_free()
	await process_frame
	quit(1 if failures else 0)
