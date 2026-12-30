# VMware Workstation 简体中文汉化包

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#下载)
[![Language: zh_CN](https://img.shields.io/badge/Language-%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87-red.svg)](#下载)

为 VMware Workstation 官方版补齐简体中文界面：每版一个汉化包 zip，纯文件替换，没有安装程序、没有脚本。

> [!TIP]
> 第一次操作请看手把手教程：[docs/使用教程.md](docs/使用教程.md)（零基础向：装官方版、复制汉化、设置语言、恢复英文、常见问题）。

> [!IMPORTANT]
> 本项目为非官方汉化项目，与 Broadcom / VMware 官方无关。VMware、VMware Workstation 是 Broadcom 旗下 VMware 的商标。

## 下载

| 版本 | 产品版本 | Build | 汉化包 | 官方原版 |
| --- | --- | --- | --- | --- |
| 26H1 | 26.0.0 | 25388281 | [VMware-Workstation-26H1-zh_CN.zip](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/VMware-Workstation-26H1-zh_CN.zip) | [官方安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/VMware-Workstation-Full-26H1-25388281.exe) |
| 26H1u1 | 26.0.1 | 25688693 | [VMware-Workstation-26H1u1-zh_CN.zip](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/VMware-Workstation-26H1u1-zh_CN.zip) | [官方安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/VMware-Workstation-Full-26H1u1-25688693.exe) |
| 26H2 | 26.5.0 | 25993741 | [VMware-Workstation-26H2-zh_CN.zip](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-26H2-zh_CN.zip) | [官方安装包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/VMware-Workstation-Full-26H2-25993741.exe) |

三个版本是三个不同的翻译包，版本必须严格对应：装的哪个 build，就用哪个汉化包。每个 release 里还有 `SHA256SUMS.txt` 核对哈希。

## 使用方法

顺序不能乱：官方版没装完整之前不要复制汉化文件。

1. 安装官方版 VMware Workstation。安装程序提示重启（或退出码 3010）就**必须先重启**，重启完成前不要复制任何汉化文件——此时官方文件还没全部落地，提前覆盖会造成文件版本不一致。
2. 重启后先打开一次 VMware，确认英文版能正常启动，再关闭主窗口。英文版打不开就不要汉化，先重新运行对应版本官方安装包做修复安装，修好能正常启动再继续。任务栏托盘图标右键「退出」是灰色点不动属于正常现象（主窗口开着、有虚拟机在后台运行，或托盘由后台服务托管时会被禁用），不要依赖它，下一步用命令统一结束进程和服务。
3. 以管理员身份打开 PowerShell，结束 VMware 进程并停止服务（某个服务提示不存在可忽略）：

   ```powershell
   Stop-Service VMAuthdService,VMUSBArbService,"VMware NAT Service",VMnetDHCP -Force -ErrorAction SilentlyContinue
   Stop-Process -Name vmware,vmware-tray,vmware-authd,vmware-usbarbitrator64,vmnetdhcp,vmnat,dllhost -Force -ErrorAction SilentlyContinue
   Start-Sleep -Seconds 5
   ```

4. 解压对应版本汉化包，把里面除 `使用说明.txt`、`SHA256SUMS.txt` 外的文件和 `messages` 文件夹复制到 VMware 安装目录覆盖（默认 `C:\Program Files\VMware\VMware Workstation`；覆盖前先备份同名原文件 `vmwarebase.dll`、`vmnetcfg.exe`，26H1u1 / 26H2 还有 `vmware-tray.exe`）。复制完启动服务：

   ```powershell
   Start-Service VMAuthdService,VMUSBArbService,"VMware NAT Service",VMnetDHCP -ErrorAction SilentlyContinue
   ```

5. 打开 `%APPDATA%\VMware\preferences.ini`（没有就新建），加入一行 `pref.locale = "zh_CN"`，然后打开 VMware。

主界面、托盘、虚拟网络编辑器即为简体中文。详细步骤见 [docs/使用教程.md](docs/使用教程.md)。

恢复英文：先按第 3 步结束进程、停止服务，删掉安装目录的 `messages\zh_CN`，把备份的原文件复制回去，去掉 `preferences.ini` 里的 `pref.locale` 行，再按第 4 步启动服务。

提示：复制时提示文件被占用，就重启电脑后不要打开 VMware，先执行第 3 步停止命令，再立刻复制。

### 报错「无法定位程序输入点 … 于动态链接库 vmwarecui.dll」

`vmwarecui.dll` 不在汉化包内，这个报错是官方文件版本不一致：官方安装提示重启但没重启（退出码 3010 文件未落全）、或安装目录混了不同版本的文件。处理：重启电脑，重新运行对应版本官方安装包修复安装到同一目录，先确认英文版能正常启动，再按上面顺序复制汉化。

## 汉化内容

- 主界面菜单/对话框全中文；`vmware.vmsg` 词条按每版官方目标键生成，覆盖率 100%（26H1 7115 键、26H1u1 7073 键、26H2 7055 键），占位符逐项校验。三版逐版审计补译 19 条残留英文（如 CPU 代际 `Generation`、Esc 键、CPU 数），其余无中文条目均为操作系统/产品专有名词、协议名与格式串。
- 系统托盘中文（26H1 官方托盘自带简体中文资源，无需替换；26H1u1 / 26H2 包内含中文 `vmware-tray.exe`）。资源逐项对照：`vmui` 64/64、`vmappsdk` 26H1 与 26H1u1 为 2917/2917、26H2 为 2912/2912，缺失资源 0；中文菜单/对话框/字符串表无英文句子残留（字体名与产品专有名词除外）。
- 虚拟网络编辑器中文：包内 `vmwarebase.dll` 与 `vmnetcfg.exe` 已预先打好汉化补丁（语言判定修复 + 标题「虚拟网络编辑器」），直接覆盖即可。
- 包内文件按安装目录结构摆放：`messages/zh_CN/` 三文件、已打补丁的 `vmwarebase.dll` / `vmnetcfg.exe`、中文托盘（如需）、`使用说明.txt`、`SHA256SUMS.txt`。原文件与汉化文件的 SHA256 对应关系写在包内 `使用说明.txt`，覆盖前核对原文件哈希，对不上说明版本不对，不要覆盖。

汉化方式按 [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN) 的完整汉化，虚拟网络编辑器补丁参考 [FUHUACHEN0803/VMware-Workstation-zh_CN](https://github.com/FUHUACHEN0803/VMware-Workstation-zh_CN) 并按每个 build 独立定位验证。26H1 资源为 26H1u1 完整汉化资源（资源 ID 与 26H1 日文资源逐项一致）加按目标键校验的词条；26H1u1 / 26H2 为与各自 build 精确对应的完整汉化资源。

## 已知限制

- `vmwarebase.dll` 与 `vmnetcfg.exe` 覆盖后 Broadcom 官方签名失效，个别杀毒软件可能误报；先核对哈希再用。
- 版本不对不要覆盖，可能导致 VMware 无法启动；覆盖前务必备份原文件。
- 升级或重装官方版会覆盖汉化，升级后用对应新版本汉化包重新替换。
- 在线帮助、日志、命令行工具和客户机内 VMware Tools 仍为英文。
- 文件与哈希均已本地校验，真实机器 GUI 显示以首次实际替换为准；发现个别界面未汉化请带版本和截图反馈。

## 自己打包

仓库只放代码和配置，不放官方安装包与汉化 DLL。版本信息集中在 [`versions.json`](versions.json)，没有 GitHub Actions 工作流，打包发布都手动：

```bash
# 需要 Python 3 + 7-Zip
python3 scripts/package.py          # 全部三版
python3 scripts/package.py 26H2     # 单版
# 产物：dist/VMware-Workstation-<版本>-zh_CN.zip
```

添加新版本：官方包上传到 `official` release，准备对应 build 的汉化资源，从官方包提取已安装的 `vmwarebase.dll`（Authd.cab 副本）与 `vmnetcfg.exe` 独立定位补丁，在 `versions.json` 新增一条后运行打包脚本，手动上传到同名 tag 的 release。

## 仓库结构

| 路径 | 用途 |
| --- | --- |
| `versions.json` | 全部版本配置：官方包、汉化资源、补丁数据、哈希 |
| `scripts/package.py` | 生成每版汉化包 zip（校验、合并词条、预打补丁、打包） |
| `scripts/merge-vmsg.py` | 按目标版键集合生成并校验 `vmware.vmsg` |
| `localization/vmsg-manual.json` | 无现成译文的词条人工补译 |
| `tests/test_merge_vmsg.py` | 词条合并单元测试 |
| `docs/使用教程.md` | 零基础手把手使用教程 |

## 致谢

- 汉化资源与部署方式：[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- 旧版官方中文资源来源：VMware Workstation 17.6.4

## 版权声明

- 本仓库代码以 [MIT License](LICENSE) 发布，许可证仅覆盖本仓库代码。
- VMware Workstation 官方安装包、汉化资源文件版权归 VMware / Broadcom 所有，不在本仓库许可证范围内，请在拥有合法授权的本地 VMware Workstation 上使用。
- 本项目与 Broadcom / VMware 无关，未冒充官方签名或官方发布渠道。
