# LarpMoreBetter 0.8.1 简体中文补丁包

适用于 **LarpMoreBetter 0.8.1（Windows x64）** 的启动器简体中文补丁。游戏内 F10 菜单/HUD 已由上游内置简繁中文，本补丁只汉化 `larp-launcher.exe` 启动器界面。

## 快速安装

1. **保持补丁包为独立文件夹**（不要解压覆盖到原安装目录）。
2. 退出正在运行的启动器。
3. 双击 **`安装中文补丁.bat`**。
   - 脚本会自动寻找同级的 `LarpMoreBetter-0.8.1` 安装目录；
   - 也可把安装目录（含 `larp-launcher.exe` 和 `lmb.toml`）拖到 `安装中文补丁.bat` 上，或按提示输入路径。
4. 看到“安装成功！”后启动 `larp-launcher.exe` 即可，界面默认显示简体中文。

脚本只替换 `larp-launcher.exe`，并在首次安装前把官方原版备份为同目录的 `larp-launcher.exe.original.bak`。**不会修改** `lmb.toml`、`bin\`、`mods\`、`logs\`、`data\`、存档或游戏目录。

## 恢复英文原版

双击 **`恢复英文原版.bat`**，脚本会从 `larp-launcher.exe.original.bak` 还原官方原版启动器。也可以手动把该备份复制为 `larp-launcher.exe`。

## 语言切换

### 启动器界面

默认为简体中文：

- 在 `lmb.toml` 中加入：
  ```toml
  [launcher]
  launcher_language = "en"
  ```
  可选 `zh-CN`（默认）、`en`、`auto`（跟随 Windows 显示语言）；该键会被启动器原样保留。
- 或设置环境变量 `LMB_LAUNCHER_LANG=en`（优先级高于 `lmb.toml`）。

### 游戏内界面 / F10 菜单

- 游戏内按 **F10**，在语言/语言设置中切换简体或繁体中文；
- 或设置环境变量 `LARP_LANGUAGE=zh-CN`（繁体 `zh-TW`，英文 `en`）；
- 或在 `lmb.toml` 中加入：
  ```toml
  [overrides]
  LARP_LANGUAGE = "zh-CN"
  ```

## 更新与兼容性

- 启动器的自动更新面向官方原版：若在启动器里执行官方更新，官方 `larp-launcher.exe` 会覆盖本补丁，界面会回到官方语言。更新后需在确认补丁适用于新版本后重新安装。
- 不想被更新提示打扰，可在启动器设置中关闭“检查更新”（Check for updates）开关，或在 `lmb.toml` 中写入：
  ```toml
  [updates]
  check_on_startup = false
  [ui]
  check_updates = false
  ```
- 安装脚本会检查目标启动器版本：若不是 0.8.1（且不是已安装的中文版），默认拒绝覆盖，避免更新后误降级。
- 补丁版 exe 由官方 0.8.1 源码本地编译（GNU/MinGW 工具链），已嵌入图标、DPI 清单与版本信息（`0.8.1.0`），仅依赖 Windows 系统 DLL，无需 Cygwin/MinGW 环境，但**未做代码签名**，SmartScreen 可能提示“未知发布者”。

## 汉化范围与文件

- 约 1500 条词条、260 余条动态模板，覆盖启动器全部页面、工具提示、健康检查、崩溃诊断、成就目录、模组管理、更新提示与错误信息。
- 内置 Noto Sans SC 中文字体子集（2.1 MB），随 exe 嵌入，不依赖系统安装中文字体。
- 硬件型号（如 `NVIDIA GeForce RTX ...`）、路径、文件名、单位等按原样显示。
- 源码修改与许可证见 `source\`：
  - 修改/新增文件：`launcher/apps/larp-launcher/src/i18n.rs`、`i18n_zh.tsv`、`main.rs`、`achievements.rs`、`gui.rs`、`gui/paint.rs`、`launcher/crates/larp-ui/src/text.rs`、`views.rs`、`launcher/apps/larp-launcher/build.rs`，以及 `launcher/assets/fonts/NotoSansSC-Medium.ttf` 与许可文本。
  - 统一补丁：`source\lmb-zh-CN-source.patch`；完整许可证：`source\LICENSE-GPLv3.txt`、`source\launcher\assets\fonts\NotoSansSC-LICENSE.txt`。
- 本补丁为非官方爱好者汉化，与上游项目无关联。
