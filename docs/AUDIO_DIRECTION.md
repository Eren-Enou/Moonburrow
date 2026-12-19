# Moonburrow audio direction and production conventions

December19 technical art supplied no audio asset,mix or listening changes. The isolated domain compile uses the unchanged MoonAudio class without starting audio playback. Independent volume controls and human/device audio acceptance remain as previously recorded. [Art scope](art-review/production-2026-12-19/REPORT.md).

December 17 technical art audit: [department state](TECHNICAL_ART_DEPARTMENT_STATUS.md). No audio assets, mix controls or audio acceptance changed. Selene CPU rendering and static art validation supply no new listening evidence.

All current music, SFX and direction approvals are **provisional for development/integration**, not final release approval. Make routine creative choices autonomously within Moonburrow's established mood. Evaluate the whole game through play, then refine the mix and assets after physical Android testing.

The musical identity is a gentle, dark celestial refuge: slow minor-key phrases, delicate music-box tones, restrained organ warmth and breathing space. Audio should reward an action without urgency, guilt, startling peaks or a wall of overlapping effects. Avoid recognizable borrowed melodies or unlicensed samples. Sound and animation never delay saving or gameplay.

## Current implementation

`scripts/ui/audio.gd` owns independent music, ambience and SFX AudioStreamPlayers and their volume settings. `MoonAudio.MUSIC_PATH` centrally selects the replaceable score. Music uses an original 80-second Moonlit Refuge candidate: 32 bars of 3/4 at 72 BPM, music-box/organ/plucked/bass synthesis with a contrasting middle and returning melody. `tools/create_sanctuary_music.py` preserves its explicit note/chord events, envelopes and circular delay/release parameters; v1 WAV and `tools/create_music.py` remain archived. Exact source hash, signal analysis and provisional direction feedback are in audio_candidates.json.

Six distinct original synthesized cues cover interface, merge, craft, discovery, placement and familiar interaction. Their frequencies, durations, harmonics and envelopes remain in the audio module. They use no external samples. Source and notices are version controlled; runtime has no network/audio generation service dependency.

Ambience now uses the centrally replaceable `MoonAudio.AMBIENCE_PATH`: original `astral-air-v1.wav`, 24 seconds of deterministic periodic filtered noise. `tools/create_ambience.py` preserves seed 25122026, 85/1100 Hz filters, periodic gain and 22050 Hz mono 16 synthesis; no external samples. Peak −17.721 dBFS, RMS −31.477 dBFS, zero DC and join delta 812 PCM versus ordinary step RMS 541.747 are numerical source measurements, not listening approval. Source WAV/import metadata and provenance remain tracked.

All three controls are independent. Fresh games default ambience to 0.25; existing schema-1 saves missing it load silently at 0.0 without rewriting the file. The next meaningful save adds the field and preserves the original backup. Present malformed levels remain invalid. Both loops pause/resume together, short cues are discarded during suspension, and shutdown releases all players.

## Formats, loops and levels

Current PCM sources use 22050 Hz mono 16 WAV; Godot imports the score as QOA. Retain uncompressed source WAV and import metadata. Do not infer sample count from compressed data byte size: loop_end is rounded decoded duration × sample rate. The previous PCM-byte assumption truncated the v1 track and is covered by a playback regression.

The v2 renderer carries finite releases and three quiet delay taps across the loop boundary, without a global fade. It begins near a zero crossing. Source peak is −13.151 dBFS and RMS −25.934 dBFS before player volume; these are measurements, not loudness/quality approval. Cue headroom, distinct samples, independent mute, full-track wrap and graceful shutdown are tested. Both loops pause with the application. Native Home/resume preserved process and save; actual phone listening, external audio interruptions and tactile quality remain unverified.

Keep source/generation parameters replaceable without modifying crafting, discovery, economy or save IDs. If audio becomes data-driven beyond the current central path, validate references explicitly and keep the audio module as the playback owner. Preserve notices and source provenance with each integration. See ART_DIRECTION.md for the shared provisional policy and TESTING.md for executed checks.

## Play and device review

Listen at the default mix and at independent channel settings, with rapid merges/crafting, navigation, full-room interactions, several music loops and pause/resume. Check quiet phone speakers and headphones for harsh transients, repeat fatigue, masking of cues, loop gaps/clicks and excessive ambience. Verify sliders persist and one mute cannot change another channel. Record actual model/OS/build/results on the identified 4 GB / 64 GB phone; source waveform checks and Windows playback do not prove Android listening/performance quality.

## Proposed expansion audio

Retain the original procedural waltz/ambience/cues and three working independent levels. Additional woodland/chamber/dream or studio music is conditional on a useful room/activity and human listening, not a track quota. Resident sounds should initially respect SFX mute plus per-resident sound/hide controls and a shared burst budget; add another bus only if review shows it helps. Pause/cancel with scene/app lifecycle and reduced sensory intensity.

Any cockatiel chirp is original synthesis or appropriately licensed audio, never an inferred/imitation recording of the individual pet. Its sound/motion/introduction preview is part of the separate approval gate. No bird sound or invitation becomes live in the gift through a general music/art integration approval.
