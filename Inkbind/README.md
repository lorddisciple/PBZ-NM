# Inkbind

Rebind every key in Phantom Blade ZERO, even the ones the game won't let you touch.

I made Inkbind because the game locks half of its keys and ignores AZERTY keyboards. It's a UE4SS Lua mod that adds an in-game key binding panel. It changes every keyboard and mouse key,
including the keys the Controls menu locks, fixes AZERTY keyboards, and speaks English, French and Chinese.

[Download on Nexus Mods](https://www.nexusmods.com/profile/vqw) · [Releases](https://github.com/lorddisciple/PBZ-NM/releases) · Version 1.4.0 · [Changelog](CHANGELOG.md)

## Features

- **Insert** or **F8** opens the panel over the game. A new key works at once, no restart.
- Drawn in the game's own fonts: ink-black panel, vermilion seal. Keys look like keycaps, mouse buttons like a mouse.
- **Controller:** rebind every action's controller button from the same panel. **L3 + R3** opens it; the panel follows
  the device you use (keyboard by default), and a controller tab draws the pad with what each button does.
- **Keyboard tab:** your keyboard and mouse drawn with what every key does, coloured by movement, combat and exploration.
- **Locked keys unlocked:** movement (WASD, arrow keys, the boat), lock-on target switching (mouse wheel), the pause key.
- **Every Controls menu action**, including keys that menu refuses.
- **Swap or keep both** when the key you pick is already taken: the question shows right in the row.
- Choosing a key gives you 5 seconds, then gives up on its own.
- **One-press layouts:** game default (WASD), AZERTY (ZQSD), ESDF. Every key moves, actions included.
- **AZERTY fix:** the number row (`& é " ' ( - è _ ç à`) works. In the base game these keys do nothing and show up as an empty key.
- **Hidden keys follow your bindings:** the Phantom Edge long press on Left Ctrl, the second Dodge on Left Shift, the boat's speed-up and tutorial-section keys.
- **Conflicts at a glance:** a key used twice shows in amber.
- **English / French / Chinese**, switched with `L`.
- **Updates itself:** when a new version is out, the panel says so. Press **U** to install it.
- **Safe:** no game file is changed, saves are untouched.

## Install

1. Install **UE4SS for Phantom Blade ZERO** and check that it runs.
2. Extract the archive into the game folder (the one with the `platform` folder). You should get
   `PBZ\platform\steam\ue4ss\Mods\Inkbind\enabled.txt`.
3. Start the game, load your save, press **Insert** or **F8**.

Use only one key rebinding mod at a time. To update, extract the new version over the old one: your keys are kept.

## Panel controls

| Key | Action |
|---|---|
| Up / Down | choose an action |
| Left / Right, Tab | change tab |
| Enter | change the key, then press the new one (Layouts tab: apply) |
| Backspace | back to the game's key |
| Delete | no key (locked keys only) |
| L | language |
| U | check for updates, or install the new version |
| G / N | open the author's GitHub / Nexus Mods page |
| Keyboard tab | arrows browse the keys (Left / Right at the edge change tab), Enter jumps to the action |
| Esc | close |

If the new key is already used: **Enter** swaps the two keys, **Backspace** keeps both, **Esc** cancels.

### On a controller

Press any controller button in the panel (or open it with **L3 + R3**) and it switches to the controller.

| Button | Action |
|---|---|
| D-pad / left stick | choose an action |
| LB / RB | change tab |
| A | change the button, then press the new one (short B press = B, hold B = cancel) |
| X | back to the game's button |
| View | language |
| B | close |
| Controller tab | browse the buttons, A jumps to the action |

Conflicts: **A** swaps, **X** keeps both, **B** cancels. Moving, walking, the camera, lock-on switching and the pause
menu stay on the sticks and the Menu button: the game gives them no button to change.

## Settings

Everything is saved in `Mods\Inkbind\Scripts\settings.lua`, created on the first start. It can be edited by hand:
the running game picks up the change within about 2 seconds. Each line is explained in the file
(mouse wheel bindings, the keys that open the panel, language, font...).

## Updates

About 10 seconds after the game starts (at most once every 12 hours), Inkbind reads
[updates/Inkbind.txt](../updates/Inkbind.txt) from this repository to see if a newer version exists. That is the only
thing it downloads on its own, and the game is never slowed down: the download runs in the background with Windows' own
`curl`.

Nothing is installed until you press **U** in the panel. Inkbind then downloads the release archive from this
repository only, checks its SHA-256 against the published one, unpacks it and replaces its files. `settings.lua` is
never touched. The new version runs from the next game start.

To turn updates off completely, set `check_updates = false` in `settings.lua`. A small window may show in the
taskbar for a moment while a download runs; it closes by itself.

## How it works

Phantom Blade ZERO uses Unreal's Enhanced Input. Keys live in *input mapping contexts*: lists of (action, key) pairs.

- Actions from the Controls menu are *player mappable*: Inkbind changes them through the player's key profile
  (`MapPlayerKey`), exactly like the menu. The game saves them with its own settings.
- Keys the menu does not offer are written into the loaded mapping contexts, in memory only, and the engine is asked
  to rebuild the player's mappings. Without Inkbind, the game has its own keys again.

Every two seconds Inkbind compares what the game has with what it should have and fixes the difference, so changes in
the game's menu or in `settings.lua` are picked up while playing.

| File (`mod/Scripts/`) | Role |
|---|---|
| `main.lua` | start-up, frame loop, the keys that open the panel |
| `bindings.lua` | what the keys should be, and applying them to the game |
| `panel.lua` | the in-game panel (UMG widgets built from Lua, no .pak) |
| `layouts.lua` | ready-made layouts, as moves of the game's default keys |
| `keynames.lua` | key names: engine names, spellings for settings.lua |
| `store.lua` | reading and writing `settings.lua` |
| `i18n.lua` | English, French and Chinese texts |
| `updater.lua` | update check and install from GitHub releases (shared by all my mods) |

## Building

From the repository root: `python tools/build.py Inkbind` → `dist/Inkbind-<version>.zip`.

## License

All rights reserved, see [LICENSE](../LICENSE). No reuse, modification or re-upload outside pull requests to this
repository.

## Credits

Made by **lorddisciple**: [GitHub](https://github.com/lorddisciple) · [Nexus Mods](https://www.nexusmods.com/profile/vqw).
If you'd like to support my work, my crypto addresses are on the [main page](../README.md#support-my-work).
Thanks to the UE4SS team, and to the author of PBZControlRemapper, whose mod first documented which keys the game locks.
