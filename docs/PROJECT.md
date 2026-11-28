# GIW — project guide

The one place to get context on what we're building and how to work on it. Keep it current when something changes.

## The game

A first-person 3D story game about **the butterfly effect**.

- The player wakes up in an old house they have inherited (who left it, and why, is still open).
- The house is full of old **pictures**. Looking at a picture lets the player step into it and live that moment: a playable memory.
- Choices inside memories should ripple out and change things: the house, other memories, the story.

**Still undecided:** the inheritance story, what a memory plays like, how changes show up in the house, how the game ends.

**Mood:** dark, quiet and sad. A house that someone left behind: night outside, a few dying lights, dust sheets, packed boxes, a table set for one.

## Current state

| Done | Placeholder / missing |
|---|---|
| Three-level house (basement, ground floor, upstairs) with 13 furnished spaces and walkable stairs | Pictures show blurry sepia noise, not real photos |
| First-person walking (WASD/arrows + mouse), E to use things (doors open/close; the front door is locked) | Pictures can't be looked at or entered yet |
| Lighting and mood: moonlight, flickering lamps, fog, dust, cobwebs | No sound or music |
| 33 pictures and prints marked for the memory mechanic (13 ground, 10 upstairs, 10 darkroom prints) | No menus, saving, story or memory scenes; the attic hatch doesn't open |

## Getting started

1. Install **Godot 4.7.2** (standard build, not .NET) and **Git LFS**: `brew install git-lfs && git lfs install`.
2. Clone the repo. Git LFS downloads the models and textures automatically. If the assets come down as tiny text files, run `git lfs pull`.
3. Open `project.godot` in Godot and press Play (F5). `scenes/main.tscn` is the starting scene.

Controls: WASD / arrows to walk, mouse to look, **E** to use what you're looking at (doors), Esc frees the mouse (click to recapture). **V** switches between first and third person (debug builds only, for testing).

## Project layout

