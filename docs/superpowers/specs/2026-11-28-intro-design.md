# Intro: locked out of the family house — design

Date: 2026-11-28
Status: approved 2026-11-28, implemented

## Intent

The game is about the butterfly effect. Its opening sets up the core move of the whole game: the present is dead and shut, and a photo is the only way back into the past.

A man comes back to his family's old house before dawn. The house is abandoned and dark. It's locked. He walks around it, looks in through the windows at the forgotten rooms, and is drawn to the one window with a light still on. There he finds a photo of his grandmother. Focusing on it pulls him into her memory, 50 years earlier, when the house was clean, cozy and warm. That memory (grandma's gameplay) is the **next** piece of work. This piece ends at the moment he's pulled in.

This changes the opening described in `docs/PROJECT.md` ("the player wakes up in an old house they have inherited"). The project guide gets updated to match (see Deliverables).

## Goals

1. The player starts **outside, in the hour before dawn**, on the path in front of the house. It's **very dark**: an almost black sky with a faint cold grey-blue low on the horizon, morning mist on the ground, wind, bare trees, and a house slowly falling apart.
2. The outside of the house reads as an old, damaged family home: a roof with missing tiles and some sag, weathered outer walls, a chimney, a porch, one window boarded up and a couple of others broken or cracked, weeds, a broken fence.
3. The first thing to do is try the **front door**. A locked-handle rattle plays and a subtitle says it's locked and suggests looking in through the windows.
4. Every ground-floor room you can see through a window looks forgotten: furniture everywhere and knocked over, debris, broken glass, cobwebs and dust.
5. **The house is dark inside.** The only light on in the whole house is the oil lamp next to grandma's photo, in a **back** window that can't be seen from the start. Its warm glow in the mist draws the player around the house to it.
6. In that window is the photo of grandma. Holding the interact key while looking at it slowly focuses on it. When the focus completes, the camera pulls into the photo, then the screen goes black for **0.5 s**, and the game moves on to a stand-in for grandma's memory.
7. A **now/then** era switch exists, so the next piece (grandma's day) can reuse the same house with the present-day decay removed.

## Non-goals (this piece)

- Grandma's gameplay, the "then" lighting and weather, the clean and cozy dressing. The stand-in after the black screen is only a placeholder.
- Entering the house in the present. The door stays locked for the whole intro.
- Real photos. The grandma photo stays a placeholder image, but it must be clearly different from the noise placeholders on the other pictures.
- Voice acting, menus, saving, footsteps.
- Interaction for the other 33 memory pictures inside the house. Only the grandma photo is focusable in this piece, but the interaction system has to work for any of them later.

## Anti-goals (would make it a failure even if it works)

- The player can't figure out what to do: the door hint must point them to the windows, and the photo has to be findable.
- It's so dark that the player can't find their way. "Very dark" still means the path, the house's outline, the fence and the trees can be made out against the sky and the mist.
- The player can get inside, walk off the edge of the world, or get stuck on the porch or the trees.
- The UI is heavy. The prompt must stay minimal (see Interaction).
- Cheerful or modern visuals in the present. This must follow the visual rules in `docs/PROJECT.md` (faded colours, weak warm lights, cold moonlight, old and worn assets).
- Restructuring teammates' floor scenes, or making big edits to `upstairs.tscn` or `basement.tscn`.

## Decisions made with the user

### Interaction: hold to focus (option A)

Three ways of focusing on the photo were considered:

- **A. Hold a key: zoom, sepia and ticking build while you hold, and letting go cancels.** Chosen: the player stays in control and the feeling builds.
- B. Press once, then an automatic camera move. Rejected: less agency.
- C. Stare for a few seconds with no key. Rejected: players may not discover it.

Details the user decided:

- **One key, E**, for everything: a **press** for the door, a **hold** for the photo.
- **Minimal prompt:** just the key letter inside a small circle, with no text label. On a hold interaction, a **ring around the key fills clockwise** as you hold. On a press interaction, the same key-in-circle shows without any fill.
- The **door comes first**. Pressing E on it plays a lock-rattle sound and shows the subtitle (wording is the builder's call, in the spirit of: *"It's locked..."* then *"Maybe I can see inside through one of the windows."*).
- The **photo only becomes focusable after the door has been tried**, so the story stays in order.
- **Hold behaviour:** while held, the camera FOV slowly narrows, the screen edges darken and turn sepia, and clock ticking gets louder. When released early, progress drains back and the effects ease off.
- **On completion**, the camera pulls through the glass into the photo until it fills the screen, then the screen goes fully **black for 0.5 s**, then the game moves on to the next scene.
- The man has no voice. His lines are on-screen subtitles.

### House versions: one house with a now/then switch (option 1)

The house generator script was deleted upstream (commit `09a1814`). The house is now edited by hand in the editor, with one scene per floor (`house.tscn`, `upstairs.tscn`, `basement.tscn`). Three ways of holding the present and the past were considered:

- **1. One house, with now-only and then-only content groups and an era switch.** Chosen: it builds on the existing `Neglect` nodes, doesn't restructure teammates' files, and lets future butterfly-effect changes be expressed as switching content on or off.
- 2. Two copies of the house, one per era. Rejected: every layout change has to be made twice, the copies drift, and it doubles the merge conflicts.
- 3. Split every floor into a shell plus per-era dressing scenes. Rejected for now: it restructures all three floor files while teammates are working in them.

(An earlier option, extending `tools/build_house.gd`, was dropped because the script no longer exists.)

### Lighting in the present: the house is dark except one lamp (option C)

Today every ground-floor room has a light burning (fire, oil lamps, candles, flickering bulbs), which doesn't fit a locked, abandoned house. Three options were considered:

- A. Keep every light on. Rejected: it doesn't read as dead and forgotten.
- B. All lights off, and the man carries a flashlight. Rejected: it adds a feature and the beam-hunting changes the feel.
- **C. Every light in the house is off in the present, except the study oil lamp right next to grandma's photo.** Chosen: it's very dark and depressing, and the single warm glow in a back window guides the player to the photo without any UI.

The teammates' lights are **not removed from the scenes**. They're tagged as existing only in the past (`era_then`), so grandma's era can use them.

**Time of day:** the hour before dawn ("it should be like in the morning, so it should be very dark").

**Revised after the first playable build (2026-11-28).** The user found it "too horror vibey" and said the lights don't make sense in a 50-year-old house:
- **It's now an early foggy morning:** a pale overcast sky that's a little brighter and warmer in the east, a weak low morning sun with soft shadows, and white-grey fog and ground mist. The screen vignette is softer.
- **The house has no light sources at all.** Every OmniLight3D is removed from all three floors, including the study lamp's light. The lamp, lantern, candle and bulb models stay as unlit props, and the bulb, safelight and ember glows are now non-glowing materials.
- **The fireplace is cold.**
- **Finding the photo:** there's no glow to guide the player any more, so they find the photo by looking through the windows, as the door hint says. Daylight through the north window lights the photo's front. A back-yard tree that blocked the study window from across the yard was moved.
- Sections 2a and 3 below describe the original before-dawn version. Where they conflict with this note, this note wins.

### The outside lives in its own scene

All the exterior work goes in a new `scenes/exterior.tscn`: yard, path, porch, roof, chimney, outer wall cladding, boarded window, fence, trees, plants, boundary. `house.tscn` instances it in place of today's `Exterior` node. That way the outside can be worked on without colliding with whoever edits the ground floor.

## Current state the builder needs to know

- Godot **4.7.2**, Forward+, Jolt physics. The entry scene is `scenes/main.tscn` (house + player + vignette). The player spawns at `(0, 0.05, 4.6)`, which is inside the hallway, and that has to move outside.
- The player (`scenes/player.tscn`, `scripts/player.gd`) is a `CharacterBody3D` with a capsule (r 0.3, h 1.7), a camera at y 1.6 and FOV 70, a slow walk (2 m/s), no jump. The input actions are `move_*`; Esc frees the mouse.
- Footprint: walls at x = ±7 and z = ±6, 0.2 m thick (outer faces at ±7.1, ±6.1). Ground floor at y 0, ceiling 2.8; upstairs floor 3.0, ceiling 5.7. **There is no roof.** North is −z. The **front door** is on the south wall at `(0, 1.05, 6)` (opening 1.1 × 2.1). It's a CSG box with collision (in `Hallway/Furniture`).
- **Outer walls use the indoor wallpaper material** on their outside faces. They need exterior cladding.
- **Ground-floor windows** (centre y 1.5, opening 1.4 × 1.2, sill at y 0.9): living W `(-7,3)`, living S `(-4.25,6)`, study N `(-4.25,-6)`, bedroom N `(4.25,-6)`, bedroom E `(7,-1.3)`, kitchen E `(7,3)`, kitchen S `(4.25,6)`. Upstairs has the same pattern at y 4.5, plus `(0, 4.5, 6)` over the door. The glass is a `MeshInstance3D` **without collision**. The window holes are CSG subtractions, and the frames have collision, including a centre cross-bar.
- **Exterior today** (in `house.tscn`): an 80 × 80 ground slab at y −0.25 (top at −0.15), with a 14.4 × 12.4 hole cut where the house stands, and 7 CSG box "dead trees" at 10–15 m. With the ground at −0.15 and the camera at 1.6, the player's eye outside is at about 1.45, right at the ground-floor windows' centre (1.5), and the sill is about 1.05 m above the ground, so the player can't climb in.
- **Neglect** is already a node per floor (`Neglect/Cobwebs`, `DustMotes`, `Dust`), with reusable props in `scenes/props/` (`cobweb.tscn`, `dust_decal.tscn`, `dust_motes.tscn`).
- **Pictures** are `Node3D`s in the `memory_pictures` group, with a `Frame` and a `Photo` mesh, and the front faces local +Z. None of them have collision.
- **Study (ground floor, north-west):** a writing desk (`ClassicConsole_01`) sits right under the study's north window at `(-4.25, 0, -5.55)`, with papers and **reading glasses** on it (top at about y 0.96).
- Lighting and mood: the `WorldEnvironment` and `Moonlight` in `house.tscn` set a dark background colour, volumetric fog 0.02, exposure 4.0 and saturation 0.65. The visual rules are in `docs/PROJECT.md`. Ground-floor lights today: two hallway bulbs, the fireplace and an oil lamp in the living room, an oil lamp in the study, a candle in the kitchen, and an oil lamp in the bedroom. Upstairs and the basement have their own (landing bulb, lantern, night light, oil lamp, bath candle, darkroom safelight, cellar bulb, and so on).
- Git LFS tracks `.ogg/.wav/.mp3/.png/.jpg/...`. Commit the `.import` and `.uid` files. New assets must be CC0 (or checked) and added to `assets/CREDITS.md`.

## Design

### 1. Era switch

- An **`Era` autoload** holds the current era (`NOW` or `THEN`, default `NOW`).
- Content is tagged with groups: **`era_now`** for nodes that exist only in the present, and **`era_then`** for nodes that exist only in the past. Untagged nodes exist in both.
- When a level scene loads, nodes tagged for the *other* era are **removed** (freed), not just hidden. Hidden CSG and physics bodies would still collide.
- Switching era means setting `Era` and loading the next scene. There's no live swap.
- In this piece, everything new that only belongs to the present goes under `era_now` nodes: the decay dressing, the boarded and broken windows, the dead-tree look, the extra cobwebs. Each floor's existing `Neglect` node also goes in `era_now`. Tagging the teammates' other present-day items (dust sheets, moving boxes, packed suitcases) is left for the grandma piece.
- The `WorldEnvironment` and `Moonlight` in `house.tscn` become the **pre-dawn** "now" lighting (see 2a). Lighting for grandma's day is set up in the grandma piece; this piece only has to not block it. For example, keep the "now" environment as a saved resource that the era can swap.

### 2a. Present-day lighting (pre-dawn, house dark)

- **Sky:** almost black overhead, with a faint cold grey-blue band low on the horizon toward the east (+x). It's a procedural or gradient sky, not a flat colour, so the house and the trees show as silhouettes against it.
- **Key light:** the `Moonlight` becomes a weak, cold, low-angle pre-dawn light, with shadows still on. Overall it's darker than today's interior-focused setup. Exposure and ambient are tuned so the anti-goal holds: the path, the house's outline, the fence and the trees stay readable.
- **Morning mist:** ground-hugging volumetric fog, denser outside than today's 0.02, lit faintly by the sky. The study lamp's glow should show in it at the back of the house.
- **Interior lights off:** in all three floors, every `OmniLight3D` for a lamp, candle, fire, bulb, night light or safelight is tagged `era_then`. So is the glowing geometry that goes with it (bulb glow, fireplace embers, any emissive flame or night-light mesh). Where needed, an `era_now` unlit version stands in: a dead bulb, cold ash in the fireplace. The lamp and candle *models* themselves stay in both eras.
- **The one exception:** the **study oil lamp** (`Study/vintage_oil_lamp` and its `OmniLight3D` at about `(-3.7, 1.33, -5.6)`, next to where the photo goes) stays lit in the present, with a calm flicker. It's tuned so it lights the photo clearly and throws a visible warm patch through the north window into the mist.
- Since the other rooms get only faint sky-light through their windows, the decay there will mostly read as **dark shapes**. Put the most telling mess **close to the windows** and **in the study**, where the lamp lights it.

### 2. Exterior (`scenes/exterior.tscn`)

- **Yard:** the ground replaces today's slab (keeping the hole under the house). It has a worn dirt path from the spawn point to the porch, dead grass, weeds and patches of dirt.
- **Boundary:** an old, partly collapsed fence around the yard (roughly 15–20 m from the house on each side, builder's call), backed by **invisible walls** so the player can't leave. Trees and fog beyond the fence hide the edge of the world.
- **Trees:** real tree models (Poly Haven CC0, for example `dead_tree_trunk_02`, `dead_quiver_trunk`, bare or dark `pine_tree_01`/`fir_tree_01`, plus `tree_stump_*`, `dry_branches_medium_01`, `root_cluster_*`), scattered around the house and denser beyond the fence. Each tree the player can reach gets a simple collider. Watch performance (see Constraints).
- **House shell from outside:**
  - **Outer wall cladding** on all four sides, both storeys, with weathered and stained texture. Openings must line up exactly with every window and the front door.
  - A **pitched roof** over the 14.2 × 12.2 footprint, with an overhang, a slight sag, and some **missing tiles** (holes or darker patches).
  - A **chimney** on the roof roughly above the living-room fireplace (around x −4.25).
  - A **porch** or front step at the door, so the 0.15 m step from the ground to the floor isn't a lip, with a broken or loose board.
- **Window damage** (builder's pick of which window gets what, but the **study north** window, where the photo is, stays see-through):
  - **Boarded:** one front window (living S `(-4.25,6)` is a good candidate), with boards on the outside. This lives in `exterior.tscn`.
  - **Broken / cracked:** two or three others. The intact glass is hidden in the present and replaced by a broken-glass version, with shards on the sill or the floor below. This touches `house.tscn` (`Structure/WindowGlass`), and the broken version is tagged `era_now`.
- Wind ambience loops outside.

### 3. Interior decay (rooms seen through the windows)

- Living room, study, bedroom and kitchen get more present-day mess under `era_now` (for example a node `Decay` in each room, or extra children under the floor's `Neglect`): knocked-over chairs, a toppled side table, stacked or shoved furniture, fallen books and papers, broken glass near broken windows, fallen plaster, extra cobwebs in window corners, and dust.
- **Add, don't move.** The teammates' story props stay where they are (the table set for one, the chair turned towards the bed, the covered mirror, and so on). New mess goes around them.
- It has to read as "forgotten" **from outside, before dawn, through glass**, with only sky-light (and the study lamp) to see by. The builder checks the view from each window.

### 4. The grandma photo

- A new framed photo **on the study desk**, next to the reading glasses, **turned toward the north window** so it's clearly visible from outside, about 0.5–1 m from the glass. It's a placeholder image, sepia, portrait-shaped, and visibly different from the noise placeholders. It's set up so a real photo can be dropped in later as a texture.
- It's in `memory_pictures` and has an interaction collider sized a little larger than the frame, so the window's cross-bar doesn't make it fiddly to target.
- It's **not focusable until the door has been tried**. Before that, looking at it shows no prompt.

### 5. Interaction system (reusable)

- **`Interactable`**, a script or component attached to any object, with:
  - a mode, **press** or **hold**
  - a hold duration (photo: about 3 s)
  - an enabled flag
  - a max distance
  - a signal on completion

  It's on its own physics layer, so the player's look-check can find it.
- **The player's look-check** is a ray from the centre of the camera, about 3 m long (enough to reach the photo through the window from the path outside). Walls and window frames block it. Only the closest enabled `Interactable` counts.
- **Hold logic:** progress rises while E is held and the target stays in view. It drains back (faster than it fills) when E is released or the player looks away. Hold interactions report their progress every frame, so the effects can follow it.
- **Input:** add an `interact` action bound to **E** in `project.godot`.

### 6. Prompt and subtitles (HUD)

- **Prompt:** a small circle with the key letter (`E`) in it, slightly below the screen centre. For hold interactions, a ring around the circle fills clockwise with progress. For press interactions, it shows the circle without any fill. There's no text label. It fades in and out as you start and stop looking at an interactable. It reads the key from the input map, so rebinding later changes the letter.
- **Subtitles:** bottom centre, plain and readable, faded in and out. The two door lines play one after the other.
- **A small centre dot** as a crosshair, so targeting through a window is possible.

### 7. Focus effect and transition

While holding on the photo (driven by its progress, 0 to 1):
- The camera FOV narrows from 70 toward about 35.
- A full-screen effect darkens the edges and shifts the colour toward sepia, getting stronger with progress.
- Clock ticking fades in and gets louder.

On completion:
- Player input is locked.
- The camera moves from the player's eye **through the window opening to just in front of the photo**, looking at it, over about 1–1.5 s, with the FOV still narrowing, until the photo fills the screen. The path is clear by construction, since the player could see the photo.
- **A cut to black, held for 0.5 s.**
- Set `Era` to `THEN` and change to the **stand-in scene** (`scenes/memory_grandma.tscn` or similar). It's a placeholder that says grandma's memory begins here, and the grandma piece replaces it.

The game also **fades in from black** at the very start.

### 8. Sound

- A locked-door rattle (the door press), a wind loop (outside, always), clock ticking (the focus hold), and a low swell or whoosh on the pull-in.
- All CC0 (for example Kenney audio packs or CC0 sounds on OpenGameArt). They go in `assets/audio/<name>/` and are added to `assets/CREDITS.md`, with their `.import` files committed.

### 9. Spawn

- The player moves to the path in front of the house, about 4–5 m south of the door, facing the door (north). That's set in `main.tscn`.

## Constraints

- **Follow `docs/PROJECT.md`:** the visual rules, CC0 assets with credits, `.import`/`.uid` committed, lamps with `no_shadow.gd`, never "Editable Children" on models, and subtraction boxes kept after the wall boxes in the node order.
- **Floor files:** edits to `house.tscn` are limited to: swapping `Exterior` for an instance of `exterior.tscn`, the pre-dawn `WorldEnvironment`/`Moonlight`, broken-window glass changes, ground-floor decay nodes, the grandma photo, the door's interactable, and era tagging (`era_now` on `Neglect` and the new decay; `era_then` on the lights and glowing parts, plus their unlit stand-ins). `upstairs.tscn` and `basement.tscn` get only era tagging (their `Neglect` as `era_now`, their lights and glowing parts as `era_then`, plus unlit stand-ins where needed) and glass changes if an upstairs window is broken. Tell the team in chat that all three floors are being touched, mostly the ground floor.
- **Visual rules exception:** `docs/PROJECT.md` says every room needs a readable light. In the present, that no longer holds: the house is dark except the study lamp. The project guide is updated to say so.
- **Performance:** Forward+ with fog and shadows is already fairly heavy. Use the imported models' LODs, keep tree counts and shadow-casting lights modest, and don't add new shadowed lights outside beyond the moon.
- **No collision from hidden content:** inactive-era nodes are freed at load (see Era switch).

## Calls made in writing this (not discussed, check them)

- **Grandma's photo goes on the study desk**, beside the reading glasses, under the north window. That's the back of the house, it's lit by the one lamp left on, and the glasses hint that the desk was hers.
- **Pressing the door again** replays the rattle with a shorter line ("Still locked.") instead of repeating the hint.
- **The game fades in from black** at the start.
- **The stand-in after the black screen** is a separate placeholder scene, which the grandma piece replaces.
- **Sounds:** a locked-door rattle, a wind loop, clock ticking, and a swell on the pull-in. There are no footsteps or music yet.
- **Upstairs, the basement and the hallway's own lights** go dark in the present too, not just the ground-floor rooms, so the house is consistently dead.
- **Only the grandma photo is focusable** in this piece. The 33 other pictures get the same system later.

## Left to the builder

- The exact fence line, tree placement and count, which windows are broken and which is boarded, and the specific CC0 assets and sounds.
- Roof shape details (gable direction, overhang, how missing tiles are shown) and the exterior wall texture.
- Subtitle wording, prompt size and style, fade timings, the exact FOV and effect curves, ray length, and the hold drain speed.
- How the decay nodes are organised inside each room, as long as they're `era_now`.
- What the stand-in scene shows, as long as it's obviously a placeholder.

## Deliverables

- `scenes/exterior.tscn`, the interaction system, HUD, focus effect, transition, `Era` autoload, sounds, the stand-in scene, and the ground-floor edits listed above.
- Updated `docs/PROJECT.md`: the new opening, the intro flow, the era switch (how to tag `era_now`/`era_then`), how to make something interactable, the new scenes and scripts, and the new assets in `assets/CREDITS.md`.
