class_name VoicedStage
extends Stage
## A Stage whose lines are also spoken. line() and say() look the text up in the voice-line manifest
## (assets/audio/voice_lines/manifest.json, cut from Story_Script.md) among the script scenes in `scenes`, play its
## clip and keep the subtitle up until it has been heard. The text is matched without the speaker ("Grandpa: ...")
## or the quotes round Daniel's own words, and without punctuation; a line said twice takes its takes in script order.
## A line with no clip is only a subtitle, timed for reading as in Stage, with a warning in the log.
## In debug builds Space skips the line on screen (the play-through tests use it).
## shortcut: reads the manifest JSON at run time, so an exported game has to include *.json; bake the lookup into a
## resource when we export.

const MANIFEST := "res://assets/audio/voice_lines/manifest.json"
## Seconds a subtitle stays after its clip ends.
const TAIL := 0.3

## Story_Script.md scenes this stage speaks ("S07", "S08").
@export var scenes: PackedStringArray
## Earlier scenes whose takes this stage falls back on for a line `scenes` have no take of: the things Daniel looked at
## on the first visit (props/estate_observations.tscn) are still about the house later.
@export var earlier_scenes: PackedStringArray

var _clips := {}  # spoken text (see _key) -> takes, in script order
var _earlier := {}  # the same, from earlier_scenes
## Plays the current take at its measured dialogue level.
var voice := AudioStreamPlayer.new()
## The audio bus line() and say() speak through (a scene can muffle it).
var bus := &"Dialogue"
## Stops the line's clock and its clip for a moment (the voices behind a door falling silent); the line carries on
## from where it stopped when it's cleared.
var hush := false:
	set(v):
		if hush and not v and _text != "":
			hud.say([_text], maxf(0.5, _left - 0.9))  # its subtitle may have gone meanwhile
		hush = v
		voice.stream_paused = v
var _skip := false
var _text := ""
var _left := 0.0


func _ready() -> void:
	voice.bus = bus
	add_child(voice)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	for cue: Dictionary in manifest.cues:
		if cue.status != "exported" or not (cue.scene in scenes or cue.scene in earlier_scenes):
			continue
		var clips: Dictionary = _clips if cue.scene in scenes else _earlier
		clips.get_or_add(_key(cue.text), []).append({
			"path": manifest.audio_root + cue.audio,
			"gain_db": cue.get("gain_db", 0.0),
		})


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_skip = true


## True if there is a clip for this line (the tests check every line has one).
func has_voice(text: String) -> bool:
	return not _takes(text).is_empty()


## Starts the clip at the requested offset and returns its remaining duration, or zero if there is no recording.
func speak(text: String, output_bus := &"Dialogue", from_seconds := 0.0) -> float:
	var takes := _takes(text)
	if takes.is_empty():
		push_warning("No voice line for: " + text)
		return 0.0
	var take: Dictionary = takes[0]
	voice.stream = load(take.path)
	voice.volume_db = take.gain_db
	voice.bus = output_bus
	if takes.size() > 1:
		takes.pop_front()  # the next time it's said, the next take; the last one repeats
	voice.play(from_seconds)
	return voice.stream.get_length() - from_seconds


func thoughts(lines: PackedStringArray, seconds_per_line := 2.8) -> void:
	await hud.say(lines, seconds_per_line, false, _take_thought)


## One line: spoken, shown, and waited for. "" is a beat of silence.
func line(text: String) -> void:
	var up := READ_BASE + text.length() * READ_PER_CHAR
	if text != "":
		var heard := speak(text, bus)
		if heard > 0.0:
			up = heard + TAIL
		hud.say([text], up - text.length() * 0.02)  # say() adds 0.02 s per character itself
		_text = text
	await _hold(up + 0.9)
	_text = ""


## A phrase from an existing take, for dialogue that continues after a player's action.
func line_part(take: String, caption: String, from_seconds: float, end_seconds := -1.0) -> void:
	var duration := speak(take, bus, from_seconds)
	if duration <= 0.0:
		duration = READ_BASE + caption.length() * READ_PER_CHAR
	elif end_seconds >= 0.0:
		duration = minf(duration, end_seconds - from_seconds)
	else:
		duration += TAIL
	hud.say([caption], maxf(0.0, duration - caption.length() * 0.02))
	_text = caption
	await _hold(duration)
	voice.stop()
	_text = ""


## The guide girl's line (Stage.ghost_line): her clip through the echoing "Ghost" bus and an echoing subtitle. With
## no clip, `voice` (or only the subtitle) as in Stage.
func ghost_line(text: String, voice: AudioStream = null) -> void:
	var heard := speak(text, &"Ghost")
	if heard <= 0.0:
		await super(text, voice)
		return
	var up := heard + TAIL
	hud.say([text], up - text.length() * 0.02, true)
	await _hold(up + 0.9)


## Waits `seconds` of unpaused game time, or until the line is skipped (Space, debug builds).
func _hold(seconds: float) -> void:
	_skip = false
	_left = seconds
	while _left > 0.0 and not _skip:
		await get_tree().process_frame
		if not get_tree().paused and not hush:
			_left -= get_process_delta_time()
	if _skip:
		voice.stop()


## A line in passing (a thought, a hint): spoken and shown, not waited for.
func say(text: String) -> void:
	hud.say([text], maxf(2.8, speak(text, bus) + TAIL))


func _take_thought(text: String) -> Dictionary:
	var takes := _takes(text)
	if takes.is_empty():
		return {}
	var take: Dictionary = takes[0]
	if takes.size() > 1:
		takes.pop_front()  # the next time it's said, the next take; the last one repeats
	return {"clip": load(take.path), "gain_db": take.gain_db, "bus": bus}


func _takes(text: String) -> Array:
	for clips: Dictionary in [_clips, _earlier]:
		var takes: Array = clips.get(_key(text), [])
		if takes.is_empty() and ": " in text:  # "Grandpa: ..."
			takes = clips.get(_key(text.substr(text.find(": ") + 2)), [])
		if not takes.is_empty():
			return takes
	return []


static func _key(text: String) -> String:
	var key := ""
	for c in text.to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			key += c
	return key
