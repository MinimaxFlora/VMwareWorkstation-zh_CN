; Unofficial Simplified Chinese installer: embeds the official installer,
; runs it silently, then applies zh_CN resources and pref.locale.

Unicode True
ManifestDPIAware True
RequestExecutionLevel admin
SetCompressor /FINAL lzma
SetCompressorDictSize 32

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "WordFunc.nsh"
!include "x64.nsh"

!ifndef PAYLOAD_DIR
  !define PAYLOAD_DIR "${__FILEDIR__}\..\build\payload"
!endif
!ifndef OUTPUT_FILE
  !define OUTPUT_FILE "${__FILEDIR__}\..\dist\VMware-Workstation-Full-26H2-25993741.exe"
!endif

!ifndef VERSION_LABEL
  !define VERSION_LABEL "26H2"
!endif
!ifndef PRODUCT_VERSION
  !define PRODUCT_VERSION "26.5.0"
!endif
!ifndef BUILD_NUMBER
  !define BUILD_NUMBER "25993741"
!endif
!ifndef OFFICIAL_EXE
  !define OFFICIAL_EXE "VMware-Workstation-Full-26H2-25993741.exe"
!endif
!ifndef REPLACE_TRAY
  !define REPLACE_TRAY 1
!endif
!ifndef DEFAULT_INSTALL_DIR
  !define DEFAULT_INSTALL_DIR "ProgramFiles64"
!endif
!define PRODUCT_NAME "VMware Workstation Pro ${VERSION_LABEL} 简体中文版"
!define FULL_VERSION "${PRODUCT_VERSION}.${BUILD_NUMBER}"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\VMwareWorkstation-zh_CN"

Name "${PRODUCT_NAME}"
OutFile "${OUTPUT_FILE}"
!if "${DEFAULT_INSTALL_DIR}" == "ProgramFilesX86"
InstallDir "$PROGRAMFILES32\VMware\VMware Workstation"
!else
InstallDir "$PROGRAMFILES64\VMware\VMware Workstation"
!endif
InstallDirRegKey HKLM "${UNINSTALL_KEY}" "InstallLocation"
BrandingText "MinimaxFlora 非官方汉化版"
ShowInstDetails show
ShowUninstDetails show

VIProductVersion "${PRODUCT_VERSION}.0"
VIAddVersionKey /LANG=2052 "ProductName" "${PRODUCT_NAME}"
VIAddVersionKey /LANG=2052 "CompanyName" "MinimaxFlora"
VIAddVersionKey /LANG=2052 "FileDescription" "VMware Workstation Pro ${VERSION_LABEL} (${FULL_VERSION}) 简体中文版安装程序（非官方）"
VIAddVersionKey /LANG=2052 "FileVersion" "${FULL_VERSION}"
VIAddVersionKey /LANG=2052 "ProductVersion" "${FULL_VERSION}"
VIAddVersionKey /LANG=2052 "LegalCopyright" "VMware Workstation 版权归 VMware / Broadcom 所有；汉化打包 MinimaxFlora"

Var RebootRequired
Var BackupDir
Var BackupName
Var HadZhCN
Var HadTray
Var DefaultDir
Var RequestedDir
Var RegistryDir
Var LocateAttempt
Var ReuseBackup
Var ExistingDir

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "VMware Workstation Pro ${VERSION_LABEL} 简体中文版"
!define MUI_WELCOMEPAGE_TEXT "本程序将安装 VMware Workstation Pro ${VERSION_LABEL}（${PRODUCT_VERSION} build ${BUILD_NUMBER}）官方版，并自动套用简体中文汉化，安装完成打开即是中文界面。$\r$\n$\r$\n安装前请关闭正在运行的 VMware Workstation 和所有虚拟机。$\r$\n$\r$\n这是非官方汉化版，与 Broadcom / VMware 官方无关。"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${__FILEDIR__}\license.txt"
!define MUI_DIRECTORYPAGE_TEXT_TOP "选择 VMware Workstation 的安装目录。官方安装程序会安装到此目录，汉化文件也会部署到此目录。"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "安装完成"
!define MUI_FINISHPAGE_TEXT "VMware Workstation Pro ${VERSION_LABEL} 简体中文版已安装完成。$\r$\n$\r$\n请从桌面或开始菜单的 VMware Workstation 快捷方式打开，界面即为简体中文。$\r$\n$\r$\n如果安装过程中提示需要重启，请先重启电脑再打开 VMware。"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "SimpChinese"

