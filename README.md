# PBZ-NM

My mods for **Phantom Blade ZERO** (PC, Steam).

I'm lorddisciple, and I make every mod in this repository myself. It only holds my own work: no third-party mods,
no reuploads. Each mod is also on my [Nexus Mods page](https://www.nexusmods.com/profile/vqw), which is the easiest
place to download them.

## Mods

| Mod | What it does | Version |
|---|---|---|
| [**Inkbind**](Inkbind/) | Rebind every keyboard and mouse key from an in-game panel, including the keys the Controls menu locks. AZERTY fix, one-press layouts, English / French / Chinese. | 1.1.0 |

More are on the way.

## Installing

My mods are [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) Lua mods:

1. Install **UE4SS for Phantom Blade ZERO** and check that it runs.
2. Download the mod's archive from its Nexus Mods page.
3. Extract it into the game folder (the one that contains the `platform` folder).

Each mod has its own README with the details.

## Support my work

If my mods made your game better and you want to help me keep making new ones and updating the old ones, you can
send a tip in crypto. Thank you, it really helps.

**Ethereum (ETH)**
```
0xf1EE36D666B2338c67f2D689f1656c9F7381Fb87
```

**Bitcoin (BTC)**
```
bc1qzc7qdrcgkhzmgsnls8mjuauj37sek9gj2ktx0p
```

Only send ETH on the Ethereum network to the ETH address, and BTC to the BTC address.

Endorsing the mods on Nexus Mods helps a lot too, and it's free.

## Bugs and ideas

Open an issue here, or post in the Bugs tab of the mod's Nexus Mods page. Please add the end of your `UE4SS.log`
(in `PBZ\platform\steam\ue4ss\`), it tells me what went wrong.

## For developers

```
PBZ-NM/
├── tools/build.py       builds the release archive of a mod
└── <ModName>/
    ├── README.md
    ├── CHANGELOG.md
    └── mod/             exactly what goes into ...\ue4ss\Mods\<ModName>\
```

`python tools/build.py` builds every mod into `dist/<ModName>-<version>.zip` (Python 3, nothing to install).

## License

**All rights reserved.** You can read the code and play the mods, but you can't reuse, copy, modify or re-upload any
part of it. Changes are welcome only as pull requests to this repository. Full terms in [LICENSE](LICENSE).
