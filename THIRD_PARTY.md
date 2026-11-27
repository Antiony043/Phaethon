# Third-Party Notices & Licenses

Original Phaethon code is licensed under [AGPL-3.0-only](LICENSE) (`Copyright (C) 2026 Antiony043`). Target client: `CNBetaWin3.4.5` (`0.1.0`, Zig `0.17.0`, `x86_64-windows-gnu`).

| Component | Source & License |
|---|---|
| Remielle (`remielle/remielle-legacy` `6394493c`, `7491865`; `CovenantOfDayat/remielle` `d89f54a9`) | Protocol definitions, initial xorpad, 34 verbatim inputs + 6 derived templates ([vendor/remielle/SOURCE.json](vendor/remielle/SOURCE.json)), default test RSA keys/secrets, and adapted logic; AGPL-3.0 ([vendor/remielle/LICENSE](vendor/remielle/LICENSE)) |
| Client public key parameter | `src/protocol/fixtures/crypto/client-public.bin` (`5ba34ba3...`), AGPL-3.0 |
| Zig & runtime libraries | Zig (MIT); mingw-w64 |

Standalone server repository only (no Dear ImGui, Zift/zstd, stb, or Eous/Corona). See also [vendor/remielle/README.md](vendor/remielle/README.md).
