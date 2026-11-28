# Voice lines still to record

Lines the game speaks (not reads) that have no recording in `assets/audio/voice_lines/manifest.json`. They show as subtitles only. Both are **Daniel Reed**, adult, inner voice, and both are fallbacks the game added, not lines from `Story_Script.md`.

| Where | Line |
|---|---|
| 12 May 2001 (`scripts/past_may_2001.gd`, `HINT_MAGAZINE`): the nudge if he hasn't found the magazine after a while | The gardening magazine. I saw it on the coffee table in the sitting room. |
| 9 June 2001 (`scripts/memory_grandpa.gd`): the bench can't be reached from where he clicked | I can get closer through the workshop aisle. |

When a line is recorded, add it to the manifest under its scene (S03/S04, S07/S08). The game finds a clip by the line's text, so the wording must match exactly.

Not voice lines, on purpose: the letter hint in `present_honey.gd` (on-screen text, as the script says), the old project notes and the diary pages in `present_final.gd`, the magazine spreads and the letters. They are read.

The S00–S06 lines recorded in November 2026 (the flat, the first visit's things, the portrait, the calendar in 2001, after Grandma) are all wired in.
