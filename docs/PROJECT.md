# GIW — project guide

The one place to get context on what we're building and how to work on it. Keep it current when something changes.

## The game

A first-person 3D story game about **the butterfly effect**.

- A man comes back, early on a foggy morning, to his family's old house. It's abandoned and **locked**.
- The house is full of old **pictures**. Focusing on a picture lets the player step into it and live that moment: a playable memory.
- **The opening (built):** you start outside. Trying the front door, you find it locked, with a hint to look through the windows. Walking round the house and looking in through the windows, you find a photo of grandma on the desk in the study's back window. Holding E on the photo pulls you into it: half a second of black, then her memory, 50 years earlier, when the house was clean, cozy and warm.
- Choices inside memories should ripple out and change things: the house, other memories, the story.

**Still undecided:** who the man is and why he came back, what grandma's memory plays like (next up), how changes show up in the house, how the game ends.

**Mood (the present):** quiet and sad, not horror. An early, grey, foggy morning, with ground mist, bare dead trees and a house falling apart: missing slates, a boarded window, broken glass. Inside, there are no lights on at all: furniture is knocked over, with dust sheets, cobwebs, and a cold fireplace. **Mood (the past):** to be built; warm, clean, lived in.

Full design of the opening: `docs/superpowers/specs/2026-11-28-intro-design.md`.

## Current state