!macro CHECK_VMWARE_RUNNING
  StrCpy $R9 0
  ; Get-Process by image name avoids tasklist/find pipe and locale
  ; parsing; ExecWait returns its exit code directly.
  ExecWait 'powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "if (Get-Process -Name vmware,vmware-vmx -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"' $R8
  ${If} $R8 == 0
    StrCpy $R9 1
  ${EndIf}
!macroend

!macro KILL_TRAY
  nsExec::ExecToLog 'taskkill.exe /IM vmware-tray.exe /F'
  Pop $R8
  Sleep 800
!macroend

; vmwarebase.dll stays loaded by services/tray, so stop them before patching.
!macro STOP_VMWARE_SERVICES
  nsExec::ExecToLog 'sc.exe stop VMAuthdService'
  Pop $R8
  nsExec::ExecToLog 'taskkill.exe /IM vmware-authd.exe /F'
  Pop $R8
  !insertmacro KILL_TRAY
  Sleep 1200
!macroend

!macro START_VMWARE_SERVICES
  nsExec::ExecToLog 'sc.exe start VMAuthdService'
  Pop $R8
!macroend

Function .onInit
  SetRegView 64
!if "${DEFAULT_INSTALL_DIR}" == "ProgramFilesX86"
  StrCpy $DefaultDir "$PROGRAMFILES32\VMware\VMware Workstation"
!else
  StrCpy $DefaultDir "$PROGRAMFILES64\VMware\VMware Workstation"
!endif
  StrCpy $RebootRequired 0
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "VMware Workstation Pro ${VERSION_LABEL} 仅支持 64 位 Windows，安装已取消。" /SD IDOK
    Abort
  ${EndIf}
  ; An existing VMware directory wins so upgrades keep their location.
  ReadRegStr $R0 HKLM "SOFTWARE\VMware, Inc.\VMware Workstation" "InstallPath"
  ${If} $R0 == ""
    ReadRegStr $R0 HKLM "SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation" "InstallPath"
  ${EndIf}
  ${If} $R0 != ""
    StrCpy $R1 $R0 1 -1
    ${If} $R1 == "\"
      StrCpy $R0 $R0 -1
    ${EndIf}
    ${If} ${FileExists} "$R0\vmware.exe"
      StrCpy $INSTDIR $R0
      StrCpy $ExistingDir $R0
    ${EndIf}
  ${EndIf}
  ; Never reset $INSTDIR here: silent /D is parsed before .onInit and a
  ; custom directory has no vmware.exe yet on a fresh install.
FunctionEnd

Function un.onInit
  SetRegView 64
FunctionEnd


; Registry and default locations are fallbacks when the bootstrapper
; installed elsewhere than the directory the user picked.
Function TryCandidate
  ${If} $R9 == 1
    Return
  ${EndIf}
  ${If} $R2 == ""
    Return
  ${EndIf}
  StrCpy $R1 $R2 1 -1
  ${If} $R1 == "\"
    StrCpy $R2 $R2 -1
  ${EndIf}
  ${If} ${FileExists} "$R2\vmware.exe"
    StrCpy $INSTDIR $R2
    StrCpy $R9 1
  ${EndIf}
FunctionEnd

!macro RESOLVE_BACKUP_DIR
  ReadINIStr $BackupName "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "BackupName"
  ${If} $BackupName != ""
    StrCpy $BackupDir "$INSTDIR\backup-zh_CN\$BackupName"
  ${Else}
    ReadINIStr $BackupDir "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "BackupDir"
  ${EndIf}
