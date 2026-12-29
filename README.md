# NuPhy Halo75 V2 Battery

[中文](#中文) · [English](#english) · [Releases](https://github.com/cqc0101/NuPhy-Halo75-V2-battery/releases/latest)

## 中文

让 **NuPhy Halo75 V2 QMK/VIA ANSI** 通过原装 2.4 GHz 接收器，在 macOS 原生「电池」小组件显示键盘电量。社区项目，包含键盘主控固件和 Mac 读取工具。

### 使用

1. 确认型号为 Halo75 V2 ANSI（横向单排 Enter），有线 USB ID 为 `19F5:32F5`，接收器为 `19F5:3247`。多个型号共用接收器 ID，请同时核对型号和布局。
2. 保存 VIA 配置，准备[原厂固件](https://pay.nuphy.com/pages/qmk-firmwares)和恢复方案。刷写中断可能导致键盘无法启动，Esc 进入 DFU 也可能失效。
3. 从 [Release](https://github.com/cqc0101/NuPhy-Halo75-V2-battery/releases/latest) 下载全部三个文件，在下载目录运行 `shasum -a 256 -c SHA256SUMS.txt`。按 [NuPhy 官方步骤](https://pay.nuphy.com/pages/update-instructions)用 QMK Toolbox 将 .bin 刷入键盘主控。无线模块和接收器沿用原厂固件。
4. 切换无线模式，短按 Fn + 4，确认能打字。解压 Mac 工具，打开 NuPhy.command。若提示输入监控权限，请授权终端并重启终端。保持键盘唤醒约 30 秒，在桌面添加苹果「电池」小组件。终端需保持运行，按 Ctrl+C 退出。

已在一把 Halo75 V2 和 Intel Mac 上验证有线及 2.4 GHz 打字、连续电量读数和原生组件显示。充电切换、蓝牙和 Apple 芯片机型仍待验证。工具使用 macOS 私有电源接口，系统更新可能影响显示。发布包未经 Apple 公证，可按下方命令自行编译。

如需恢复，若仍可进入 DFU，可按官方步骤刷回对应型号的原厂 QMK 固件。请先核对版本，恢复前保存的键位可能需要重新导入。

## English

Show **NuPhy Halo75 V2 QMK/VIA ANSI** battery levels in the native macOS Batteries widget over the stock 2.4 GHz receiver. This community project pairs custom keyboard firmware with a Mac reader.

### Setup

1. Verify the Halo75 V2 ANSI layout (single-row Enter), wired USB ID `19F5:32F5` and receiver ID `19F5:3247`. Several models share this receiver ID.
2. Export your VIA settings and obtain the [matching stock firmware](https://pay.nuphy.com/pages/qmk-firmwares). An interrupted flash can prevent startup and disable Esc-based recovery.
3. Download all three [release assets](https://github.com/cqc0101/NuPhy-Halo75-V2-battery/releases/latest). Run `shasum -a 256 -c SHA256SUMS.txt` in the download directory. Follow [NuPhy’s instructions](https://pay.nuphy.com/pages/update-instructions) to flash the .bin to the keyboard MCU with QMK Toolbox. Keep the stock RF and receiver firmware.
4. Select wireless mode, tap Fn + 4 and check typing. Extract the Mac ZIP and open NuPhy.command. Grant Terminal Input Monitoring if prompted and restart Terminal. Keep the keyboard awake for 30 seconds. Add the Batteries widget and leave Terminal running. Ctrl+C stops the reader.

Tested on one Halo75 V2 and an Intel Mac with wired and wireless typing, repeated readings and native widget display. Charging transitions, Bluetooth and Apple Silicon remain unverified. The reader uses private macOS power APIs that may change. The binary is unnotarized. Build from source below if preferred.

For rollback, if DFU is accessible, follow the official procedure with the matching factory QMK image. Check version compatibility and reimport your saved mappings as needed.

## 原理与构建 / Protocol and build

键盘约每 15 秒通过多媒体控制报告发送电量。读取工具仅解析报告 3 的完整电量序列，超过 65 秒未更新会撤下电池记录。

The firmware encodes a battery sample about every 15 seconds in Consumer Control report 3. The reader validates the sequence and removes stale entries after 65 seconds.

在仓库根目录执行。Mac 端需要 Xcode 命令行工具。固件需要 QMK 环境、Arm GNU Toolchain 13.3.Rel1 和 dfu-util 0.11。构建脚本使用固定版本的上游代码。

From the repository root, use Xcode Command Line Tools for the reader. For firmware, install the [QMK build environment](https://docs.qmk.fm/getting_started_build_tools), Arm GNU Toolchain 13.3.Rel1 and dfu-util 0.11. The script checks out the pinned source and dependencies.

```sh
clang -fobjc-arc -framework Foundation -framework IOKit macos/NuPhy.m -o macos/NuPhy
./macos/NuPhy --test
./macos/NuPhy --check
./firmware/build.sh
```

## 致谢与许可 / Credits and license

- [Oliver Crossley (@ollycrossley)](https://github.com/ollycrossley/nuphy-custom-firmware/commit/1342d46b9b512bc2cb4ecf94a65080668716aa56) — Halo96 V2 电量协议与发送实现 / original telemetry protocol and transmitter.
- [NuPhy](https://github.com/nuphy-src/qmk_firmware/tree/f1856912d603800eaca227ae2e1c5c8548fdf261) — 键盘与无线支持 / board and radio support.
- [QMK contributors](https://github.com/qmk/qmk_firmware) — QMK 固件框架 / firmware framework.
- [cqc0101](https://github.com/cqc0101) — Halo75 V2 移植、Mac 读取工具与实机测试 / Halo75 V2 port, macOS reader and hardware testing.

[GPL v2](LICENSE). 保留上游版权声明和适用的后续版本授权。Upstream notices and applicable “or later” permissions remain in effect.
