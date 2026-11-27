# Phaethon

English | [简体中文](README_ZH.md)

![version](https://img.shields.io/badge/version-0.1.0-blue)
![license](https://img.shields.io/badge/license-AGPL--3.0--only-green)

A standalone, headless Windows x64 server emulator targeting client version `CNBetaWin3.4.5`. This is the server core embedded in [Pyrois](https://github.com/Antiony043/Pyrois) and works alongside the [Eous](https://github.com/Antiony043/Eous) client patch.

## Download & Quick Start

Download `Phaethon-0.1.0-win-x64.zip` from the **[Releases page](https://github.com/Antiony043/Phaethon/releases)** (for the full desktop GUI, see [Pyrois](https://github.com/Antiony043/Pyrois)).

1. Prepare a compatible `CNBetaWin3.4.5` game client separately.
2. Extract the server archive to a writable folder and launch `Phaethon.exe` from the directory containing `phaethon.zon` and `assets/cnbeta345/`:
   ```powershell
   .\Phaethon.exe --manage
   ```
3. Install the [Eous](https://github.com/Antiony043/Eous) client patch (`Eous.exe` + `Corona.dll`) into your game folder and run `Eous.exe`.
4. Log in with any local username and password to auto-create an account and enter the city. Type `stop` (or press `Ctrl+C`) in the console when finished so saves flush cleanly.

## Features

- Local login & isolated multi-account saves
- Overworld with main-city NPCs and exploration zones
- Training room, Shiyu Defense & Deadly Assault
- Agents, W-Engines, Drive Discs, Skins, Awakenings, Dynamic Wallpapers & Quick Teams
- Interactive `--manage` console & offline read-only save export
- Built-in local defaults (no manual key generation required)

## Building from Source

Requires Zig `0.17.0` (`.zigversion`): [Windows x86_64](https://ziglang.org/download/0.17.0/zig-x86_64-windows-0.17.0.zip) · [All builds](https://ziglang.org/download/).

```powershell
zig version
zig build -Doptimize=ReleaseFast
```

Binaries and assets are written to `zig-out/bin/`.

## Configuration & CLI

Loads [packaging/phaethon.zon](packaging/phaethon.zon) by default (`127.0.0.1` ports `20100/TCP`, `12401/TCP`, `20501/UDP`). Built-in test defaults require no extra setup; optionally generate custom local keys with `tools/New-PyroisServerKeys.ps1` and set `keys_path` / `client_secret_path`.

```powershell
.\zig-out\bin\Phaethon.exe --manage [--config .\phaethon.zon] [--log-file phaethon.log] [--trace-game]
.\zig-out\bin\Phaethon.exe --config .\phaethon.zon --export <account-id> --output <export.zon>
```

Console commands (`--manage`): `list`, `status`, `inspect UID`, `edit UID <file.zon>`, `save UID`, `backup UID|all`, `kick UID`, `schedule <file.zon>`, `stop`, `help`.

Tests:

```powershell
zig build test-unit -j1 --summary all
zig build test-integration -j1 --summary all
```

## Acknowledgements & Community

> **Note:** Phaethon is independently maintained. The author is **not** a member of or affiliated with ReversedRooms.

Built on open-source protocol research and game data from **ReversedRooms** and **Xeon** ([remielle/remielle-legacy](https://git.xeondev.com/remielle/remielle-legacy) · [CovenantOfDayat/remielle](https://git.xeondev.com/CovenantOfDayat/remielle)). ReversedRooms channels (please report Phaethon issues in this repository):

- [Remielle Discord](https://remielle.xeondev.com) · [ReversedRooms Discord](https://discord.xeondev.com) · [Telegram](https://t.me/reversedrooms)

## License

Licensed under [AGPL-3.0-only](LICENSE) and provided as-is without warranty. Third-party attributions are in [THIRD_PARTY.md](THIRD_PARTY.md).
