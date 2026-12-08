# Phaethon

简体中文 | [English](README_EN.md)

![version](https://img.shields.io/badge/version-0.2.2-blue)
![license](https://img.shields.io/badge/license-AGPL--3.0--only-green)

面向 Windows x64 的独立无界面单人服务端，当前支持客户端版本 `CNBetaWin3.5.1`。协议定义与游戏数据基于 **ReversedRooms** 开源项目 [Zinni](https://git.xeondev.com/CovenantOfDayat/zinni) 的研究成果；Phaethon 专注于独立二进制存档/备份与管理接口，也是 [Pyrois](https://github.com/Antiony043/Pyrois) 桌面工作台内置的服务端核心，配合 [Eous](https://github.com/Antiony043/Eous) 客户端补丁使用。

## 下载与快速开始

新手或只需要纯服务端时，**[点击此处前往 Releases 页面下载](https://github.com/Antiony043/Phaethon/releases)** `Phaethon-0.2.2-win-x64.zip`（如需图形桌面管理，请前往 [Pyrois](https://github.com/Antiony043/Pyrois)）。

1. 提前准备好 `CNBetaWin3.5.1` 客户端。
2. 将服务端压缩包完整解压到可写目录，在包含 `phaethon.zon` 与 `assets/cnbeta350/` 的目录启动：
   ```powershell
   .\Phaethon.exe --manage
   ```
3. 将 [Eous](https://github.com/Antiony043/Eous) 补丁（`Eous.exe` 与 `Corona.dll`）复制到游戏目录后运行 `Eous.exe` 启动游戏。
4. 在登录界面输入任意账号和密码即可自动建号并进城；退出服务端时请在控制台输入 `stop`（或按 `Ctrl+C`）以确保存档完整落盘。

## 已实现的功能

- 本地登录与多账号隔离存档（支持跨用户重建 UID 导入与满配预设）
- 主城 NPC 与大世界探索
- 自由训练（支持 VR 拍照活动覆写）、式舆防卫战与危局强袭战（含重开）
- 角色、音擎、驱动盘（含游戏内锁定/弃置/批量拆解）、时装、觉醒、动态壁纸与快捷配队
- 拍照模式全解锁与大师模式、鼠键键位持久化、灵活语音包覆盖（保持当前 / 最新 / 关闭）及外置热更清单（`hotfix.zon`）
- `--manage` 控制台管理与双向 `.zon` 文本存档导出/回导（`--export` / `--import-zon`）
- 内置默认本地测试参数，开箱即用

## 从源码构建

需要 Zig `0.17.0`（见 `.zigversion`）：[Windows x86_64](https://ziglang.org/download/0.17.0/zig-x86_64-windows-0.17.0.zip) · [其他平台](https://ziglang.org/download/)。

```powershell
zig version
zig build -Doptimize=ReleaseFast
```

产物输出在 `zig-out/bin/` 目录。

## 配置与命令行

默认加载 [packaging/phaethon.zon](packaging/phaethon.zon)（以及可选的外置热更 [packaging/hotfix.zon](packaging/hotfix.zon)），监听 `127.0.0.1` 的 `20100/TCP`、`12401/TCP` 与 `20501/UDP`。已内置默认本地参数；如需自定义密钥，可用 `tools/New-PyroisServerKeys.ps1` 生成后在 `phaethon.zon` 中配置 `keys_path` 与 `client_secret_path`。

```powershell
.\zig-out\bin\Phaethon.exe --manage [--config .\phaethon.zon] [--log-file phaethon.log] [--trace-game]
.\zig-out\bin\Phaethon.exe --config .\phaethon.zon --export <account-id> --output <export.zon>
.\zig-out\bin\Phaethon.exe --config .\phaethon.zon --import-zon <export.zon> [--target-uid <account-id>]
.\zig-out\bin\Phaethon.exe --hotfix-status
.\zig-out\bin\Phaethon.exe --fetch-hotfix [url] [--apply] [--keep-audio-overlay]
.\zig-out\bin\Phaethon.exe --import-hotfix <file> [--keep-audio-overlay]
.\zig-out\bin\Phaethon.exe --reset-hotfix
```

`--import-zon` 在停服独占锁下校验所有玩家模板与引用后原子写盘，保留目标账号原登录凭据并在 `backups/` 自动留存导入前备份。`--manage` 支持：`list`、`status`、`inspect UID`、`edit UID <file.zon>`、`save UID`、`backup UID|all`、`kick UID`、`schedule <file.zon>`、`stop`、`help`。

测试命令：

```powershell
zig build test-unit -j1 --summary all
zig build test-integration -j1 --summary all
```

## 致谢与社区

> **声明：** 本项目由个人独立维护，**作者并非 ReversedRooms 成员**。

协议研究与模板数据参考自 **ReversedRooms** 与 **Xeon**（[CovenantOfDayat/zinni](https://git.xeondev.com/CovenantOfDayat/zinni) · [remielle/remielle-legacy](https://git.xeondev.com/remielle/remielle-legacy)）。ReversedRooms 社区（Phaethon 使用问题请直接在本仓库提交 Issue）：

- [Zinni Discord](https://cecilia.xeondev.com) · [ReversedRooms Discord](https://discord.xeondev.com) · [Telegram](https://t.me/reversedrooms)

## 开源许可

本项目自有源码采用 [AGPL-3.0-only](LICENSE)，按原样提供，不附带任何担保。第三方来源详见 [THIRD_PARTY.md](THIRD_PARTY.md)。
