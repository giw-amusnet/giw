No Beginning voice lines

Each character folder contains MP3 clips and a lines.txt index. Search the
index for the dialogue, scene, or cue ID to find the matching filename.

The filename starts with the cue ID. For example, S01_002 is the second voice
cue in scene S01. Young Daniel's filenames also include "child" and live in
Daniel Reed's folder.

manifest.json is the machine-readable cue list. Join audio_root and a cue's
audio field to get its Godot resource path. The text field holds the exact
spoken text from Story_Script.md, and source_line points into that file.
Recordings from earlier drafts have a null source_line when the corresponding
line has been removed from the current script.
The gain_db field sets the playback trim for each take. The mix closes 80%
of the difference between measured loudness and -20.5 LUFS (-22.5 LUFS for
whispers and echoes), leaving 2.5 dB of peak headroom before the final mix.
After Grandpa's memory, Lily's in-person lines use the standard dialogue level.
Only cues marked exported have an audio file ready to attach.

S19 reuses Daniel's original arrival clip from S01 as directed by the
script. Its manifest entry points to the same file and gives the source cue
in reuse_of. The optional S15 letter voiceover has its own cue.
