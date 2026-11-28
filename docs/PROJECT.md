# GIW — project guide

The one place to get context on what we're building and how to work on it. Keep it current when something changes.

## The game

A first-person 3D story game about **the butterfly effect**.

### Story draft

- In the [story draft](story.md#the-inheritance), an inheritance letter slides under Orin Rook’s apartment door and tells him where to find the house in Bellwash.
- A portrait of Senna alone above the mantel opens the [1977 packing memory](story.md#packing-and-departure). Senna has 30 seconds upstairs before the staircase leads into the departure animation. A brief prompt decides whether Orin finds the front door unlocked or has to enter through a window. Inside, he can enter four family memories in any order, with two behind local time shifts.
- Each family ending changes what appears in the hallway. All four good endings unlock Orin’s own memories in [The Last Light](story.md#the-last-light). The optional [A Place for Latch](story.md#a-place-for-latch) follows the dog Senna and Davor rescued and restores his portrait upstairs.

### Playable opening

- **The main menu (built):** the house in Bellwash at night, from the lane, in fog and light snow, with a slow piano theme and the wind. *Play* pushes in towards the house as everything fades to black, then the prologue starts. *Quit* closes the game. In the game, **Esc** pauses: over a blurred still it says where and when you are (*Bellwash, 3 February 1977, Senna's memory*), with *Resume* and *Exit* (back to the main menu).
- **The prologue (built):** Orin's rented flat in **Brinport**. A short cutscene with black bars: he's at the kitchen table, someone pushes an envelope under the front door, he turns round, the bars go and you have control. Picking up the envelope opens the letter and the deed full screen (each page can only be turned or put away after a few seconds). A thought then says to drive out there, but to look around first. A few things in the flat give a thought on E (the cup, the shirt over the chair, the calendar, the empty frame, the window). The front door first just opens onto an empty landing; after the letter it becomes *Hold E: Go to Bellwash*. He won't go without the car keys from the kitchen table ("I'm forgetting something...", then "The car keys. I left them on the table."). With them, the screen goes black, and you hear the door shut, the stairs, the car, the drive and steps on wet grass.
- **The opening at the house (built):** you arrive by the gate; Orin's car is parked on the lane behind you. Trying the front door, you find it locked, with a hint to look through the windows. Every window is grimy, the broken ones too. The boarded living-room window beside the door has a strip of glass between the boards: hold E to wipe it, and there's a portrait of a woman (Senna, the man's grandmother) above the mantel. Holding E on it pulls you into it: half a second of black, then her memory.
- **Senna's memory (built):** 3 February 1977, the evening the family leaves. A short scene in the living room, then a minute as Senna to gather three things upstairs (a checklist stays on screen; the things glow and are taken by walking up to them). When she goes downstairs, or the minute runs out, the family leaves. At the front door the moment slows down: a few seconds, shown by a bar, to take the keys from the hall table and lock up. See "Senna's memory" below.
- **Back in 2008 (built):** you come out beside the window, with only "Get into the house" on screen: the way in is for the player to work out. If she left the keys, the front door opens and the keys are on the hall table under dust. If she locked it, you pick up the loose stone by the path (it lies there from the start) and get in through the side window. The front door opens and shuts from both sides. The suitcases Davor carried to the car are gone from the hall, and whatever Senna left upstairs is still where she left it, with a thought from Orin on E.
- Choices inside memories ripple out and change things in the house.

The full narrative is in [the story draft](story.md), with character sheets in [the cast directory](characters/). The four later family memories are planned.

**Setting:** Brinport (where Orin rents a flat) and Bellwash, forty minutes upriver, are in **Rovess**, where the governing party once decided who could teach, get a work permit, or go on to secondary school. **Ordel** lies across the water. Placeholders of ours, easy to change: the clerk's name (H. Vell), Orin's address, the lane (Millrace Lane), plot no. 114/7, the deed's 1951 date and its holders (A. Rook, L. Rook). They're in `scenes/letter.tscn` and on the envelope in `scenes/apartment.tscn`.

**Mood (the present):** quiet and sad, not horror. An early, grey, foggy morning, with ground mist, bare dead trees and a house falling apart: missing slates, a boarded window, broken glass. Inside, there are no lights on at all: furniture is knocked over, with dust sheets, cobwebs, and a cold fireplace. **Mood (the past):** a winter evening after dark. The house is clean and lived in, lit only by its own lamps and the fire.

See the [apartment prologue spec](superpowers/specs/2026-11-28-apartment-prologue-design.md), the [opening prototype spec](superpowers/specs/2026-11-28-intro-design.md) and the [1977 memory spec](superpowers/specs/2026-11-28-memory-1977-design.md).

## Current state

| Done | Placeholder / missing |
|---|---|
| Three-level house (basement, ground floor, upstairs) with 13 furnished spaces and walkable stairs | Pictures show blurry sepia noise, not real photos (Senna's portrait is rendered in the engine) |
| First-person walking (WASD/arrows + mouse); third person for the memories | Only Senna's portrait can be focused; the other 33 pictures aren't hooked up yet |
| The prologue in Orin's Brinport flat: cutscene, letter and deed, thoughts, the car keys, *Go to Bellwash*, the drive over black | The flat is built from boxes and a few models; the shirt and coat are rough |
| The opening: arriving by the gate on a foggy morning, the locked door, wiping the glass between the boards, Senna's portrait, hold-to-focus, the pull into the memory | The four family memories, the time shifts and Orin's own memories from the story |
| Senna's memory: the 1977 house, the tableau, a minute of packing with a checklist, the departure with Davor and Leda, the slowed-down key moment | Davor and Senna don't visibly hand anything over |
| Back in 2008 with the door as she left it: unlocked with the keys on the hall table, or in through the side window with a stone | Nothing happens yet once you're inside in the present |
| The outside: yard, path, porch, roof, chimney, fence, bare trees, mist, grimy windows, the lane with Orin's car; the player can't leave the yard | The basement has no 1977 dressing (the memory doesn't go there) |
| Now/then era switch (`Era` autoload + `era_now`/`era_then` groups); `Story` autoload for what a memory decided; scene changes over black (`Transition` autoload) | Most sound effects are recorded CC0; the clock tick, the pull-in and the prologue's own sounds (envelope, chair, rain, fridge, wiping, the drive) are synthesized; the only music is the menu theme (synthesized too) |
| Footsteps that follow the floor (wood, grass, concrete) | |
| Interaction system (`Interactable` + the player's `Interactor`), minimal prompt, subtitles; room doors open and close with E | No saving (Exit to the menu starts over) and no settings; the attic hatch doesn't open |
| Main menu over the house at night, with music; pause menu on Esc | |

## Getting started

1. Install **Godot 4.7.2** (standard build, not .NET) and **Git LFS**: `brew install git-lfs && git lfs install`.
2. Clone the repo. Git LFS downloads the models and textures automatically. If the assets come down as tiny text files, run `git lfs pull`.
3. Open `project.godot` in Godot and press Play (F5). The game starts at the main menu (`scenes/main_menu.tscn`); *Play* goes to the prologue in `scenes/apartment.tscn`. To start in the flat straight away, open `scenes/apartment.tscn` and press F6 (Run Current Scene). To start at the house, open `scenes/main.tscn` and press F6 (Run Current Scene). To skip the apartment cutscene while testing, tick **Skip Cutscene** on the `Prologue` node.

4. **Tests:** `scripts/tests/` has play-throughs that print PASS/FAIL and exit with the number of failures: `test_prologue.gd` (the flat and the drive), `test_intro.gd` (the opening at the house, and 2008 after the memory), `test_memory.gd` (Senna's memory and the 2008 side; add `-- hit` or `-- miss` for the key moment), `test_menus.gd` (the main menu, Play, and pausing in the flat), `test_present_honey.gd` (the call, the grandparents and the girl) and `test_packing.gd` (the packing rule). Run one with `godot --headless --path . -s res://scripts/tests/test_intro.gd`. They play in real time, one to two minutes each. Run them before you push.

Controls: WASD / arrows to walk, mouse to look, **E** to use (press for doors and things to look at; hold to wipe the window, focus on a photo or leave the flat), **Esc** pauses (Resume, or Exit to the main menu). **V** switches between first and third person and **F9** jumps straight into Senna's memory (debug builds only, for testing).

Open `scenes/house_daylight.tscn` and press **F6** to walk through the house in warm daylight. Press **E** at the front door to open it. Tune the yard sunlight on `House/MorningSun` and the interior lighting under `WindowLight`. The living-room window casts shadows onto the floor and furniture, and a small volume inside the room catches the light in the air.

The daylight yard is in `scenes/props/daylight_yard.tscn`. It uses a baked Terrain Tool heightfield, three baked Cosmo Tree Gen ash variants, and SimpleGrassTextured tufts with a wind material. The approach stays level and clear, with denser grass on the banks. Move or rotate tree instances under `Trees` in the yard scene.

## Project layout

```
assets/
  models/<id>/        CC0 furniture, plants and logs from Poly Haven; front door from Polyscann, room door from OpenGameArt
  models/player/      the heir (player character): heir.glb, editable source in source/heir.blend
  models/characters/  story characters, one folder each; editable sources in source/ (venn_couple, lower_bell, red_parcel .blend)
  models/car_saloon/  the family's 1970s saloon, modelled for this project (source/car_saloon.blend)
  animations/         Mixamo motion-capture clips (mixamo/), old Quaternius UAL pack (ual/), humanoid bone maps for retargeting
  textures/<id>/      CC0 textures (Poly Haven, ambientCG) + our cobweb, dust, wall crack and Senna's portrait
  audio/<id>/         sound effects (CC0 from Freesound, footsteps from Kenney; the clock, the pull-in and the prologue's sounds synthesized). A .tres AudioStreamRandomizer in a folder mixes its takes. menu_theme/ is the menu music (synthesized, loops)
  CREDITS.md          where every third-party asset came from
scenes/
  main_menu.tscn      where the game starts: the house at night (house.tscn, its own night, moon and snow), a drifting camera, music, Play / Quit
  pause_menu.tscn     autoload "Pause": the pause menu (blur, where and when, Resume / Exit)
  menu_theme.tres     the look of both menus' buttons and text
  apartment.tscn      the prologue: Orin's flat in Brinport + player + HUD + Letter + Prologue (runs it)
  letter.tscn         the letter and the deed, read full screen (the text is in the two pages' RichTextLabels)
  main.tscn           the house in Bellwash: house + player + vignette + HUD + Intro (runs the opening)
  house.tscn          ground floor, stairs, lighting/environment; instances the scenes below
  upstairs.tscn       second floor (own scene so people can work on floors in parallel)
  basement.tscn       basement + cellar stairs
  exterior.tscn       everything outside: cladding, roof, chimney, porch, yard, fence, trees, mist, wind, window grime, the lane + car
  decay/              present-day mess per floor (ground_floor_decay.tscn: debris, broken glass, cobwebs)
  then/               1977 dressing and lights per floor (ground_floor_then, upstairs_then, exterior_then) + night_environment.tres
  hud.tscn            centre dot, E prompt (hold ring, label, time-left bar), subtitles, captions, cinematic bars, timer, objective list, focus effect, fades
  memory_1977.tscn    Senna's memory: house + player (as Senna) + Davor, Leda, the car, cameras, marks, story props
  present_honey.tscn  the present after the grandfather's memory: the call from Honey (Audrey), the grandparents in the yard, the girl who runs inside and vanishes (open it and press F6; nothing loads it yet)
  return_2008.tscn    the present after the memory: spawn point, side window, keys on the hall table, what Senna left upstairs (the loose stone is in exterior.tscn)
  characters/         one scene per story character (senna_venn, bram_venn, audrey…): model + AnimationPlayer, to drop into a scene
  player.tscn         the player: first-person camera + Interactor, third-person spring-arm camera, Body (heir model + animation)
  props/              reusable pieces: front_door, room_door, cobweb, dust_motes, dust_decal, senna_portrait, house_keys, car (Orin's hatchback, CSG), yard_fence (rail fence + gate)
scripts/
  era.gd              autoload "Era": now/then; frees nodes of the other era as they load
  transition.gd       autoload "Transition": travel(scene, sound) frees this scene, plays the journey over black, loads the next
  interactable.gd     put on an Area3D to make something usable (press or hold); Prompt = text under the key
  thought.gd          an Interactable that only gives Orin a thought (its lines show as subtitles)
  interactor.gd       the player's look-check: finds the Interactable at the centre of the screen
  story.gd            autoload "Story": what a memory decided (memory_done, door_locked, items); reset() for a new game
  main_menu.gd        the main menu: the camera drift, fading in, Play (push in, fade out, Story.reset(), the flat), Quit
  pause_menu.gd       autoload "Pause": Esc pauses the tree in any scene with a Player; where and when per scene (PLACES); Exit
  menu_marker.gd      the line beside the focused menu item; hovering an item focuses it
  prologue.gd         the apartment: cutscene → envelope → letter → door → drive to Bellwash
  letter.gd           shows the letter pages one by one, with a delay before each can be turned or put away
  intro.gd            the opening at the house: door → wipe the boarded window → portrait → focus → pull → memory
  window_dust.gd      grime on a window pane that the player wipes off by holding E
  highlight.gd        Highlight.set_on(node, strength): the glow on things that can be taken
  memory_1977.gd      Senna's memory, start to finish
  packing.gd          the one-minute packing rule (tests/test_packing.gd checks it)
  present_honey.gd    runs present_honey.tscn: the ring, the call, talking to the grandparents, the girl's run (marks under Beat/Marks)
  return_2008.gd      the present after the memory: the door as she left it, the stone and the side window
  carried.gd          a prop that follows one of a character's bones (suitcases, the exercise book)
  era_environment.gd  on WorldEnvironment: swaps in the night environment in 1977
  bare_tree.gd        @tool leafless tree built from code; change its seed for a new tree
  lamp.gd             attach to lamp/lantern/bulb models (extends no_shadow.gd); goes out in the present
  player.gd           walking, footsteps, mouse look, first/third person (set_view_mode), input_locked for cutscenes
  step_surface.gd     StepSurface.sound_at(): which footstep sound the floor at a spot makes
  walker_steps.gd     footsteps for people a cutscene walks (under Davor, Leda and the player in the memory)
  tests/              play-through tests (see Getting started)
  door.gd             hinged door (both door scenes): opens with its Interactable, locked doors rattle, per-door tint; plays Hinge/Creak and Shut if present
  random_sound.gd     on an AudioStreamPlayer3D: replays it after random pauses (house creaks, the gate's hinge)
  flicker_light.gd    attach to a light to make it waver like a dying bulb or fire (no lights use it right now)
  no_shadow.gd        stops a model blocking the light inside it (lamp.gd builds on it)
  hud/                HUD scripts: key prompt, centre dot, HUD controller
shaders/              focus (sepia while focusing on a photo), flame (hearth, lamps, candles), window_dust (grime: wipeable, or broken through), dust_sheet (covered furniture), highlight (glow on things to take), rain_glass + rainy_street (the view from the flat), paper (the letter)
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
   |  room     |         |           |     |  room     |         | (cellar   |
   +-----------+-window--+-----------+     +-----------+--door---+  stairs)  +
                                                 north is up, x = -7 .. 7, z = -6 .. 6
 BASEMENT (x -5.5..7, z -4.5..4.5)
   Darkroom in the west (x -5.35..-0.5, z -2.5..2.5, door on its east side); storage
   and boiler fill the rest. The cellar stairs come down from the kitchen at the east end.
```

- **Main stairs** run along the hall's west wall between the doorways. They climb north from the front door to the landing, and some family photos hang beside them.
- **Cellar stairs** go down from the kitchen's north wall, eastwards, behind a guard rail. The fridge was removed to make room.

The house has **no light sources**: the lamps, lanterns, candles and bulbs are only props, unlit, and the fireplace is cold. It's lit by daylight through the windows. The present-day mess on the ground floor (knocked-over stools and crates, fallen books and papers, plaster, broken glass and leaves under the broken windows, a cold fireplace) lives in `scenes/decay/ground_floor_decay.tscn`.

| Room | Story details |
|---|---|
| Hallway | Shut front door (locked; the intro's first interaction), unopened letters, packed suitcases, grandfather clock at the far end, two dead bulbs, a gallery of 6 family photos, and a pale patch where a picture was taken down |
| Living room | Cold fireplace, one armchair facing it, a sofa under a dust sheet, a mantel clock and candlesticks. **Senna's portrait** hangs above the mantel (`LivingRoom/Pictures/MantelPicture`, an instance of `props/senna_portrait.tscn`), facing the boarded front window; a crack rises from the mantel's corner beside it (`LivingRoom/MantelCrack`, also in the portrait) |
| Study | Writing desk under the north (back) window with papers, reading glasses and an unlit oil lamp; a bookshelf with books pulled out onto the floor, moving boxes, a picture leaning on the floor |
| Kitchen | Table with an untouched tea set and a single candle, one chair knocked over |
| Bedroom | Gothic bed, a rocking chair turned towards it, a dresser mirror covered with a cloth (mourning custom), a small photo on the dresser |
| Landing (up) | Attic hatch with a pull cord (doesn't open yet), an unlit bulb and lantern, a portrait at the end of the hall |
| Child's room (up) | Small metal bed with a quilt, a night light, a porcelain horse on the windowsill, a toy basket and a baseball on the floor |
| Sewing room (up) | Spinning wheel, a dress form facing the door, furniture under dust sheets, an oil lamp |
| Bathroom (up) | Clawfoot tub with a little cold water and a rubber duck, a candle on the rim, an uncovered ornate mirror, a towel |
| Box room (up) | Everything packed away: boxes, crates, a suitcase, a rolled rug, and four framed pictures turned to face the wall (a story hook) |
| Darkroom (basement) | Red safelight, developing trays, an enlarger, a camera and chemical bottles, and 10 prints drying on two lines |
| Storage (basement) | Rusty boiler with a pipe along the joists, a metal rack, crates, boxes, covered furniture, a bare pull-chain bulb |

### Story routes in the house

The living-room window beside the front door faces Senna’s portrait at `LivingRoom/Pictures/MantelPicture`. The story routes use the main staircase to the upstairs landing and child’s room and the cellar stairs from the kitchen to the basement storage area.

Senna’s packing items are in the upstairs child’s room, box room, and sewing room. The top of `Hallway/Staircase` starts the departure animation. If Senna locks the front door, Orin uses a loose stone by the path to enter through the west living-room side window (`Structure/WindowGlass/Glass`). Both entry routes lead to the same hallway.

| Memory or side story | Entry or trigger | Hallway or landing frame |
|---|---|---|
| The Lower Bell | `Hallway/Pictures/HallPicture5` beside the grandfather clock | `HallPicture5` |
| The Return Address | `Hallway/Pictures/HallPicture6` beside the suitcase | `HallPicture6` |
| The Red Parcel | `BoxRoom/Pictures/TurnedPicture1` after the box-room time shift | `HallPicture4` |
| The Chair by the Door | `Darkroom/Prints/Print8` after the darkroom time shift | `HallPicture3` |
| A Place for Latch | Dog tag in the box room, mended collar in the sewing room, dog portrait in the darkroom | `Landing/Pictures/EndOfHallPortrait` |

The box-room shift starts at `Landing/Pictures/LandingPicture1` and uses the vase on the landing table. The sewing-room shift starts at `ChildsRoom/Pictures/ChildsRoomPicture` and uses the stool and worktable. These puzzles gate the existing upstairs `Doors/BoxRoomDoor` and `Doors/SewingRoomDoor`. The darkroom shift starts at a contact print on `Storage/worn_metal_rack` and uses a planned inside bolt at the existing doorway. A shift can be retried on its own without completing a family memory, and the sewing room is optional for the family stories.

The study desk displays the shared chapter keepsakes once both related family endings are known. The living-room window finale becomes available after all four family memories. With four good endings Orin recovers his own past. With any blank family frame he gets the incomplete ending. Latch’s landing portrait can be restored on either route.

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
  - `Now`: the present only (dead trees, weeds, the gate's creak, boarded and broken windows, fallen slates, ground mist, wind).
  - `Then`: 1977 only: an instance of `then/exterior_then.tscn` (moon, porch light, bare trees).
- **Neglect** (present only, group `era_now`): `Cobwebs`, `DustMotes`, `Dust` (decals), `Decay` (the instance of `decay/ground_floor_decay.tscn`) and `Sounds` (wind moaning down the cold fireplace's chimney, random floor and ceiling creaks). Looping or ambient sounds go in the `ambience` group so the intro silences them when it pulls you into a photo.
- **Doors:** the front door and the four ground-floor room doors (`upstairs.tscn` has its own `Doors` node for the four upstairs rooms).
- **Then:** an instance of `then/ground_floor_then.tscn` (1977 only; `upstairs.tscn` has its own).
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

- **Switching:** call `player.set_view_mode(player.View.THIRD_PERSON)` when entering a memory, and `View.FIRST_PERSON` when coming back. The direction the player faces carries over between views. In debug builds, V toggles it for testing.
- **Third-person camera:** sits over the right shoulder on a `SpringArm3D`, so it pulls in instead of going through walls. Mouse look orbits it, and WASD moves relative to the camera.
- **`Body`:** where the character model lives. It's only visible in third person and turns smoothly towards the walking direction (its front is −Z).
- **The character, "the heir":** a man around 30 in an olive jacket over a striped shirt, jeans and worn brown shoes, with short messy brown hair. He was built with MakeHuman (the MPFB plugin in Blender), so he's CC0.
  - **In-game model:** `assets/models/player/heir.glb` (1.80 m tall, 52-bone skeleton with Mixamo names, so Mixamo animations fit directly).
  - **Editable source:** `assets/models/player/source/heir.blend`, with textures packed in. Godot ignores this folder.
  - **To change him:** open the `.blend`, edit the `Heir` character (MPFB panel), then re-export. The export steps are: make an export copy, bake modifiers and remove helpers, apply shape keys, then export a GLB with skinning, `+Y up`, and no animations, to `heir.glb`. **Before exporting, run the `straighten_spine.py` text block** (stored in the .blend, Scripting tab) with the export rig selected. Also: the eyebrow material's bump map must stay disconnected. The glTF exporter turns it into a normal map made from the brow colour image, and Godot then compresses that image as a normal map, so the brows render yellow-green. MakeHuman's male skeleton zigzags in the middle of the spine (Spine1 leans back 24°, Spine2 forward 17°). Godot reads bone directions from joint positions, so without this every animation gives him a hunchback. The script moves those two joints onto a straight line without moving the mesh. In `player.tscn` the model is turned 180° inside `Body`, because MakeHuman characters face +Z.
- **Animations:** realistic motion capture from **Mixamo**, merged into one file, `assets/animations/mixamo/mixamo.glb`, imported as an *animation library*. Clips: `Idle` (Breathing Idle), `Walk`, `Sad_Idle`, `Sad_Walk`, `Standing_Idle`, `Talking`, `Interact` (Picking Up Object).
  - **Source files:** the original Mixamo downloads are in `mixamo/source/` (Godot ignores that folder). To add a clip, download it from mixamo.com (FBX Binary, Without Skin, 30 fps, "In Place" for walks), put it there, then in Blender import every FBX, rename each action to the clip name, put them as NLA tracks on one armature and export a GLB with animation mode "NLA tracks". Set its loop mode in `mixamo.glb.import`.
  - The old Quaternius UAL pack is still in `assets/animations/ual/`, but nothing uses it now: its clips looked stylised and goofy for this game.
  - **How the clips fit him:** both skeletons are retargeted to Godot's humanoid profile using the bone maps in `assets/animations/bone_maps/`. That gives them the same bone names, so the clips play on the heir.
  - **His import has "fix silhouette" on (threshold 2°).** It straightens his A-pose rest pose to the T-pose the clips were made for. Without it his arms and legs come out wrong. Keep it on if you re-export him. **The animation library has it on too** (`mixamo.glb.import`), so both sides share the same reference pose. Both use the same **filter, `LeftShoulder, RightShoulder`**: Mixamo's collarbones are level, MakeHuman's slope down 29° like real ones. Without the filter Godot lifts them to level, and every character walks around in a permanent shrug with boxy shoulders. If only the characters have it, every pose comes out offset (hunchback, chest leaning back).
  - **`Body/AnimationTree`** blends Idle and Walk by speed, and plays Interact once when E is pressed in third person.
  - **`PostureFix`** (`scripts/posture_fix.gd`, a SkeletonModifier3D under his skeleton) corrects every clip after it plays:
    - *Collarbones* (`shoulder_amount`): lifted back to rest, with the upper arms turned back by the same amount. On MakeHuman's sloped collarbones the Mixamo walk drops them a further ~16°, so without it he looks narrow whenever he walks. Just overriding the collarbones with Idle's is wrong: the arm swing is built around the dropped collarbones, so his arms swing out wide.
    - *Waist* (`waist_forward_deg`, 7°): every clip leans his torso back 7–9° from the Spine bone, with the neck tipped forward to make up for it. The Spine is tilted forward and the Neck back by the same amount, so the torso stands about straight and the head still faces where the clip points it.
  - **Walking speed in third person** is `third_person_speed` (1.2 m/s). The Walk clip naturally travels about 1.4 m/s (`WALK_ANIM_SPEED`, measured from planted-foot travel), so the tree slows it down to match and his feet don't slide. `Sad_Walk` is about 0.7 m/s.
  - **Other clips in the library:** `Sad_Idle`, `Sad_Walk`, `Standing_Idle`, `Talking`. Add them to the tree as needed.
- **Interaction in third person:** the player's one `Interactor` moves from `Camera3D` to the third-person camera when switching views. The HUD and `intro.gd` keep working, because it's the same node. Its `reach_offset` is set to the camera's distance behind the player, so reach and each Interactable's `max_distance` still count from the player. Keep the game starting in first person: `intro.gd` finds the Interactor at `Player/Camera3D/Interactor` when it starts.

### Senna's memory (`scenes/memory_1977.tscn`, `scripts/memory_1977.gd`)

The story's "Packing and departure". It must be loaded with `Era.current` already set to `THEN` (the intro does that; in debug builds F9 on the opening jumps straight in), or the 1977 dressing is missing.

1. **Tableau** (fixed camera, no control): Senna stands at the living-room window with a hand on the catch, turns to the clock; Davor steps into the lamplight by two open suitcases and tells her what to fetch (`BRIEFING`, a short exchange between them), then tries the catch himself. Each line stays up long enough to read (`_line`: `READ_BASE` + `READ_PER_CHAR` per character).
2. **Packing:** control passes to Senna on the upstairs landing, in third person, with a one-minute timer at the top of the screen and the objective list in the top-left corner (`hud.set_objective`). The three things under `Pickups` (`Schoolbooks` on the desk in the child's room; `Application`, one of the two box-room suitcases, with the application inside; `Blanket` on the sewing-room table. The house's own copy of that suitcase is hidden in the memory) glow (`scripts/highlight.gd`); the nearest one within `PICK_RANGE` of her glows brighter and E takes it: it disappears, is struck off the list and goes straight into `Story.items`. The look ray is off meanwhile. The rule is in `scripts/packing.gd`. When the minute runs out she is put at the top of the stairs and the departure starts.
3. **Departure:** the `StairTrigger` area over the top steps starts it (or the time running out). Davor takes what she collected, carries the suitcases out and leaves the keys on the hall table; Leda follows with her exercise book; Senna walks to the front door.
4. **Keys:** the camera finds the keys on the hall table, the world slows to `KEY_SLOWMO`, and the prompt *Take the keys and lock the door* shows with a bar that empties over `KEY_WINDOW` (3 s of real time). Pressed: she takes the keys and locks the door (`Story.door_locked = true`). Missed: she pulls it shut and the keys stay. A caption says which.
5. **Exit:** from the lane, with only the living room still lit, the car pulls away. Then `Story.memory_done = true`, the era goes back to now and `main.tscn` loads; `scripts/return_2008.gd` takes over from the intro.

How it's put together:
- **Positions are `Marker3D`s under `Marks`**; a marker's −Z is the way the person faces. Move a marker to restage a step. People walk in straight lines between marks (`_walk`), with no pathfinding, so keep the lines clear of furniture.
- **The player is Senna:** `player.tscn` has a `body_scene` export; the memory sets it to her model. In cutscenes the script moves the player itself and sets `cutscene_walk` for the walk animation.
- **Hands** (on the window catch, around the exercise book) use the engine's `TwoBoneIK3D`, added at runtime by `_reach()`.
- **Carried props** (`Props/SuitcaseL`, `SuitcaseR`, `ExerciseBook`) use `scripts/carried.gd`: they follow a bone, upright.
- **`Story` autoload** (`scripts/story.gd`) carries the outcome to the present: `memory_done`, `door_locked`, `items`. Nothing reads `items` yet.

### Story characters (NPCs)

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

## Visual rules (keep the mood consistent)

- **Foggy morning, not horror.** The present is an early, overcast morning: a pale grey sky that's a little brighter and warmer in the east, a weak low `MorningSun` with soft shadows, and white-grey fog (global volumetric fog plus the ground mist in `exterior.tscn`). The house has no light sources, so rooms are lit only by daylight through the windows. The light-coloured trims outline the windows and door against the dark siding. The past (1977) is a winter night: see "Now and then".
- **If you add a light** (for 1977, say), keep it weak with a short range (energy about 0.5–1.6, range 3–6 m), with shadows on. Warm light from lamps, candles and fire is orange, roughly `1.0, 0.62, 0.32`. Add `scripts/flicker_light.gd` for flames (`strength` 0.15 for a calm flame).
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
- **Add a light:** the present has none on purpose. Lights that only exist in 1977 go in the floor's `scenes/then/` scene (its root is in `era_then`): an `OmniLight3D`, shadows on, kept weak.
- **Add a memory picture:** duplicate an existing picture node (for example `Hallway/Pictures/HallPicture1`). It must stay in the **`memory_pictures`** group, which is how the game will find them. The picture's front faces its local +Z axis.

### Now and then (the era switch)

The same house is used for the present (2008) and for the past (1977 so far). The `Era` autoload (`scripts/era.gd`) knows which era the game is in (`Era.current`, `Era.is_now()`).
- Put a node in the group **`era_now`** if it only exists in the present (dust, debris, broken glass, the dead garden), or **`era_then`** if it only exists in the past (lit lamps, flowers). Untagged nodes exist in both. A tagged node takes all its children with it. (Node panel → Groups.)
- When a scene loads, nodes of the other era are **freed**, not hidden: hidden CSG and physics bodies would still collide. In the editor you see both eras at once.
- Something that sits in a different place in each era needs two copies, one in each group.
- To switch era: set `Era.current`, then change scene (the intro does this when it pulls you into the portrait, and the memory sets it back).
- **The 1977 look** lives in `scenes/then/`, one scene per floor, instanced into the floor scene as `Then`, the same way `decay/` holds the present-day mess. Open those to edit lamps, fire, sofa, curtains, plants and so on. Furniture that only exists in the present (dust sheets, moving boxes, the knocked-over chair, the hallway suitcase) is tagged `era_now` in the floor scenes.
- **Night instead of fog:** `scripts/era_environment.gd` on `WorldEnvironment` swaps in `then/night_environment.tres` in 1977 (dark blue sky, no fog, a dim warm ambient). `MorningSun` is `era_now`; the `Moon` is in `exterior_then.tscn`.
- **Door paint:** the front door and room doors use the shared `assets/materials/snow_white_door_paint.tres` material.
- **Downstairs 1977 furniture has no collision** (the sofa, the coffee table, the second chair): the memory only gives the player control upstairs. Add `StaticBody3D`s if a later memory lets the player walk there.

### Making something usable (press or hold E)

1. Add an `Area3D` and attach `scripts/interactable.gd`. Give it a `CollisionShape3D` that covers the object, a bit bigger than it.
2. Set `Mode` (Press or Hold), `Hold Time`, `Max Distance`, and whether it's `Enabled`.
3. Connect its `interacted` signal (fires on a press, or when a hold completes). `progress_changed` reports hold progress (0..1), which the intro uses to drive the zoom, sepia and ticking.

The player's `Interactor` (a ray from the camera) finds it. Walls and window frames block the ray; glass doesn't. The HUD shows the key in a circle, and for holds a ring fills around it.

### Thoughts, prompt labels, footsteps and moving between places

- **Something to look at:** add an `Area3D` with `scripts/thought.gd` and a collision shape, and type its `Lines`. Pressing E shows them as subtitles (the scene needs the HUD).
- **Prompt text:** an Interactable's `Prompt` shows under the key ("Go to Bellwash", "Wipe the dust"). Leave it empty for just the key.
- **Disabled interactables** don't block the look ray, so something behind one can be used (the portrait behind the wiped window).
- **Dust sheets:** the covered furniture in the present (`Covered*` boxes, the living-room sofa, the bedroom sheet) uses `shaders/dust_sheet.gdshader`: cotton with folds down the sides, stains and dust on top, in world space, so any box can wear it.
- **Window grime:** `Exterior/Now/WindowGrime` has one quad per pane, just outside the glass (the window_dust shader, no Interactable). A pane with no glass left gets one too, with `instance_shader_parameters/broken` set to a seed: that knocks a jagged hole through it. Only `Exterior/Now/LivingWindowDust`, on the boarded living-room window, can be wiped. A new window needs its own quad. Seen from inside, the grime glows a little with the daylight. `return_2008.gd` frees the side window's grime with its glass.
- **Footsteps:** `player.gd` plays one every stride. People a cutscene walks (Davor, Leda, and Senna while she's not under control) get a `WalkerSteps` node (`scripts/walker_steps.gd`) that does the same from how far they move. Both ask `StepSurface` (`scripts/step_surface.gd`) which sound the floor makes. To give a floor its own sound, select its collider (a CSG with Use Collision, a StaticBody3D, or a parent of either) and add the metadata `surface` = `wood`, `stone` (concrete, gravel) or `grass` (Inspector → Add Metadata). Untagged floors fall back to a guess from where the player stands: wood in the house and on the porch, concrete in the basement, grass outside. The flat's floor is `wood`, its landing `stone`, the porch `wood` and the lane `stone`.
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

- Stage the hallway's six blank frames. Follow the transition pattern in `memory_1977.gd` and `return_2008.gd` and record outcomes in `Story`.
- Reuse the hold-to-focus `Interactable` from `scenes/props/senna_portrait.tscn` for the four family memories. Build the three local time shifts and their room unlocks.
- Build the study keepsakes, the two versions of The Last Light, and Latch’s landing portrait.
- Senna's memory, polish: a visible hand-over in the departure, a use for `Story.items` in 2008, 1977 dressing for the basement.
- Sound: music in the game itself (the menu has its theme); recorded versions of the clock, the pull-in and the prologue's synthesized sounds. Footsteps use the floor's `surface` metadata ("wood", "stone", "grass") when it has one, otherwise they guess from where the player stands (`_floor_sound` in `player.gd`).
- Real photos for the pictures, including the darkroom prints and the turned frames in the box room.
- Present-day mess for upstairs and the basement (only the ground floor has a `Decay` scene so far).
- The attic: make the hatch open and build the attic.
- Check performance on weaker machines (Forward+ with fog and shadows is fairly heavy).
