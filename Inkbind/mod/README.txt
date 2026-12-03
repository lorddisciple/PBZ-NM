INKBIND - Rebind Every Key in Phantom Blade ZERO
================================================
Version 1.4.0 - by lorddisciple
GitHub:     https://github.com/lorddisciple
Nexus Mods: https://www.nexusmods.com/profile/vqw

An in-game panel to rebind every keyboard and mouse key, including the ones the
Controls menu locks, and every controller button. Fixes AZERTY keyboards.
English, French and Chinese.

FEATURES
- Press Insert or F8 in the game: the panel opens over the game. A new key works
  at once, no restart.
- Drawn in the game's own fonts, so it looks like part of the game.
- Rebind the keys the game locks: movement (WASD, arrow keys, the boat too),
  lock-on target switching (mouse wheel), the pause key (Esc).
- Rebind every action from the Controls menu, with keys that menu refuses.
- Key already taken? Inkbind asks: swap the two keys, or keep both.
- Ready-made layouts, one key press each: the game's keys (WASD), AZERTY
  keyboard (ZQSD), ESDF. They move every key, actions included.
- AZERTY fix: the number row (& é " ' ( - è _ ç à) works. In the base game these
  keys do nothing and show up as an empty key.
- Hidden keys follow your bindings. The game keeps copies of some keys that
  ignore your settings: Phantom Edge long press on Left Ctrl, a second Dodge on
  Left Shift, the boat's speed-up, tutorial-section keys. Inkbind makes them use
  your keys.
- A key used by two actions shows in amber.
- Keys are drawn as keycaps and mouse buttons as a small mouse.
- Keyboard tab: your keyboard and mouse with what each key does.
- Controller: rebind every action's controller button from the same panel.
  Open it with L3 + R3 (both sticks pressed). A controller tab draws the
  controller with what each button does.
- Language: EN / FR / ZH in the top right corner, L to switch. English by default.
- Updates itself: when a new version is out, the panel says so; press U to install.

REQUIREMENTS
- Phantom Blade ZERO (Steam). Tested on build 26936481.
- UE4SS for Phantom Blade ZERO (tested with UE4SS 4.0.0).

INSTALL
1. Install UE4SS and make sure it runs.
2. Extract the archive into the game folder (the one with the "platform" folder).
   You should end up with:
   PBZ\platform\steam\ue4ss\Mods\Inkbind\enabled.txt
3. Start the game. UE4SS.log shows "[Inkbind] Version 1.4.0 loaded."

Use only one key rebinding mod at a time. If you have another one, turn it off
(delete its enabled.txt, or set it to 0 in Mods\mods.txt).

UPDATE
Extract the new archive over the old one. Your keys are kept: they live in
settings.lua, which the archive does not contain.

THE PANEL
Load your save and press Insert or F8 while you control your character.

  Up / Down        choose an action
  Left / Right     change tab (Tab works too)
  Enter            change it, then press the new key (Esc cancels)
                   on the Layouts tab: apply the layout
  Backspace        back to the game's key
  Delete           no key (keys the game locks only)
  L                language: English, French, Chinese
  G / N            open the author's GitHub / Nexus Mods page in your browser
  U                check for updates, or install the new version
  Keyboard tab     arrows browse the keys, Enter jumps to the action
  Esc              close (Insert and F8 too)

ON A CONTROLLER
The panel opens on the keyboard. Press any controller button (or open it with
L3 + R3) and it switches to the controller: the rows then show buttons, and
the last tab draws the controller.

  D-pad / left stick   choose an action
  LB / RB              change tab
  A                    change it, then press the new button
                       (a short press on B picks B; hold B to cancel)
  X                    back to the game's button
  View                 language
  B                    close
  Controller tab       browse the buttons, A jumps to the action

Moving, walking, the camera, lock-on switching and the pause menu stay on the
sticks and the Menu button: the game gives them no button to change.

When the new key is already used by another action, the row asks:
  Enter = swap the two keys, Backspace = keep both, Esc = cancel.
  (controller: A = swap, X = keep both, B = cancel)
If no key is pressed within 5 seconds, nothing changes.

While the panel is open the game ignores your keys: nothing you press moves or
attacks.

LAYOUTS
- Game default (WASD): every key back to the game's own.
- AZERTY keyboard (ZQSD): every key moved to the same place on a French
  keyboard (Q -> A, W -> Z, 1 -> &, 2 -> é, M -> , ...).
- ESDF: the left hand one key to the right; every letter and number key moves
  one key right (W -> E, Q -> W, F -> G ...).
Layouts start from the game's default keys and replace what you set before.

UPDATES
About 10 seconds after the game starts (at most once every 12 hours) Inkbind
looks on GitHub (github.com/lorddisciple/PBZ-NM) for a newer version. Nothing is
installed until you press U in the panel: the download is then checked (SHA-256)
and your settings are kept. Restart the game to use the new version.
To turn this off: check_updates = false in settings.lua.

SETTINGS FILE
Inkbind keeps everything in Mods\Inkbind\Scripts\settings.lua, made the first
time the game starts with the mod. You can edit it in any text editor: save it
and the change applies in the running game within about 2 seconds. Each line is
explained in the file. To put an action on the mouse wheel, write WheelUp or
WheelDown there. font_style = "engine" switches the panel to Unreal's default
font.

CHINESE TEXT
Chinese uses the game's own Chinese font. If it ever shows as empty boxes,
UE4SS.log lists the fonts the game has loaded: copy the name of one with Chinese
characters into chinese_font in settings.lua, for example:
  chinese_font = "/Game/PBZContent/UI/Fonts/ZH_FZKaiTi_Font.ZH_FZKaiTi_Font",

GOOD TO KNOW
- The game's Controls menu and tutorial texts still show the old keys (WASD, the
  mouse wheel, an empty key for AZERTY digits). Only the pictures are old.
- Locked keys and hidden copies are changed in memory only: without Inkbind the
  game has its own keys again. Actions from the Controls menu are saved by the
  game with its settings.
- Not changed: menu keys (Confirm, Back, Switch Tab, on keyboard and controller),
  Special Skill combinations, quick-time event keys.

UNINSTALL
1. In the panel, open the Layouts tab and apply "Game default (WASD)", so the
   game gets its own keys back.
2. Delete PBZ\platform\steam\ue4ss\Mods\Inkbind.
No game file is changed and saves are not touched.

CHANGELOG
1.4.0
- Controller support: rebind controller buttons, L3 + R3 opens the panel,
  controller tab, the panel follows the device you use.
- Lighter on the game while you play.
1.3.0
- Keycaps, 5 s key choice, conflict question in the row, Keyboard tab.
- Smoother opening animation.
1.2.3
- Credits restyled as a page of the same menu.
1.2.2
- Quieter credits card, dimmed at rest.
1.2.1
- Credits in a smaller card to the right of the key table.
- Update jobs no longer leave a command window open.
1.2.0
- Auto-update from GitHub (press U in the panel to install).
1.1.0
- The panel uses the game's own fonts; Chinese works without any setting.
- Swap or keep both when a key is already used.
- Layouts tab: game default (WASD), AZERTY (ZQSD), ESDF.
- Credits column.
1.0.0
- First release.

LICENSE
Copyright (c) 2026 lorddisciple. All rights reserved. You may use this mod to
play the game. You may not reuse, copy, modify or re-upload any part of it.
Full terms: https://github.com/lorddisciple/PBZ-NM/blob/main/LICENSE

THANKS
- The UE4SS team.
- The author of PBZControlRemapper, whose mod first documented which keys the
  game locks.
