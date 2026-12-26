LarpMoreBetter 0.8.1 简体中文补丁包 —— 使用说明
==================================================

一、补丁内容
------------
- 简体中文版启动器 larp-launcher.exe（基于上游 0.8.1 源码加入中文翻译和内置 Noto Sans SC 中文字体子集）。
- 启动器界面、设置说明、健康检查、崩溃诊断、成就页、模组页、工具页、错误提示等均已汉化（约 1500 条词条，含 260 余条动态模板）。
- 游戏内 F10 菜单/HUD 本身已由上游提供简体中文（zh-CN）和繁体中文（zh-TW），本补丁不修改游戏引擎、着色器或任何游戏文件。
- 硬件型号、文件名、路径、帧率/容量单位等保持原样显示。

二、不会改动的内容
------------------
- 安装脚本只会替换安装目录中的 larp-launcher.exe。
- 首次安装前会把官方原版启动器备份为 larp-launcher.exe.original.bak（同目录），并生成 larp-launcher.exe.original.sha256.txt。
- 不会修改 lmb.toml、bin\、mods\、logs\、data\、settings-backup\、存档或游戏目录（例如 D:\12311\GAME\Grand Theft Auto VI）。
- 不会修改注册表、Steam 或 NVIDIA 设置。

三、安装步骤
------------
1. 保持本补丁包为独立文件夹，不要把它解压/覆盖到原安装目录里。
   推荐目录结构（本机已按此放置）：
     ...\LarpMoreBetter-0.8.1\LarpMoreBetter-0.8.1\              <- 原安装目录（含 lmb.toml）
     ...\LarpMoreBetter-0.8.1\LarpMoreBetter-0.8.1-中文补丁包\  <- 本补丁包
2. 先退出正在运行的 LarpMoreBetter 启动器。
3. 双击本文件夹中的“安装中文补丁.bat”。
   - 脚本会自动寻找同级的 LarpMoreBetter-0.8.1 安装目录。
   - 如果没有自动找到，可把安装目录（其中同时有 larp-launcher.exe 和 lmb.toml）直接拖到“安装中文补丁.bat”图标上；或按窗口提示输入/拖入路径。
4. 看到“安装成功！”后，正常启动 larp-launcher.exe，界面即为简体中文。
5. 可重复运行安装脚本：已安装时会提示“已经是中文补丁版”，不会重复备份或损坏文件。

四、恢复英文原版
----------------
- 双击本文件夹中的“恢复英文原版.bat”，按提示选择/自动定位安装目录，即可把备份的官方原版 larp-launcher.exe 还原。
- 也可以手动把安装目录中的 larp-launcher.exe.original.bak 复制为 larp-launcher.exe。
- 恢复后 lmb.toml、存档、模组等不受影响。

五、切换语言
------------
【启动器界面】默认简体中文。可用以下任一方式切回英文或跟随系统：
- 在 lmb.toml 中添加：
    [launcher]
    launcher_language = "en"
  可选值：zh-CN（默认）、en、auto（跟随 Windows 显示语言）。
- 或设置环境变量：set LMB_LAUNCHER_LANG=en（优先级高于 lmb.toml）。
- 注意：lmb.toml 中的该设置保存在 [launcher] 段，启动器保存其他设置时会原样保留。
【游戏内界面 / F10 菜单】
- 在游戏内按 F10 打开菜单，在语言（Language）选项中切换简体/繁体中文。
- 或设置环境变量 LARP_LANGUAGE=zh-CN（繁体：zh-TW；英文：en）。
- 也可在 lmb.toml 的 [overrides] 段写入：LARP_LANGUAGE = "zh-CN"。

六、注意事项与已知限制
----------------------
1. 关于更新：启动器自带的更新检查/更新功能针对官方原版。若在启动器内执行官方更新，官方原版会替换本中文补丁（界面回到官方语言）。建议更新前先备份并确认新版补丁是否可用；不想被更新提示打扰，可在启动器设置中关闭“检查更新”开关，或在 lmb.toml 中设置：
     [updates]
     check_on_startup = false
     [ui]
     check_updates = false
   更新后如仍需中文，请在确认补丁 exe 适用于新版本后再重新安装本补丁（安装脚本检测到版本号不是 0.8.1 时会默认拒绝，避免误覆盖）。
2. 本补丁的 larp-launcher.exe 由官方 0.8.1 源码加中文化改动后用 MinGW/GNU 工具链本地编译，已嵌入图标、DPI 清单和版本信息（0.8.1.0），仅依赖 Windows 系统 DLL，不需要安装 Cygwin/MinGW。二进制未做代码签名，Windows SmartScreen 可能提示“未知发布者”，选择“仍要运行”即可；如被杀毒软件误报，可添加信任。
3. 极少数由程序动态拼接、属于烟雾测试夹具或未来新增的字符串可能仍显示英文；硬件型号、路径、文件名等按原样显示属正常现象。
4. 本补丁为非官方爱好者汉化，与 LarpMoreBetter 上游作者无关。启动器源代码修改遵循 GPL v3（见 source\LICENSE-GPLv3.txt）；中文字体为 Noto Sans SC 子集，遵循 SIL OFL 1.1（见 source\launcher\assets\fonts\NotoSansSC-LICENSE.txt）。修改后的源码文件和统一补丁位于 source\ 文件夹。

七、文件清单
------------
larp-launcher.exe                 中文补丁版启动器（0.8.1，16,748,032 字节）
安装中文补丁.bat / install-zh.ps1        安装脚本
恢复英文原版.bat / restore-original.ps1  恢复脚本
patch-common.ps1                  脚本公共函数
使用说明.txt / README-中文.md      说明文档
source\                           修改后的源码文件、补丁和许可证
