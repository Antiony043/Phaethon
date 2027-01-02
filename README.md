<div align="center">
  <img src="assets/branding/Phaethon.png" alt="Phaethon" width="128" />
  <h1>Phaethon</h1>
  <p>简体中文 | <a href="README_EN.md">English</a></p>
  <p>
    <img src="https://img.shields.io/badge/version-0.2.6-blue" alt="version" />
    <img src="https://img.shields.io/badge/license-AGPL--3.0--only-green" alt="license" />
  </p>
</div>

面向 Windows x64 的独立无界面单人服务端，当前支持客户端版本 `CNBetaWin3.5.3`。协议定义与游戏数据基于 **ReversedRooms** 开源项目的研究成果（上游仓库与固定提交见 [THIRD_PARTY.md](THIRD_PARTY.md)）；Phaethon 专注于独立二进制存档/备份与管理接口，也是 [Pyrois](https://github.com/Antiony043/Pyrois) 桌面工作台内置的服务端核心，配合 [Eous](https://github.com/Antiony043/Eous) 客户端补丁使用。

## 下载与快速开始

新手或只需要纯服务端时，**[点击此处前往 Releases 页面下载](https://github.com/Antiony043/Phaethon/releases)** `Phaethon-0.2.6-win-x64.zip`（如需图形桌面管理，请前往 [Pyrois](https://github.com/Antiony043/Pyrois)）。

1. 提前准备好 `CNBetaWin3.5.3` 客户端。
2. 将服务端压缩包完整解压到可写目录，在包含 `phaethon.zon` 与 `assets/phlegon/` 的目录启动：
   ```powershell
   .\Phaethon.exe --manage
   ```
3. 将 [Eous](https://github.com/Antiony043/Eous) 补丁（`Eous.exe` 与 `Corona.dll`）复制到游戏目录后运行 `Eous.exe` 启动游戏。
4. 在登录界面输入任意账号和密码即可自动建号并进城；退出服务端时请在控制台输入 `stop`（或按 `Ctrl+C`）以确保存档完整落盘。

## 已实现的功能

- 本地登录、主动退出登录即时落盘与多账号隔离存档（支持跨用户重建 UID 导入与满配预设）
- 主城 NPC 与大世界探索（支持大世界编队携带邦布）
- 自由训练（支持 VR 拍照活动覆写）、定期清扫与恶名狩猎（支持携带邦布进战）、式舆防卫战（支持剧变节点改期）与危局强袭战（含重开与试炼/绝境改期）
- 角色、音擎、驱动盘（含游戏内锁定/弃置/批量拆解）、时装、觉醒、动态壁纸与快捷配队
- 拍照模式全解锁与大师模式、鼠键键位持久化、灵活语音包覆盖（保持当前 / 最新 / 关闭）及外置热更清单（`hotfix.zon`）
- `--manage` 控制台管理与双向 `.zon` 文本存档导出/回导（`--export` / `--import-zon`）
- 内置默认本地测试参数，开箱即用

## 从源码构建

需要 Zig `0.17.1`（见 `.zigversion`）：[Windows x86_64](https://ziglang.org/download/0.17.1/zig-x86_64-windows-0.17.1.zip) · [其他平台](https://ziglang.org/download/)。

```powershell
zig version
zig build -Doptimize=ReleaseFast
```

产物与默认配置文件 `phaethon.zon` 输出在 `zig-out/bin/` 目录。

## 配置与命令行

默认读取可执行文件同目录的 `phaethon.zon`（源码构建已自动安装至 `zig-out/bin/phaethon.zon`，配置模板见 [packaging/phaethon.zon](packaging/phaethon.zon)，可选外置热更模板见 [packaging/hotfix.zon](packaging/hotfix.zon)），监听 `127.0.0.1` 的 `20100/TCP`、`12401/TCP` 与 `20501/UDP`。已内置默认本地参数；如需自定义本地 RSA 密钥对，可用 `tools/New-PyroisServerKeys.ps1` 生成 `private/keys.bin`（配置为 `keys_path`）及配套 `eous/` 公钥 XML（如需覆盖 `client_secret_path` 请单独提供对应文本文件）。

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

`--import-zon` 在停服独占锁下校验所有玩家模板与引用后原子写盘，保留目标账号原登录凭据并在 `backups/` 自动留存导入前备份。`--manage` 支持：`list`、`status`、`inspect UID`、`edit UID <file.zon>`、`save UID`、`backup UID|all`、`kick UID`、`battles [1..16]`、`battles export <1..16> <prefix>`、`loadout export <UID> <file.zon> <avatar1> ...`、`loadout apply <UID> <file.zon>`、`cleanup-discs preview|apply <UID> <trashed|unequipped>`、`schedule <file.zon>`、`schedule set <1|shiyu|9|trial|16|extreme> <zone> [...]`、`practice off | <zone> <layer> [buff]`、`stop`、`help`。

测试命令：

```powershell
zig build test-unit -j1 --summary all
zig build test-integration -j1 --summary all
```

## 致谢与社区

> **声明：** 本项目由个人独立维护，**作者并非 ReversedRooms 成员**。

协议研究与模板数据参考自 **ReversedRooms** 与 **Xeon** 的开源研究项目（上游仓库链接与固定提交见 [THIRD_PARTY.md](THIRD_PARTY.md)）：

- **应用图标**：由 **won戏疯子** 绘制（[assets/branding/SOURCE.md](assets/branding/SOURCE.md)）

ReversedRooms 社区（Phaethon 使用问题请直接在本仓库提交 Issue）：

- [ReversedRooms Discord](https://discord.xeondev.com) · [Telegram](https://t.me/reversedrooms)

## 开源许可

本项目自有源码采用 [AGPL-3.0-only](LICENSE)，按原样提供，不附带任何担保。第三方来源详见 [THIRD_PARTY.md](THIRD_PARTY.md)。