| Done | Placeholder / missing |
|---|---|
| Three-level house (basement, ground floor, upstairs) with 13 furnished spaces and walkable stairs | Pictures show blurry sepia noise, not real photos (grandma's is a painted placeholder) |
| First-person walking (WASD/arrows + mouse) | Only grandma's photo can be focused; the other 33 pictures aren't hooked up yet |
| The opening: outside on a foggy morning, the locked door, grandma's photo, hold-to-focus, the pull into the memory | Grandma's memory is a placeholder screen ("50 years earlier") |
| The outside: yard, path, porch, roof, chimney, fence, bare trees, mist; the player can't leave the yard | The past ("then") version of the house: no clean/cozy dressing or daytime lighting yet |
| Now/then era switch (`Era` autoload + `era_now`/`era_then` groups) | Sounds are synthesized placeholders (door, wind, clock, pull-in); no music or footsteps |
| Interaction system (`Interactable` + the player's `Interactor`), minimal prompt, subtitles | No menus or saving; the attic hatch doesn't open; you can't get inside the house in the present |

## Getting started

1. Install **Godot 4.7.2** (standard build, not .NET) and **Git LFS**: `brew install git-lfs && git lfs install`.
2. Clone the repo. Git LFS downloads the models and textures automatically. If the assets come down as tiny text files, run `git lfs pull`.
3. Open `project.godot` in Godot and press Play (F5). `scenes/main.tscn` is the starting scene.

Controls: WASD / arrows to walk, mouse to look, **E** to use (press for the door, hold to focus on a photo), Esc frees the mouse (click to recapture).

## Project layout

```
assets/
  models/<id>/        CC0 furniture, plants and logs from Poly Haven (glTF + textures)
  textures/<id>/      CC0 textures (Poly Haven, ambientCG) + our cobweb, dust and grandma photo placeholder
  audio/<id>/         sounds (door, wind, clock, pull-in): synthesized placeholders for now
  CREDITS.md          where every third-party asset came from
scenes/
  main.tscn           entry point: house + player + vignette + HUD + Intro (runs the opening)
  house.tscn          ground floor, stairs, lighting/environment; instances the scenes below
  upstairs.tscn       second floor (own scene so people can work on floors in parallel)
  basement.tscn       basement + cellar stairs
  exterior.tscn       everything outside: cladding, roof, chimney, porch, yard, fence, trees, mist, wind
  decay/              present-day mess per floor (ground_floor_decay.tscn: debris, broken glass, cobwebs)
  hud.tscn            centre dot, E prompt with hold ring, subtitles, focus effect, fades
  memory_grandma.tscn placeholder for grandma's memory (what the opening leads into)
  player.tscn         first-person player (capsule + camera + Interactor)
  props/              reusable pieces: cobweb, dust_motes, dust_decal, grandma_photo
scripts/
  era.gd              autoload "Era": now/then; frees nodes of the other era as they load
  interactable.gd     put on an Area3D to make something usable (press or hold)
  interactor.gd       the player's look-check: finds the Interactable at the centre of the screen
  intro.gd            the opening's logic: door → photo → focus → pull → memory
  bare_tree.gd        @tool leafless tree built from code; change its seed for a new tree
  lamp.gd             attach to lamp/lantern/bulb models (extends no_shadow.gd); goes out in the present
  player.gd           walking and mouse look (slow walk speed on purpose); input_locked for cutscenes
  flicker_light.gd    attach to a light to make it waver like a dying bulb or fire (no lights use it right now)
  no_shadow.gd        stops a model blocking the light inside it (lamp.gd builds on it)
  hud/                HUD scripts: key prompt, centre dot, HUD controller
shaders/focus.gdshader  sepia + dark blurred edges while focusing on a photo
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

| Room | Story details |
|---|---|
The house has **no light sources**: the lamps, lanterns, candles and bulbs are only props, unlit, and the fireplace is cold. It's lit by daylight through the windows. The present-day mess on the ground floor (knocked-over stools and crates, fallen books and papers, plaster, broken glass and leaves under the broken windows, a cold fireplace) lives in `scenes/decay/ground_floor_decay.tscn`.

| Room | Story details |
|---|---|
| Hallway | Shut front door (locked; the intro's first interaction), unopened letters, packed suitcases, grandfather clock at the far end, two dead bulbs, a gallery of 6 family photos, and a pale patch where a picture was taken down |
| Living room | Fireplace with embers, one armchair facing it, a sofa under a dust sheet, a mantel clock and candlesticks |
| Study | Writing desk under the north (back) window with papers, reading glasses, an unlit oil lamp and **grandma's photo** (`Study/Pictures/GrandmaPhoto`, turned to face the window); a bookshelf with books pulled out onto the floor, moving boxes, a picture leaning on the floor |
| Kitchen | Table with an untouched tea set and a single candle, one chair knocked over |
| Bedroom | Gothic bed, a rocking chair turned towards it, a dresser mirror covered with a cloth (mourning custom), a small photo on the dresser |
| Landing (up) | Attic hatch with a pull cord (doesn't open yet), a dying bulb, a lantern left lit, a portrait at the end of the hall |
| Child's room (up) | Small metal bed with a quilt, a night light, a porcelain horse on the windowsill, a toy basket and a baseball on the floor |
| Sewing room (up) | Spinning wheel, a dress form facing the door, furniture under dust sheets, an oil lamp |
| Bathroom (up) | Clawfoot tub with a little cold water and a rubber duck, a candle on the rim, an uncovered ornate mirror, a towel |
| Box room (up) | Everything packed away: boxes, crates, a suitcase, a rolled rug, and four framed pictures turned to face the wall (a story hook) |
| Darkroom (basement) | Red safelight, developing trays, an enlarger, a camera and chemical bottles, and 10 prints drying on two lines |
| Storage (basement) | Rusty boiler with a pipe along the joists, a metal rack, crates, boxes, covered furniture, a bare pull-chain bulb |

### How `house.tscn` is organised

- **WorldEnvironment / MorningSun:** global mood (see the visual rules below).
- **Structure:** floor, ceiling, walls, window frames and glass, built from CSG boxes. Doorways and window holes are *subtraction* boxes inside `Walls`. They must stay *after* the wall boxes in the node order, or they won't cut.
- **Hallway, LivingRoom, Study, Kitchen, Bedroom:** each holds a `Furniture` CSG node (simple shapes such as rugs and the bookshelf), the furniture models, its lights and a `Pictures` node.
- **Exterior:** an instance of `scenes/exterior.tscn` (open that scene to edit the outside). It contains:
  - `Shell`: outer wall cladding, roof, chimney and porch, which exist in both eras. The cladding's window and door holes are subtraction boxes, and must match the windows in the floor scenes.
  - `Ground`: the yard and the path, with a hole cut where the house stands, so it doesn't poke into the basement.
  - `Boundary`: invisible walls along the fence line.
  - `FrontDoor`: the door's Interactable and its locked sound.
  - `Now`: the present only (dead trees, weeds, broken fence, boarded and broken windows, fallen slates, ground mist, wind).
  - `Then`: grandma's era. It's empty for now.
- **Neglect** (present only, group `era_now`): `Cobwebs`, `DustMotes`, `Dust` (decals) and `Decay` (the instance of `decay/ground_floor_decay.tscn`).
- **Upstairs / Basement:** instances of `upstairs.tscn` and `basement.tscn`, organised the same way (Structure, one node per room, Neglect). Open those scenes to edit those floors.

### Stairs (read before changing them)

The player is a `CharacterBody3D`, and it can't climb real steps. Each staircase therefore has three parts:
- **`Steps`:** the visible steps, with no collision.
- **`Ramp`:** an invisible sloped collision box laid over the step edges. This is what you actually walk on.
- **`UnderStairs`:** a low invisible box that stops you walking into the solid stair block from the side.

If you move or resize a staircase, move its `Ramp` with it, and keep the matching opening in the floor or ceiling above (a subtraction box in `Structure/Ceiling` or `Structure/Floor`) long enough for headroom. Too short an opening and the player's head catches on the edge halfway up.

## Visual rules (keep the mood consistent)

- **Foggy morning, not horror.** The present is an early, overcast morning: a pale grey sky that's a little brighter and warmer in the east, a weak low `MorningSun` with soft shadows, and white-grey fog (global volumetric fog plus the ground mist in `exterior.tscn`). The house has no light sources, so rooms are lit only by daylight through the windows. The light-coloured trims outline the windows and door against the dark siding. Grandma's era (a warm day) is still to be designed.
- **If you add a light** (for grandma's era, say), keep it weak with a short range (energy about 0.5–1.6, range 3–6 m), with shadows on. Warm light from lamps, candles and fire is orange, roughly `1.0, 0.62, 0.32`. Add `scripts/flicker_light.gd` for flames (`strength` 0.15 for a calm flame).
- **A light inside a lamp model needs the model's shadows turned off**, or it throws a big black shape on the ceiling. Attach `scripts/lamp.gd` to the lamp model's root node (as on the oil lamps, lanterns and bulb). It extends `no_shadow.gd`, and in the present it also puts the model's flame and glow out (unless `lit_in_present` is ticked), so the lamps read as unlit props. Don't use "Editable Children" to switch shadows off mesh by mesh: Godot then copies the whole mesh into the scene file and it grows by megabytes.
- **Colours are faded:** the environment cuts saturation to 0.7. Exposure is 1.0, and that one number (`tonemap_exposure` in `house.tscn`) controls overall brightness, together with the ambient light from the sky (`ambient_light_energy`, 0.8).
- **The world is old and worn:** prefer vintage or antique assets, dirty textures and dust. Avoid anything modern, clean or bright.

## How to work on the house (in the Godot editor)

Open `scenes/house.tscn` and edit it directly. There is no generator script any more.

- **Move or rotate furniture:** select the model node under its room and use the move/rotate tools.
- **Add a cobweb:** drag `scenes/props/cobweb.tscn` into the scene. Its origin is the anchor point (top centre), so put it in a ceiling corner, turn it to span the corner diagonally, and scale it (1 = 1 m wide).
- **Add dust or grime:** drag in `scenes/props/dust_decal.tscn`. It sprays down onto everything inside its box. Set `Size` to cover the surface (keep Y small, about 0.15, for table tops) and rotate it so repeats don't line up.
- **Add floating dust:** drag in `scenes/props/dust_motes.tscn`. One per room is enough; it fills about a 4 × 2.4 × 4 m box.
- **Add a light:** the present has none on purpose. For a light that only exists in grandma's day, add an `OmniLight3D` to the `era_then` group, turn shadows on and keep it weak.
- **Add a memory picture:** duplicate an existing picture node (for example `Hallway/Pictures/HallPicture1`). It must stay in the **`memory_pictures`** group, which is how the game will find them. The picture's front faces its local +Z axis.

### Now and then (the era switch)

The same house is used for the present and for grandma's day, 50 years earlier. The `Era` autoload (`scripts/era.gd`) knows which era the game is in (`Era.current`, `Era.is_now()`).
- Put a node in the group **`era_now`** if it only exists in the present (dust, debris, broken glass, the dead garden), or **`era_then`** if it only exists in the past (lit lamps, flowers). Untagged nodes exist in both. A tagged node takes all its children with it. (Node panel → Groups.)
- When a scene loads, nodes of the other era are **freed**, not hidden: hidden CSG and physics bodies would still collide. In the editor you see both eras at once.
- Something that sits in a different place in each era needs two copies, one in each group.
- To switch era: set `Era.current`, then change scene (the intro does this when it pulls you into grandma's photo).

### Making something usable (press or hold E)

1. Add an `Area3D` and attach `scripts/interactable.gd`. Give it a `CollisionShape3D` that covers the object, a bit bigger than it.
2. Set `Mode` (Press or Hold), `Hold Time`, `Max Distance`, and whether it's `Enabled`.
3. Connect its `interacted` signal (fires on a press, or when a hold completes). `progress_changed` reports hold progress (0..1), which the intro uses to drive the zoom, sepia and ticking.

The player's `Interactor` (a ray from the camera) finds it. Walls and window frames block the ray; glass doesn't. The HUD shows the key in a circle, and for holds a ring fills around it.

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

- **Grandma's memory (next):** the house in her day (tag the present-day dust sheets, moving boxes, packed suitcases and so on as `era_now`; add warm daytime lighting and cozy dressing as `era_then`), her gameplay, and how the player returns. It replaces `scenes/memory_grandma.tscn`.
- Hook up the other memory pictures with the same `Interactable` (hold) setup as `scenes/props/grandma_photo.tscn`.
- Decide the story: who the man is, why he came back, and what the butterfly effect changes.
- Sound: replace the synthesized placeholders with recorded CC0 sounds, and add footsteps, house creaks and music.
- Real photos for the pictures, including grandma's, the darkroom prints and the turned frames in the box room.
- Present-day mess for upstairs and the basement (only the ground floor has a `Decay` scene so far).
- The attic: make the hatch open and build the attic.
- Check performance on weaker machines (Forward+ with fog and shadows is fairly heavy).
