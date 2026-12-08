# Moonburrow audio direction and production conventions

All current music, SFX and direction approvals are **provisional for development/integration**, not final release approval. Make routine creative choices autonomously within Moonburrow's established mood. Evaluate the whole game through play, then refine the mix and assets after physical Android testing.

The musical identity is a gentle, dark celestial refuge: slow minor-key phrases, delicate music-box tones, restrained organ warmth and breathing space. Audio should reward an action without urgency, guilt, startling peaks or a wall of overlapping effects. Avoid recognizable borrowed melodies or unlicensed samples. Sound and animation never delay saving or gameplay.

## Current implementation

`scripts/ui/audio.gd` owns independent music and SFX AudioStreamPlayers and their volume settings. `MoonAudio.MUSIC_PATH` centrally selects the replaceable score. Music uses an original 80-second Moonlit Refuge candidate: 32 bars of 3/4 at 72 BPM, music-box/organ/plucked/bass synthesis with a contrasting middle and returning melody. `tools/create_sanctuary_music.py` preserves its explicit note/chord events, envelopes and circular delay/release parameters; v1 WAV and `tools/create_music.py` remain archived. Exact source hash, signal analysis and provisional direction feedback are in audio_candidates.json.

Six distinct original synthesized cues cover interface, merge, craft, discovery, placement and familiar interaction. Their frequencies, durations, harmonics and envelopes remain in the audio module. They use no external samples. Source and notices are version controlled; runtime has no network/audio generation service dependency.

**Independent ambience control is required but not yet implemented.** Current UI/save settings expose only music and SFX; do not describe a third channel as working. Next audio slice must introduce a separate ambience player/resource reference and slider, with backward-compatible handling of existing saves, pause/resume/shutdown and independent mute tests. Keep ambience optional and quiet; it must not be baked into the music if the player cannot control it separately.

## Formats, loops and levels

Current PCM sources use 22050Hz mono16 WAV; Godot imports the score as QOA. Retain uncompressed source WAV and import metadata. Do not infer sample count from compressed data byte size: loop_end is rounded decoded duration × sample rate. The previous PCM-byte assumption truncated the v1 track and is covered by a playback regression.

The v2 renderer carries finite releases and three quiet delay taps across the loop boundary, without a global fade. It begins near a zero crossing. Source peak is −13.151dBFS and RMS −25.934dBFS before player volume; these are measurements, not loudness/quality approval. Cue headroom, distinct samples, independent mute, full-track wrap and graceful shutdown are tested. Music pauses with the application; actual Android interruptions and output hardware remain unverified.

Keep source/generation parameters replaceable without modifying crafting, discovery, economy or save IDs. If audio becomes data-driven beyond the current central path, validate references explicitly and keep the audio module as the playback owner. Preserve notices and source provenance with each integration. See ART_DIRECTION.md for the shared provisional policy and TESTING.md for executed checks.

## Play and device review

Listen at the default mix and at independent channel settings, with rapid merges/crafting, navigation, full-room interactions, several music loops and pause/resume. Check quiet phone speakers and headphones for harsh transients, repeat fatigue, masking of cues, loop gaps/clicks and excessive ambience. Verify sliders persist and one mute cannot change another channel. Record actual model/OS/build/results on the identified 4 GB / 64 GB phone; source waveform checks and Windows playback do not prove Android listening/performance quality.
