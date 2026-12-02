# Inkbind

Rebind every key in Phantom Blade ZERO, even the ones the game won't let you touch.

I made Inkbind because the game locks half of its keys and ignores AZERTY keyboards. It's a UE4SS Lua mod that adds an in-game key binding panel. It changes every keyboard and mouse key,
including the keys the Controls menu locks, fixes AZERTY keyboards, and speaks English, French and Chinese.

[Download on Nexus Mods](https://www.nexusmods.com/profile/vqw) · Version 1.1.0 · [Changelog](CHANGELOG.md)

## Features

- **Insert** or **F8** opens the panel over the game. A new key works at once, no restart.
- Drawn in the game's own fonts: ink-black panel, vermilion seal.
- **Locked keys unlocked:** movement (WASD, arrow keys, the boat), lock-on target switching (mouse wheel), the pause key.
- **Every Controls menu action**, including keys that menu refuses.
- **Swap or keep both** when the key you pick is already taken.
- **One-press layouts:** game default (WASD), AZERTY (ZQSD), ESDF. Every key moves, actions included.
- **AZERTY fix:** the number row (`& é " ' ( - è _ ç à`) works. In the base game these keys do nothing and show up as an empty key.
- **Hidden keys follow your bindings:** the Phantom Edge long press on Left Ctrl, the second Dodge on Left Shift, the boat's speed-up and tutorial-section keys.
- **Conflicts at a glance:** a key used twice shows in amber.
- **English / French / Chinese**, switched with `L`.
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
| G / N | open the author's GitHub / Nexus Mods page |
| Esc | close |

If the new key is already used: **Enter** swaps the two keys, **Backspace** keeps both, **Esc** cancels.

## Settings

Everything is saved in `Mods\Inkbind\Scripts\settings.lua`, created on the first start. It can be edited by hand:
the running game picks up the change within about 2 seconds. Each line is explained in the file
(mouse wheel bindings, the keys that open the panel, language, font...).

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

## Building

From the repository root: `python tools/build.py Inkbind` → `dist/Inkbind-<version>.zip`.

## License

All rights reserved, see [LICENSE](../LICENSE). No reuse, modification or re-upload outside pull requests to this
repository.

## Credits

Made by **lorddisciple**: [GitHub](https://github.com/lorddisciple) · [Nexus Mods](https://www.nexusmods.com/profile/vqw).
If you'd like to support my work, my crypto addresses are on the [main page](../README.md#support-my-work).
Thanks to the UE4SS team, and to the author of PBZControlRemapper, whose mod first documented which keys the game locks.
