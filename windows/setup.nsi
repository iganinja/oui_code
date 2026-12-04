; OUI Code's installer for Windows, which tools/build_setup.sh makes, with OUI Calc and oui_run: for the person alone,
; with no administrator, in the folder Check for Updates replaces them in, with a place in the Start menu and a way out
; in Windows' list of apps. Silent with /S. The settings beside the programs stay when they are uninstalled.
Unicode true
!include MUI2.nsh
!include LogicLib.nsh

!define NAME "OUI Code"
!define UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall\OUI Code"

Name "${NAME}"
OutFile "${OUTPUT}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\oui_code"
SetCompressor /SOLID lzma
BrandingText " "

!define MUI_ICON "${SOURCE}/icons/oui_code.ico"
!define MUI_UNICON "${SOURCE}/icons/oui_code.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\oui_codew.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

LangString IN_USE ${LANG_ENGLISH} "${NAME}, OUI Calc or oui_run is open. Close it and try again."
LangString IN_USE ${LANG_SPANISH} "${NAME}, OUI Calc u oui_run está abierto. Ciérralo y vuelve a intentarlo."
LangString RUN ${LANG_ENGLISH} "oui_run, which runs JavaScript programs"
LangString RUN ${LANG_SPANISH} "oui_run, que ejecuta programas en JavaScript"
LangString TERMINALS ${LANG_ENGLISH} "Find them from a terminal (PATH)"
LangString TERMINALS ${LANG_SPANISH} "Encontrarlos desde una terminal (PATH)"
LangString DESKTOP ${LANG_ENGLISH} "Desktop shortcut"
LangString DESKTOP ${LANG_SPANISH} "Acceso directo en el escritorio"

; One that is running can be renamed, and OUI Code takes the old one away the next time it starts.
!macro PutProgram program
    Delete "$INSTDIR\${program}.old"
    ${If} ${FileExists} "$INSTDIR\${program}"
        Rename "$INSTDIR\${program}" "$INSTDIR\${program}.old"
        Delete "$INSTDIR\${program}.old"
    ${EndIf}
    File "${PROGRAMS}/${program}"
!macroend

; The folder put in the person's PATH, or taken out of it. Through PowerShell, as NSIS would cut a long one short; its
; %VARIABLES% stay as they are written.
!macro ChangePath added
    System::Call 'kernel32::SetEnvironmentVariable(t "OUI_FOLDER", t "$INSTDIR")'
    nsExec::Exec `powershell -NoLogo -NoProfile -Command "$$k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $$true); $$p = @([string]$$k.GetValue('Path', '', 'DoNotExpandEnvironmentNames') -split ';' | Where-Object { $$_ -and $$_ -ne $$env:OUI_FOLDER }); if (${added}) { $$p += $$env:OUI_FOLDER }; $$k.SetValue('Path', ($$p -join ';'), 'ExpandString')"`
    Pop $0
    SendMessage ${HWND_BROADCAST} ${WM_SETTINGCHANGE} 0 "STR:Environment" /TIMEOUT=5000
!macroend

Section "${NAME}"
    SectionIn RO
    SetOutPath "$INSTDIR"
    !insertmacro PutProgram oui_code.exe
    !insertmacro PutProgram oui_codew.exe
    File "${SOURCE}/LICENSE"
    File "${PROGRAMS}/THIRD_PARTY_NOTICES.txt"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    CreateShortcut "$SMPROGRAMS\OUI Code.lnk" "$INSTDIR\oui_codew.exe"
    ; No version: Check for Updates brings newer ones without this installer.
    WriteRegStr HKCU "${UNINSTALL}" "DisplayName" "${NAME}"
    WriteRegStr HKCU "${UNINSTALL}" "DisplayIcon" "$INSTDIR\oui_code.exe"
    WriteRegStr HKCU "${UNINSTALL}" "Publisher" "iganinja"
    WriteRegStr HKCU "${UNINSTALL}" "URLInfoAbout" "https://github.com/iganinja/oui_code"
    WriteRegStr HKCU "${UNINSTALL}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${UNINSTALL}" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKCU "${UNINSTALL}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
    WriteRegDWORD HKCU "${UNINSTALL}" "NoModify" 1
    WriteRegDWORD HKCU "${UNINSTALL}" "NoRepair" 1
SectionEnd

Section "OUI Calc"
    !insertmacro PutProgram oui_calc.exe
    !insertmacro PutProgram oui_calcw.exe
    CreateShortcut "$SMPROGRAMS\OUI Calc.lnk" "$INSTDIR\oui_calcw.exe"
SectionEnd

Section "$(RUN)"
    !insertmacro PutProgram oui_run.exe
SectionEnd

Section "$(TERMINALS)"
    !insertmacro ChangePath 1
SectionEnd

Section /o "$(DESKTOP)"
    CreateShortcut "$DESKTOP\OUI Code.lnk" "$INSTDIR\oui_codew.exe"
SectionEnd

; Leaves the error flag set when the program is open.
!macro CheckClosed program
    ${If} ${FileExists} "$INSTDIR\${program}"
        FileOpen $0 "$INSTDIR\${program}" a
        ${IfNot} $0 == ""
            FileClose $0
        ${EndIf}
    ${EndIf}
!macroend

Section "Uninstall"
    ${Do}
        ; All of them or none: one that is open can be neither written to nor deleted.
        ClearErrors
        !insertmacro CheckClosed oui_code.exe
        !insertmacro CheckClosed oui_calc.exe
        !insertmacro CheckClosed oui_run.exe
        ${IfNot} ${Errors}
            ${Break}
        ${EndIf}
        MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(IN_USE)" /SD IDCANCEL IDRETRY +2
        Abort
    ${Loop}
    Delete "$INSTDIR\oui_code.exe"
    Delete "$INSTDIR\oui_calc.exe"
    Delete "$INSTDIR\oui_run.exe"
    Delete "$INSTDIR\oui_codew.exe"
    Delete "$INSTDIR\oui_calcw.exe"
    Delete "$INSTDIR\*.exe.old"
    Delete "$INSTDIR\LICENSE"
    Delete "$INSTDIR\THIRD_PARTY_NOTICES.txt"
    Delete "$INSTDIR\uninstall.exe"
    Delete "$SMPROGRAMS\OUI Code.lnk"
    Delete "$SMPROGRAMS\OUI Calc.lnk"
    Delete "$DESKTOP\OUI Code.lnk"
    !insertmacro ChangePath 0
    ; Only when nothing of the person's is left in it.
    RMDir "$INSTDIR"
    DeleteRegKey HKCU "${UNINSTALL}"
SectionEnd
