# Godot Universal Mac Launcher

A zero-dependency Zsh launcher script for **Godot Engine** projects on **macOS**. Designed to be double-clicked directly from the Finder, it automates Git branch selection, repository updates, asset importing, and custom launch arguments based on the script's filename.

## Features

* **Auto-detects Git Root:** Place the script anywhere inside your repository (root folder, `tools/`, `scripts/`, etc.). It automatically locates the project root.
* **Interactive Branch Selector:** Fetches remote branches and displays an arrow-key (`↑`/`↓` + `Enter`) terminal menu if multiple branches exist. Automatically checks out and pulls (`--ff-only`) the selected branch.
* **Headless Asset Import:** Runs `godot --headless --import` before launching to ensure all new textures, scenes, and resources are properly cached.
* **Filename-Driven CLI Arguments:** Pass flags to Godot simply by renaming or duplicating the `.command` file (e.g., `Launch--demo.command`).
* **Auto-Closing Terminal:** Automatically closes the macOS Terminal window once you quit the game.

---

## Installation

1. Copy `Launch.command` anywhere inside your Godot Git repository.
2. Open Terminal once to make the script executable:
```zsh
chmod +x /path/to/your/repo/Launch.command

```


3. Double-click `Launch.command` in the Finder to run your game.

### Requirements

* **macOS** (uses native Zsh and AppleScript)
* **Godot** installed in `/Applications/Godot.app` or available in your system `PATH` (e.g., via Homebrew).

---

## Passing Parameters via Filename

You can pass command-line flags to Godot without editing the script. Any suffix starting with `--` in the filename is parsed and forwarded as a launch argument.

| Filename | Command Executed |
| --- | --- |
| `Launch.command` | `godot --path .` |
| `Launch--demo.command` | `godot --path . --demo` |
| `Launch--fullscreen.command` | `godot --path . --fullscreen` |
| `Launch--demo--verbose.command` | `godot --path . --demo --verbose` |

### Pro Tip: Use Symlinks for Multiple Launchers

Instead of duplicating the script and maintaining multiple copies, create symbolic links with different names:

```zsh
ln -s Launch.command Launch--demo.command
ln -s Launch.command Launch--debug.command

```

> **Note for GDScript:** If you use custom game flags (like `--demo`), read them in your project using `OS.get_cmdline_args()`. If you strictly use `OS.get_cmdline_user_args()`, update the launch line in the script to include `--` before `${EXTRA_ARGS[@]}`:
> ```zsh
> "$GODOT_BIN" --path . -- "${EXTRA_ARGS[@]}"
> 
> ```
> 
> 

---

## Optional: Clean Terminal Auto-Close

By default, macOS Terminal might keep the window open with a `[Process completed]` message depending on your profile settings. To ensure the window closes automatically when exiting the game:

1. Open **Terminal** > **Settings** (`Cmd + ,`).
2. Go to **Profiles** > **Shell**.
3. Set **When the shell exits** to **Close if the shell exited cleanly**.

---

## License

MIT License — Feel free to use, modify, and distribute this script in your own Godot projects.
