# Third-Party Notices & Licenses

Original Phaethon code is licensed under [AGPL-3.0-only](LICENSE) (`Copyright (C) 2026 Antiony043`). Target client: `CNBetaWin3.5.1` (`0.2.4`, Zig `0.17.1`, `x86_64-windows-gnu`).

| Component | Source & License |
|---|---|
| Remielle / Zigie ([remielle/remielle-legacy](https://git.xeondev.com/remielle/remielle-legacy) `2c45ce6b`, `7491865`; [RiduTimes/zigie](https://git.xeondev.com/RiduTimes/zigie), formerly `CovenantOfDayat/zinni` / `cecilia/cecilia` / `CovenantOfDayat/remielle`, `8d5790ec`, `cfc875dc`, `26fa9483`) | Protocol definitions, initial xorpad, 21 verbatim inputs + 26 converted/derived templates ([vendor/remielle/SOURCE.json](vendor/remielle/SOURCE.json)), default test RSA keys/secrets, and adapted logic; AGPL-3.0 ([vendor/remielle/LICENSE](vendor/remielle/LICENSE)) |
| Client public key parameter | `src/protocol/fixtures/crypto/client-public.bin` (`5ba34ba3...`), AGPL-3.0 |
| Zig & runtime libraries | Zig (MIT); mingw-w64 |

Standalone server repository only (no Dear ImGui, Zift/zstd, stb, or Eous/Corona). See also [vendor/remielle/README.md](vendor/remielle/README.md).
