# Inkbind changelog

## 1.4.0
- Controller support: every action's controller button can be changed from the panel. The new button really
  replaces the game's (its hidden copies follow too: second Dodge, boat speed-up, menu, map, Mind's Eye).
- L3 + R3 opens the panel. It opens on the keyboard and switches to whatever device you press.
- Controller navigation: d-pad or left stick, LB / RB tabs, A change, X default, B close (hold B to cancel a choice),
  View language.
- Controller tab: the controller drawn with what each button does, coloured by movement / combat / exploration.
- settings.lua gets a controller section (PadA, PadRB, PadUp...).
- Lighter on the game: fewer engine calls per frame, in play and in the panel.

## 1.3.0
- Keys are drawn as keycaps, mouse buttons as a small mouse; the help line uses keycaps too.
- Choosing a key opens the row: it waits 5 seconds (then gives up), and the new key drops into place.
- A key already taken asks inside the row: swap the two keys, keep both, or cancel. The other action is marked.
- New Keyboard tab: your keyboard (AZERTY or QWERTY) and mouse drawn with what each key does, coloured by
  movement / combat / exploration. Arrows browse it, Enter jumps to the action.
- New setting keyboard_layout (auto / azerty / qwerty). Settings files from older versions get the new options added.
- Smoother opening: the panel no longer jumps when it appears.

## 1.2.3
- The credits are now a second page of the same menu: same card, height, header line, tab, rows and footer
  as the key table. GitHub and Nexus Mods rows open with G and N. The dimming of 1.2.2 is gone.

## 1.2.2
- Quieter credits card: narrower, see-through, dimmed at rest. It lights up when you press G, N or U,
  or when an update is waiting.

## 1.2.1
- Credits in a smaller card of their own, to the right of the key table.
- The update check and install no longer leave a command window open.
- The "panel opens once you are in control" message is written at most every few seconds.

## 1.2.0
- Auto-update from GitHub: Inkbind tells you when a new version is out, press U in the panel to install it.
  The download is checked (SHA-256) before anything is replaced, and your settings are kept.
  Turn it off with check_updates = false.

## 1.1.0
- The panel uses the game's own fonts. Chinese works out of the box.
- Key already taken? Swap the two keys or keep both.
- New Layouts tab: game default (WASD), AZERTY (ZQSD), ESDF, one key press each.
- Credits column.

## 1.0.0
- First release: in-game panel (Insert / F8), locked keys, AZERTY fix, hidden keys follow your bindings,
  English / French / Chinese.