!macroend

Section "安装 VMware Workstation Pro ${VERSION_LABEL} 简体中文版" SecInstall
  SetRegView 64
  !insertmacro CHECK_VMWARE_RUNNING
  ${If} $R9 == 1
    MessageBox MB_OK|MB_ICONSTOP "VMware Workstation 正在运行。请先关闭 VMware Workstation 和所有虚拟机，再重新运行本安装程序。" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}

  ; A trailing backslash would break INSTALLDIR quoting.
  StrCpy $R1 $INSTDIR 1 -1
  ${If} $R1 == "\"
    StrCpy $INSTDIR $INSTDIR -1
  ${EndIf}

  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  DetailPrint "正在释放官方安装包..."
  File "${PAYLOAD_DIR}\${OFFICIAL_EXE}"
  File "${__FILEDIR__}\Set-Locale.ps1"
  File "${__FILEDIR__}\Apply-Patches.ps1"
  File "${PAYLOAD_DIR}\patch-config.json"
!if ${REPLACE_TRAY} == 1
  File /oname=vmware-tray-zh_CN.exe "${PAYLOAD_DIR}\vmware-tray.exe"
!endif
  SetOutPath "$PLUGINSDIR\zh_CN"
  File "${PAYLOAD_DIR}\zh_CN\vmui-zh_CN.dll"
  File "${PAYLOAD_DIR}\zh_CN\vmappsdk-zh_CN.dll"
  File "${PAYLOAD_DIR}\zh_CN\vmware.vmsg"
  SetOutPath "$PLUGINSDIR"

  StrCpy $RequestedDir $INSTDIR
  ${If} $ExistingDir != ""
  ${AndIf} $RequestedDir != $ExistingDir
    DetailPrint "注意：已检测到现有 VMware 安装在 $ExistingDir。官方安装程序覆盖/升级时通常保留原目录，不会移动到 $RequestedDir；汉化将套用到实际安装目录。如需更换目录，请先卸载现有 VMware 再安装。"
    MessageBox MB_OK|MB_ICONEXCLAMATION "已检测到现有 VMware 安装在 $ExistingDir。$\r$\n官方安装程序覆盖/升级时通常保留原目录，不会移动到所选目录 $RequestedDir，汉化将套用到实际安装目录。$\r$\n如需更换安装目录，请先卸载现有 VMware，再重新运行本安装程序。" /SD IDOK
  ${EndIf}
  DetailPrint "正在静默安装 VMware Workstation Pro ${VERSION_LABEL} 官方版到 $RequestedDir（需要几分钟，请勿关闭）..."
  ${If} $INSTDIR == $DefaultDir
    StrCpy $R0 "$\"$PLUGINSDIR\${OFFICIAL_EXE}$\" /s /v$\"/qn EULAS_AGREED=1 ADDLOCAL=ALL REBOOT=ReallySuppress$\""
  ${Else}
    ; VMware's bootstrapper wants unescaped inner quotes; the escaped form is ignored.
    StrCpy $R0 "$\"$PLUGINSDIR\${OFFICIAL_EXE}$\" /s /v$\"/qn EULAS_AGREED=1 ADDLOCAL=ALL REBOOT=ReallySuppress INSTALLDIR=$\"$INSTDIR$\"$\""
  ${EndIf}
  ExecWait $R0 $0
  DetailPrint "官方安装程序退出码：$0"
  ${If} $0 == 3010
  ${OrIf} $0 == 1641
    StrCpy $RebootRequired 1
  ${ElseIf} $0 != 0
    MessageBox MB_OK|MB_ICONSTOP "VMware 官方安装失败（退出码 $0），汉化未套用。$\r$\n请确认没有其它安装程序正在运行、磁盘空间充足，并查看 Windows 事件日志或 %TEMP% 下的 VMware 安装日志后重试。" /SD IDOK
    SetErrorLevel $0
    Abort
  ${EndIf}

  ; 3010 can return before every file lands, so poll the known locations.
  StrCpy $R9 0
  StrCpy $LocateAttempt 0
  ${Do}
    StrCpy $R2 $RequestedDir
    Call TryCandidate
    ReadRegStr $RegistryDir HKLM "SOFTWARE\VMware, Inc.\VMware Workstation" "InstallPath"
    StrCpy $R2 $RegistryDir
    Call TryCandidate
    ReadRegStr $R2 HKLM "SOFTWARE\VMware, Inc.\VMware Workstation" "InstallDir"
    Call TryCandidate
    ReadRegStr $R2 HKLM "SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation" "InstallPath"
    Call TryCandidate
    ReadRegStr $R2 HKLM "SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation" "InstallDir"
    Call TryCandidate
    StrCpy $R2 $DefaultDir
    Call TryCandidate
    StrCpy $R2 "$PROGRAMFILES64\VMware\VMware Workstation"
    Call TryCandidate
    StrCpy $R2 "$PROGRAMFILES32\VMware\VMware Workstation"
    Call TryCandidate
    ${If} $R9 == 1
      ${Break}
    ${EndIf}
    IntOp $LocateAttempt $LocateAttempt + 1
    ${If} $LocateAttempt >= 12
      ${Break}
    ${EndIf}
    DetailPrint "等待 VMware 文件落地（第 $LocateAttempt 次检查）..."
    Sleep 5000
  ${Loop}
  ${If} $R9 != 1
    MessageBox MB_OK|MB_ICONSTOP "官方安装已结束（退出码 $0），但找不到 vmware.exe，汉化未套用。$\r$\n已检查：所选目录 $RequestedDir；注册表 InstallPath $RegistryDir；默认目录 $DefaultDir。$\r$\n请确认 VMware 是否安装成功，重启电脑后可重新运行本安装程序。" /SD IDOK
    SetErrorLevel 2
    Abort
  ${EndIf}
  DetailPrint "VMware 安装目录：$INSTDIR"
  ${If} $INSTDIR != $RequestedDir
    DetailPrint "注意：官方安装程序实际安装到了 $INSTDIR，与所选目录 $RequestedDir 不同，汉化将套用到实际目录。"
    MessageBox MB_OK|MB_ICONEXCLAMATION "官方安装程序实际安装到了 $INSTDIR，与所选目录 $RequestedDir 不同。汉化将套用到实际安装目录。" /SD IDOK
  ${EndIf}

  !insertmacro KILL_TRAY

  ; Reinstalling must keep the first backup, which holds the true originals.
  StrCpy $ReuseBackup 0
  !insertmacro RESOLVE_BACKUP_DIR
  ReadINIStr $R6 "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "Version"
  ${If} $BackupDir != ""
  ${AndIf} $R6 == "${FULL_VERSION}"
  ${AndIf} ${FileExists} "$BackupDir\vmwarebase.dll.orig"
    StrCpy $ReuseBackup 1
    ReadINIStr $HadZhCN "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadZhCN"
    ReadINIStr $HadTray "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadTray"
    DetailPrint "检测到已有汉化备份，保留原始备份：$BackupDir"
  ${Else}
  ${GetTime} "" "L" $R3 $R4 $R5 $R6 $R7 $R8 $R9
  StrCpy $BackupName "$R5$R4$R3-$R7$R8$R9"
  StrCpy $BackupDir "$INSTDIR\backup-zh_CN\$BackupName"
  CreateDirectory "$BackupDir"
  StrCpy $HadZhCN 0
  StrCpy $HadTray 0
  ${If} ${FileExists} "$INSTDIR\messages\zh_CN\vmware.vmsg"
    StrCpy $HadZhCN 1
    CreateDirectory "$BackupDir\zh_CN"
    ClearErrors
    CopyFiles /SILENT "$INSTDIR\messages\zh_CN\*.*" "$BackupDir\zh_CN\"
    ${If} ${Errors}
      DetailPrint "警告：备份已有 zh_CN 语言文件失败，继续安装。"
    ${EndIf}
  ${EndIf}
