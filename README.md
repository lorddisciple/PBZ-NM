# PBZ-NM — Phantom Blade ZERO mods

Mods for **Phantom Blade ZERO** (PC, Steam), by **lorddisciple**.
Every mod here is also published on [Nexus Mods](https://www.nexusmods.com/profile/vqw).

## Mods

| Mod | What it does | Version |
|---|---|---|
| [**Inkbind**](Inkbind/) | Rebind every keyboard and mouse key from an in-game panel, including the keys the Controls menu locks. AZERTY fix, one-press layouts, English / French / Chinese. | 1.1.0 |

## Installing a mod

Most mods here are [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) Lua mods:

1. Install **UE4SS for Phantom Blade ZERO** and check that it runs.
2. Download the mod's archive from its Nexus Mods page.
3. Extract it into the game folder (the one that contains the `platform` folder).

Each mod's folder has its own README with the details.

## Repository layout

```
PBZ-NM/
├── README.md            this page
├── tools/
│   └── build.py         builds the release archive of any mod
└── <ModName>/
    ├── README.md        what the mod does, how to use it
    ├── CHANGELOG.md
    └── mod/             exactly what goes into ...\ue4ss\Mods\<ModName>\
```

Build the archives (Python 3, no extra package):

```
python tools/build.py            # every mod
python tools/build.py Inkbind    # one mod
```

They are written to `dist/<ModName>-<version>.zip`, ready to extract into the game folder.

## License

**All rights reserved.** You may read this code and play the mods, but you may not reuse, copy, modify or
re-upload any part of it. Changes are welcome only as pull requests to this repository.
See [LICENSE](LICENSE) for the full terms.

## Bugs and ideas

Open an issue here, or post in the Bugs tab of the mod's Nexus Mods page. For a UE4SS mod, please add the end of
`UE4SS.log` (in `PBZ\platform\steam\ue4ss\`).
