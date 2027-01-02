# Third-Party Notices & Licenses

Original Phaethon code is licensed under [AGPL-3.0-only](LICENSE) (`Copyright (C) 2026 Antiony043`). Target client: `CNBetaWin3.5.3` (`0.2.6`, Zig `0.17.1`, `x86_64-windows-gnu`).

| Component | Source & License |
|---|---|
| Remielle / Zinni ([remielle/remielle-legacy](https://git.xeondev.com/remielle/remielle-legacy) `2c45ce6b`, `7491865`; [CovenantOfDayat/zinni](https://git.xeondev.com/CovenantOfDayat/zinni), formerly `RiduTimes/zigie` / `cecilia/cecilia` / `CovenantOfDayat/remielle`, `d89f54a9`, `8d5790ec`, `cfc875dc`, `26fa9483`; [CovenantOfDayat/assets](https://git.xeondev.com/CovenantOfDayat/assets) & [CovenantOfDayat/generated](https://git.xeondev.com/CovenantOfDayat/generated) `CNBetaWin3.5.3-r1`) | Initial xorpad, baseline schemas/graphs, 50 pinned inputs ([vendor/remielle/SOURCE.json](vendor/remielle/SOURCE.json): 4 preserved baseline files + 46 `CNBetaWin3.5.3` Phlegon templates & world binaries converted from upstream open-source game data), default test RSA keys/secrets, and adapted logic; AGPL-3.0 ([vendor/remielle/LICENSE](vendor/remielle/LICENSE)) |
| analytics-server ([analytics.moe/analytics-server](https://gitea.com/analytics.moe/analytics-server) `3d719d6`, `a7f147a`, `8cc9a92`, `8fb41d0`, `4d9a6dc`, `931ab26`, `e4b1dab`) | `CNBetaWin3.5.3` official HTTPS CDN hotfix metadata (`8cc9a92`), served hotfix `21437789` passive/weapon CRIT Rate adjustments (`931ab26`), training restart reference (`e4b1dab`), and protocol/table definitions; AGPL-3.0 |
| Client public key parameter | `src/protocol/fixtures/crypto/client-public.bin` (`5ba34ba3...`), AGPL-3.0 |
| Zig & runtime libraries | Zig (MIT); mingw-w64 |
| Branding icon | Original artwork by won戏疯子; hashes in [assets/branding/SOURCE.md](assets/branding/SOURCE.md) |

Standalone server repository only (no Dear ImGui, Zift/zstd, stb, or Eous/Corona). See also [vendor/remielle/README.md](vendor/remielle/README.md).
