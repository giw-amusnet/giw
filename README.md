# giw

Godot 4.7 first-person 3D story game about the butterfly effect.

**Start here: [docs/PROJECT.md](docs/PROJECT.md)** covers the concept, current state, how the house is organised, and how to work on it.

## Setup

Large assets (models, textures, audio) are stored with Git LFS. Install it once before cloning: `brew install git-lfs && git lfs install`.
New binary types are tracked in `.gitattributes` (`git lfs track "*.ext"`).

## Run

Open `project.godot` in Godot 4.7, or:

```sh
/path/to/Godot.app/Contents/MacOS/Godot --path .
```

Controls: WASD / arrows to walk, mouse to look, Esc frees the mouse (click to recapture).