!if ${REPLACE_TRAY} == 1
  ${If} ${FileExists} "$INSTDIR\vmware-tray.exe"
    StrCpy $HadTray 1
    ClearErrors
    CopyFiles /SILENT "$INSTDIR\vmware-tray.exe" "$BackupDir\vmware-tray.exe.orig"
    ${If} ${Errors}
      DetailPrint "警告：备份原托盘程序失败，继续安装。"
    ${EndIf}
  ${EndIf}
!endif
  WriteINIStr "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "BackupName" "$BackupName"
  WriteINIStr "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadZhCN" "$HadZhCN"
  WriteINIStr "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadTray" "$HadTray"
  WriteINIStr "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "Version" "${FULL_VERSION}"
  ${EndIf}

  DetailPrint "正在部署简体中文语言文件..."
  CreateDirectory "$INSTDIR\messages\zh_CN"
  ClearErrors
  CopyFiles /SILENT "$PLUGINSDIR\zh_CN\*.*" "$INSTDIR\messages\zh_CN\"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "复制中文语言文件到 $INSTDIR\messages\zh_CN 失败。请确认 VMware 和托盘程序已关闭后重试。" /SD IDOK
    SetErrorLevel 3
    Abort
  ${EndIf}

!if ${REPLACE_TRAY} == 1
  DetailPrint "正在替换中文托盘程序..."
  ClearErrors
  CopyFiles /SILENT "$PLUGINSDIR\vmware-tray-zh_CN.exe" "$INSTDIR\vmware-tray.exe"
  ${If} ${Errors}
    !insertmacro KILL_TRAY
    ClearErrors
    CopyFiles /SILENT "$PLUGINSDIR\vmware-tray-zh_CN.exe" "$INSTDIR\vmware-tray.exe"
    ${If} ${Errors}
      DetailPrint "警告：中文托盘程序替换失败，主界面汉化不受影响。"
      MessageBox MB_OK|MB_ICONEXCLAMATION "中文托盘程序替换失败（文件可能被占用），主界面汉化不受影响。重启电脑后托盘仍为英文，如需中文托盘请重新运行本安装程序。" /SD IDOK
    ${EndIf}
  ${EndIf}
