# VMware Workstation Pro 26H2 简体中文版

VMware Workstation Pro 26H2（26.5.0 build 25993741）简体中文版单文件安装程序。官方 26H2 只提供英语、法语、日语、西班牙语界面，没有简体中文；本项目把官方安装包和简体中文汉化打成一个安装程序，**双击安装完打开就是中文**，不用再手动套汉化包。

> 非官方汉化版，与 Broadcom / VMware 官方无关。

## 下载

到本仓库 [Releases](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases) 下载：

- `VMware-Workstation-Full-26H2-25993741-zh_CN.exe` —— 简体中文版安装程序
- `SHA256SUMS.txt` —— 校验文件，下载后建议核对 SHA256

## 安装

1. 关闭正在运行的 VMware Workstation 和所有虚拟机。
2. 双击 `VMware-Workstation-Full-26H2-25993741-zh_CN.exe`，按中文向导选择安装目录（默认 `C:\Program Files\VMware\VMware Workstation`）。
3. 安装程序会先静默安装 VMware 官方版（自动接受 VMware 许可协议），再自动套用简体中文汉化。整个过程需要几分钟，请勿关闭。
4. 完成后从桌面或开始菜单快捷方式打开 VMware，界面即为简体中文。如果提示需要重启，请先重启电脑再打开。

支持静默安装：`VMware-Workstation-Full-26H2-25993741-zh_CN.exe /S`（安装到默认目录；VMware 正在运行时会直接报错中止）。

系统要求与官方版相同：64 位 Windows 10 / 11。

## 卸载

在 Windows「设置 → 应用」中卸载「VMware Workstation Pro 26H2 简体中文版」：卸载程序会先恢复英文原文件（原托盘程序、原语言文件）、移除默认语言设置，再静默卸载 VMware 官方版。

注意：不要直接卸载官方的「VMware Workstation」条目，那样汉化备份和语言设置会残留；请卸载上面这个简体中文版条目。

## 汉化原理

按 [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN) 的 26H2 完整汉化方式部署，不修改 `vmwarebase.dll`，不精简官方组件，不包含 SLIC / MSDM / Mac 解锁等任何修改：

- 把 `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll`、`vmware.vmsg` 复制到安装目录的 `messages\zh_CN`；
- 替换中文托盘程序 `vmware-tray.exe`；
- 在当前用户的 `%APPDATA%\VMware\preferences.ini` 中设置 `pref.locale = "zh_CN"`（保留文件其它内容）；
- 被替换的原文件备份到安装目录的 `backup-zh_CN\<时间戳>\`，卸载时按备份恢复。

## 关于未签名提示

本安装包未做代码签名（汉化改动资源后 Broadcom 官方签名失效，私钥不在我们手里无法恢复；很多开源项目同样未签名）。首次运行时 SmartScreen 若弹「未知发布者」，先用 release 里的 `SHA256SUMS.txt` 核对下载文件哈希（PowerShell 运行 `Get-FileHash .\VMware-Workstation-Full-26H2-25993741-zh_CN.exe -Algorithm SHA256`），一致后再点「更多信息 → 仍要运行」；哈希对不上就不要运行，重新下载。

## 已知限制

- `pref.locale` 方式下，虚拟网络编辑器等个别组件可能仍显示英文，主界面和托盘为简体中文。
- 汉化资源移植后相关 DLL 和托盘程序不具有 Broadcom 官方签名，杀毒软件或 SmartScreen 可能提示风险，校验方法见上文。
- 默认语言设置只写入安装时当前 Windows 用户的 `preferences.ini`；其它 Windows 用户首次打开若为英文，可在自己的 `%APPDATA%\VMware\preferences.ini` 中加入一行 `pref.locale = "zh_CN"`。
- 升级或重装 VMware 官方版会覆盖汉化文件，升级后请重新运行本中文版安装程序（或等本仓库发布对应新版本）。
- 本安装程序固定对应 26H2 build 25993741，不要用于其它版本。

## 从源码构建

仓库里只放代码，不放官方安装包和汉化 DLL。所有版本信息集中在 `versions.json`，构建脚本按版本下载并校验全部输入文件的大小和 SHA256（校验不过中止构建），再用 NSIS 编译：

```powershell
# 需要 Windows + NSIS 3（choco install nsis -y）
./build.ps1 -Version 26H2
# 产物：dist/VMware-Workstation-Full-26H2-25993741-zh_CN.exe 和 dist/SHA256SUMS.txt
```

GitHub Actions 工作流 `Build zh_CN installer` 仅手动触发，输入版本标签（如 `26H2`）：在 Windows runner 上构建、静默安装冒烟测试（校验 `vmware.exe`、`messages\zh_CN` 三文件和 `pref.locale`），通过后发布到 release，tag 和资产名由版本推导（如 tag `26H2-zh_CN`）。

## 如何添加新版本

以后出 27H1、27H2 等新版时，只需在 `versions.json` 的 `versions` 里加一条配置，不用改脚本：

1. 准备该版本的官方安装包下载地址，并算好它的大小和 SHA256。
2. 准备与该 build **严格对应**的 zh_CN 汉化资源（`vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll`、`vmware.vmsg`，如需中文托盘再加 `vmware-tray.exe`），固定到来源仓库的某个 commit 和目录，逐个算好大小和 SHA256。资源必须针对该 build 制作，绝不能拿上一版的 DLL 凑数。
3. 在 `versions.json` 里按现有 26H2 条目的格式新增一条：版本标签、产品版本、build、官方包文件名/地址/大小/SHA256、汉化资源仓库/commit/目录/是否替换托盘/每个文件的大小和 SHA256；如需改默认版本，再改 `defaultVersion`。
4. 本地跑 `./build.ps1 -Version <新版本>` 验证，或手动触发工作流并输入新版本标签。

构建会做交叉校验：配置缺失、官方文件名与版本/build 对不上、汉化目录与版本标签对不上、任一文件大小或 SHA256 对不上，都会直接中止，绝不会把旧版资源静默套到新版上。

## 致谢与版权

- 汉化资源与部署方式致谢 [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)。
- 汉化资源提取或改编自 VMware Workstation 安装程序，版权归 VMware / Broadcom 所有，请在拥有合法授权的本地 VMware Workstation 上使用。
- VMware、VMware Workstation 是 Broadcom 旗下 VMware 的商标。本项目与 Broadcom / VMware 无关，安装程序发布者为 MinimaxFlora，未冒充官方签名。

## English

Unofficial Simplified Chinese installer for VMware Workstation Pro 26H2 (26.5.0 build 25993741), which ships without a Chinese UI. One installer silently installs the official build and applies the zh_CN language resources, Chinese tray and `pref.locale = "zh_CN"`, so the UI is Chinese right after installation. Download from Releases, verify with `SHA256SUMS.txt`, and uninstall via the "VMware Workstation Pro 26H2 简体中文版" entry in Windows Settings.
