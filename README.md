# Dual-PC Live Assistant by MiniMax

> **由 minimax 创建** · 本仓库为 `XMchuqiu/dual-pc-live-assistant` 的**便携版分发仓库**，由 MiniMax 打包构建。
>
> 上游源码仓库不受任何影响，本仓库与它是两个独立的仓库。

## 这是什么

双机直播助手 —— 解决「一台机器推流、另一台机器零转码转发 + 本机监看」的双机直播场景。

核心链路：

```
OBS（游戏机 A）──RTMP──> 中继（本机，ffmpeg -c copy 零转码）──> 本地录像 + UDP 本机监看
```

零转码意味着中继不吃 CPU，画质不二次损失，延迟不累积。

## 下载

本仓库根目录直接提供成品，无需编译：

| 文件 | 大小 | 说明 |
|---|---|---|
| `双机直播助手.exe` | 63.4 MB | **自包含单文件版**，已内置 .NET 8 运行时，目标机器无需安装任何开发环境 |
| `bin/ffmpeg.exe` | 61.5 MB | 中继核心依赖（GPLv3，见下方授权说明），**必须与主程序放同一目录** |
| `SHA256SUMS.txt` | — | 全部文件的 SHA256 校验值 |
| `src/` | — | 完整源码（含 `.csproj`），可自行编译 |
| `tools/build-portable.ps1` | — | 一键复现本打包产物的脚本 |
| `docs/` | — | 上游使用说明与原始 README |

### 使用方式

1. 下载 `双机直播助手.exe` 与 `bin/ffmpeg.exe`（保持目录结构）
2. 双击运行 `双机直播助手.exe`
3. 按界面左侧 5 步操作

校验完整性（推荐用随附脚本，一次校验全部文件）：

```
# 在仓库根目录执行
powershell -ExecutionPolicy Bypass -File tools\verify-checksums.ps1
```

脚本会逐个比对 `SHA256SUMS.txt` 中的 SHA256，输出「通过 / 不符 / 缺失」并给出退出码。

也可手工校验单个文件：

```
Get-FileHash .\双机直播助手.exe -Algorithm SHA256
```

> **关于行尾**：`SHA256SUMS.txt` 使用 CRLF 行尾（与仓库内文件的实际字节保持一致，
> 因为上游源码本身即为 CRLF，便于逐字节比对与追溯）。
> 因此在 Git Bash / Linux 下直接用 `sha256sum -c` 会因路径末尾多出回车符而报
> "FAILED open or read" —— 请改用上述 PowerShell 脚本，它已正确处理该情况。

### 体积说明

| 版本 | 体积 | 依赖 |
|---|---|---|
| 本仓库自包含版 | 63.4 MB | 无（内置 .NET 8 运行时） |
| 上游 `dist/` 版 | 173 KB | 需系统自带 .NET Framework 4.x（Win10/11 自带） |

自包含版体积大 360 倍，换来的是「任何一台 Windows 10/11 电脑双击即用」。若目标机器都是标准 Win10/11，上游 173 KB 的版本更轻便。

## 适用范围与已知限制

- **仅支持 Windows**（WinForms + `user32.dll` 硬依赖，无法在 macOS / Linux 运行）
- **仅 x64 架构**（`win-x64`）
- 局域网内其它设备**无法**直接监看（性能取舍，需在监看机上用 VLC 打开 UDP 地址）
- 录像为 FLV 封装，尾部在异常断电时可能损坏几秒
- 界面为固定尺寸，不支持自由缩放
- 推流端设置改的是**本机** OBS，A 端机器上也要运行本程序；不改场景源

## 授权

### 本仓库自有代码

**MIT License** —— 见 `LICENSE`。

### 第三方组件：FFmpeg

`bin/ffmpeg.exe` 来自 npm 包 [`@ffmpeg-installer/win32-x64`](https://www.npmjs.com/package/@ffmpeg-installer/win32-x64) **v4.1.0**，构建配置含 `--enable-gpl --enable-version3 --enable-libx264`，因此为 **GPLv3** 授权。

- 完整 GPLv3 条款：<https://www.gnu.org/licenses/gpl-3.0.html>
- FFmpeg 源码：<https://ffmpeg.org/download.html>
- 版权归属：FFmpeg 项目及其贡献者（Copyright (c) 2000-2018 the FFmpeg developers）

**提请注意**：FFmpeg 的 GPLv3 授权与本仓库的 MIT 授权属于不同授权体系。若再分发本目录中的 `bin/ffmpeg.exe`，需自行确认符合 GPLv3 的再分发条款（包括提供对应源码与保留版权声明）。本仓库保留原始上游声明与来源信息以便追溯。

### 上游项目

原始项目 [XMchuqiu/dual-pc-live-assistant](https://github.com/XMchuqiu/dual-pc-live-assistant) 由 **XMchuqiu** 开发，MIT 授权，**代码由 AI 编写**，需求、验收与真机测试由人类完成。

本仓库是上游的**分发副本**，未修改上游源码仓库的任何文件。

## 上游项目快照

本次打包所基于的上游提交：

| 项 | 值 |
|---|---|
| 仓库 | `XMchuqiu/dual-pc-live-assistant` |
| 分支 | `main` |
| 提交 | `566cf6d`（README：下载章节更新到 v1.1.0） |
| 源码规模 | `Core.cs` 1581 行 · `ProgramGui.cs` 1149 行 · `SenderForm.cs` 991 行 |

上游 `main` 在此之前的 3 个提交中新增了「推流端设置」面板（`src/SenderForm.cs`），并修正了顶栏总状态标签的定位逻辑 —— 本仓库产物已包含这两项。

## 自行构建

```powershell
# 需要 .NET 8 SDK
cd src
dotnet publish -c Release -r win-x64 --self-contained true -o ../out `
  -p:PublishSingleFile=true `
  -p:IncludeNativeLibrariesForSelfExtract=true `
  -p:EnableCompressionInSingleFile=true
```

或使用一键脚本：

```powershell
.\tools\build-portable.ps1
```

## 致谢

- [XMchuqiu](https://github.com/XMchuqiu) —— 原项目作者
- [FFmpeg](https://ffmpeg.org) —— 中继核心
- [MiniMax](https://minimaxi.com) —— 本仓库打包与维护