!endif

  DetailPrint "正在汉化虚拟网络编辑器（按此 build 校验后打补丁）..."
  !insertmacro STOP_VMWARE_SERVICES
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\Apply-Patches.ps1" -Mode Apply -InstallDir "$INSTDIR" -BackupDir "$BackupDir" -ConfigPath "$PLUGINSDIR\patch-config.json"'
  Pop $0
  !insertmacro START_VMWARE_SERVICES
  ${If} $0 != 0
    DetailPrint "警告：虚拟网络编辑器补丁未完全应用（退出码 $0），主界面汉化不受影响。"
    MessageBox MB_OK|MB_ICONEXCLAMATION "虚拟网络编辑器汉化补丁未完全应用（目标文件与此版本预期不一致，已跳过以免损坏程序）。主界面和托盘汉化不受影响。" /SD IDOK
  ${EndIf}

  DetailPrint "正在设置默认界面语言为简体中文..."
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\Set-Locale.ps1" -Mode Set'
  Pop $0
  ${If} $0 != 0
    DetailPrint "警告：写入 pref.locale 失败（退出码 $0）。"
    MessageBox MB_OK|MB_ICONEXCLAMATION "写入默认语言设置失败。安装完成后请手动在 %APPDATA%\VMware\preferences.ini 中加入一行：$\r$\npref.locale = $\"zh_CN$\"" /SD IDOK
  ${EndIf}

  WriteUninstaller "$INSTDIR\Uninstall-zh_CN.exe"
  WriteRegStr HKLM "${UNINSTALL_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKLM "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall-zh_CN.exe"'
  WriteRegStr HKLM "${UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall-zh_CN.exe" /S'
  WriteRegStr HKLM "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTALL_KEY}" "Publisher" "MinimaxFlora"
  WriteRegStr HKLM "${UNINSTALL_KEY}" "DisplayVersion" "${FULL_VERSION}"
  WriteRegStr HKLM "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\vmware.exe"
  WriteRegDWORD HKLM "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTALL_KEY}" "NoRepair" 1

  DetailPrint "汉化部署完成。原文件备份在 $BackupDir"
  ${If} $RebootRequired == 1
    MessageBox MB_OK|MB_ICONINFORMATION "VMware 官方安装提示需要重启电脑。汉化已经套用完成，请重启后再打开 VMware Workstation。" /SD IDOK
  ${EndIf}
