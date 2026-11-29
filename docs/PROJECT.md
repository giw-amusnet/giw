# GIW — project guide

The one place to get context on what we're building and how to work on it. Keep it current when something changes.

## The game

A first-person 3D story game about **the butterfly effect**.

### Story draft

- In the story ([Story_Outline.md](../Story_Outline.md); scenes, lines and staging in [Story_Script.md](../Story_Script.md)), Daniel Reed inherits his grandfather Arthur's neglected house in Bellwash. A step inside, a little blonde girl comes in behind him and leads him to a dusty black-and-white family portrait above the mantel.
- Wiping the dust from his grandmother's face carries him into his childhood, at eight (Danny). Small acts there change the present: colour comes back to the people in the portrait, and the people he lost come back, a little at a time. Three visits: Grandma's cosmos (12 May 2001, built), Grandpa's wooden bird (9 June 2001) and a note for his parents (24–25 August 2001). We follow the script's story and staging but write our own prompts.

### Playable opening

- **The main menu (built):** the house in Bellwash at night, from the lane, in fog and light snow, with a slow piano theme and the wind. *Play* pushes in towards the house as everything fades to black, then the prologue starts. *Chapters* lists the parts of the story (Prologue: The letter; I. The key; II. Grandma's cosmos, 12 May 2001; III. Grandma; IV. The wooden bird, 9 June 2001; V. Grandpa) and starts at any of them, with the story flags and era that part needs (`CHAPTERS` in `main_menu.gd`). *Quit* closes the game. In the game, **Esc** pauses: over a blurred still it says where and when you are (*Bellwash, 12 May 2001, Danny, eight years old*), with *Resume* and *Exit* (back to the main menu).
- **The prologue (built):** Daniel's rented flat in **Brinport**, 24 November 2026. A short cutscene with black bars: he's at the kitchen table, someone pushes an envelope under the front door, he turns round, the bars go and you have control. Picking up the envelope opens the estate office's letter (his grandfather Arthur left him the house) and the deed full screen (each page can only be turned or put away after a few seconds). His keys are in the envelope too ("The big one for the front. I still remember that."). A thought then says to drive out there, but to look around first. A few things in the flat give a thought on E (the cup, the shirt over the chair, the calendar, the empty frame, the window). The front door first just opens onto an empty landing; after the letter it becomes *Hold E: Go to Bellwash*. He won't go without the car keys from the kitchen table. With them, the screen goes black and the drive is a cutscene: outside, on a rainy terraced street in Brinport (`scenes/brinport_street.tscn`, built in `scripts/brinport_street.gd`), he comes out of his front door, walks along the wet pavement to his car, gets in and drives off; then, at Bellwash, the car comes over the hill on Millrace Lane through the fog with its headlights on, pulls up by the house, the engine stops, the screen goes dark, a car door shuts, and he is standing at the gate (`scripts/arrival.gd`, started by `intro.gd` when `Story.arriving`). His car is `scenes/props/saloon.tscn` (`car_saloon.glb`, lights, engine, `drive()` along a path), also the one parked on the lane.
- **The inherited house (built, S01–S02):** you arrive by the gate on a foggy morning; Daniel's car is parked on the lane behind you. The front door is locked: the first E says *Unlock* (with the key from the envelope), the next *Open*, then *Close* / *Open*. A step inside he puts the letter on the hall table ("I should have come sooner."). His eyes go through the living-room doorway: a little blonde girl in a yellow cardigan is already standing by the fireplace, empty-handed, looking up at the photograph (she is put there when the front door opens, out of sight from the porch). She turns and looks at him ("Hello? Are you here with someone?" / "This way."). In the living room she points up at the family portrait over the mantel ("There."). *Look at the photograph* (E) is a close look at the five of them and at his own blurred hand ("Mom always said I moved just before the shutter." / "She was right."); meanwhile she slips out behind him. Holding E (*Wipe the dust from her face*) clears the dust from Grandma's face while regret comes up, then the portrait pulls him in and the room fills with daylight. Things in the house give a thought on E (the coat hooks, the suitcases, the stopped clock, the hall photos, the tea set for two, the rocking chair, Grandpa's reading glasses, the armchair by the cold fire, Mom and Dad's photo on the nightstand, the workbench in the shed).
- **The first visit: 12 May 2001 (built, S03–S04):** a spring Saturday. Daniel is eight again, Danny, in third person, in front of the same portrait. Through the open front door, Grandma is talking to her sister Maggie, who died this spring; she sits on her bench in the front garden among bare pots, with Maggie’s seed tin on the side table and an empty pot on the potting bench. The garden stays in gray morning fog until Danny returns through the portrait. Talking to her (*Talk to Grandma*), she makes room for him. Her seed tin holds Maggie's packet, "Cosmos — Maggie" (a close-up). Her gardening magazine is on the sitting-room coffee table. *Open the magazine* reads it full screen (A / D turn the page, E reads a page or keeps it open at the cosmos). He carries it open to her table (*Show her the page*); she chooses one pot ("One pot. I could manage one."), he holds it steady while she fills it and sows the seeds (*Hold it steady*), she sets it by the front door and thanks him. Touching the portrait before that does nothing ("I'm not ready to go."); after it, it takes him back.
- **The changed present (built, S05–S06):** Grandma is alive. Her part of the portrait fills with colour. The girl crosses the hall with her cosmos ("Wait. Where did you get that flower?" / "Come and see."), holds out her hand (*Take her hand*) and leads him out of the house; at the garden she lets go and runs on round the corner of the house, gone before Grandma looks up from her pots. Grandma's garden is the front garden (the shared garden layout, with her bench and potted cosmos); the house itself is still as worn as before. She thinks it's an ordinary visit ("There you are, Danny."): *Hug her*, then *Let go* when you're ready; he sits with her on the bench (*Sit with her*) and they talk about Maggie; *Stand up*, and back inside Grandpa's grey figure in the portrait catches his eye.

- **The second visit: 9 June 2001 (built, S07–S08):** after the bench, looking at the portrait once more (E) and then *Touch Grandpa's photograph* pulls him in again (`to_grandpa.gd`, its own node in `present_garden.tscn`). Danny in third person, as in May. Grandma has kept planting: more pots by the front door ("She kept planting."). Grandpa sits idle on his stool in the shed, its doors open. *Pick up the wooden bird* from the bench's bottom shelf (its wing is off), *Show Grandpa the bird*, *Place the bird on the bench*, then *Fit the loose wing* in a close-up of the workbench. Move it over the peg with the mouse, arrow keys or WASD. Hold E or the left mouse button for two seconds while Grandpa seats the peg. An early release keeps the wing aligned. Danny answers the workshop speakerphone. Henry calls about his wobbly chair and agrees to bring it and Audrey tomorrow after lunch. Once the call ends, Danny sets the red-handled clamp on the workbench for that visit. Then *Touch Grandpa's face in the portrait* takes him back; before that the portrait only gives a line.
- **The present after it (built, S09–S10):** `present_honey.tscn`, built on the house map for this stage (`scenes/stages/03_grandfather.tscn`: Grandma's garden and Grandpa's repairs to the outside; the inside is still worn). Grandpa's part of the portrait fills with colour; the mended bird is on the mantel. His phone rings (*Answer: Honey*): Audrey, his wife, with Lily at home. The estate notice on the hall table is now a note from Grandpa (*Read the letter*, the same full-screen reader as the prologue's). In the garden Grandma sits on her bench and Grandpa stands by Henry's old chair; *Speak to Grandpa*, and Lily comes out of the house, runs back in, waits at the portrait-room doorway and is gone when he gets there. After Grandpa’s memory Lily appears solid to the family and uses the ordinary dialogue and footstep buses. She fades when she reaches the portrait.
- **Voices:** these two scenes are spoken. Their `Stage` node is a `VoicedStage` (`scripts/voiced_stage.gd`): each line plays its clip from `assets/audio/voice_lines/` (looked up by its text in `manifest.json`) and the subtitle stays up as long as the clip. The flat (S00) and S01–S06 are spoken the same way. A thing Daniel looks at (`Thought`) speaks only with `voiced` on. `earlier_scenes` lets a later stage fall back on earlier takes: `present_garden.tscn` lists S01–S02 for the first visit's things (`props/estate_observations.tscn`), still about the house.

- **The third visit: 24–25 August 2001 (built, S11–S14):** *Touch your parents' faces* at the end of `present_honey.tscn` opens it (`past_august_2001.tscn`). Here E starts conversations and quick looks, and what Danny does with his hands is done with the mouse: the view stops turning, the mouse moves his hand, and holding E puts it to work (`Gesture`). Nothing can fail, and what the player makes stays in the story.
  - *S11:* Mom and Dad argue behind their bedroom door upstairs, with no press: muffled from below and clearer the higher he is on the stairs. Walking straight up without a pause makes a tread creak: the voices stop a moment, then go on lower. In the garden Grandma chooses a cosmos and holds it out; he cuts it with her scissors (hold E and pull) and takes it in the jar from her table. Turn or start too fast and the water slops ("Keep it upright, love.").
  - *S12:* at his desk he traces the note's faint words (hold E to write); the shaky line he draws is the note from then on. On Mom's nightstand the mouse moves the jar and E sets it down where he likes; the note leans against it. Her footsteps on the stairs: she waits at the top until he is in his own room, then he watches through the gap of his door as she finds it ("Mrs. Wife."). *Go to sleep* is a plain press.
  - *S13:* Mom asks for the things on the tray one at a time (top left of the screen) and he hands them over with E; the wrong jar just goes back. He cracks the eggs on the rim (hold E and flick; too hard and she fishes out the shell), and stirs in circles: Mom steadies the bowl, and each line of their talk waits for a few turns of the spoon. He spreads the icing; when it's mostly covered she points at the barest patch he really left ("You missed a bit."). The cake tips on its plate if he turns fast on the way to the table.
  - *S14:* Dad's key in the door; he runs to him (he really runs) and the hug starts when he gets there. They talk; then holding E holds on to both of them for as long as it's held, his thoughts coming meanwhile (letting go early loses nothing). Mom cuts the cake where the mouse puts her knife: his piece is as big as he makes it.
  - *S15:* *Leave something for yourself*: back at his desk, *Write to your younger self* shows the first page full screen and *Write the second page* the second, which is read aloud (no typing). *Leave the letter and notebook* puts them in his drawer, and the portrait takes him back. Before that it only says "One more thing. For me."
  - Their bedroom is the upstairs box room, cleared and given a bed and her nightstand in this scene only (the house has no other room for it).
