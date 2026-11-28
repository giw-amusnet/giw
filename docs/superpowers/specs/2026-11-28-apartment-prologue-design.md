# Prologue: the letter in Brinport — design

Date: 2026-11-28
Status: approved 2026-11-28 (in conversation), implemented

## Intent

Before the house, the game opens in Orin Rook's rented flat in Brinport on 24 November 2008, the day the letter arrives. It sets up who he is (no memory before a wet morning last February), why he goes to Bellwash, and why the house is locked (no keys were found). It ends with the drive to Bellwash heard over a black screen and Orin arriving at the house's gate. From there the existing opening continues (`2026-11-28-intro-design.md`).

Lore, from the team: the envelope slides under the door while Orin sits at the kitchen table, scrapes over the floor and stops against one of his work shoes. He opens the door and the landing is empty. The letter says he inherits a house in Bellwash, forty minutes upriver; a town clerk reopened the estate after matching entries in the civil registers. He recognizes only his own name in the papers. The enclosed deed gives the name of a lane and an old plot number. Bellwash lies in Rovess; Ordel is across the water.

## What was asked for

- Start in the apartment, in the kitchen. The envelope slides in under the door as a short cutscene with black bars at the top and bottom. Orin turns round, the bars go, and the player has control.
- Pick the envelope up; it opens in front of the player to read. There's a delay before it can be closed.
- After it's closed, an inner thought, as a hint: "I should probably drive out there", which also hints that there are things to look at in the flat.
- A few things in the flat to interact with, and the main one: hold E on the front door to "Go to Bellwash".
- Then the screen goes dark, with sounds: the door closing, the car driving, footsteps on damp grass. Footsteps on grass are also the default walking sound.
- The house scene then loads on its own (the two places are never loaded together), and the player spawns further from the house, near the gate.
- At the house, the photo stays in the study's back window, but first the player wipes the dust off that window (from the lore: "he wipes the dust from the window and leans in").

## Decisions (ours, approved with the proposal)

- Date caption "24 November 2008 · Brinport" in the bottom bar during the cutscene; "Bellwash" when the house fades in.
- Two pages: the clerk's letter, then the deed (typewritten, older paper, a red "estate reopened" stamp). Each page shows its prompt (Next / Put away) only after 3 s.
- Things to look at, each a thought on E: the cold cup, the shirt over the other chair (the first thing he remembers), the calendar (nothing written on it since February), the empty picture frame that came with the flat, the rainy window. Before the letter is read, the front door opens a little onto the empty landing ("No one's there.") and closes again.
- Thoughts: "Post? Nobody writes to me." after the cutscene; "Bellwash... I should probably drive out there." + "Though I could take a last look around first." after the letter; "There's a photograph in there..." after wiping the study window.
- Placeholder names and numbers: clerk H. Vell, Flat 7, 22 Cable Street, Millrace Lane, plot 114/7, registered 3 March 1951, holders A. Rook and L. Rook. Grandma's name is left for the writers.
- All new sounds are synthesized placeholders, like the intro's (the free sound site refused downloads).

## How it's built

- `scenes/apartment.tscn` is the new main scene (built by a one-off script from boxes and a few CC0 models, then edited by hand). `scripts/prologue.gd` runs the cutscene and flow; `scenes/letter.tscn` + `scripts/letter.gd` show the papers.
- `scripts/transition.gd` (autoload `Transition`) frees the current scene, plays the journey sound over black while loading the next scene in the background, then switches.
- `scripts/footsteps.gd` on the player: a step every stride; the sound comes from the `surface` metadata of the collider underfoot (grass if none).
- `scripts/thought.gd`: an Interactable that only shows lines. `Interactable.prompt` adds a label under the key. Disabled Interactables no longer block the look ray.
- `scripts/window_dust.gd` + `shaders/window_dust.gdshader` on the study window (era_now); `intro.gd` gates door → window → photo.

## Revision (2026-11-28, after the first playtest)

- Leaving needs the car keys from the table. Without them: "I'm forgetting something...", then "The car keys. I left them on the table." The door stays shut and can be tried again. Picking them up plays a jingle.
- The prologue opens and shuts the front door itself (no `use_interactable`), so it stays shut when he doesn't leave.
- All present-day windows with glass are grimy; only the study's can be wiped.
- Orin's car (`scenes/props/car.tscn`) is parked on Millrace Lane behind the gate, with a driveway and a lane sign.
- Fixed: rain ran up the flat's window (glass drops and the street rain); the hall wall and the landing wall shared faces round the front door and flickered (z-fighting), as did the hall and landing floors under the door.

## Revision (2026-11-28, merged with Senna's 1977 memory)

- The trigger photo is now Senna's portrait above the mantel, seen through the boarded living-room window (from `2026-11-28-memory-1977-design.md`). So the wipe moved with it: the grime on the glass between the boards (`Exterior/Now/LivingWindowDust`) is the one that can be wiped, and the study window has plain grime. After the memory the wiped window stays wiped.
- Every window is grimy now, including the three panes with no glass left in the present (front bedroom, kitchen, upstairs over the porch): grime with a jagged hole and cracks. From indoors the grime glows a little with the daylight. Breaking the side window (locked route back in 2008) removes its grime too.
- The lane runs along the path of the 1977 car (centred on z = 22.5), with the driveway from the gate and the sign between the fence and the lane. Two trees stood on it (one inside Orin's car, one beside the 1977 car's path); they're on the verge now. Orin's car is parked on the far side of the lane, east of the gate. The lane sounds like gravel underfoot.
- Main brought its own footsteps (Kenney recordings, in `player.gd`) and door sounds (creak and shut, on the door scenes). We use those: `player.gd` now reads the floor's `surface` metadata first, and our footstep script, synthesized steps and the flat's extra door sounds are gone. The car keys use the recorded `audio/keys`.
- The drive to Bellwash (`audio/drive_to_bellwash`) is about 6 dB louder, more on its quiet parts (the door, the stairs, the steps on grass): compressed, then limited below clipping.