```
assets/
  models/<id>/        CC0 furniture from Poly Haven; front door from Polyscann, room door from OpenGameArt
  textures/<id>/      CC0 floor/wall/fabric textures (Poly Haven, ambientCG) + our cobweb and dust textures
  CREDITS.md          where every third-party asset came from
scenes/
  main.tscn           entry point: house + player + screen vignette
  house.tscn          ground floor, stairs, lighting/environment; instances the two scenes below
  upstairs.tscn       second floor (own scene so people can work on floors in parallel)
  basement.tscn       basement + cellar stairs
  player.tscn         the player: first-person camera, third-person spring-arm camera, Body (character model), prompt
  props/              reusable pieces: front_door, room_door, cobweb, dust_motes, dust_decal
scripts/
  player.gd           walking, mouse look, E to interact, first/third person (set_view_mode)
  door.gd             hinged door (used by both door scenes): open/close/locked, per-door tint
  flicker_light.gd    attach to any light to make it waver like a dying bulb or fire
  no_shadow.gd        attach to a lamp/lantern model so it doesn't block the light inside it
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
| Hallway | Shut front door, unopened letters, packed suitcases, grandfather clock at the far end, one flickering bulb and one barely alive, a gallery of 6 family photos, and a pale patch where a picture was taken down |
| Living room | Fireplace with embers, one armchair facing it, a sofa under a dust sheet, a mantel clock and candlesticks |
| Study | Writing desk with papers and reading glasses, a bookshelf with books missing, moving boxes, a picture leaning on the floor |
| Kitchen | Table with an untouched tea set and a single candle, one chair knocked over |
| Bedroom | Gothic bed, a rocking chair turned towards it, a dresser mirror covered with a cloth (mourning custom), a small photo on the dresser |
| Landing (up) | Attic hatch with a pull cord (doesn't open yet), a dying bulb, a lantern left lit, a portrait at the end of the hall |
| Child's room (up) | Small metal bed with a quilt, a night light still on, a porcelain horse on the windowsill, a toy basket and a baseball on the floor |
| Sewing room (up) | Spinning wheel, a dress form facing the door, furniture under dust sheets, an oil lamp |
| Bathroom (up) | Clawfoot tub with a little cold water and a rubber duck, a candle on the rim, an uncovered ornate mirror, a towel |
| Box room (up) | Everything packed away: boxes, crates, a suitcase, a rolled rug, and four framed pictures turned to face the wall (a story hook) |
| Darkroom (basement) | Red safelight, developing trays, an enlarger, a camera and chemical bottles, and 10 prints drying on two lines |
| Storage (basement) | Rusty boiler with a pipe along the joists, a metal rack, crates, boxes, covered furniture, a bare pull-chain bulb |

### How `house.tscn` is organised

- **WorldEnvironment / Moonlight:** global mood (see the visual rules below).
- **Structure:** floor, ceiling, walls, window frames and glass, built from CSG boxes. Doorways and window holes are *subtraction* boxes inside `Walls`. They must stay *after* the wall boxes in the node order, or they won't cut.
- **Hallway, LivingRoom, Study, Kitchen, Bedroom:** each holds a `Furniture` CSG node (simple shapes such as rugs and the bookshelf), the furniture models, its lights and a `Pictures` node.
- **Exterior:** ground and dead trees seen through the windows. The ground has a hole cut out where the house stands, so it doesn't poke into the basement.
- **Neglect:** `Cobwebs`, `DustMotes` and `Dust` (decals).
- **Doors:** the front door and the four ground-floor room doors (`upstairs.tscn` has its own `Doors` node for the four upstairs rooms).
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
- **Making something usable with E:** give a node an `interact()` function, plus an optional `prompt()` that returns the hint text, and give it or a child a collision shape. The player's ray (2 m from the camera) finds it automatically and shows "[E] …". Pictures can use the same mechanism later.

### The player: first and third person

The game is first person in the house and **third person inside the memories** (the pictures). One `Player` scene handles both views:

- **Switching:** call `player.set_view_mode(player.View.THIRD_PERSON)` when entering a memory, and `View.FIRST_PERSON` when coming back. The direction the player faces carries over between views. In debug builds, V toggles it for testing.
- **Third-person camera:** sits over the right shoulder on a `SpringArm3D`, so it pulls in instead of going through walls. Mouse look orbits it, and WASD moves relative to the camera.
- **`Body`:** where the character model lives. It's only visible in third person and turns smoothly towards the walking direction (its front is −Z).
- **The character, "the heir":** a man around 30 in an olive jacket over a striped shirt, jeans and worn brown shoes, with short messy brown hair. He was built with MakeHuman (the MPFB plugin in Blender), so he's CC0.
  - **In-game model:** `assets/models/player/heir.glb` (1.80 m tall, 52-bone skeleton with Mixamo names, so Mixamo animations fit directly).
  - **Editable source:** `assets/models/player/source/heir.blend`, with textures packed in. Godot ignores this folder.
  - **To change him:** open the `.blend`, edit the `Heir` character (MPFB panel), then re-export. The export steps are: make an export copy, bake modifiers and remove helpers, apply shape keys, then export a GLB with skinning, `+Y up`, and no animations, to `heir.glb`. In `player.tscn` the model is turned 180° inside `Body`, because MakeHuman characters face +Z.
- **Animations:** from Quaternius's **Universal Animation Library** (CC0, 43 clips) in `assets/animations/ual/`, imported as an *animation library*.
  - **How the clips fit him:** both skeletons are retargeted to Godot's humanoid profile using the bone maps in `assets/animations/bone_maps/`. That gives them the same bone names, so the clips play on the heir.
  - **His import has "fix silhouette" on (threshold 2°).** It straightens his A-pose rest pose to the T-pose the clips were made for. Without it his arms and legs come out wrong. Keep it on if you re-export him.
  - **`Body/AnimationTree`** blends Idle and Walk by speed, and plays Interact once when E is pressed in third person.
  - **Walking speed in third person** is `third_person_speed` (1.2 m/s). The Walk clip naturally travels 0.97 m/s, so the tree speeds it up to match and his feet don't slide.
  - **Other useful clips in the library:** `Walk_Formal`, `Idle_Talking`, `Sitting_Enter` / `Sitting_Idle` / `Sitting_Exit`, `PickUp_Table`, `Crouch_*`. Add them to the tree as needed.
- **Interaction in third person:** uses the third-person camera's own ray, so E works in both views.

## Visual rules (keep the mood consistent)

- **Darkness is the point, but every room needs at least one readable light source.** Warm light comes from lamps, candles and fire (orange, roughly `1.0, 0.62, 0.32`); cold light is moonlight through the windows (blue).
- **Lights are weak with short range** (energy about 0.5–1.6, range 3–6 m) and have shadows on. Add `scripts/flicker_light.gd` for dying bulbs and flames (`strength` 0.15 for a calm flame, 0.7+ for a failing bulb).
- **A light inside a lamp model needs the model's shadows turned off**, or it throws a big black shape on the ceiling. Attach `scripts/no_shadow.gd` to the lamp model's root node (as on the oil lamps and lanterns). Don't use "Editable Children" to switch shadows off mesh by mesh: Godot then copies the whole mesh into the scene file and it grows by megabytes.
- **Colours are faded:** the environment cuts saturation to 0.65. Exposure is 4.0, and that one number controls overall brightness.
- **The world is old and worn:** prefer vintage or antique assets, dirty textures and dust. Avoid anything modern, clean or bright.

## How to work on the house (in the Godot editor)

Open `scenes/house.tscn` and edit it directly. There is no generator script any more.

- **Move or rotate furniture:** select the model node under its room and use the move/rotate tools.
- **Add a cobweb:** drag `scenes/props/cobweb.tscn` into the scene. Its origin is the anchor point (top centre), so put it in a ceiling corner, turn it to span the corner diagonally, and scale it (1 = 1 m wide).
- **Add dust or grime:** drag in `scenes/props/dust_decal.tscn`. It sprays down onto everything inside its box. Set `Size` to cover the surface (keep Y small, about 0.15, for table tops) and rotate it so repeats don't line up.
- **Add floating dust:** drag in `scenes/props/dust_motes.tscn`. One per room is enough; it fills about a 4 × 2.4 × 4 m box. The specks are soft and tiny, fade in and out, and only show where there's light, like real dust.
- **Editing a prop scene** (cobweb, dust, doors) updates every copy in the house. Don't override a prop's mesh or material on a single copy in the Inspector: that saves a private copy, and later changes to the prop scene won't reach it.
- **Add a light:** add an `OmniLight3D`, turn shadows on, keep it weak, and attach `flicker_light.gd` if it should waver.
- **Add a memory picture:** duplicate an existing picture node (for example `Hallway/Pictures/HallPicture1`). It must stay in the **`memory_pictures`** group, which is how the game will find them. The picture's front faces its local +Z axis.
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

- Picture interaction: give the pictures `interact()`/`prompt()` and a collision shape (the E-to-use system already exists), then transition into the memory.
- Door sounds (creak, latch, the locked rattle).
- The first memory scene, and how the player returns to the house.
- Decide the story: who left the house, and what the butterfly effect changes.
- Sound: house ambience, clock ticking, floor creaks, flickering bulb.
- Real photos for the pictures, including the darkroom prints and the turned frames in the box room.
- The attic: make the hatch open and build the attic.
- Check performance on weaker machines (Forward+ with fog and shadows is fairly heavy).
