<div align="center">
  <img src="assets/branding/Phaethon.png" alt="Phaethon" width="128" />
  <h1>Phaethon</h1>
  <p><a href="README.md">简体中文</a> | English</p>
  <p>
    <img src="https://img.shields.io/badge/version-0.2.6-blue" alt="version" />
    <img src="https://img.shields.io/badge/license-AGPL--3.0--only-green" alt="license" />
  </p>
</div>

A standalone, headless Windows x64 server emulator targeting client version `CNBetaWin3.5.3`. Protocol definitions and game data build on open-source research by **ReversedRooms** (see [THIRD_PARTY.md](THIRD_PARTY.md) for upstream repositories and pinned commits). Phaethon focuses on isolated binary save/backup management and server tooling; it is embedded in [Pyrois](https://github.com/Antiony043/Pyrois) and works alongside the [Eous](https://github.com/Antiony043/Eous) client patch.

## Download & Quick Start

Download `Phaethon-0.2.6-win-x64.zip` from the **[Releases page](https://github.com/Antiony043/Phaethon/releases)** (for the full desktop GUI, see [Pyrois](https://github.com/Antiony043/Pyrois)).

1. Prepare a compatible `CNBetaWin3.5.3` game client separately.
2. Extract the server archive to a writable folder and launch `Phaethon.exe` from the directory containing `phaethon.zon` and `assets/phlegon/`:
   ```powershell
   .\Phaethon.exe --manage
   ```
3. Install the [Eous](https://github.com/Antiony043/Eous) client patch (`Eous.exe` + `Corona.dll`) into your game folder and run `Eous.exe`.
4. Log in with any local username and password to auto-create an account and enter the city. Type `stop` (or press `Ctrl+C`) in the console when finished so saves flush cleanly.

## Features

- Local login, immediate save on active logout & isolated multi-account saves (with UID-remapped backup import & full-gear starter preset support)
- Overworld with main-city NPCs and exploration zones (including Bangboo support in open-world teams)
- Training room (with configurable Photo Event override), Routine Cleanup & Notorious Hunt (with Bangboo support), Shiyu Defense (with Critical Node rotation control) & Deadly Assault (including retry and Trial/Extreme rotation control)
- Agents, W-Engines, Drive Discs (in-game lock/discard/batch dismantle), Skins, Awakenings, Dynamic Wallpapers & Quick Teams
- Full Photo Mode unlocks & master mode, keyboard/mouse keybind persistence, flexible voice pack overlay (keep current / latest / off) & external hotfix override (`hotfix.zon`)
- Interactive `--manage` console & bidirectional `.zon` save export/import (`--export` / `--import-zon`)
- Built-in local defaults (no manual key generation required)

## Building from Source

Requires Zig `0.17.1` (`.zigversion`): [Windows x86_64](https://ziglang.org/download/0.17.1/zig-x86_64-windows-0.17.1.zip) · [All builds](https://ziglang.org/download/).

```powershell
zig version
zig build -Doptimize=ReleaseFast
```

Binaries, assets, and the default `phaethon.zon` are written to `zig-out/bin/`.

## Configuration & CLI

Loads `phaethon.zon` beside the executable by default (automatically installed to `zig-out/bin/phaethon.zon` on source builds; template: [packaging/phaethon.zon](packaging/phaethon.zon); optional external hotfix template: [packaging/hotfix.zon](packaging/hotfix.zon)), listening on `127.0.0.1` ports `20100/TCP`, `12401/TCP`, and `20501/UDP`. Built-in test defaults require no extra setup; optionally generate custom local RSA keys with `tools/New-PyroisServerKeys.ps1` to create `private/keys.bin` (for `keys_path`) and paired `eous/` public key XML files (provide `client_secret_path` separately if overriding the built-in client secret).

```powershell
.\zig-out\bin\Phaethon.exe --manage [--config .\phaethon.zon] [--data-dir <dir>] [--log-file phaethon.log] [--trace-game] [--backup-on-stop]
.\zig-out\bin\Phaethon.exe --version
.\zig-out\bin\Phaethon.exe --help
.\zig-out\bin\Phaethon.exe --config .\phaethon.zon --export <account-id> --output <export.zon>
.\zig-out\bin\Phaethon.exe --config .\phaethon.zon --import-zon <export.zon> [--target-uid <account-id>]
.\zig-out\bin\Phaethon.exe --hotfix-status
.\zig-out\bin\Phaethon.exe --fetch-hotfix [url] [--apply] [--keep-audio-overlay]
.\zig-out\bin\Phaethon.exe --import-hotfix <file> [--keep-audio-overlay]
.\zig-out\bin\Phaethon.exe --reset-hotfix
```

`--import-zon` validates every template/reference under the stopped directory lock, backs up the existing save under `backups/`, and preserves stored account credentials. Console commands (`--manage`): `list`, `status`, `inspect UID`, `edit UID <file.zon>`, `save UID`, `backup UID|all`, `kick UID`, `battles [1..16]`, `battles export <1..16> <prefix>`, `loadout export <UID> <file.zon> <avatar1> ...`, `loadout apply <UID> <file.zon>`, `cleanup-discs preview|apply <UID> <trashed|unequipped>`, `schedule <file.zon>`, `schedule set <1|shiyu|9|trial|16|extreme> <zone> [...]`, `practice off | <zone> <layer> [buff]`, `stop`, `help`.

Tests:

```powershell
zig build test-unit -j1 --summary all
zig build test-integration -j1 --summary all
```

## Acknowledgements & Community

> **Note:** Phaethon is independently maintained. The author is **not** a member of or affiliated with ReversedRooms.

Built on open-source protocol research and game data from **ReversedRooms** and **Xeon** (upstream repositories and pinned commits are maintained in [THIRD_PARTY.md](THIRD_PARTY.md)):

- **Application Icon**: Artwork by **won戏疯子** ([assets/branding/SOURCE.md](assets/branding/SOURCE.md))

ReversedRooms channels (please report Phaethon issues in this repository):

- [ReversedRooms Discord](https://discord.xeondev.com) · [Telegram](https://t.me/reversedrooms)

## License

Licensed under [AGPL-3.0-only](LICENSE) and provided as-is without warranty. Third-party attributions are in [THIRD_PARTY.md](THIRD_PARTY.md).
