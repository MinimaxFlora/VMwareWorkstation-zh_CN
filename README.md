# VMware Workstation 简体中文版

**简体中文** | [English](README.en.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

[![Build](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml/badge.svg)](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#系统要求)
[![Language: zh_CN](https://img.shields.io/badge/Language-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-red.svg)](#下载)

为 VMware Workstation 官方版补齐简体中文界面：单文件安装程序，安装完成打开即是中文。

> [!IMPORTANT]
> 本项目为非官方汉化项目，与 Broadcom / VMware 官方无关。VMware、VMware Workstation 是 Broadcom 旗下 VMware 的商标。

## 目录

- [简介](#简介)
- [下载](#下载)
- [功能特点](#功能特点)
- [系统要求](#系统要求)
- [安装方法](#安装方法)
- [卸载方法](#卸载方法)
- [汉化原理](#汉化原理)
- [已知限制](#已知限制)
- [从源码构建](#从源码构建)
- [添加新版本](#添加新版本)
- [仓库结构](#仓库结构)
- [致谢](#致谢)
- [版权声明](#版权声明)

## 简介

VMware Workstation 自 25H2 起不再提供简体中文界面，官方仅提供英语、法语、日语和西班牙语。本项目将官方安装包与简体中文汉化资源打包为一个安装程序：安装时先静默安装官方版，再自动部署中文语言文件、中文托盘程序和默认语言设置，用户无需手动套用汉化包。

每个版本一个 release，资产文件名与官方文件名保持一致，下载地址固定不变。

## 下载

| 版本 | 产品版本 | Build | 状态 | 下载 |
| --- | --- | --- | --- | --- |
| 25H2 | 25.0.0 | 24995812 | ✅ 可用 | [中文安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/VMware-Workstation-Full-25H2-24995812.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/SHA256SUMS.txt) |
| 25H2u1 | 25.0.1 | 25219725 | ✅ 可用 | [中文安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/VMware-Workstation-Full-25H2u1-25219725.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/SHA256SUMS.txt) |
| 26H1 | 26.0.0 | 25388281 | ✅ 可用 | [中文安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/VMware-Workstation-Full-26H1-25388281.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/SHA256SUMS.txt) |
| 26H1u1 | 26.0.1 | 25688693 | ✅ 可用 | [中文安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/VMware-Workstation-Full-26H1u1-25688693.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/SHA256SUMS.txt) |
| 26H2 | 26.5.0 | 25993741 | ✅ 可用 | [中文安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-Full-26H2-25993741.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/SHA256SUMS.txt) |
| 27H1 / 27H2 | — | — | 📋 规划中 | — |

说明：

- 对应版本 release（如 `26H2`）里放的是**中文安装包**，普通用户从这里下载。
- [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release 存放**官方原版安装包**，仅作为构建中文包的来源，普通用户无需从那里下载。
- 下载后建议用同 release 的 `SHA256SUMS.txt` 核对文件哈希再安装。

## 功能特点

- **安装完即中文**：中文安装向导、主界面菜单/对话框、`vmware.vmsg` 词条（每版目标键 100% 覆盖）、系统托盘、虚拟网络编辑器和中文卸载入口全覆盖，无需二次汉化。
- **官方原版内核**：内嵌官方安装包静默安装，不精简组件，不含 SLIC / MSDM / Mac 解锁等任何修改。仅为虚拟网络编辑器汉化对 `vmwarebase.dll` 语言判定和 `vmnetcfg.exe` 对话框标题做按 build 锁定的最小补丁（见汉化原理）。
- **可完整恢复**：被替换的原文件自动备份到安装目录 `backup-zh_CN\<时间戳>\`，卸载时先恢复英文原文件，再卸载官方版。
- **版本严格对应**：构建时校验官方包与汉化资源的大小和 SHA256，版本对不上直接中止，绝不跨版本套用资源。
- **支持静默安装**：`VMware-Workstation-Full-<版本>-<build>.exe /S`。

## 系统要求

与官方版相同：64 位 Windows 10 / 11，64 位 x86 处理器。安装需要管理员权限。

## 安装方法

1. 关闭正在运行的 VMware Workstation 和所有虚拟机。
2. 双击下载的安装包，按中文向导选择安装目录（25H2 / 25H2u1 默认 `C:\Program Files (x86)\VMware\VMware Workstation`，26.x 默认 `C:\Program Files\VMware\VMware Workstation`）。
3. 安装程序静默安装官方版（自动接受 VMware 许可协议）并套用汉化，整个过程需要几分钟，请勿关闭。
4. 完成后从桌面或开始菜单快捷方式打开 VMware，界面即为简体中文。如提示需要重启，请先重启电脑再打开。

## 卸载方法

在 Windows「设置 → 应用」中卸载「VMware Workstation Pro \<版本\> 简体中文版」：卸载程序会先恢复英文原文件、移除默认语言设置，再静默卸载 VMware 官方版。

请勿直接卸载官方的「VMware Workstation」条目，否则汉化备份和语言设置会残留。

## 汉化原理

按 [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN) 的完整汉化方式部署，虚拟网络编辑器补丁方法参考 [FUHUACHEN0803/VMware-Workstation-zh_CN](https://github.com/FUHUACHEN0803/VMware-Workstation-zh_CN) 并按每个 build 独立定位验证：

| 步骤 | 内容 |
| --- | --- |
| 语言文件 | `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll`、`vmware.vmsg` 复制到安装目录 `messages\zh_CN`；`vmware.vmsg` 在构建时按目标版官方词条键集合生成并校验 100% 覆盖与占位符一致 |
| 托盘程序 | 26H1u1 / 26H2 替换为中文 `vmware-tray.exe`；25H2 / 25H2u1 / 26H1 官方托盘自带简体中文资源，保留官方托盘不降级 |
| 虚拟网络编辑器 | 校验 `vmwarebase.dll` 原始哈希后，将 `Locale_GetUserLanguage` 中使 `vmnetcfg` 跳过语言表查询的条件跳转改为 NOP，使其正常返回 `zh_CN`；`vmnetcfg.exe` 对话框标题改为「虚拟网络编辑器」。哈希不一致自动跳过补丁，绝不盲打 |
| 默认语言 | 当前用户 `%APPDATA%\VMware\preferences.ini` 设置 `pref.locale = "zh_CN"`，保留文件其它内容 |
| 备份恢复 | 被替换/补丁的原文件备份到 `backup-zh_CN\<时间戳>\` 并写清单，卸载时按清单恢复后再卸载官方版 |

各版汉化资源来源：25H2 / 25H2u1 为 17.6.4 官方简体中文资源（x86）加按目标键增补的词条；26H1 为 26H1u1 完整汉化资源（资源 ID 与 26H1 日文资源逐项一致）加按目标键校验的词条；26H1u1 / 26H2 为与各自 build 精确对应的完整汉化资源。

## 已知限制

- **未做代码签名**：汉化改动资源后 Broadcom 官方签名失效，私钥不在我们手里无法恢复。首次运行时 SmartScreen 若弹「未知发布者」，先用 `SHA256SUMS.txt` 核对哈希（PowerShell：`Get-FileHash .\VMware-Workstation-Full-26H2-25993741.exe -Algorithm SHA256`），一致后再点「更多信息 → 仍要运行」；哈希对不上不要运行，重新下载。
- 虚拟网络编辑器补丁会使 `vmwarebase.dll` 与 `vmnetcfg.exe` 的 Broadcom 官方签名失效，个别杀毒软件可能误报；补丁按 build 锁定，目标文件哈希不一致时自动跳过（此时网络编辑器可能为英文，主界面不受影响）。
- 各版均已通过 CI 静默安装冒烟测试（文件、哈希、补丁、备份、卸载入口），但真实机器上的 GUI 显示效果仍以首次实际安装为准；如发现个别界面未汉化，请带版本和截图反馈。
- 默认语言只写入安装时当前 Windows 用户的配置；其它用户首次打开若为英文，在自己的 `preferences.ini` 中加入一行 `pref.locale = "zh_CN"` 即可。
- 升级或重装官方版会覆盖汉化文件，升级后请重新运行对应版本的中文安装包。

## 从源码构建

仓库只放代码，不放官方安装包和汉化 DLL。版本信息集中在 [`versions.json`](versions.json)：

```powershell
# 需要 Windows + NSIS 3 + 7-Zip + Python（choco install nsis 7zip -y）
./build.ps1 -Version 26H2
# 产物：dist/VMware-Workstation-Full-26H2-25993741.exe 与 dist/SHA256SUMS.txt
```

GitHub Actions 工作流 `Build zh_CN installer` 仅手动触发，在版本下拉框中选择要构建的版本：Windows runner 上下载并校验输入、编译、静默安装冒烟测试，通过后发布到与版本标签同名的 release，资产文件名与官方文件名相同。

## 添加新版本

以新增 27H1 为例，只需加一条配置，不用改脚本：

1. 把 27H1 官方安装包上传到 [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release。
2. 准备与该 build 对应的 zh_CN 汉化资源并固定来源仓库 commit 和目录；如需复用相邻版本资源，必须先逐项核对资源 ID 与词条键集合并在配置说明中写明依据，绝不能无证据套用。
3. 从官方包只读提取 `vmwarebase.dll` / `vmnetcfg.exe`，独立定位语言判定补丁模式并确认唯一，记录偏移、原字节、补丁字节和补丁前后 SHA256；模式找不到或不唯一时不要硬套其它版本偏移。
4. 在 `versions.json` 按现有条目格式新增一条：标签、产品版本、build、架构、默认安装目录、官方文件名/大小/SHA256、汉化资源来源与每个文件的大小/SHA256、托盘策略、词条生成校验值、补丁数据，并把 `ready` 设为 `true`。官方包地址固定为 `https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/<官方文件名>`。
5. 在工作流版本选项中加入新标签，手动触发构建；中文包会发布到同名 tag 的 release。构建会生成并校验该版 `vmware.vmsg`（目标键 100% 覆盖、占位符一致），冒烟测试通过后才发布。

配置未补全（`ready` 为 `false` 或缺字段）时构建会明确报错并列出缺什么，不会用其它版本的包或资源顶替。

## 仓库结构

| 路径 | 用途 |
| --- | --- |
| `versions.json` | 全部版本配置：官方包、汉化资源、哈希、是否就绪 |
| `build.ps1` | 下载并校验输入，调用 NSIS 编译中文安装包 |
| `installer/` | NSIS 安装脚本、语言设置脚本、安装说明 |
| `scripts/smoke-test.ps1` | CI 静默安装冒烟测试 |
| `scripts/merge-vmsg.py` | 按目标版键集合生成并校验 `vmware.vmsg` |
| `installer/Apply-Patches.ps1` | 虚拟网络编辑器补丁应用与恢复 |
| `localization/vmsg-manual.json` | 无现成译文的词条人工补译 |
| `.github/workflows/build.yml` | 手动触发的构建与发布工作流 |

## 致谢

- 汉化资源与部署方式：[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- 旧版官方中文资源来源：VMware Workstation 17.6.4

## 版权声明

- 本仓库代码以 [MIT License](LICENSE) 发布，许可证仅覆盖本仓库代码。
- VMware Workstation 官方安装包、汉化资源文件（DLL、托盘程序、消息文件）版权归 VMware / Broadcom 所有，不在本仓库许可证范围内，请在拥有合法授权的本地 VMware Workstation 上使用。
- 本项目与 Broadcom / VMware 无关，未冒充官方签名或官方发布渠道。