- **The last present (built, S16–S19):** `present_final.tscn`, built on the last house map (`scenes/stages/04_parents.tscn`: garden, outside and inside all restored, with its sitting room). The colour reaches Mom, Dad and the boy, and the photograph becomes a recent one, seven people (`family_recent.jpg`, rendered by `scripts/recent_photo_studio.gd`). *Look at the photograph*; his parents' voices from the kitchen; he goes to them and holds E to hold on to them. A key in the door: Audrey, and the real Lily (solid, no ghost), who runs to him (*Kneel and hug Lily*) and was at home until now. Grandpa, by his wingback in the sitting room, gives him the box (on the rug beside the chair): *Open the notebooks* reads nine diary pages full screen, to 17 November 2024 and the day after. Lily puts down the wooden bird. *Join Lily at the portrait* and she reaches for the glass and it shows the neglected hall of the opening, Daniel alone, and her echo going in to him ("This way."). The old house in the glass is a second copy of `house.tscn` in its own SubViewport, built while he reads. Called to dinner, *Take Lily's hand*; she leads him to the table. The camera backs down the hall, through the open entrance and out across the yard. **FIN** appears as the house fades to black, followed by the main menu.

The full narrative is in [Story_Outline.md](../Story_Outline.md). The whole script, S01 to S19, is now playable end to end.

**Setting:** Brinport (where Daniel rents a flat) and Bellwash, forty minutes upriver, are in **Rovess**. Placeholders of ours, easy to change: the estate office's address, Daniel's address, the lane (Millrace Lane), plot no. 114/7, the deed's 1969 date and its holders (A. Reed, E. Reed). The letter's own text is the script's. They're in `scenes/letter.tscn` and on the envelope in `scenes/apartment.tscn`.

**Mood (the present):** quiet and sad, not horror. An early, grey, foggy morning, with ground mist, bare dead trees and a house falling apart: missing slates, a boarded window, broken glass. Inside, there are no lights on at all: furniture is knocked over, with dust sheets, cobwebs, and a cold fireplace. **Mood (the past):** a clear spring day in May 2001: a green lawn, trees in young leaf, a clean, lived-in house lit by daylight.

Older specs in `docs/superpowers/` (the apartment prologue, the opening prototype, the 1977 memory) describe the previous story; only the [apartment prologue spec](superpowers/specs/2026-11-28-apartment-prologue-design.md) still matches the game.

## Current state

