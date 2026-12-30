# VMware Workstation 간체 중국어판

[简体中文](README.md) | [English](README.en.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | **한국어**

[![Build](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml/badge.svg)](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#시스템-요구-사항)
[![Language: zh_CN](https://img.shields.io/badge/Language-%EA%B0%84%EC%B2%B4-%EC%A4%91%EA%B5%AD%EC%96%B4-red.svg)](#다운로드)

VMware Workstation 공식판에 간체 중국어 UI를 보완하는 단일 설치 프로그램입니다. 설치 직후부터 중국어로 사용할 수 있습니다.

> [!IMPORTANT]
> 이 프로젝트는 비공식 현지화 프로젝트이며 Broadcom / VMware 공식과 무관합니다. VMware, VMware Workstation은 Broadcom 산하 VMware의 상표입니다.

## 목차

- [소개](#소개)
- [다운로드](#다운로드)
- [기능](#기능)
- [시스템 요구 사항](#시스템-요구-사항)
- [설치 방법](#설치-방법)
- [제거 방법](#제거-방법)
- [현지화 원리](#현지화-원리)
- [알려진 제한](#알려진-제한)
- [소스에서 빌드](#소스에서-빌드)
- [새 버전 추가](#새-버전-추가)
- [저장소 구조](#저장소-구조)
- [감사의 글](#감사의-글)
- [저작권](#저작권)

## 소개

VMware Workstation은 25H2부터 간체 중국어 UI를 제공하지 않으며, 공식적으로는 영어, 프랑스어, 일본어, 스페인어만 제공합니다. 이 프로젝트는 공식 설치 프로그램과 간체 중국어 리소스를 하나로 묶어, 공식판을 무인 설치한 뒤 중국어 파일, 트레이, 기본 로캘을 자동으로 배치합니다.

버전마다 release가 있고 파일 이름은 공식 이름과 같아 다운로드 주소가 바뀌지 않습니다.

## 다운로드

| 버전 | 제품 버전 | Build | 상태 | 다운로드 |
| --- | --- | --- | --- | --- |
| 25H2 | 25.0.0 | 24995812 | ✅ 사용 가능 | [중국어 설치 프로그램](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/VMware-Workstation-Full-25H2-24995812.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2/SHA256SUMS.txt) |
| 25H2u1 | 25.0.1 | 25219725 | ✅ 사용 가능 | [중국어 설치 프로그램](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/VMware-Workstation-Full-25H2u1-25219725.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/25H2u1/SHA256SUMS.txt) |
| 26H1 | 26.0.0 | 25388281 | ✅ 사용 가능 | [중국어 설치 프로그램](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/VMware-Workstation-Full-26H1-25388281.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1/SHA256SUMS.txt) |
| 26H1u1 | 26.0.1 | 25688693 | ✅ 사용 가능 | [중국어 설치 프로그램](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/VMware-Workstation-Full-26H1u1-25688693.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H1u1/SHA256SUMS.txt) |
| 26H2 | 26.5.0 | 25993741 | ✅ 사용 가능 | [중국어 설치 프로그램](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-Full-26H2-25993741.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/SHA256SUMS.txt) |
| 27H1 / 27H2 | — | — | 📋 계획 중 | — |
| 27H1 / 27H2 | — | — | 📋 계획 중 | — |

- 버전별 release(예: `26H2`)에 **중국어 설치 프로그램**이 있습니다. 일반 사용자는 여기서 다운로드하세요.
- [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release는 **공식 설치 프로그램** 보관소로, 빌드 입력 전용입니다.
- 설치 전에 같은 release의 `SHA256SUMS.txt`로 해시를 확인하세요.

## 기능

- **설치 직후 중국어**: 메인 UI, 메뉴, 대화 상자, 트레이가 간체 중국어로 표시됩니다.
- **공식 코어**: 공식판을 내장해 무인 설치합니다. 구성 요소 제거와 SLIC / MSDM / Mac 잠금 해제는 없습니다. 가상 네트워크 편집기 중국어화를 위해서만 `vmwarebase.dll` 언어 판정과 `vmnetcfg.exe` 대화 상자 제목에 빌드별로 고정된 최소 패치를 적용합니다.
- **완전 복원 가능**: 교체 전 파일은 `backup-zh_CN\<타임스탬프>\`에 백업되며, 제거 시 영어 원본으로 되돌립니다.
- **엄격한 버전 대응**: 크기와 SHA256을 검증하고 불일치 시 빌드를 중단합니다. 다른 버전 리소스를 재사용하지 않습니다.
- **무인 설치 지원**: `VMware-Workstation-Full-<버전>-<build>.exe /S`

## 시스템 요구 사항

공식판과 같습니다. 64비트 Windows 10 / 11, 64비트 x86 프로세서. 관리자 권한이 필요합니다.

## 설치 방법

1. VMware Workstation과 모든 가상 머신을 닫습니다.
2. 다운로드한 설치 프로그램을 실행하고 설치 경로를 선택합니다(25H2 / 25H2u1 기본값 `C:\Program Files (x86)\VMware\VMware Workstation`, 26.x 기본값 `C:\Program Files\VMware\VMware Workstation`).
3. 공식판 무인 설치(VMware EULA 자동 동의)와 현지화가 진행됩니다. 몇 분 걸리므로 닫지 마세요.
4. 바탕 화면이나 시작 메뉴 바로 가기로 실행하면 중국어 UI가 표시됩니다. 재시작을 요구하면 먼저 재시작하세요.

## 제거 방법

Windows 「설정 → 앱」에서 「VMware Workstation Pro \<버전\> 简体中文版」을 제거하세요. 영어 원본 복원, 로캘 설정 삭제, VMware 본체 무인 제거가 순서대로 진행됩니다.

공식 「VMware Workstation」 항목을 직접 제거하면 백업과 설정이 남으므로 피하세요.

## 현지화 원리

[Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)의 완전 현지화 방식을 따릅니다.

| 단계 | 내용 |
| --- | --- |
| 언어 파일 | `vmui-zh_CN.dll`, `vmappsdk-zh_CN.dll`, `vmware.vmsg`를 `messages\zh_CN`에 복사 |
| 트레이 | 중국어 `vmware-tray.exe`로 교체(버전 설정에 따름) |
| 가상 네트워크 편집기 | `vmwarebase.dll` 원본 해시를 확인한 뒤 `Locale_GetUserLanguage`에서 `vmnetcfg`가 언어 표 조회를 건너뛰게 하는 조건 점프를 NOP로 바꿔 `zh_CN`을 반환하게 합니다. `vmnetcfg.exe` 대화 상자 제목도 간체 중국어가 됩니다. 해시가 다르면 패치를 건너뜁니다 |
| 기본 로캘 | 현재 사용자의 `%APPDATA%\VMware\preferences.ini`에 `pref.locale = "zh_CN"` 설정, 다른 줄은 유지 |
| 백업 | 원본을 `backup-zh_CN\<타임스탬프>\`에 저장하고 제거 시 복원 |

## 알려진 제한

- **서명되지 않은 설치 프로그램**: 리소스를 바꾸면 Broadcom 서명이 무효가 되며, 개인 키가 없어 복원할 수 없습니다. SmartScreen이 「알 수 없는 게시자」를 표시하면 먼저 `SHA256SUMS.txt`로 해시를 확인하고, 일치할 때만 「추가 정보 → 실행」을 선택하세요. 일치하지 않는 파일은 실행하지 말고 다시 다운로드하세요.
- 가상 네트워크 편집기 패치는 `vmwarebase.dll`과 `vmnetcfg.exe`의 Broadcom 서명을 무효화하므로 일부 백신 프로그램이 오탐할 수 있습니다. 패치는 빌드별로 고정되며 해시가 다르면 자동으로 건너뜁니다(이 경우 네트워크 편집기는 영어로 남을 수 있지만 메인 UI에는 영향이 없습니다).
- 모든 버전이 CI 무인 설치 스모크 테스트(파일, 해시, 패치, 백업, 제거 항목)를 통과했지만 실제 컴퓨터의 GUI 표시는 첫 설치로 확인해야 합니다. 번역되지 않은 화면이 있으면 버전과 스크린샷으로 알려 주세요.
- 로캘은 설치한 Windows 사용자에게만 기록됩니다. 다른 사용자는 자신의 `preferences.ini`에 `pref.locale = "zh_CN"`을 추가하세요.
- 공식판 업그레이드나 재설치는 현지화를 덮어씁니다. 이후 해당 중국어 설치 프로그램을 다시 실행하세요.

## 소스에서 빌드

저장소에는 코드만 있으며, 버전 정보는 [`versions.json`](versions.json)에 모여 있습니다.

```powershell
# Windows + NSIS 3 + 7-Zip + Python 필요 (choco install nsis 7zip -y)
./build.ps1 -Version 26H2
# 출력: dist/VMware-Workstation-Full-26H2-25993741.exe 와 dist/SHA256SUMS.txt
```

GitHub Actions 워크플로 `Build zh_CN installer`는 수동 실행 전용이며 버전 드롭다운에서 선택합니다. Windows runner에서 입력 검증, 컴파일, 무인 설치 스모크 테스트를 수행하고, 버전 태그와 같은 이름의 release에 공식 파일 이름 그대로 게시합니다.

## 새 버전 추가

27H1 같은 새 버전은 설정 하나만 추가하면 됩니다.

1. 27H1 공식 설치 프로그램을 [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release에 업로드합니다.
2. 해당 build 전용 zh_CN 리소스를 준비하고 소스 저장소 commit과 디렉터리를 고정합니다. 이전 버전 DLL을 재사용하지 않습니다.
3. `versions.json`에 기존 형식으로 추가하고 `ready`를 `true`로 설정합니다. 공식 URL은 `https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/<공식 파일 이름>`으로 고정입니다.
4. 워크플로 버전 선택지에 라벨을 추가하고 수동 실행합니다.

미완성 항목(`ready: false` 또는 누락 필드)은 부족한 내용을 명시하고 빌드를 중단합니다. 다른 버전의 패키지나 리소스로 대체하지 않습니다.

## 저장소 구조

| 경로 | 용도 |
| --- | --- |
| `versions.json` | 전체 버전 설정: 공식 패키지, 리소스, 해시, 준비 상태 |
| `build.ps1` | 입력 다운로드와 검증, NSIS 컴파일 |
| `installer/` | NSIS 스크립트, 로캘 설정 스크립트, 설치 설명 |
| `scripts/smoke-test.ps1` | CI 무인 설치 스모크 테스트 |
| `scripts/merge-vmsg.py` | 대상 키 집합 기준으로 `vmware.vmsg` 생성 및 검증 |
| `installer/Apply-Patches.ps1` | 가상 네트워크 편집기 패치 적용과 복원 |
| `localization/vmsg-manual.json` | 기존 번역이 없는 키의 수동 번역 |
| `.github/workflows/build.yml` | 수동 빌드 및 게시 워크플로 |

## 감사의 글

- 현지화 리소스와 방식: [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- 가상 네트워크 편집기 패치 방법: [FUHUACHEN0803/VMware-Workstation-zh_CN](https://github.com/FUHUACHEN0803/VMware-Workstation-zh_CN) (빌드별로 독립 위치 확인 및 검증)
- 원본 중국어 리소스: VMware Workstation 17.6.4

## 저작권

- 이 저장소의 코드는 [MIT License](LICENSE)로 공개되며, 대상은 코드뿐입니다.
- VMware Workstation 공식 설치 프로그램과 현지화 리소스 파일(DLL, 트레이, 메시지 파일)의 저작권은 VMware / Broadcom에 있으며 이 라이선스 대상이 아닙니다. 정식 라이선스가 있는 로컬 환경에서만 사용하세요.
- 이 프로젝트는 Broadcom / VMware와 무관하며 공식 서명이나 공식 배포를 사칭하지 않습니다.
