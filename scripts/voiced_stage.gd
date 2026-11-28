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

var _clips := {}  # spoken text (see _key) -> Array of clip paths, in script order
## The player the clips are heard through (a scene can turn it down: voices behind a door).
var voice := AudioStreamPlayer.new()
## The audio bus line() and say() speak through (a scene can muffle it).
var bus := &"Master"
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
	add_to_group(&"voiced_stage")  # Thought speaks through it
	add_child(voice)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	for cue: Dictionary in manifest.cues:
		if cue.scene in scenes and cue.status == "exported":
			_clips.get_or_add(_key(cue.text), []).append(manifest.audio_root + cue.audio)


func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_skip = true


## True if there is a clip for this line (the tests check every line has one).
func has_voice(text: String) -> bool:
	return not _takes(text).is_empty()


## Starts the clip for a line, on the audio bus `bus`; returns its length in seconds, 0 if there is none.
func speak(text: String, bus := &"Master") -> float:
	var takes := _takes(text)
	if takes.is_empty():
		push_warning("No voice line for: " + text)
		return 0.0
	voice.stream = load(takes[0])
	voice.bus = bus
	if takes.size() > 1:
		takes.pop_front()  # the next time it's said, the next take; the last one repeats
	voice.play()
	return voice.stream.get_length()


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


func _takes(text: String) -> Array:
	var takes: Array = _clips.get(_key(text), [])
	if takes.is_empty() and ": " in text:  # "Grandpa: ..."
		takes = _clips.get(_key(text.substr(text.find(": ") + 2)), [])
	return takes


static func _key(text: String) -> String:
	var key := ""
	for c in text.to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			key += c
	return key