SectionEnd

; Search one uninstall hive. Entries without uninstall strings (the
; x86 build leaves such a stub in the 64-bit hive) must not stop the
; search: the real MSI entry lives in the WOW6432Node hive.
!macro FIND_OFFICIAL_UNINSTALL SUBKEY
  StrCpy $1 0
  ${Do}
    EnumRegKey $2 HKLM "${SUBKEY}" $1
    ${If} $2 == ""
      ${Break}
    ${EndIf}
    IntOp $1 $1 + 1
    ${If} $2 == "VMwareWorkstation-zh_CN"
      ${Continue}
    ${EndIf}
    ReadRegStr $3 HKLM "${SUBKEY}\$2" "DisplayName"
    StrCpy $4 $3 18
    ${If} $4 == "VMware Workstation"
      ReadRegStr $R5 HKLM "${SUBKEY}\$2" "QuietUninstallString"
      ReadRegStr $R6 HKLM "${SUBKEY}\$2" "UninstallString"
      ${If} $R5 != ""
      ${OrIf} $R6 != ""
        ${Break}
      ${EndIf}
    ${EndIf}
  ${Loop}
!macroend

Section "Uninstall"
  SetRegView 64
  !insertmacro CHECK_VMWARE_RUNNING
  ${If} $R9 == 1
    MessageBox MB_OK|MB_ICONSTOP "VMware Workstation 正在运行。请先关闭 VMware Workstation 和所有虚拟机，再重新卸载。" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}

  InitPluginsDir
  SetOutPath "$PLUGINSDIR"
  File "${__FILEDIR__}\Set-Locale.ps1"
  File "${__FILEDIR__}\Apply-Patches.ps1"
  File "${PAYLOAD_DIR}\patch-config.json"

  !insertmacro RESOLVE_BACKUP_DIR
  ReadINIStr $HadZhCN "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadZhCN"
  ReadINIStr $HadTray "$INSTDIR\backup-zh_CN\manifest.ini" "zh_CN" "HadTray"

  !insertmacro KILL_TRAY

  DetailPrint "正在恢复虚拟网络编辑器原文件..."
  !insertmacro STOP_VMWARE_SERVICES
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\Apply-Patches.ps1" -Mode Restore -InstallDir "$INSTDIR" -BackupDir "$BackupDir" -ConfigPath "$PLUGINSDIR\patch-config.json"'
  Pop $0
  ${If} $0 != 0
    DetailPrint "警告：恢复虚拟网络编辑器原文件未完全成功（退出码 $0）。"
  ${EndIf}

  DetailPrint "正在恢复原托盘程序和语言文件..."
!if ${REPLACE_TRAY} == 1
  ${If} $HadTray == 1
  ${AndIf} ${FileExists} "$BackupDir\vmware-tray.exe.orig"
    ClearErrors
    CopyFiles /SILENT "$BackupDir\vmware-tray.exe.orig" "$INSTDIR\vmware-tray.exe"
    ${If} ${Errors}
      DetailPrint "警告：恢复原托盘程序失败。"
    ${EndIf}
  ${ElseIf} $HadTray == 0
    Delete "$INSTDIR\vmware-tray.exe"
  ${EndIf}
