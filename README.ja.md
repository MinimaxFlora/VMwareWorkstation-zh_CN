# VMware Workstation 簡体字中国語版

[简体中文](README.md) | [English](README.en.md) | [繁體中文](README.zh-TW.md) | **日本語** | [한국어](README.ko.md)

[![Build](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml/badge.svg)](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#システム要件)
[![Language: zh_CN](https://img.shields.io/badge/Language-%E7%B0%A1%E4%BD%93%E5%AD%97%E4%B8%AD%E5%9B%BD%E8%AA%9E-red.svg)](#ダウンロード)

VMware Workstation 公式版に簡体字中国語 UI を補う単一インストーラーです。インストール直後から中国語で使えます。

> [!IMPORTANT]
> 本プロジェクトは非公式のローカライズであり、Broadcom / VMware 公式とは関係ありません。VMware、VMware Workstation は Broadcom 傘下の VMware の商標です。

## 目次

- [概要](#概要)
- [ダウンロード](#ダウンロード)
- [特徴](#特徴)
- [システム要件](#システム要件)
- [インストール](#インストール)
- [アンインストール](#アンインストール)
- [ローカライズの仕組み](#ローカライズの仕組み)
- [既知の制限](#既知の制限)
- [ソースからビルド](#ソースからビルド)
- [新しいバージョンの追加](#新しいバージョンの追加)
- [リポジトリ構成](#リポジトリ構成)
- [謝辞](#謝辞)
- [著作権](#著作権)

## 概要

VMware Workstation は 25H2 以降、簡体字中国語 UI を提供しておらず、公式には英語・フランス語・日本語・スペイン語のみです。本プロジェクトは公式インストーラーと簡体字中国語リソースを 1 つにまとめ、公式版をサイレントインストールした後に中国語ファイル、トレイ、既定ロケールを自動で配置します。

バージョンごとに release があり、ファイル名は公式と同じため、ダウンロード URL は変わりません。

## ダウンロード

| バージョン | 製品バージョン | Build | 状態 | ダウンロード |
| --- | --- | --- | --- | --- |
| 25H2 | 25.0.0 | 24995812 | ✅ 利用可能 | [中国語インストーラー](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/VMware-Workstation-Full-25H2-24995812.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/SHA256SUMS.txt) |
| 25H2u1 | 25.0.1 | 25219725 | ✅ 利用可能 | [中国語インストーラー](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/VMware-Workstation-Full-25H2u1-25219725.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/SHA256SUMS.txt) |
| 26H1 | 26.0.0 | 25388281 | ✅ 利用可能 | [中国語インストーラー](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/VMware-Workstation-Full-26H1-25388281.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/SHA256SUMS.txt) |
| 26H1u1 | 26.0.1 | 25688693 | ✅ 利用可能 | [中国語インストーラー](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/VMware-Workstation-Full-26H1u1-25688693.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/SHA256SUMS.txt) |
| 26H2 | 26.5.0 | 25993741 | ✅ 利用可能 | [中国語インストーラー](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-Full-26H2-25993741.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/SHA256SUMS.txt) |
| 27H1 / 27H2 | — | — | 📋 計画中 | — |
| 27H1 / 27H2 | — | — | 📋 計画中 | — |

- バージョン別 release（例：`26H2`）に**中国語インストーラー**があります。一般ユーザーはこちらからダウンロードしてください。
- [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release は**公式インストーラー**の保管場所で、ビルド入力専用です。
- インストール前に同じ release の `SHA256SUMS.txt` でハッシュを確認してください。

## 特徴

- **直後から中国語**：メイン UI、メニュー、ダイアログ、トレイが簡体字中国語になります。
- **公式コア**：公式版を内蔵してサイレントインストールします。コンポーネント削除や SLIC / MSDM / Mac アンロックはありません。仮想ネットワークエディタの中国語化のためだけに、`vmwarebase.dll` の言語判定と `vmnetcfg.exe` のダイアログタイトルへ build ごとに固定した最小パッチを適用します。
- **完全復元可能**：置換前のファイルは `backup-zh_CN\<タイムスタンプ>\` にバックアップされ、アンインストール時に英語版へ戻します。
- **厳密なバージョン対応**：サイズと SHA256 を検証し、不一致ならビルドを中止します。別バージョンのリソースは流用しません。
- **サイレントインストール対応**：`VMware-Workstation-Full-<バージョン>-<build>.exe /S`

## システム要件

公式版と同じです。64 ビット Windows 10 / 11、64 ビット x86 プロセッサ。管理者権限が必要です。

## インストール

1. VMware Workstation とすべての仮想マシンを閉じます。
2. ダウンロードしたインストーラーを実行し、インストール先を選びます（25H2 / 25H2u1 の既定は `C:\Program Files (x86)\VMware\VMware Workstation`、26.x の既定は `C:\Program Files\VMware\VMware Workstation`）。
3. 公式版のサイレントインストール（VMware EULA への自動同意）とローカライズが行われます。数分かかるので閉じないでください。
4. デスクトップまたはスタートメニューのショートカットから起動すると、中国語 UI で表示されます。再起動を求められたら先に再起動してください。

## アンインストール

Windows の「設定 → アプリ」で「VMware Workstation Pro \<バージョン\> 简体中文版」をアンインストールしてください。英語版ファイルの復元、ロケール設定の削除、VMware 本体のサイレントアンインストールが順に行われます。

公式の「VMware Workstation」項目を直接削除すると、バックアップや設定が残るため避けてください。

## ローカライズの仕組み

[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN) の完全ローカライズ方式に従います。

| 手順 | 内容 |
| --- | --- |
| 言語ファイル | `vmui-zh_CN.dll`、`vmappsdk-zh_CN.dll`、`vmware.vmsg` を `messages\zh_CN` へコピー |
| トレイ | 中国語 `vmware-tray.exe` に置換（バージョン設定による） |
| 仮想ネットワークエディタ | `vmwarebase.dll` の元のハッシュを検証したうえで、`Locale_GetUserLanguage` 内で `vmnetcfg` に言語テーブル参照をスキップさせる条件ジャンプを NOP 化し、`zh_CN` を返させます。`vmnetcfg.exe` のダイアログタイトルも簡体字中国語になります。ハッシュ不一致時はパッチをスキップします |
| 既定ロケール | 現在のユーザーの `%APPDATA%\VMware\preferences.ini` に `pref.locale = "zh_CN"` を設定し、他の行は保持 |
| バックアップ | 元ファイルを `backup-zh_CN\<タイムスタンプ>\` に保存し、アンインストール時に復元 |

## 既知の制限

- **未署名インストーラー**：リソース改変により Broadcom の署名は無効になり、秘密鍵がないため復元できません。SmartScreen が「不明な発行元」と表示したら、まず `SHA256SUMS.txt` でハッシュを確認し、一致した場合のみ「詳細情報 → 実行」を選んでください。一致しないファイルは実行せず再ダウンロードしてください。
- 仮想ネットワークエディタのパッチにより `vmwarebase.dll` と `vmnetcfg.exe` の Broadcom 署名は無効になり、一部のウイルス対策ソフトが誤検知する場合があります。パッチは build ごとに固定され、ハッシュ不一致時は自動でスキップします（その場合ネットワークエディタは英語のままですが、メイン UI には影響しません）。
- 全バージョンが CI サイレントインストールスモークテスト（ファイル、ハッシュ、パッチ、バックアップ、アンインストール項目）を通過していますが、実機での GUI 表示は初回インストールで確認してください。未翻訳の画面があればバージョンとスクリーンショットで報告してください。
- ロケールはインストールした Windows ユーザーにのみ書かれます。他のユーザーは自分の `preferences.ini` に `pref.locale = "zh_CN"` を追加してください。
- 公式版のアップグレードや再インストールでローカライズは上書きされます。その後は対応する中国語インストーラーを再実行してください。

## ソースからビルド

リポジトリにはコードのみがあり、バージョン情報は [`versions.json`](versions.json) に集約されています。

```powershell
# Windows + NSIS 3 + 7-Zip + Python が必要（choco install nsis 7zip -y）
./build.ps1 -Version 26H2
# 出力：dist/VMware-Workstation-Full-26H2-25993741.exe と dist/SHA256SUMS.txt
```

GitHub Actions ワークフロー `Build zh_CN installer` は手動実行のみで、バージョンドロップダウンから選びます。Windows runner で入力の検証、コンパイル、サイレントインストールのスモークテストを行い、バージョンタグと同名の release へ公式ファイル名のまま公開します。

## 新しいバージョンの追加

27H1 のような新バージョンは、設定を 1 件追加するだけで対応できます。

1. 27H1 公式インストーラーを [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release にアップロードします。
2. その build 専用の zh_CN リソースを用意し、ソースリポジトリの commit とディレクトリを固定します。前バージョンの DLL は流用しません。
3. `versions.json` に既存形式で追加し、`ready` を `true` にします。公式 URL は `https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/<公式ファイル名>` に固定です。
4. ワークフローのバージョン選択肢にラベルを追加して手動実行します。

未完成のエントリ（`ready: false` や不足項目）では、不足内容を明示してビルドを中止します。他バージョンのパッケージやリソースで代用することはありません。

## リポジトリ構成

| パス | 用途 |
| --- | --- |
| `versions.json` | 全バージョン設定：公式パッケージ、リソース、ハッシュ、準備状態 |
| `build.ps1` | 入力のダウンロードと検証、NSIS コンパイル |
| `installer/` | NSIS スクリプト、ロケール設定スクリプト、インストーラー説明 |
| `scripts/smoke-test.ps1` | CI サイレントインストールのスモークテスト |
| `scripts/merge-vmsg.py` | 対象キー集合に対して `vmware.vmsg` を生成・検証 |
| `installer/Apply-Patches.ps1` | 仮想ネットワークエディタのパッチ適用と復元 |
| `localization/vmsg-manual.json` | 既存訳のないキーの手動翻訳 |
| `.github/workflows/build.yml` | 手動ビルド・公開ワークフロー |

## 謝辞

- ローカライズリソースと方式：[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- 仮想ネットワークエディタのパッチ方法：[FUHUACHEN0803/VMware-Workstation-zh_CN](https://github.com/FUHUACHEN0803/VMware-Workstation-zh_CN)（build ごとに独立して位置特定・検証済み）
- 元の中国語リソース：VMware Workstation 17.6.4

## 著作権

- 本リポジトリのコードは [MIT License](LICENSE) で公開され、対象はコードのみです。
- VMware Workstation 公式インストーラーとローカライズリソース（DLL、トレイ、メッセージファイル）の著作権は VMware / Broadcom に帰属し、本ライセンスの対象外です。正規ライセンスのあるローカル環境でのみ使用してください。
- 本プロジェクトは Broadcom / VMware と無関係で、公式署名や公式配布を装うものではありません。
