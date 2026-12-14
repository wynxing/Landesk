# Landesk

这是 **Landesk**（原生 Win32 + DirectComposition + Direct2D / DirectWrite 桌面工具：壁纸、桌面组件、任务栏、Dock、灵动岛、音乐等）的独立开源仓库，基于原 [HloongDev/Lumedesktop](https://github.com/HloongDev/Lumedesktop) 的原生重构路线脱离演化而来。
当前版本与源码快照说明见 [`SOURCE-REVISION.txt`](SOURCE-REVISION.txt)。

**当前版本：1.0.0** · [Releases 下载](https://github.com/wynxing/Landesk/releases) · [问题反馈 (Issues)](https://github.com/wynxing/Landesk/issues) · [构建说明](BUILDING.md)

## 功能

- 静态与动态壁纸（Media Foundation 硬件解码 + 可选 mpv 回退）、桌面组件和共享液态玻璃材质。
- Dock、启动台和 Windows 任务栏美化。
- 灵动岛、日历、待办、倒数日、性能监控、番茄钟与桌面时钟。
- 原生音乐播放、3D 歌词可视化及在线音乐平台适配。

## 目录

| 入口 | 内容 |
|---|---|
| [`native-rebuild/`](native-rebuild/) | 客户端源码、资源、测试与构建脚本 |
| [`BUILDING.md`](BUILDING.md) | 编译、测试和安装包生成方法 |
| [`THIRD-PARTY.md`](THIRD-PARTY.md) | 第三方组件与许可 |
| [`SOURCE-REVISION.txt`](SOURCE-REVISION.txt) | 版本与上游基线记录 |
| [`updates.json`](updates.json) | 客户端自动检查更新清单 |

## 联网与解耦说明

- 本独立仓库默认**不连接**原 `lumedesktop.com` 服务：原官网账号体系与官方在线壁纸目录已停用，保留本地壁纸与自定义导入、天气接口（MET Norway 等）及音乐平台功能。
- 更新检查与问题反馈直接接入 `https://github.com/wynxing/Landesk`（检查更新读取仓库 `updates.json`，安装包来自 GitHub Releases）。
- 安装标识（`AppId`、`Software\Landesk`、进程锁、窗口类名及可执行文件名 `LandeskShell.exe` 等）已独立隔离，可与原版 Lume 共存。

## 许可与声明

Copyright (C) 2026 Landesk Contributors
Based on Lumedesktop (Copyright (C) 2026 Lume authors).

本程序整体继续按 **GNU Affero General Public License 第 3 版（AGPL-3.0）** 发布，全文见 [`LICENSE`](LICENSE)。
根据 AGPL-3.0 第 7 条保留商标说明，本项目已更名为 **Landesk** 并使用独立标识发布，与原 `Lume` 名称及商标无关。
程序中包含的第三方组件按各自原有许可使用，清单与原文见 [`THIRD-PARTY.md`](THIRD-PARTY.md) 及各 `licenses/`、`*NOTICE*`、`*SOURCES*` 文件。

## 构建

见 [`BUILDING.md`](BUILDING.md)。