!endif

  ${If} $HadZhCN == 1
  ${AndIf} ${FileExists} "$BackupDir\zh_CN\vmware.vmsg"
    RMDir /r "$INSTDIR\messages\zh_CN"
    CreateDirectory "$INSTDIR\messages\zh_CN"
    CopyFiles /SILENT "$BackupDir\zh_CN\*.*" "$INSTDIR\messages\zh_CN\"
  ${Else}
    RMDir /r "$INSTDIR\messages\zh_CN"
  ${EndIf}

  DetailPrint "正在移除默认语言设置..."
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PLUGINSDIR\Set-Locale.ps1" -Mode Remove'
  Pop $0

  DeleteRegKey HKLM "${UNINSTALL_KEY}"
  Delete "$INSTDIR\Uninstall-zh_CN.exe"
  RMDir /r "$INSTDIR\backup-zh_CN"

  StrCpy $R5 ""
  StrCpy $R6 ""
  ; 32-bit VMware registers its uninstall entry in the WOW6432Node view.
  SetRegView 64
  !insertmacro FIND_OFFICIAL_UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall"
  ${If} $R5 == ""
  ${AndIf} $R6 == ""
    !insertmacro FIND_OFFICIAL_UNINSTALL "Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"
  ${EndIf}

  StrCpy $R7 ""
  ${WordFind2X} $R6 "{" "}" "+1" $R8
  ${IfNot} ${Errors}
  ${AndIf} $R8 != ""
    StrCpy $R7 "msiexec.exe /X{$R8} /qn REBOOT=ReallySuppress"
  ${ElseIf} $R5 != ""
    StrCpy $R7 $R5
  ${ElseIf} $R6 != ""
    ${WordFind} $R6 "MsiExec" "E+1" $R8
    ${IfNot} ${Errors}
      ${WordReplace} $R6 "/I" "/X" "+" $R7
      ${WordReplace} $R7 "/i" "/X" "+" $R7
      StrCpy $R7 "$R7 /qn REBOOT=ReallySuppress"
    ${EndIf}
  ${EndIf}
  FileOpen $9 "$TEMP\vmware-zh-uninstall.log" w
  FileWrite $9 "InstallDir=$INSTDIR$\r$\nQuietUninstallString=$R5$\r$\nUninstallString=$R6$\r$\nCommand=$R7$\r$\n"
  FileClose $9
  !insertmacro START_VMWARE_SERVICES

  ${If} $R7 == ""
    DetailPrint "未找到可静默执行的官方卸载命令，汉化已恢复。"
    MessageBox MB_OK|MB_ICONINFORMATION "汉化已恢复为英文。未找到 VMware 官方卸载命令，请到 Windows「设置 → 应用」中手动卸载 VMware Workstation。" /SD IDOK
  ${Else}
    DetailPrint "正在静默卸载 VMware Workstation 官方版..."
    ExecWait $R7 $0
    DetailPrint "官方卸载退出码：$0"
    FileOpen $9 "$TEMP\vmware-zh-uninstall.log" a
    FileWrite $9 "ExitCode=$0$\r$\n"
    FileClose $9
    ${If} $0 == 3010
    ${OrIf} $0 == 1641
      MessageBox MB_OK|MB_ICONINFORMATION "VMware Workstation 已卸载，需要重启电脑才能完全清理驱动和服务。" /SD IDOK
    ${ElseIf} $0 != 0
      MessageBox MB_OK|MB_ICONEXCLAMATION "汉化已恢复，但 VMware 官方卸载失败（退出码 $0）。请到 Windows「设置 → 应用」中手动卸载 VMware Workstation。" /SD IDOK
      SetErrorLevel $0
    ${EndIf}
  ${EndIf}
SectionEnd
