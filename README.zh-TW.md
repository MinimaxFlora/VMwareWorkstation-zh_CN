# VMware Workstation 簡體中文版

[简体中文](README.md) | [English](README.en.md) | **繁體中文** | [日本語](README.ja.md) | [한국어](README.ko.md)

[![Build](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml/badge.svg)](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#系統需求)
[![Language: zh_CN](https://img.shields.io/badge/Language-%E7%B0%A1%E9%AB%94%E4%B8%AD%E6%96%87-red.svg)](#下載)

為 VMware Workstation 官方版補齊簡體中文介面：單一安裝程式，安裝完成開啟即是中文。

> [!IMPORTANT]
> 本專案為非官方漢化專案，與 Broadcom / VMware 官方無關。VMware、VMware Workstation 是 Broadcom 旗下 VMware 的商標。

## 目錄

- [簡介](#簡介)
- [下載](#下載)
- [功能特點](#功能特點)
- [系統需求](#系統需求)
- [安裝方法](#安裝方法)
- [解除安裝方法](#解除安裝方法)
- [漢化原理](#漢化原理)
- [已知限制](#已知限制)
- [從原始碼建置](#從原始碼建置)
- [新增版本](#新增版本)
- [倉庫結構](#倉庫結構)
- [致謝](#致謝)
- [版權聲明](#版權聲明)

## 簡介

VMware Workstation 自 25H2 起不再提供簡體中文介面，官方僅提供英語、法語、日語和西班牙語。本專案將官方安裝包與簡體中文漢化資源打包為一個安裝程式：安裝時先靜默安裝官方版，再自動部署中文語言檔案、中文系統匣程式和預設語言設定，使用者無需手動套用漢化包。

每個版本一個 release，資產檔名與官方檔名保持一致，下載地址固定不變。

## 下載

| 版本 | 產品版本 | Build | 狀態 | 下載 |
| --- | --- | --- | --- | --- |
| 25H2 | 25.0.0 | 24995812 | ✅ 可用 | [中文安裝包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/VMware-Workstation-Full-25H2-24995812.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/SHA256SUMS.txt) |
| 25H2u1 | 25.0.1 | 25219725 | ✅ 可用 | [中文安裝包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/VMware-Workstation-Full-25H2u1-25219725.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/SHA256SUMS.txt) |
| 26H1 | 26.0.0 | 25388281 | ✅ 可用 | [中文安裝包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/VMware-Workstation-Full-26H1-25388281.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/SHA256SUMS.txt) |
| 26H1u1 | 26.0.1 | 25688693 | ✅ 可用 | [中文安裝包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/VMware-Workstation-Full-26H1u1-25688693.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/SHA256SUMS.txt) |
| 26H2 | 26.5.0 | 25993741 | ✅ 可用 | [中文安裝包](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-Full-26H2-25993741.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/SHA256SUMS.txt) |
| 27H1 / 27H2 | — | — | 📋 規劃中 | — |
| 27H1 / 27H2 | — | — | 📋 規劃中 | — |

說明：

- 對應版本 release（如 `26H2`）裡放的是**中文安裝包**，一般使用者從這裡下載。
- [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release 存放**官方原版安裝包**，僅作為建置中文包的來源。
- 下載後建議用同 release 的 `SHA256SUMS.txt` 核對檔案雜湊再安裝。

## 功能特點

- **安裝完即中文**：主介面、選單、對話框和系統匣程式均為簡體中文，無需二次漢化。
- **官方原版核心**：內嵌官方安裝包靜默安裝，不精簡元件，不含 SLIC / MSDM / Mac 解鎖等任何修改。僅為虛擬網路編輯器漢化對 `vmwarebase.dll` 語言判定和 `vmnetcfg.exe` 對話框標題做按 build 鎖定的最小補丁。
- **可完整還原**：被替換的原檔案自動備份到安裝目錄 `backup-zh_CN\<時間戳>\`，解除安裝時先還原英文原檔案。
- **版本嚴格對應**：建置時校驗官方包與漢化資源的大小和 SHA256，版本對不上直接中止。
- **支援靜默安裝**：`VMware-Workstation-Full-<版本>-<build>.exe /S`。

## 系統需求

與官方版相同：64 位元 Windows 10 / 11，64 位元 x86 處理器。安裝需要系統管理員權限。

## 安裝方法

1. 關閉正在執行的 VMware Workstation 和所有虛擬機器。
2. 雙擊下載的安裝包，按中文精靈選擇安裝目錄（25H2 / 25H2u1 預設 `C:\Program Files (x86)\VMware\VMware Workstation`，26.x 預設 `C:\Program Files\VMware\VMware Workstation`）。
3. 安裝程式靜默安裝官方版（自動接受 VMware 授權合約）並套用漢化，整個過程需要幾分鐘，請勿關閉。
4. 完成後從桌面或開始功能表捷徑開啟 VMware，介面即為簡體中文。如提示需要重新啟動，請先重新啟動電腦再開啟。

## 解除安裝方法

在 Windows「設定 → 應用程式」中解除安裝「VMware Workstation Pro \<版本\> 简体中文版」：解除安裝程式會先還原英文原檔案、移除預設語言設定，再靜默解除安裝 VMware 官方版。

請勿直接解除安裝官方的「VMware Workstation」項目，否則漢化備份和語言設定會殘留。

## 漢化原理

按 [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN) 的完整漢化方式部署：

| 步驟 | 內容 |
| --- | --- |
| 語言檔案 | `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll`、`vmware.vmsg` 複製到安裝目錄 `messages\zh_CN` |
| 系統匣程式 | 替換為中文 `vmware-tray.exe`（按版本設定決定是否替換） |
| 虛擬網路編輯器 | 校驗 `vmwarebase.dll` 原始雜湊後，將 `Locale_GetUserLanguage` 中使 `vmnetcfg` 跳過語言表查詢的條件跳轉改為 NOP，使其正常返回 `zh_CN`；`vmnetcfg.exe` 對話框標題改為簡體中文。雜湊不一致自動跳過補丁，絕不盲打 |
| 預設語言 | 目前使用者 `%APPDATA%\VMware\preferences.ini` 設定 `pref.locale = "zh_CN"`，保留檔案其它內容 |
| 備份還原 | 原檔案備份到 `backup-zh_CN\<時間戳>\` 並寫清單，解除安裝時按清單還原 |

## 已知限制

- **未做程式碼簽章**：漢化改動資源後 Broadcom 官方簽章失效，私鑰不在我們手裡無法還原。首次執行時 SmartScreen 若彈「未知發行者」，先用 `SHA256SUMS.txt` 核對雜湊，一致後再點「更多資訊 → 仍要執行」；雜湊對不上不要執行，重新下載。
- 虛擬網路編輯器補丁會使 `vmwarebase.dll` 與 `vmnetcfg.exe` 的 Broadcom 官方簽名失效，個別防毒軟體可能誤報；補丁按 build 鎖定，目標檔案雜湊不一致時自動跳過（此時網路編輯器可能為英文，主介面不受影響）。
- 各版均已通過 CI 靜默安裝冒煙測試（檔案、雜湊、補丁、備份、解除安裝入口），但真實機器上的 GUI 顯示效果仍以首次實際安裝為準；如發現個別介面未漢化，請帶版本和截圖回報。
- 預設語言只寫入安裝時目前 Windows 使用者的設定；其它使用者首次開啟若為英文，在自己的 `preferences.ini` 中加入一行 `pref.locale = "zh_CN"` 即可。
- 升級或重裝官方版會覆蓋漢化檔案，升級後請重新執行對應版本的中文安裝包。

## 從原始碼建置

倉庫只放程式碼，不放官方安裝包和漢化 DLL。版本資訊集中在 [`versions.json`](versions.json)：

```powershell
# 需要 Windows + NSIS 3 + 7-Zip + Python（choco install nsis 7zip -y）
./build.ps1 -Version 26H2
# 產物：dist/VMware-Workstation-Full-26H2-25993741.exe 與 dist/SHA256SUMS.txt
```

GitHub Actions 工作流程 `Build zh_CN installer` 僅手動觸發，在版本下拉框中選擇要建置的版本：Windows runner 上下載並校驗輸入、編譯、靜默安裝冒煙測試，通過後發布到與版本標籤同名的 release，資產檔名與官方檔名相同。

## 新增版本

以新增 27H1 為例，只需加一條設定，不用改腳本：

1. 把 27H1 官方安裝包上傳到 [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release。
2. 準備與該 build **嚴格對應**的 zh_CN 漢化資源，固定來源倉庫 commit 和目錄；絕不能拿上一版的 DLL 湊數。
3. 在 `versions.json` 按現有條目格式新增一條並把 `ready` 設為 `true`。官方包地址固定為 `https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/<官方檔名>`。
4. 在工作流程版本選項中加入新標籤，手動觸發建置；中文包會發布到同名 tag 的 release。

設定未補全（`ready` 為 `false` 或缺欄位）時建置會明確報錯並列出缺什麼，不會用其它版本的包或資源頂替。

## 倉庫結構

| 路徑 | 用途 |
| --- | --- |
| `versions.json` | 全部版本設定：官方包、漢化資源、雜湊、是否就緒 |
| `build.ps1` | 下載並校驗輸入，呼叫 NSIS 編譯中文安裝包 |
| `installer/` | NSIS 安裝腳本、語言設定腳本、安裝說明 |
| `scripts/smoke-test.ps1` | CI 靜默安裝冒煙測試 |
| `scripts/merge-vmsg.py` | 按目標版鍵集合生成並校驗 `vmware.vmsg` |
| `installer/Apply-Patches.ps1` | 虛擬網路編輯器補丁套用與還原 |
| `localization/vmsg-manual.json` | 無現成譯文的詞條人工補譯 |
| `.github/workflows/build.yml` | 手動觸發的建置與發布工作流程 |

## 致謝

- 漢化資源與部署方式：[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- 虛擬網路編輯器補丁方法：[FUHUACHEN0803/VMware-Workstation-zh_CN](https://github.com/FUHUACHEN0803/VMware-Workstation-zh_CN)（已按每個 build 獨立定位驗證）
- 舊版官方中文資源來源：VMware Workstation 17.6.4

## 版權聲明

- 本倉庫程式碼以 [MIT License](LICENSE) 發布，授權僅涵蓋本倉庫程式碼。
- VMware Workstation 官方安裝包、漢化資源檔案（DLL、系統匣程式、訊息檔案）版權歸 VMware / Broadcom 所有，不在本倉庫授權範圍內，請在擁有合法授權的本機 VMware Workstation 上使用。
- 本專案與 Broadcom / VMware 無關，未冒充官方簽章或官方發布管道。