| Done | Placeholder / missing |
|---|---|
| Three-level house (basement, ground floor, upstairs) with 13 furnished spaces and walkable stairs, and Grandpa's shed in the yard | Pictures show blurry sepia noise, not real photos (the family portrait is rendered in the engine) |
| First-person walking (WASD/arrows + mouse); third person in the past (Danny) | — |
| The last present: the recent photograph, his parents, Audrey and the real Lily, the notebooks, the glass showing the opening, dinner, the title | No credits after the title; Audrey squeezing his hand and the montage of the echo's other appearances aren't staged; the family stands round the table (one of them sits) |
| 24–25 August 2001, hands-on with the mouse: the argument from the stairs, the cosmos and the jar, the traced note, hiding from Mom, the cake (handing over, eggs, stirring, icing, carrying), running to Dad, holding on to them both, the size of his piece. Spoken | The evening and the morning share the day's light; Mom keeps Sive's headscarf; the props (jar, tray, bowl, cake, knife) are simple shapes; the activity sounds are synthesized |
| 9 June 2001: Grandpa in his shed, the wooden bird, fitting the wing, Henry's call and the clamp; then the present after it: the call from Honey, Grandpa's note, Arthur's embrace and back pat in the garden, Lily. Both spoken (voice lines) | Henry speaks through a telephone filter routed to dialogue. The clamp and wooden bird stay on the bench. |
| The prologue in Daniel's Brinport flat: cutscene, the estate letter, deed and keys, thoughts, the car keys, *Go to Bellwash*, the drive over black | The flat is built from boxes and a few models; the shirt and coat are rough |
| The inherited house: *Unlock* / *Open*, the girl coming in behind him and leading him to the portrait, *Look at the photograph* (his blurred hand), wiping the dust from Grandma's face, the pull into the past | Grandma is the grandmother model in 2001 too, her hair darkened (no younger model); Mom (Sive) keeps her headscarf, there's no hair under it; no sitting, hugging or gardening clips (sitting is a skeleton modifier, `SitPose`; hugs and holding things are IK; gardening is the Interact clip) |
| 12 May 2001: Grandma on her bench, Maggie's packet, the magazine reader, showing her the cosmos, holding the pot, the pot by the door, the portrait only after her thanks | The basement has no past dressing (the visit doesn't go there) |
| The changed present: Grandma's colour in the portrait, the girl leading him out and slipping away, Grandma's garden (the team's front garden), the hug with *Let go*, sitting on her bench, Grandpa in the portrait | The house is still worn on purpose; it's repaired a little at a time in later visits |
| The outside: yard, path, porch, roof, chimney, fence, bare trees, mist, grimy windows, the shed, the lane with Daniel's car; the player can't leave the yard | Most sound effects are recorded CC0. The clock tick, the pull-in, the prologue effects and the title theme are synthesized. “Between the Rings” loops during gameplay. |
| Now/then era switch (`Era` autoload + `era_now`/`era_then` groups); `Story` autoload for how far the story has got; scene changes over black (`Transition` autoload) | No saving (Exit to the menu starts over); the only setting is graphics quality; the attic hatch doesn't open |
| Footsteps that follow the floor (wood, grass, concrete); interaction system (`Interactable` + the player's `Interactor`), minimal prompt, subtitles; doors open and close with E | |
| Main menu over the house at night, with music; pause menu on Esc | |

## Getting started

1. Install **Godot 4.7.2** (standard build, not .NET) and **Git LFS**: `brew install git-lfs && git lfs install`.
2. Clone the repo. Git LFS downloads the models and textures automatically. If the assets come down as tiny text files, run `git lfs pull`.
3. Open `project.godot` in Godot and press Play (F5). The game starts at the main menu (`scenes/main_menu.tscn`); *Play* goes to the prologue in `scenes/apartment.tscn`. To start in the flat straight away, open `scenes/apartment.tscn` and press F6 (Run Current Scene). To start at the house, open `scenes/main.tscn` and press F6. To skip the apartment cutscene while testing, tick **Skip Cutscene** on the `Prologue` node.

4. **Tests:** `scripts/tests/` has play-throughs that print PASS/FAIL and exit with the number of failures: `test_prologue.gd` (the flat and the drive), `test_intro.gd` (the house: the door, the girl, the portrait, the dust, into 2001, plus the shed), `test_past.gd` (12 May 2001 with Grandma, the packet, the magazine and the pot, then the changed present: the girl, the hug, the bench), `test_menus.gd` (the main menu, Play, and pausing in the flat), `test_past_august.gd` (the third visit, driving the mouse gestures, and the letter; about three minutes), `test_present_final.gd` (the last present, to the title and the menu), `test_memory_grandpa.gd` (from Grandma's present into 9 June 2001: the bird, the wing, the clamp, and back) and `test_present_honey.gd` (the call from Honey, Grandpa's note, the grandparents and Lily). The last two also check that every line has its voice clip. Lines that still have no recording are listed in [MISSING_VOICE_LINES.md](MISSING_VOICE_LINES.md). Run one with `godot --headless --path . -s res://scripts/tests/test_intro.gd`. They play in real time, one to two minutes each. Run them before you push.

Controls: WASD / arrows to walk, mouse to look, **E** to use (press for doors and things to look at; hold to touch the portrait or leave the flat), **Esc** pauses (Resume, or Exit to the main menu). **V** switches between first and third person and **F9** jumps straight into 12 May 2001 from the house (debug builds only, for testing).

Open `scenes/house_daylight.tscn` and press **F6** to walk through the house in warm daylight. Press **E** at the front door to open it. Tune the yard sunlight on `House/MorningSun` and the interior lighting under `WindowLight`. The living-room window casts shadows onto the floor and furniture, and a small volume inside the room catches the light in the air.

The daylight yard is in `scenes/props/daylight_yard.tscn`. It uses a baked Terrain Tool heightfield, three baked Cosmo Tree Gen ash variants, and SimpleGrassTextured tufts with a wind material. The approach stays level and clear, with denser grass on the banks. Move or rotate tree instances under `Trees` in the yard scene.

### House restoration maps

The family memories reuse the estate Daniel has just visited. Eleanor’s May memory, her present-day reunion and Arthur’s June workshop visit share the same garden layout. In May the pots and beds are bare, and the gray arrival fog lasts through the planting quest. The flowers first appear in daylight when Danny returns to the present. They are still in bloom in June. In August the parents’ memory uses the repaired grandfather map. The present-day returns use the garden, repaired exterior and furnished interior in turn, with their quest actors and portrait interactions. The standalone scenes are in `scenes/stages/`.

Open a scene from `scenes/stages/` and press **F6** to walk through it from the gate. The four previews share the terrain, fence and workshop. Take the right fork on the front walk to reach the workshop’s double doors.

| Scene | House and grounds |
|---|---|
| `01_arrival.tscn` | A neglected house in grey morning fog, with bare trees and a single oil lamp. |
| `02_grandmother.tscn` | A planted garden and leafy trees in warm lunchtime light. |
| `03_grandfather.tscn` | Repaired siding and roof, a working porch lantern and warm indoor lights. |
| `04_parents.tscn` | A furnished interior with a tiled bathroom, paintings, food and flowers. |

Use the **Restorations** flags on the preview root to combine the garden, exterior and interior changes independently.

**In the story** the same restorations happen one visit at a time. The present-day scenes (`main.tscn`, `present_honey.tscn`) use `house_dark.tscn` with `scripts/story_house.gd` on it, which reads how far the story has got (`Story.grandma_saved`, `Story.grandpa_saved`) or its **Stage** export, and builds the house before it enters the tree:

| Stage | When | The house |
|---|---|---|
| Arrival | first visit | grey fog, dead trees, filthy walls and flaking doors, cobwebs, dust in the air |
| Grandma | after 12 May 2001 | her garden planted, trees in leaf, lunchtime light (`grandmother_lunchtime.tscn`); no cobwebs or dust; walls a little cleaner |
| Grandpa | after 9 June 2001 (`present_honey.tscn`) | the outside mended (`restored_exterior.gd`): siding, trim, porch rail and lantern, roof, chimney, whole windows, lamps that work; the evening garden |
| Parents | after the third visit (not built yet) | the inside done up (`restored_interior.tscn`, the restored `sitting_room.tscn`): clean paint, furniture, paintings, food |

The grime is `scripts/house_wear.gd`: it swaps the flat paint of the walls, ceilings and doors (the team's colours) for `shaders/worn_surface.gdshaderinc` (the stained `decrepit_wallpaper` texture in the paint's colour, damp at the foot of the walls, streaks from the ceiling, paint flaking off the doors) at a wear that drops each stage: 1, 0.85, 0.6, then clean. The past keeps the clean paint.

## Project layout

```
assets/
  models/<id>/        CC0 furniture, plants and logs from Poly Haven; front door from Polyscann, room door from OpenGameArt
                      (small clutter such as bottles, the tea set and apples has its textures capped at 256 px on import)
  models/player/      the heir (player character): heir.glb, editable source in source/heir.blend
  models/characters/  story characters, one folder each; editable sources in source/ (venn_couple, lower_bell, red_parcel .blend)
  models/car_saloon/  a 1970s saloon, modelled for this project (source/car_saloon.blend); not used at the moment
  animations/         Mixamo motion-capture clips (mixamo/), old Quaternius UAL pack (ual/), humanoid bone maps for retargeting
  textures/<id>/      CC0 textures (Poly Haven, ambientCG) + our cobweb, dust, wall crack and the family portrait
  audio/<id>/         sound effects (CC0 from Freesound, footsteps from Kenney; the clock, the pull-in and the prologue's sounds synthesized). A .tres AudioStreamRandomizer in a folder mixes its takes. menu_theme/ holds the title music. theme_music/ holds the gameplay score.
  CREDITS.md          where every third-party asset came from
scenes/
  main_menu.tscn      where the game starts: the house at night (house.tscn, its own night, moon and snow), a drifting camera, music, Play / Quit
  pause_menu.tscn     autoload "Pause": the pause menu (blur, where and when, Resume / Graphics / Exit)
  menu_theme.tres     the look of both menus' buttons and text
  apartment.tscn      the prologue: Daniel's flat in Brinport + player + HUD + Letter + Prologue (runs it)
  letter.tscn         the letter and the deed, read full screen (the text is in the two pages' RichTextLabels)
  main.tscn           the foggy arrival map (S01–S02), Lily, the estate letter and the dusty family portrait
  present_garden.tscn Grandma’s restored garden (S05–S06), the reunion and the portrait that leads to Arthur
  past_may_2001.tscn  12 May 2001: the garden before it blooms, in arrival fog, Danny, Grandma, her planting quest, the magazine reader and the packet camera
  house.tscn          ground floor, stairs, lighting/environment; instances the scenes below
  upstairs.tscn       second floor (own scene so people can work on floors in parallel)
  basement.tscn       basement + cellar stairs
  exterior.tscn       everything outside: cladding, roof, chimney, porch, yard, fence, shed, trees, mist, wind, window grime, the lane + car
  decay/              present-day mess per floor (ground_floor_decay.tscn: debris, broken glass, cobwebs)
  then/               the past's dressing per floor (ground_floor_then, upstairs_then, exterior_then: sun, leafy trees,
                      a green lawn) + day_environment.tres
  hud.tscn            centre dot, E prompt (hold ring, label, time-left bar), subtitles, captions, cinematic bars, timer, objective list, focus effect, fades
  memory_grandpa.tscn 9 June 2001: house + player (Danny) + Grandpa in the shed, the wooden bird, speakerphone, red-handled clamp, the
                      June pots by the door, marks (load it with Era at THEN: to_grandpa.gd does)
  present_honey.tscn  the present after the second visit: the mended house, Grandma's garden, the call from Honey (Audrey),
                      Grandpa's note on the hall table, the grandparents in the garden, Lily who runs inside and vanishes
  present_final.tscn  the last present (S16-S19): everyone alive, the box of notebooks, the portrait's last connection, dinner
  past_august_2001.tscn 24-25 August 2001: house + player (Danny) + Grandma, Mom (Claire) and Dad (Thomas), their room, his
                      desk and the note, the tray, bowl and cake at the counter, marks, the activity camera, sounds
  characters/         one scene per story character (grandmother, ferryman, lily, ansel, audrey…): model + AnimationPlayer
  player.tscn         the player: first-person camera + Interactor, third-person spring-arm camera, Body (heir model + animation)
  props/              reusable pieces: front_door, room_door, cobweb, dust_motes, dust_decal, family_portrait, house_keys, car
                      (Daniel's hatchback, CSG), yard_fence (rail fence + gate), shed + shed_door, magazine, flower,
                      garden_bench, potting_bench, seed_tin, watering_can, tear_calendar, coat_hooks, garden_label,
                      wooden_bird (the bird Grandpa made; its Wing goes to WingMended when it's glued)
  debug/              character viewers, and portrait_studio.tscn (renders the family portrait and the small photos)
scripts/
  era.gd              autoload "Era": now/then; frees nodes of the other era as they load
  graphics.gd         autoload "Graphics": quality Low / Medium / High (menus' Graphics button, user://settings.cfg)
  transition.gd       autoload "Transition": travel(scene, sound) frees this scene, plays the journey over black, loads the next
  interactable.gd     put on an Area3D to make something usable (press or hold); Prompt = text under the key
  thought.gd          an Interactable that only gives Daniel a thought (its lines show as subtitles)
  interactor.gd       the player's look-check: finds the Interactable at the centre of the screen
  story.gd            autoload "Story": how far the story has got (door_unlocked, visited_past, grandma_saved, reunited, back_from_past); reset() for a new game
  stage.gd            Stage: cutscene staging (people stand on and walk between Marker3Ds, turn, reach with IK, play clips, lines)
  main_menu.gd        the main menu: the camera drift, fading in, Play (push in, fade out, Story.reset(), the flat), Quit
  pause_menu.gd       autoload "Pause": Esc pauses the tree in any scene with a Player; where and when per scene (PLACES); Exit
  menu_marker.gd      the line beside the focused menu item; hovering an item focuses it
  prologue.gd         the apartment: cutscene → envelope (letter, deed, key) → door → drive to Bellwash
  letter.gd           shows the letter pages one by one, with a delay before each can be turned or put away
  intro.gd            the house in 2026: Unlock / Open → letter down, the girl in behind him → the portrait → look → wipe → 2001
  past_may_2001.gd    12 May 2001: talk to Grandma → Maggie's packet → the magazine → show her → hold the pot → touch the portrait
  reunion.gd          2026 changed: Grandma's colour → the girl leads him out → Grandma's garden → the hug → the bench → Grandpa
  family_portrait.gd  FamilyPortrait: set_colour(part, amount) / bloom(part) per person (ELEANOR, ARTHUR, PARENTS, DANNY),
                      set_dust / set_wiped, point_at(uv) (FACE_UV, HAND_UV)
  cast.gd             Cast: who plays whom, and dress() / younger() for a role
  sit_pose.gd         SitPose: a skeleton modifier that seats a character (no sitting clip); Stage.sit / stand_up use it
  magazine.gd         Magazine: the gardening magazine read full screen; build_spread() also feeds open_magazine.gd
  flower_pot.gd       FlowerPot: a terracotta pot from code, empty, with compost or with cosmos; photo_frame.gd: a framed photo
  portrait_studio.gd  renders the family portrait and its mask from the character models (see the script for how to run it)
  flower.gd           Flower: one flower built from code (round, or a cosmos like the girl's); FlowerBed in flower_bed.gd plants a bed of them
  spring_lawn.gd      in the past, tints the yard's withered grass green
  highlight.gd        Highlight.set_on(node, strength): the glow on things that can be taken
  voiced_stage.gd     VoicedStage: a Stage whose line() and say() also play the line's voice clip (see "Voices" above)
  to_grandpa.gd       in present_garden.tscn: after the reunion, the touch on Grandpa's figure that opens the second visit
  memory_grandpa.gd   9 June 2001: find Grandpa → the bird → show him → on the bench → fit and steady the wing → Henry’s call → set out the clamp → the portrait
  present_honey.gd    runs present_honey.tscn: the ring, the call, Grandpa's note, talking to the grandparents, Lily's run
  past_august_2001.gd 24-25 August 2001, S11 to S15: every hands-on moment is a function there (_stir, _ice, _family_hug...)
  present_final.gd    runs present_final.tscn, S16 to S19 (its beats in order: Beat)
  recent_photo_studio.gd renders the recent family photograph (scenes/debug/recent_photo_studio.tscn; windowed)
  gesture.gd          Gesture: while active the mouse moves Danny's hand instead of the view; turns, travel, pull, peak
  paint_surface.gd    PaintSurface: a patch the hand paints on (the note's ink, the icing); coverage(), barest()
  cake.gd             Cake: the sponge and its icing; cut(from, to) takes a wedge out with its own part of the icing
  careful_carry.gd    carried.gd that tips with how the carrier moves and says when it spills (the jar, the cake)
  hug.gd              Hug.wrap_arm() follows a relative’s moving back with the wrist, palm and fingers. Hug.hold_on() handles the two player-held family hugs.
  carried.gd          a prop that follows one of a character's bones (the flower, the magazine, the pot, the watering can); drop() puts it down
  era_environment.gd  on WorldEnvironment: swaps in the day environment in the past
  bare_tree.gd        @tool tree built from code, leafless or (leaves) in young leaf; change its seed for a new tree
  lamp.gd             attach to lamp/lantern/bulb models (extends no_shadow.gd); unlit unless `lit` is on
  player.gd           walking, footsteps, mouse look, first/third person (set_view_mode), input_locked for cutscenes, body_scene
  step_surface.gd     StepSurface.sound_at(): which footstep sound the floor at a spot makes
  walker_steps.gd     footsteps for people a cutscene walks (the girl, Grandma, the player while led)
  tests/              play-through tests (see Getting started)
  door.gd             hinged door (front, room and shed doors): opens with its Interactable, locked doors rattle, per-door tint; plays Hinge/Creak and Shut if present
  random_sound.gd     on an AudioStreamPlayer3D: replays it after random pauses (house creaks, the gate's hinge)
  flicker_light.gd    attach to a light to make it waver like a dying bulb or fire (no lights use it right now)
  no_shadow.gd        stops a model blocking the light inside it (lamp.gd builds on it)
  hud/                HUD scripts: key prompt, centre dot, HUD controller
shaders/              focus (sepia while touching the portrait), portrait (black and white, colour per person, dust on the glass), magazine_picture (the magazine's photos), flame, window_dust (grime, or broken through), dust_sheet (covered furniture), highlight (glow on things to take), rain_glass + rainy_street (the view from the flat), paper (the letter)
docs/PROJECT.md       this file
```

## The house

Three levels, all the same 14 × 12 m footprint except the smaller basement. Heights: basement floor −2.6 m (ceiling −0.2), ground floor 0 m (ceiling 2.8), upstairs 3.0 m (ceiling 5.7).

```
 UPSTAIRS                                GROUND FLOOR
   +-----------+---------+-----------+     +-----------+---------+-----------+
   |  Sewing   | Landing |  Bathroom |     |  Study    |  ^      |  Bedroom  |
   |  room     |  (attic |           |     |           |  | main |           |
   +-----------+  hatch) +-----------+     +-----------+  stairs +-----------+
   |  Child's  |         |  Box room |     |  Living   |  |      | Kitchen   |
   |  room     |         |           |     |  room     |         |           |
   +-----------+-window--+-----------+     +-----------+--door---+-----------+
                                                 north is up, x = -7 .. 7, z = -6 .. 6
 BASEMENT (x -3.3..1.7, z -2.24..3.45): one room under the hall. The cellar stairs come
   down under the main stairs, southwards, and land in the middle of it; the boiler stands
   against the east wall.
```

- **Main stairs** run along the hall's west wall between the doorways. They climb north from the front door to the landing, and some family photos hang beside them.
- **Cellar stairs** go down under the main stairs: a doorway in the back of the main staircase (from the hall, behind the stairs) opens onto them, and they descend southwards beneath it. The main stairs' steps are hollow from the fifth up (`Hallway/Staircase/Under` holds the side panel facing the hall, the soffit and the door frame), and the ground floor has its opening there (`Structure/Floor/CSGBox3D3`).

The house has **no light sources**: the lamps, lanterns, candles and bulbs are only props, unlit, and the fireplace is cold. It's lit by daylight through the windows. The present-day mess on the ground floor (knocked-over stools and crates, fallen books and papers, plaster, broken glass and leaves under the broken windows, a cold fireplace) lives in `scenes/decay/ground_floor_decay.tscn`.

| Room | Story details |
|---|---|
| Hallway | Shut front door (locked; the intro's first interaction), unopened letters, packed suitcases, grandfather clock at the far end, two dead bulbs, a gallery of 6 family photos, and a pale patch where a picture was taken down |
| Living room | Cold fireplace, one armchair facing it, a sofa under a dust sheet, a mantel clock and candlesticks. **The family portrait** hangs above the mantel (`LivingRoom/Pictures/FamilyPortrait`, an instance of `props/family_portrait.tscn`), facing the boarded front window; a crack runs from its corner up to the ceiling (`LivingRoom/MantelCrack`) |
| Study | Writing desk under the north (back) window with papers, reading glasses and an unlit oil lamp; a bookshelf with books pulled out onto the floor, moving boxes, a picture leaning on the floor |
| Kitchen | Table with an untouched tea set and a single candle, one chair knocked over |
| Bedroom | Gothic bed, a rocking chair turned towards it, a dresser mirror covered with a cloth (mourning custom), a small photo on the dresser |
| Landing (up) | Attic hatch with a pull cord (doesn't open yet), an unlit bulb and lantern, a portrait at the end of the hall |
| Child's room (up) | Small metal bed with a quilt, a night light, a porcelain horse on the windowsill, a toy basket and a baseball on the floor |
| Sewing room (up) | Spinning wheel, a dress form facing the door, furniture under dust sheets, an oil lamp |
| Bathroom (up) | Clawfoot tub with a little cold water and a rubber duck, a candle on the rim, an uncovered ornate mirror, a towel |
| Box room (up) | Everything packed away: boxes, crates, a suitcase, a rolled rug, and four framed pictures turned to face the wall (a story hook) |
| Basement | Rusty gas boiler with its flue into the wall, a bare pull-chain bulb; in the present, rubbish: bin bags, cardboard boxes, old papers, a tin, a plank (plain low-poly shapes, `Neglect/Rubbish`) |

### Story routes in the house

- **The family portrait** hangs above the living-room mantel (`LivingRoom/Pictures/FamilyPortrait`, an instance of `props/family_portrait.tscn`), in every era. In 2026 it's dusty: first a press (*Look at the photograph*), then a hold (*Wipe the dust from her face*); in 2001 it's clean and a press (*Touch the glass*).
- **The girl** comes in through the open front door behind him (`Marks` in `main.tscn`: `GirlPorch`, `Door`, `Hall`, `HallTurn`, `LivingDoor`), to the portrait (`GirlCabinet`, pointing at `GirlPoint`), and out (`GirlGone`). In the changed present she crosses the hall (`GirlHall` → `GirlDoorway`), leads him out to `GardenTurn` and runs on round the west corner of the house (`GirlBed`, `GirlBench`, `GirlCorner`, `GirlAround`).
- **Grandma's garden** (changed present only, `Reunion/Garden`): the team's `props/front_garden.tscn` (beds either side of the path), her bench facing the west bed, a side table, the potting bench under the living-room window, cosmos in pots (by the front door too), a label with Maggie's name. She works at her pots (`EleanorPots`) and sits on the bench (`EleanorSeat`, Daniel at `DanielSeat`).
- **2001:** Danny comes to in front of the portrait (`ChildStart`). Grandma's corner is in the front garden, west of the path, seen through the living-room window: her bench (facing the path), the table with the seed tin and Maggie's photo, the potting bench under the window, empty pots. Danny finds the gardening magazine on the sitting-room coffee table. The planted pot goes by the front door (`PotByDoor`). The tear-off calendar (*12 May 2001*) is in the kitchen, beside the doorway.
- **The shed** (`Exterior/Shed`, `props/shed.tscn`) stands east of the house, doors to the front yard. It's Grandpa's workshop, for the second visit: a workbench with a vice, a plane, a mallet and a half-carved bird, a tool board (saw, hammer, chisels, brace, rope), a shelf of tins, boards leaning in the corner, a sawhorse, a stool, a crate, a bucket, an unlit lantern. Its two plank doors (`props/shed_door.tscn`, door.gd) open outwards with E; the left one has dropped on its hinges and hangs ajar. In 2026 it has cobwebs and dust (`Neglect`, era_now).

### How `house.tscn` is organised

- **WorldEnvironment / MorningSun:** global mood (see the visual rules below).
- **Structure:** floor, ceiling, walls, window frames and glass, built from CSG boxes. Doorways and window holes are *subtraction* boxes inside `Walls`. They must stay *after* the wall boxes in the node order, or they won't cut.
- **Hallway, LivingRoom, Study, Kitchen, Bedroom:** each holds a `Furniture` CSG node (simple shapes such as rugs and the bookshelf), the furniture models, its lights and a `Pictures` node.
- **Exterior:** an instance of `scenes/exterior.tscn` (open that scene to edit the outside). It contains:
  - `Shell`: outer wall cladding, roof, chimney and porch, which exist in both eras. The cladding's window and door holes are subtraction boxes, and must match the windows in the floor scenes.
  - `Ground`: the yard and the path, with a hole cut where the house stands, so it doesn't poke into the basement.
  - `Boundary`: invisible walls along the fence line.
  - `Fence`: the rail fence and the gate, standing open (an instance of `props/yard_fence.tscn`), in both eras.
  - `FrontDoor`: the door's Interactable and its locked sound.
  - `Shed`: Grandpa's workshop east of the house (an instance of `props/shed.tscn`), in both eras; its cobwebs and dust are `era_now`.
  - `Now`: the present only (dead trees, weeds, the gate's creak, boarded and broken windows, fallen slates, ground mist, wind).
  - `Then`: the past only: an instance of `then/exterior_then.tscn` (the sun, the trees in young leaf, `SpringLawn` turning the yard green).
- **Neglect** (present only, group `era_now`): `Cobwebs`, `DustMotes`, `Dust` (decals), `Decay` (the instance of `decay/ground_floor_decay.tscn`) and `Sounds` (wind moaning down the cold fireplace's chimney, random floor and ceiling creaks). Looping or ambient sounds go in the `ambience` group so the intro silences them when it pulls you into a photo.
- **Doors:** the front door and the four ground-floor room doors (`upstairs.tscn` has its own `Doors` node for the four upstairs rooms).
- **Then:** an instance of `then/ground_floor_then.tscn` (the past only; `upstairs.tscn` has its own).
- **Upstairs / Basement:** instances of `upstairs.tscn` and `basement.tscn`, organised the same way (Structure, one node per room, Neglect). Open those scenes to edit those floors.

### Stairs (read before changing them)

The player is a `CharacterBody3D`, and it can't climb real steps. Each staircase therefore has three parts:
- **`Steps`:** the visible steps, with no collision.
- **`Ramp`:** an invisible sloped collision box laid over the step edges. This is what you actually walk on.
- **`UnderStairs`:** a low invisible box that stops you walking into the solid stair block from the side.

If you move or resize a staircase, move its `Ramp` with it, and keep the matching opening in the floor or ceiling above (a subtraction box in `Structure/Ceiling` or `Structure/Floor`) long enough for headroom. Too short an opening and the player's head catches on the edge halfway up.

### Doors and interaction

- **Two door scenes, so the entrance stands out:**
  - **`scenes/props/front_door.tscn`:** the heavy, dark-stained wooden door, used only for the front door.
  - **`scenes/props/room_door.tscn`:** a painted six-panel door with aged off-white paint, a brass knob and its own painted frame, used for every room.
- **Settings in the Inspector** (both scenes use `scripts/door.gd`):
  - **`start_open`:** 0 = shut, 1 = fully open. Some doors are deliberately ajar.
  - **`swing`:** which side of the wall it opens to. All current doors use −1, so they open into the room.
  - **`locked`:** a locked door rattles instead of opening. The front door is locked.
  - **`tint`:** multiplies the paint or wood colour. Each room's door has a slightly different paint (pale green, faded blue, cream…).
  - **`leaf` and `hinge_axis`:** which part swings and around which axis. These are set inside each door scene; leave them alone.
- **Changes only show in-game.** Open angle and tint are applied when the game runs, so the editor always shows doors shut and untinted.
- **To add a room door:** drag `room_door.tscn` into a doorway, centred in the wall. A standard doorway is a 1.0 × 2.1 m subtraction box, and the door's frame covers its edges. Rotate it so it lies in the wall: 0° for walls running east–west, ±90° for walls running north–south.
- **How doors are used:** each door has its own `Interactable` (`LeafBody/Interactable`), which swings with the leaf, and its `interacted` signal opens or closes the door. The front door is different: its `use_interactable` points at the intro's `Exterior/FrontDoor` interactable, so one press triggers both the intro (locked sound, subtitle) and the door's rattle, and the door's own interactable is switched off.
- **Making something usable with E:** use the `Interactable` system (see `scripts/interactable.gd`): an `Area3D` with that script plus a collision shape, then connect its `interacted` signal.

### The player: first and third person

The game is first person in the house and **third person inside the memories** (the pictures). One `Player` scene handles both views:

- **Switching:** call `player.set_view_mode(player.View.THIRD_PERSON)` in the past, and `View.FIRST_PERSON` back in the present. The direction the player faces carries over between views. In debug builds, V toggles it for testing.
- **Third-person camera:** sits over the right shoulder on a `SpringArm3D`, so it pulls in instead of going through walls. Mouse look orbits it, and WASD moves relative to the camera. Its height and length are the scene's (`CameraPivot`, `SpringArm3D.spring_length`): 1.55 m and 2.2 m for Daniel; the past sets Danny's to 1.0 m and 1.8 m. A cutscene's framed shot (`frame_subject` with an offset) moves the boom to the subject and puts it back on his shoulder afterwards.
- **`Body`:** where the character model lives. It's only visible in third person and turns smoothly towards the walking direction (its front is −Z).
- **The character, "the heir":** a man around 30 in an olive jacket over a striped shirt, jeans and worn brown shoes, with short messy brown hair. He was built with MakeHuman (the MPFB plugin in Blender), so he's CC0.
  - **In-game model:** `assets/models/player/heir.glb` (1.80 m tall, 52-bone skeleton with Mixamo names, so Mixamo animations fit directly).
  - **Editable source:** `assets/models/player/source/heir.blend`, with textures packed in. Godot ignores this folder.
  - **To change him:** open the `.blend`, edit the `Heir` character (MPFB panel), then re-export. The export steps are: make an export copy, bake modifiers and remove helpers, apply shape keys, then export a GLB with skinning, `+Y up`, and no animations, to `heir.glb`. **Before exporting, run the `straighten_spine.py` text block** (stored in the .blend, Scripting tab) with the export rig selected. Also: the eyebrow material's bump map must stay disconnected. The glTF exporter turns it into a normal map made from the brow colour image, and Godot then compresses that image as a normal map, so the brows render yellow-green. MakeHuman's male skeleton zigzags in the middle of the spine (Spine1 leans back 24°, Spine2 forward 17°). Godot reads bone directions from joint positions, so without this every animation gives him a hunchback. The script moves those two joints onto a straight line without moving the mesh. In `player.tscn` the model is turned 180° inside `Body`, because MakeHuman characters face +Z.
- **Animations:** realistic motion capture from **Mixamo**, merged into one file, `assets/animations/mixamo/mixamo.glb`, imported as an *animation library*. Clips: `Idle` (Breathing Idle), `Walk`, `Sad_Idle`, `Sad_Walk`, `Standing_Idle`, `Talking`, `Interact` (Picking Up Object).
  - **Source files:** the original Mixamo downloads are in `mixamo/source/` (Godot ignores that folder). To add a clip, download it from mixamo.com (FBX Binary, Without Skin, 30 fps, "In Place" for walks), put it there, then in Blender import every FBX, rename each action to the clip name, put them as NLA tracks on one armature and export a GLB with animation mode "NLA tracks". Set its loop mode in `mixamo.glb.import`.
  - The Mixamo import softens the two idle clips and removes the repeated opening frame from both walk loops. Grandma eases into `Sad_Idle` when she returns to Maggie’s photograph.
  - Grandma uses the knee bend from the Quaternius `Fixing_Kneeling` clip to lift the pot and set it by the door. Her wrist and finger poses follow the clay throughout.
  - **How the clips fit him:** both skeletons are retargeted to Godot's humanoid profile using the bone maps in `assets/animations/bone_maps/`. That gives them the same bone names, so the clips play on the heir.
  - **His import has "fix silhouette" on (threshold 2°).** It straightens his A-pose rest pose to the T-pose the clips were made for. Without it his arms and legs come out wrong. Keep it on if you re-export him. **The animation library has it on too** (`mixamo.glb.import`), so both sides share the same reference pose. Both use the same **filter, `LeftShoulder, RightShoulder`**: Mixamo's collarbones are level, MakeHuman's slope down 29° like real ones. Without the filter Godot lifts them to level, and every character walks around in a permanent shrug with boxy shoulders. If only the characters have it, every pose comes out offset (hunchback, chest leaning back).
  - **`Body/AnimationTree`** blends Idle and Walk by speed, and plays Interact once when E is pressed in third person.
  - **`PostureFix`** (`scripts/posture_fix.gd`, a SkeletonModifier3D under his skeleton) corrects every clip after it plays:
    - *Collarbones* (`shoulder_amount`): lifted back to rest, with the upper arms turned back by the same amount. On MakeHuman's sloped collarbones the Mixamo walk drops them a further ~16°, so without it he looks narrow whenever he walks. Just overriding the collarbones with Idle's is wrong: the arm swing is built around the dropped collarbones, so his arms swing out wide.
    - *Waist* (`waist_forward_deg`, 7°): every clip leans his torso back 7–9° from the Spine bone, with the neck tipped forward to make up for it. The Spine is tilted forward and the Neck back by the same amount, so the torso stands about straight and the head still faces where the clip points it.
  - **Walking speed in third person** is `third_person_speed` (1.2 m/s). `Stage.walk_clip_speed()` scales the clip to each character’s hip height. A staged walk uses the speed of the move to its next mark.
  - **Other clips in the library:** `Sad_Idle`, `Sad_Walk`, `Standing_Idle`, `Talking`. Add them to the tree as needed.
- **Interaction in third person:** the player's one `Interactor` moves from `Camera3D` to the third-person camera when switching views. The HUD and `intro.gd` keep working, because it's the same node. Its `reach_offset` is set to the camera's distance behind the player, so reach and each Interactable's `max_distance` still count from the player. Keep the game starting in first person: `intro.gd` finds the Interactor at `Player/Camera3D/Interactor` when it starts.

### The first visit (`scenes/past_may_2001.tscn`, `scripts/past_may_2001.gd`)

Story_Script.md S03–S04. It must be loaded with `Era.current` already set to `THEN` (`intro.gd` does that; in debug builds F9 at the house jumps straight in), or the past's dressing is missing.

1. **Arriving:** Danny, eight, in front of the portrait, in third person (`Player.body_scene` is Ansel's model, its paper hat hidden and his dad's hair on (`Cast.dress`); first person sees from his eyes, not an adult's; `walk_clip_speed` is lower for his short legs; the camera sits lower and closer). The scene fades in from daylight white; a caption says *12 May 2001*. Through the open front door Grandma talks to Maggie (`CALLING`), then puts her sister's photo down on the table.
2. **Grandma:** on her bench (`SitPose`), her hair darkened for her age then (`Cast.younger`). *Talk to Grandma* plays `TALK`; she shifts along the bench to make room.
3. **The packet:** *Look in the tin* cuts to `Cameras/Packet` (the handwriting is a Label3D on `QuestProps/SeedTin/Packet`), then `PACKET`.
4. Danny opens the magazine on the sitting-room coffee table. A and D turn pages, and E keeps the cosmos spread open. He carries it by both edges and sets it flat between the photo and seed tin, facing Grandma. He steps away before she gets up for the packet.
5. *Hold it steady* brings Danny to the short end of the 64 cm potting bench. His wrists follow `SteadyLeft` and `SteadyRight` as Grandma scoops twice and sows Maggie’s seeds. She grips `LeftSide` and `RightSide` to carry the pot to the door, pauses by the photo, thanks Danny and sits back down.
6. **Back:** before her thanks the portrait says "I'm not ready to go."; after, his hand reaches up to the glass, the garden fades, and `present_garden.tscn` loads with `Story.grandma_saved` and `Story.back_from_past`. A hint comes after about 45 seconds stuck on the magazine or the pot.

### The changed present (`scripts/reunion.gd`)

Story_Script.md S05–S06. Completing the first visit loads `present_garden.tscn`, which inherits the grandmother map. Daniel stands in front of the portrait while Grandma's part blooms into colour (`FamilyPortrait.bloom`), the dust still on the others; the girl crosses the hall to the doorway, `Girl/Talk` becomes *Take her hand* (her right hand follows `Girl/OfferHand` as she turns to lead him), and she walks him out, Daniel a step behind (`_physics_process`). At `GardenTurn` she lets go and runs on out of sight. Near Grandma (`_met`) she sets down her watering can and turns; *Hug her* switches the player to third person so his body shows, their arms wrap around each other (`Hug.wrap_arm`), seen from a slowly circling camera, until *Let go* (a HUD prompt). When Daniel chooses *Sit with her*, the camera moves in front of the bench. Black bars frame them as Eleanor straightens a cosmos and they talk about Maggie. *Stand up* returns control to Daniel. Then `Story.reunited`, a caption, and in the living room the line about Grandpa.

### The family portrait (`scenes/props/family_portrait.tscn`)

Grandpa (the ferryman's model, no cap) and Grandma (the grandmother's, hair darkened), Mom and Dad (Sive's and Bram's models) and Danny at eight (Ansel's, with Bram's short brown hair) in front, in a photographer's studio, early 2001. Danny's right hand is blurred: he moved just before the shutter (the studio averages frames of the hand moving). `scripts/portrait_studio.gd` renders it from the character models: `godot --path . res://scenes/debug/portrait_studio.tscn` writes `assets/textures/family_portrait/family_portrait.jpg` (in colour), `family_portrait_mask.png` (who is where: red Grandma, green Grandpa, blue Mom and Dad, white Danny, blurred), `parents_photo.jpg` (on the living-room nightstand) and `maggie_photo.jpg` (on Grandma's table in 2001), and prints where Grandma's face and Danny's hand are (`FamilyPortrait.FACE_UV`, `HAND_UV`). `shaders/portrait.gdshader` shows it as an old black-and-white print under dusty glass (`set_dust`, `set_wiped` clears a patch round her face) and brings each person's colour back on its own (`FamilyPortrait.set_colour(Part.ELEANOR, 1.0)` or `bloom(...)`). Re-render after changing a character's look.

How the story scenes are put together:
- **Positions are `Marker3D`s under `Marks`**; a marker's −Z is the way the person faces. Move a marker to restage a step. People walk in straight lines between marks (`Stage.walk`), with no pathfinding, so keep the lines clear of furniture.
- **`Stage`** (`scripts/stage.gd`, a node in each story scene) does the staging: `stand`, `walk`, `turn`, `face`, `reach` / `release` (two-bone IK for hands), `play` (a clip), `line` (a subtitle, waited until read) and `wait` (stops while paused).
- **`Story` autoload** carries the outcome between scenes: `door_unlocked`, `visited_past`, `grandma_saved`, `reunited` and `back_from_past`.

### Story characters (NPCs)

**Who plays whom in the new story** (`scripts/cast.gd`): Daniel is the heir; Danny (Daniel at eight) is `ansel` with Thomas's short brown hair in place of the curls (`Cast.dress` fits Bram's `short02` to his head); Grandma (Eleanor) is `grandmother`, in 2001 too, her hair darkened; Grandpa (Arthur) is `ferryman`, cap hidden; Mom (Claire) is `sive_venn`, Dad (Thomas) `bram_venn`; the girl (Lily) is `lily`: as the guide (S01–S06) she is a ghost only Daniel sees, a `Ghost` node under `Girl` in `main.tscn` (`scripts/ghost.gd`: 38% opaque, a faint edge glow, no shadow, wavering; what she carries stays solid), her recorded lines played through the echoing `Ghost` audio bus (`Stage.ghost_line`, `default_bus_layout.tres`) with echoing subtitles; after Grandpa’s story Lily appears solid in the room and uses her ordinary voice and footsteps; Audrey is `audrey`; Maggie, only in a photo, is `senna_venn` in a straw hat. `lily_rig.glb` has its own bone names, mapped in `assets/animations/bone_maps/lily_bone_map.tres` (import settings like the others: bone map, fix silhouette).

Built the same way as the heir: MakeHuman/MPFB, with the same 52-bone Mixamo-named rig, retargeted with `heir_bone_map.tres`, "fix silhouette" on (as on the animation library), and the shared Mixamo animation library. Each one comes from its sheet in `docs/characters/`.

| Character | Scene to drop into a level | Model | Look |
|---|---|---|---|
| Senna Venn | `scenes/characters/senna_venn.tscn` | `assets/models/characters/senna_venn/` | 1977: late thirties, sturdy, broad face with high round cheeks, light skin (changed from the sheet's medium-brown on request), beauty mark under the left cheekbone, almost-black hair pinned back low, dark teal knit cardigan, brown skirt, black boots |
| Leda Venn | `scenes/characters/leda_venn.tscn` | `assets/models/characters/leda_venn/` | 1977: fourteen, lanky, warm olive-brown skin, dark hair with a heavy side fringe and a braid, dull mulberry top, dark skirt and stockings, lace-up boots |
| Davor Venn | `scenes/characters/davor_venn.tscn` | `assets/models/characters/davor_venn/` | 1977: late thirties, wiry, long face, strong straight nose, slightly downturned eyes, light olive skin, dark hair receding at the temples, tobacco-brown work jacket over a pale shirt, charcoal trousers |

**The Lower Bell (1946)** — source `assets/models/characters/source/lower_bell.blend`, viewer `scenes/debug/lower_bell_cast.tscn`:

| Character | Scene | Look |
|---|---|---|
| Bram Venn | `scenes/characters/bram_venn.tscn` | late twenties, broad shoulders, short neck, wide jaw, dense low brows, chestnut hair, smoke-brown work jacket, grey shirt, charcoal trousers, heavy boots (dry, as in the rehearsal) |
| Sive Venn | `scenes/characters/sive_venn.tscn` | about thirty, broad jaw, dense brows, faded indigo work coat with the cream blouse at the neck, dark skirt, thick stockings, laced boots, plain headscarf (`Sive_headscarf` mesh) |
| Ferryman | `scenes/characters/ferryman.tscn` | fifties, broad hips, grey moustache, weather-red nose, blue-grey eyes, low dark cap, mustard-brown oilskin, dark trousers, river boots |
| Mill foreman | `scenes/characters/mill_foreman.tscn` | early fifties, thick waist, narrow chin, flattened dark hair, dark wool vest over a pale shirt, ink on the right cuff |
| Relieved mill worker | `scenes/characters/relieved_mill_worker.tscn` | early forties, lean, high cheekbones, fair-brown hair, close cap, brown twill coat with a stitched patch on one elbow |
| Ridge watchkeeper | `scenes/characters/ridge_watchkeeper.tscn` | forties, tall and long-limbed, grey-green coat with a pale shoulder patch, knit cap, scarf at the neck, brown gloves |

**The Red Parcel (1960)** — source `assets/models/characters/source/red_parcel.blend`, viewer `scenes/debug/red_parcel_cast.tscn`:

| Character | Scene | Look |
|---|---|---|
| Audrey (the protagonist's wife) | `scenes/characters/audrey.tscn` | about twenty-three, short, light olive-brown skin, honey-blonde bob, chalk-blue shirt, utility apron with a pocket, charcoal skirt, round-toed lace-ups |
| Tovin Pell | `scenes/characters/tovin_pell.tscn` | about twenty-five, tall and narrow, brown skin, black tightly curled hair, sand shirt, asphalt-grey jacket, slate trousers, old lace-ups |
| Daughter (the blonde girl) | `scenes/characters/daughter.tscn` | about five, very fair skin, rosy cheeks, light blue eyes, long bright-blonde hair, cream blouse, cornflower skirt, white socks, red shoes |
| Lily (the blonde girl, Daniel's daughter) | `scenes/characters/lily.tscn` | about five, fair, blonde with a blue ribbon, yellow cardigan over a cream dress, red shoes (`lily_rig.glb`, its own rig and bone map) |
| Ansel (Danny, Daniel at eight, in the past and the portrait) | `scenes/characters/ansel.tscn` | five, round cheeks, dark curls, oatmeal shirt, ink-blue shorts with braces, pale socks; his red paper hat (`Ansel_paperhat_export`) is hidden in the game. Restored from git history for the new story |
| Grandmother | `scenes/characters/grandmother.tscn` | mid-sixties, fair skin (like the protagonist and his daughter), short grey hair, plum top, dark skirt, dark stockings |
| Depot porter | `scenes/characters/depot_porter.tscn` | late thirties, compact, flushed light-brown skin, cropped hair, navy depot jacket, soft-brimmed cap, grey cloth at one wrist |

- **These eleven are generated by script.** Each `.blend` holds two text blocks: `character_tools.py` (build, recolour, headwear, export) and `character_specs.py` (one entry per character: body sliders, face targets, outfit, colours). To change a character, edit its entry, run both blocks in Blender's Scripting tab, then `build(SPECS['Audrey']); dress(SPECS['Audrey']); export('Audrey', '<path>.glb')`. Texture work files go to the `TEX` folder named at the top of the tools block (a temp path: change it on another machine). The script needs the MPFB add-on with the MakeHuman system assets, and macOS `sips`.
- **How their look is made with one outfit mesh each:** colours are painted through the UVs by position (sleeves, apron, braces, patches), and stockings, socks, gloves, the moustache, cropped hair and the blouse or scarf in a neckline are painted onto the skin texture. Caps and the headscarf are simple fitted shells that follow the head bone.
- **Their opaque textures are JPEG** (about 3–5 MB per model instead of 12). They are converted with `sips`, because Godot's loader rejects the JPEG files Blender writes itself.
- **Not modelled for these ten:** Bram's flood-soaked state and the ferry-steps photo pose, Sive in 1994, Neris and Tovin's later ages, the watchkeeper's chin scarf, Neris's workbag and grey coat, the porter's metal button, the foreman's tie-less collar (the suit mesh has a tie, painted as shirt). The foreman, worker and watchkeeper sheets are "if shown" references, so those three are first passes.
- **Using a character scene:** each one is the model, turned to face −Z, plus an `AnimationPlayer` that autoplays `Idle`. Call `$AnimationPlayer.play("Talking")` (or `Sad_Idle`, `Sad_Walk`, `Walk`, `Standing_Idle`…) for other clips.
- **Editable source (Venn family, 1977):** Senna, Davor and Leda are in `assets/models/characters/source/venn_couple.blend`, with textures packed in.
- **Recoloured outfits and skin** are packed images inside that file (`senna_outfit_diffuse`, `davor_outfit_diffuse`, `senna_skin_diffuse` with the beauty mark, and so on). The original MakeHuman pack files are untouched.
- **Re-exporting:** the same steps as the heir, including `straighten_spine.py` for Davor and for Leda (her teen skeleton has the same zigzag as the male one; Senna's is straight).
- **After re-exporting a character over an existing `.glb`,** delete its extracted `.png` files (and their `.import` files) next to it before Godot reimports: Godot keeps the old extracted textures otherwise. Check that edited images were re-packed in Blender first: the exporter writes the packed bytes, not the pixels in memory. Make an export copy, bake modifiers and remove helpers, apply shape keys, then export a GLB without animations to `assets/models/characters/<name>/<name>.glb`.
- **Known gaps:** Senna's checked blouse isn't a separate layer, because the pack has no cardigan-over-blouse outfit, so her top reads as one teal knit. Davor's wind-reddened ears aren't painted in. Leda's coat and school cardigan are one layer for the same reason; her eyebrow's pointed rise and the nicked coat button aren't modelled.

## Graphics quality (`scripts/graphics.gd`)

The `Graphics` autoload holds the quality, Low / Medium / High. The Graphics button in the main menu and the pause menu steps through them, and the choice is kept in `user://settings.cfg`. The first run picks Low on an integrated GPU and Medium otherwise. Scenes don't do anything for it: lights, meshes and environments are adjusted as they appear, and put back exactly as made for High.

| | High | Medium | Low |
|---|---|---|---|
| Look | as made | the same, cheaper | for integrated GPUs |
| Sun shadows | as each light is set (the yard's whole 100 m, 4 cascades) | 30 m, 2 cascades, 2048 map; grass, particles and props under 0.6 m cast none | as Medium, but 20 m and rougher shadow edges |
| SSAO / SSIL | full resolution | half resolution, low | off |
| Glow | on, smooth upscale | on, plain upscale | off |
| Fog | volumetric | volumetric, coarser grid | plain distance fog in its place |
| 3D resolution | 100% | 100% | 75%, FSR-sharpened |

Measured on an AMD integrated GPU at 1920 × 1080, vsync off (fps):

| | High | Medium | Low |
|---|---|---|---|
| Hall (2026) | 34 | 40 | 47 |
| Living room (2026) | 34 | 40 | 72 |
| Garden, looking at the house | 35 | 42 | 74 |
| 2001 garden | 42 | 51 | 91 |

Medium mostly saves on the sun's shadows: on High the shadow pass draws the whole yard (about 1,500 extra draw calls and 3 million triangles) even indoors. When you add something, keep in mind what Medium and Low drop: a small prop casts no shadow there, and Low has no volumetric fog, SSAO or glow, so don't make a moment depend on them.

**The web build** (`export_presets.cfg`, preset "Web", to `build/web/`) runs on the Compatibility renderer (WebGL 2), which has no volumetric fog, fog volumes, SSAO, SSIL, SDFGI or TAA, and ignores a ReflectionProbe's interior ambient. `Graphics` stands in for them there at every quality: plain distance fog lit by the scene's ambient light (`WEB_FOG_LIGHT`) and over the sky, and indoors the ambient light and that fog are brought down to the indoor probe's (`Neglect/IndoorAmbient`), so the sky doesn't light the rooms. The preset includes `*.json`: the voice lines read `manifest.json` at run time, and Godot leaves non-resource files out of an export. To try the web renderer without exporting: `godot --path . --rendering-method gl_compatibility`.

## Visual rules (keep the mood consistent)

- **Foggy morning, not horror.** The present is an early, overcast morning: a pale grey sky that's a little brighter and warmer in the east, a weak low `MorningSun` with soft shadows, and white-grey fog (global volumetric fog plus the ground mist in `exterior.tscn`). The house has no light sources, so rooms are lit only by daylight through the windows. The light-coloured trims outline the windows and door against the dark siding. The past (1977) is a winter night: see "Now and then".
- **If you add a light** (in the past, say), keep it weak with a short range (energy about 0.5–1.6, range 3–6 m), with shadows on. Warm light from lamps, candles and fire is orange, roughly `1.0, 0.62, 0.32`. Add `scripts/flicker_light.gd` for flames (`strength` 0.15 for a calm flame).
- **Keep the sun's shadows sharp indoors** (`light_angular_distance = 0` on `MorningSun` in `house_dark.tscn`). A soft sun blurs its shadow with per-pixel samples that reach past the thin walls: the rooms fill with grain, a corner lights up, and a wall the sun can't reach looks sunlit. The rooms get their light from the indoor fill (`Neglect/IndoorAmbient`) instead.
- **A light inside a lamp model needs the model's shadows turned off**, or it throws a big black shape on the ceiling. Attach `scripts/lamp.gd` to the lamp model's root node (as on the oil lamps, lanterns and bulb). It extends `no_shadow.gd`, and in the present it also puts the model's flame and glow out (unless `lit_in_present` is ticked), so the lamps read as unlit props. Don't use "Editable Children" to switch shadows off mesh by mesh: Godot then copies the whole mesh into the scene file and it grows by megabytes.
- **Colours are faded:** the environment cuts saturation to 0.7. Exposure is 1.0, and that one number (`tonemap_exposure` in `house.tscn`) controls overall brightness, together with the ambient light from the sky (`ambient_light_energy`, 0.8).
- **The world is old and worn:** prefer vintage or antique assets, dirty textures and dust. Avoid anything modern, clean or bright.

## How to work on the house (in the Godot editor)

Open `scenes/house.tscn` and edit it directly. There is no generator script any more.

- **Move or rotate furniture:** select the model node under its room and use the move/rotate tools.
- **Add a cobweb:** drag `scenes/props/cobweb.tscn` into the scene. Its origin is the anchor point (top centre), so put it in a ceiling corner, turn it to span the corner diagonally, and scale it (1 = 1 m wide).
- **Add dust or grime:** drag in `scenes/props/dust_decal.tscn`. It sprays down onto everything inside its box. Set `Size` to cover the surface (keep Y small, about 0.15, for table tops) and rotate it so repeats don't line up.
- **Add floating dust:** drag in `scenes/props/dust_motes.tscn`. One per room is enough; it fills about a 4 × 2.4 × 4 m box. The specks are soft and tiny, fade in and out, and only show where there's light, like real dust.
- **Editing a prop scene** (cobweb, dust, doors) updates every copy in the house. Don't override a prop's mesh or material on a single copy in the Inspector: that saves a private copy, and later changes to the prop scene won't reach it.
- **Add a light:** the present has none on purpose. Lights that only exist in the past go in the floor's `scenes/then/` scene (its root is in `era_then`): an `OmniLight3D`, shadows on, kept weak.
- **Add a memory picture:** duplicate an existing picture node (for example `Hallway/Pictures/HallPicture1`). It must stay in the **`memory_pictures`** group, which is how the game will find them. The picture's front faces its local +Z axis.

### Now and then (the era switch)

The same house is used for the present (late autumn 2026) and for the past (12 May 2001 so far). The `Era` autoload (`scripts/era.gd`) knows which era the game is in (`Era.current`, `Era.is_now()`).
- Put a node in the group **`era_now`** if it only exists in the present (dust, debris, broken glass, the dead garden), or **`era_then`** if it only exists in the past (lit lamps, flowers). Untagged nodes exist in both. A tagged node takes all its children with it. (Node panel → Groups.)
- When a scene loads, nodes of the other era are **freed**, not hidden: hidden CSG and physics bodies would still collide. In the editor you see both eras at once.
- Something that sits in a different place in each era needs two copies, one in each group.
- To switch era: set `Era.current`, then change scene (the intro does this when it pulls you into the portrait, and the past sets it back).
- **The past's look** lives in `scenes/then/`, one scene per floor, instanced into the floor scene as `Then`, the same way `decay/` holds the present-day mess. Open those to edit lamps, fire, sofa, curtains, plants and so on. Furniture that only exists in the present (dust sheets, moving boxes, the knocked-over chair, the hallway suitcase) is tagged `era_now` in the floor scenes.
- **Day instead of fog:** `scripts/era_environment.gd` on `WorldEnvironment` swaps in `then/day_environment.tres` in the past (a clear spring sky, a warm ambient, a little haze). `MorningSun` is `era_now`; the `Sun` is in `exterior_then.tscn`. Lamps, candles and the fire are out in both eras (`lamp.gd`).
- **Door paint:** the front door and room doors use the shared `assets/materials/snow_white_door_paint.tres` material.
- **The past's living-room furniture** (sofa, coffee table, green chair) has its own collision boxes (`LivingRoom/Collision` in `ground_floor_then.tscn`): eight-year-old Danny walks there. Other past-only furniture has none yet.

### Making something usable (press or hold E)

1. Add an `Area3D` and attach `scripts/interactable.gd`. Give it a `CollisionShape3D` that covers the object, a bit bigger than it.
2. Set `Mode` (Press or Hold), `Hold Time`, `Max Distance`, and whether it's `Enabled`.
3. Connect its `interacted` signal (fires on a press, or when a hold completes). `progress_changed` reports hold progress (0..1), which the intro uses to drive the zoom, sepia and ticking.

The player's `Interactor` (a ray from the camera) finds it. Walls and window frames block the ray; glass doesn't. The HUD shows the key in a circle, and for holds a ring fills around it.

### Thoughts, prompt labels, footsteps and moving between places

- **Something to look at:** add an `Area3D` with `scripts/thought.gd` and a collision shape, and type its `Lines`. Pressing E shows them as subtitles (the scene needs the HUD).
- **Prompt text:** an Interactable's `Prompt` shows under the key ("Go to Bellwash", "Wipe the dust"). Leave it empty for just the key.
- **Disabled interactables** don't block the look ray, so something behind one can be used.
- **Dust sheets:** the covered furniture in the present (`Covered*` boxes, the living-room sofa, the bedroom sheet) uses `shaders/dust_sheet.gdshader`: cotton with folds down the sides, stains and dust on top, in world space, so any box can wear it.
- **Window grime:** `Exterior/Now/WindowGrime` has one quad per pane, just outside the glass (the window_dust shader, no Interactable). A pane with no glass left gets one too, with `instance_shader_parameters/broken` set to a seed: that knocks a jagged hole through it. `Exterior/Now/LivingWindowDust` covers the strip of glass between the boards. A new window needs its own quad. Seen from inside, the grime glows a little with the daylight.
- **Echo:** the `Ghost` audio bus (`default_bus_layout.tres`: delay taps, feedback and a large reverb) is for the guide girl: her voice lines (`VoicedStage.ghost_line` plays her clip on it) and her footsteps. The opening (`main.tscn`, S01–S02), first visit (`past_may_2001.tscn`, S03–S04), and reunion (`present_garden.tscn`, S05–S06) speak their lines through `VoicedStage` like the later scenes.
- **Footsteps:** `player.gd` plays one every stride. People a cutscene walks (the girl, Grandma, and Daniel while she leads him) get a `WalkerSteps` node (`scripts/walker_steps.gd`) that does the same from how far they move. Both ask `StepSurface` (`scripts/step_surface.gd`) which sound the floor makes. To give a floor its own sound, select its collider (a CSG with Use Collision, a StaticBody3D, or a parent of either) and add the metadata `surface` = `wood`, `stone` (concrete, gravel) or `grass` (Inspector → Add Metadata). Untagged floors fall back to a guess from where the player stands: wood in the house and on the porch, concrete in the basement, grass outside. The flat's floor is `wood`, its landing `stone`, the porch `wood` and the lane `stone`.
- **Waiting in a cutscene:** use `get_tree().create_timer(seconds, false)`. The `false` makes the timer stop while the game is paused (Esc); without it the cutscene runs on behind the pause menu. Tweens made with `create_tween()` on a node already stop. A new scene the player walks around in needs a line in `PLACES` in `scripts/pause_menu.gd` for the pause menu's place and date.
- **Moving to another place:** fade the HUD to black, then call `Transition.travel("res://scenes/next.tscn", journey_sound)`. It frees the current scene first (two places are never loaded at once), plays the sound, loads the next scene meanwhile and switches when both are done. The next scene fades itself in.

### The bare trees

`scripts/bare_tree.gd` is a `@tool` node that builds a leafless tree from code. Drag a `BareTree` (or duplicate one under `Exterior/Now/Trees`) and change `Tree Seed`, `Height`, `Trunk Radius`, `Levels` and `Droop`. The mesh isn't saved into the scene, so it costs nothing in the file. Turn `Collide` off for trees the player can't reach.
- **Change walls, doors or windows:** edit the box sizes and positions under `Structure/Walls`, and move the matching window frame and glass too.

### Adding new assets

1. Prefer **CC0** sources: [Poly Haven](https://polyhaven.com) (models and textures) and [ambientCG](https://ambientcg.com) (textures). If you use anything with another licence, check it allows our use and note it.
2. Download the **1k glTF** (models) or **1k JPG** (textures) and put it in `assets/models/<id>/` or `assets/textures/<id>/`.
3. Godot imports it when you focus the editor. Drag the `.gltf` into the scene.
4. If the player shouldn't walk through it, give it collision: add a `StaticBody3D` with a box `CollisionShape3D`.
5. Add a line to `assets/CREDITS.md`.
6. Commit the asset **and its `.import` files**. Git LFS stores binaries automatically for the types listed in `.gitattributes`; for a new binary type, run `git lfs track "*.ext"` first.

## Git and teamwork

- **Large files go through Git LFS automatically** (`.bin .glb .jpg .png .wav .ogg .mp3 .fbx .blend` and fonts). Pulling downloads only the assets that changed.
- **Always commit Godot's `.import` and `.uid` files.** Scenes find assets by those IDs.
- **Each floor is its own file** (`house.tscn` for the ground floor, `upstairs.tscn`, `basement.tscn`). Two people editing the *same* file at once will cause painful merge conflicts, so say in chat which floor you're working on.

## Next steps (open for anyone to pick up)

- The second visit (S07–S08, 9 June 2001): Grandpa withdrawn by his workshop, the broken wooden bird, Henry calling the workshop; Grandpa's part of the portrait in colour (`FamilyPortrait.Part.ARTHUR`) and the first repairs in the house. The changed present already ends at the portrait with Grandpa's grey figure.
- Connect `present_honey.tscn` (S09–S10: Audrey's call, Grandpa mentioning Henry, Lily) after the second visit.
- The third visit: the parents arguing upstairs, the flower and the note, the cake; then the letter to his younger self.
- A younger model for Grandma in 2001, and hair for Mom (Sive) under her headscarf; sitting, hugging and gardening clips to replace the IK and SitPose.
- Record versions of the clock, the pull-in and the prologue’s synthesized sounds.
- Real photos for the other pictures in the house.
- Present-day mess for upstairs (the ground floor has a `Decay` scene, the basement its rubbish).
- The attic: make the hatch open and build the attic.
- Check performance on weaker machines (Forward+ with fog and shadows is fairly heavy).
