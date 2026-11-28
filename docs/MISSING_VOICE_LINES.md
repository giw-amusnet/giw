# Voice lines still to record

Lines the game shows as subtitles that have no recording in `assets/audio/voice_lines/manifest.json` yet. Every one is **Daniel Reed**, adult, inner voice (thinking, not speaking aloud). Lines on one row with a `/` between them are shown one after the other and can be one take or two.

When a line is recorded, add it to the manifest under its scene (the prologue has no scene in `Story_Script.md` yet, so it would need one, e.g. `S00`). The game finds a clip by the line's text, so the wording must match exactly.

## The flat in Brinport (prologue, `scenes/apartment.tscn`, `scripts/prologue.gd`)

| Where | Line |
|---|---|
| The envelope slides under the door | Post? Nobody writes to me. |
| Opening the front door before the letter | No one's there. |
| After reading the letter | Bellwash... I should probably drive out there. / Though I could take a last look around first. |
| Trying to leave without the car keys | I'm forgetting something... |
| Trying again | The car keys. I left them on the table. |
| The window | Rain again. Brinport is always grey in November. / Or that's how I remember it. All three of them. |
| The calendar | Nothing written on it. / Not this month. Not any month back to February. |
| The shirt over the chair | The first thing I remember is this shirt, drying over that chair. / A wet morning in February. Nothing before it. |
| The cup | Gone cold. |
| The empty frame | It came with the flat. / I never found anything to put in it. |

## Grandpa's house, the first visit (`scenes/main.tscn`, S01–S02)

| Where | Line |
|---|---|
| The packed suitcases | Packed and waiting by the door. He never went anywhere. |
| The grandfather clock | Stopped at twenty past four. |
| The hall photos | School photos. Dad, and then me, missing a tooth. |
| The tea set | Two cups. He kept setting out two. |
| The rocking chair | A rocking chair, turned to face the bed. |
| The reading glasses | Grandpa's reading glasses, folded on a letter he never finished. |
| The armchair | One chair, pulled up to a cold fireplace. |
| The workbench in the shed | Grandpa's workshop. The tools are still on their hooks. / A little wooden bird, half carved. |
| Wiping the dust from the portrait | Grandma. I was sixteen at her funeral. / Mom and Dad. Two years this month. / And Grandpa, on his own in here all that time. |

## After Grandma's memory (`scripts/reunion.gd`, S05–S06)

| Where | Line | A recording that's close |
|---|---|---|
| Her part of the portrait colours in | Her blouse is plum. I'd forgotten that. | "Her dress is green." (S05_001) |
| The workshop | Still just as he left it. | "Still shut." (S05_006) |
| The portrait afterwards | Grandpa's still grey. | "Only Grandma has changed." (S05_008) |
| | The photograph isn't finished changing. | "The photograph **wasn't** finished changing." (S06_019) |

## 12 May 2001 (`scenes/past_may_2001.tscn`, S03)

| Where | Line | A recording that's close |
|---|---|---|
| The kitchen calendar | 12 May 2001. Two thousand and one. I was eight. | "Two thousand and one. I was eight." (S03_002) |

For the rows with a close recording, changing our text to the recorded wording voices the line without a new take. Grandma's outfit is plum in the game, so "Her dress is green." would also need her outfit recoloured.

**32 lines in all.**
