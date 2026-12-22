; SPDX-License-Identifier: GPL-3.0-or-later
; ScreenSaverPack - Copyright (c) 2026 Markus Debus
; https://github.com/fixsomebits/ScreenSaverPack
;
; Inno Setup script (Inno Setup 6.5 or later) for the screen saver pack.
; Do not compile this file directly - run build.cmd in the project folder:
; it downloads and verifies the screen savers (tools\Fetch-Payload.ps1),
; which generates ..\payload\ including payload\packages.iss, and then calls
; the Inno Setup compiler (tools\Build.ps1).
;
; The list of screen savers comes from packages.json (via payload\packages.iss).
; Adding or updating a screen saver therefore only needs a change there.
;
; The own texts of the setup are in messages.iss, the descriptions of the screen
; savers come from packages.json as well (payload\descriptions.iss).

#define Payload "..\payload"
#include Payload + "\packages.iss"

#ifndef AppVersion
  #define AppVersion PackVersion
#endif
#define AppName      "FixSomeBits ScreenSaverPack"
; file and folder name (no spaces)
#define AppFile      "ScreenSaverPack"
#define AppPublisher "fixsomebits"
#define AppCopyright "(c) 2026 Markus Debus"
#define AppURL       "https://github.com/fixsomebits/ScreenSaverPack"

[Setup]
; AppId identifies the pack for updates and uninstallation - never change it.
AppId={{EDDD4579-F044-469E-9F63-8DFBCBB302AC}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}/issues
AppUpdatesURL={#AppURL}/releases
AppCopyright={#AppCopyright}
; The screen savers go to the Windows system folder; the program folder only
; holds the documentation and the uninstaller.
DefaultDirName={autopf}\fixsomebits\{#AppFile}
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableWelcomePage=yes
PrivilegesRequired=admin
; x64compatible = 64-bit Windows on x64 and on ARM64 (the x64 builds run there).
; The screen savers are released as 64-bit builds only, so 32-bit Windows is not supported.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
WizardStyle=modern
ShowLanguageDialog=auto
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\dist
OutputBaseFilename={#AppFile}-{#AppVersion}-Setup
UninstallDisplayName={#AppName}
UninstallDisplayIcon={uninstallexe}
; Open Screen Saver Settings and running screen savers are closed by the code
; below (after asking). What is still in use afterwards is closed by Setup or,
; if that is not possible, replaced after a restart.
CloseApplications=yes
CloseApplicationsFilter=*.scr
RestartApplications=no
VersionInfoVersion={#AppVersion}
VersionInfoProductVersion={#AppVersion}
VersionInfoCompany={#AppPublisher}
VersionInfoCopyright={#AppCopyright}
VersionInfoProductName={#AppName}
VersionInfoDescription={#AppName} - Setup
#ifdef PresignedUninstaller
; Uninstaller signed separately (tools\Build.ps1 -PresignedUninstaller): the
; compiler asks for a signed uninst-<version>-<hash>.e32 in signed-uninstaller\
; and embeds it. It changes with every version of the pack.
SignedUninstaller=yes
SignedUninstallerDir=..\signed-uninstaller
#endif
#ifdef SignToolName
; Signing (setup and uninstaller) - activated by tools\Build.ps1 -Sign
SignTool={#SignToolName}
SignedUninstaller=yes
#endif

[Languages]
Name: "english";    MessagesFile: "compiler:Default.isl"
Name: "czech";      MessagesFile: "compiler:Languages\Czech.isl"
Name: "danish";     MessagesFile: "compiler:Languages\Danish.isl"
Name: "german";     MessagesFile: "compiler:Languages\German.isl"
Name: "spanish";    MessagesFile: "compiler:Languages\Spanish.isl"
Name: "finnish";    MessagesFile: "compiler:Languages\Finnish.isl"
Name: "french";     MessagesFile: "compiler:Languages\French.isl"
Name: "italian";    MessagesFile: "compiler:Languages\Italian.isl"
Name: "dutch";      MessagesFile: "compiler:Languages\Dutch.isl"
Name: "norwegian";  MessagesFile: "compiler:Languages\Norwegian.isl"
Name: "polish";     MessagesFile: "compiler:Languages\Polish.isl"
Name: "portuguese"; MessagesFile: "compiler:Languages\Portuguese.isl"
Name: "russian";    MessagesFile: "compiler:Languages\Russian.isl"
Name: "swedish";    MessagesFile: "compiler:Languages\Swedish.isl"
Name: "ukrainian";  MessagesFile: "compiler:Languages\Ukrainian.isl"

[Types]
Name: "full";   Description: "{cm:TypeFull}"
Name: "custom"; Description: "{cm:TypeCustom}"; Flags: iscustom

; ---------------------------------------------------------------------------
; One component per screen saver (generated from payload\packages.iss).
; The .scr files go to {sys}; ExtraDiskSpaceRequired adds their size to the
; size shown on the components page.
; ---------------------------------------------------------------------------
#define i 0

#sub EmitComponent
  #emit 'Name: "' + SaverComp[i] + '"; Description: "' + SaverId[i] + ' ' + SaverVer[i] + ' - {cm:Desc_' + SaverComp[i] + '}' + '"; Types: full; ExtraDiskSpaceRequired: ' + Str(FileSize(AddBackslash(SourcePath) + Payload + '\' + SaverId[i] + '\x64\' + SaverId[i] + '.scr'))
#endsub

[Components]
#for {i = 0; i < SaverCount; i++} EmitComponent

; ---------------------------------------------------------------------------
; Files: the 64-bit build as <Id>.scr in the system folder ({sys} is the
; real System32 folder), the documentation of each screen
; saver to {app}\<Id>\.
; ---------------------------------------------------------------------------
#sub EmitFiles
  #emit 'Source: "' + Payload + '\' + SaverId[i] + '\x64\' + SaverId[i] + '.scr"; DestDir: "{sys}"; Components: ' + SaverComp[i] + '; Flags: ignoreversion restartreplace uninsrestartdelete'
  #emit 'Source: "' + Payload + '\' + SaverId[i] + '\docs\*"; DestDir: "{app}\' + SaverId[i] + '"; Components: ' + SaverComp[i] + '; Flags: ignoreversion'
#endsub

[Files]
#for {i = 0; i < SaverCount; i++} EmitFiles
Source: "..\README.md";    DestDir: "{app}"; Flags: ignoreversion
Source: "..\CHANGELOG.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE";      DestDir: "{app}"; Flags: ignoreversion
Source: "..\NOTICE";       DestDir: "{app}"; Flags: ignoreversion
Source: "..\licenses\*";   DestDir: "{app}\licenses"; Flags: ignoreversion

[InstallDelete]
; BoingBallScreensaver was called BoingBallSaver up to version 2.5.x
Type: files; Name: "{sys}\BoingBallSaver.scr"; Components: boingball
; Up to December 2026 the screen savers were called CC<Name>; remove the old files
Type: files; Name: "{sys}\CCBoingBallScreensaver.scr"; Components: boingball
Type: files; Name: "{sys}\CCDigitalRainScreenSaver.scr"; Components: digitalrain
Type: files; Name: "{sys}\CCMatrixScreenSaver.scr"; Components: digitalrain
Type: files; Name: "{sys}\CCGoodNewsScreenSaver.scr"; Components: goodnews
Type: files; Name: "{sys}\CCKBDScreenSaver.scr"; Components: kbe
Type: files; Name: "{sys}\CCNerdScreenSaver.scr"; Components: nerd
Type: files; Name: "{sys}\CCRandomScreensaver.scr"; Components: random

[Run]
Filename: "{sys}\control.exe"; Parameters: "desk.cpl,,@screensaver"; WorkingDir: "{win}"; Description: "{cm:OpenSettings}"; Flags: postinstall nowait skipifsilent runasoriginaluser

; ---------------------------------------------------------------------------
; Texts: own texts and the descriptions of the screen savers (generated)
; ---------------------------------------------------------------------------
[CustomMessages]
#include "messages.iss"
#include Payload + "\descriptions.iss"

[Code]
const
  DesktopKey  = 'Control Panel\Desktop';
  SettingsKey = 'Software\fixsomebits';

{ --- Screen saver list (generated from payload\packages.iss) --------------- }

#sub EmitPascalId
  #emit "    " + Str(i) + ": Result := '" + SaverId[i] + "';"
#endsub
#sub EmitPascalComp
  #emit "    " + Str(i) + ": Result := '" + SaverComp[i] + "';"
#endsub
#sub EmitPascalUserData
  #emit "    " + Str(i) + ": Result := '" + SaverUserData[i] + "';"
#endsub

function SaverCount: Integer;
begin
  Result := {#SaverCount};
end;

function SaverId(I: Integer): String;
begin
  case I of
#for {i = 0; i < SaverCount; i++} EmitPascalId
  else
    Result := '';
  end;
end;

function SaverComponent(I: Integer): String;
begin
  case I of
#for {i = 0; i < SaverCount; i++} EmitPascalComp
  else
    Result := '';
  end;
end;

(* Per-user data folders, separated by '|' (constants like {localappdata}) *)
function SaverUserData(I: Integer): String;
begin
  case I of
#for {i = 0; i < SaverCount; i++} EmitPascalUserData
  else
    Result := '';
  end;
end;

{ --- Helpers ------------------------------------------------------------- }

function ScrPath(const Id: String): String;
begin
  Result := ExpandConstant('{sys}\' + Id + '.scr');
end;

function DocDir(const Id: String): String;
begin
  Result := ExpandConstant('{app}\' + Id);
end;

function HasParam(const Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Name) = 0 then
    begin
      Result := True;
      Exit;
    end;
end;

{ Is the screen saver <Id> the active screen saver of the current user?
  Windows often stores the path as a short 8.3 path (e.g. NE~1.SCR),
  which does not contain the name - so the short name is compared as well. }
function IsActiveScreenSaver(const Id: String): Boolean;
var
  Current, ShortName: String;
begin
  Result := False;
  if not RegQueryStringValue(HKCU, DesktopKey, 'SCRNSAVE.EXE', Current) then
    Exit;
  Current := Trim(RemoveQuotes(Trim(Current)));
  if Current = '' then
    Exit;
  if CompareText(ExtractFileName(Current), Id + '.scr') = 0 then
  begin
    Result := True;
    Exit;
  end;
  if FileExists(ScrPath(Id)) then
  begin
    ShortName := GetShortName(ScrPath(Id));
    if (ShortName <> '') and (CompareText(ExtractFileName(Current), ExtractFileName(ShortName)) = 0) then
      Result := True;
  end;
end;

{ Deactivates the screen saver of the current user if it is <Id>, so that
  Windows does not point to a file that no longer exists. }
procedure DeactivateIfActive(const Id: String);
begin
  if IsActiveScreenSaver(Id) then
  begin
    RegDeleteValue(HKCU, DesktopKey, 'SCRNSAVE.EXE');
    Log('Deactivated active screen saver ' + Id);
  end;
end;

procedure DeleteFileNowOrLater(const FileName: String);
begin
  if FileExists(FileName) and not DeleteFile(FileName) then
  begin
    { in use (e.g. by the preview) - delete it when Windows restarts }
    RestartReplace(FileName, '');
    Log('Scheduled for deletion after restart: ' + FileName);
  end;
end;

{ Deletes the settings (registry) and per-user data folders of screen saver I
  for the current user. }
procedure DeleteSettings(I: Integer);
var
  Rest, Dir: String;
  P: Integer;
begin
  RegDeleteKeyIncludingSubkeys(HKCU, SettingsKey + '\' + SaverId(I));
  Rest := SaverUserData(I);
  while Rest <> '' do
  begin
    P := Pos('|', Rest);
    if P > 0 then
    begin
      Dir := Copy(Rest, 1, P - 1);
      Delete(Rest, 1, P);
    end else
    begin
      Dir := Rest;
      Rest := '';
    end;
    Dir := ExpandConstant(Dir);
    if (Dir <> '') and DirExists(Dir) then
      DelTree(Dir, True, True, True);
  end;
end;

function HasSettings(I: Integer): Boolean;
var
  Rest, Dir: String;
  P: Integer;
begin
  Result := RegKeyExists(HKCU, SettingsKey + '\' + SaverId(I));
  Rest := SaverUserData(I);
  while (not Result) and (Rest <> '') do
  begin
    P := Pos('|', Rest);
    if P > 0 then
    begin
      Dir := Copy(Rest, 1, P - 1);
      Delete(Rest, 1, P);
    end else
    begin
      Dir := Rest;
      Rest := '';
    end;
    Result := DirExists(ExpandConstant(Dir));
  end;
end;

{ --- Close open windows ---------------------------------------------------- }

{ Looks for the Windows Screen Saver Settings (rundll32.exe with desk.cpl) and
  running screen savers of the pack (full screen, preview or settings window).
  Pids receives their process ids - screen savers first, because closing the
  Windows dialog ends their preview anyway -, the result is a list for the user. }
function FindOpenWindows(var Pids: TArrayOfInteger): String;
var
  Locator, Service, Processes, Process: Variant;
  I, J, Pass: Integer;
  Name, CommandLine, Line: String;
begin
  Result := '';
  SetArrayLength(Pids, 0);
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\CIMV2');
    for Pass := 1 to 2 do
    begin
      Processes := Service.ExecQuery('SELECT ProcessId, Name, CommandLine FROM Win32_Process');
      for I := 0 to Processes.Count - 1 do
      begin
        Process := Processes.ItemIndex(I);
        Name := Process.Name;
        Line := '';
        if Pass = 1 then
        begin
          for J := 0 to SaverCount - 1 do
            if (CompareText(Name, SaverId(J) + '.scr') = 0) or (CompareText(Name, 'CC' + SaverId(J) + '.scr') = 0) then
              Line := ChangeFileExt(Name, '');
        end
        else if (CompareText(Name, 'rundll32.exe') = 0) and not VarIsNull(Process.CommandLine) then
        begin
          CommandLine := Process.CommandLine;
          CommandLine := Lowercase(CommandLine);
          if (Pos('desk.cpl', CommandLine) > 0) and
             ((Pos('screensaver', CommandLine) > 0) or (Pos('desk.cpl,,1', CommandLine) > 0)) then
            Line := CustomMessage('WindowsDialog');
        end;
        if Line <> '' then
        begin
          SetArrayLength(Pids, GetArrayLength(Pids) + 1);
          Pids[GetArrayLength(Pids) - 1] := Process.ProcessId;
          Line := '- ' + Line + #13#10;
          if Pos(Line, Result) = 0 then
            Result := Result + Line;
        end;
      end;
    end;
  except
    Log('Open windows could not be determined: ' + GetExceptionMessage);
  end;
end;

procedure TaskKill(const Params: String);
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), Params, '', SW_HIDE, ewWaitUntilTerminated, Code);
  Log('taskkill ' + Params + ': ' + IntToStr(Code));
end;

{ Closes the open windows after asking (silent: without asking).
  Returns '' if nothing is open any more, otherwise the list. }
function CloseOpenWindows(Silent: Boolean): String;
var
  Pids: TArrayOfInteger;
  I, Round: Integer;
begin
  Result := FindOpenWindows(Pids);
  if Result = '' then
    Exit;
  Log('Open:' + #13#10 + Result);
  if not Silent then
    if MsgBox(FmtMessage(CustomMessage('AskClose'), [Result]), mbConfirmation, MB_YESNO) <> IDYES then
      Exit;
  for Round := 1 to 3 do
  begin
    { first ask the windows to close, then end what is left }
    for I := 0 to GetArrayLength(Pids) - 1 do
      TaskKill('/PID ' + IntToStr(Pids[I]));
    Sleep(1000);
    Result := FindOpenWindows(Pids);
    if Result = '' then
      Exit;
    for I := 0 to GetArrayLength(Pids) - 1 do
      TaskKill('/F /PID ' + IntToStr(Pids[I]));
    Sleep(500);
    Result := FindOpenWindows(Pids);
    if Result = '' then
      Exit;
  end;
end;

{ --- Setup ---------------------------------------------------------------- }

{ Runs before anything is changed. A text as the result stops the setup and is
  shown to the user, who can go back or try again. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Open: String;
begin
  Result := '';
  Open := CloseOpenWindows(WizardSilent);
  if Open <> '' then
  begin
    if WizardSilent then
      Log('Still open, files in use are replaced after a restart')
    else
      Result := FmtMessage(CustomMessage('CloseRefused'), [Open]);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  I: Integer;
  Id, Current: String;
begin
  if CurStep = ssInstall then
  begin
    { Changing an existing installation: remove screen savers that were
      installed by the pack before (their documentation folder exists) but
      are no longer selected. Inno Setup would otherwise keep them. }
    for I := 0 to SaverCount - 1 do
    begin
      Id := SaverId(I);
      if (not WizardIsComponentSelected(SaverComponent(I))) and DirExists(DocDir(Id)) then
      begin
        DeactivateIfActive(Id);
        DeleteFileNowOrLater(ScrPath(Id));
        DelTree(DocDir(Id), True, True, True);
        Log('Removed deselected screen saver ' + Id);
      end;
    end;
  end
  else if CurStep = ssPostInstall then
  begin
    { The old BoingBallSaver.scr was the active screen saver: switch the
      current user to the new BoingBallScreensaver. }
    if WizardIsComponentSelected('boingball') and FileExists(ScrPath('BoingBallScreensaver')) and
       RegQueryStringValue(HKCU, DesktopKey, 'SCRNSAVE.EXE', Current) then
    begin
      Current := Uppercase(ExtractFileName(RemoveQuotes(Trim(Current))));
      if (Current = 'BOINGBALLSAVER.SCR') or (Pos('BOINGB~', Current) = 1) then
      begin
        RegWriteStringValue(HKCU, DesktopKey, 'SCRNSAVE.EXE', ScrPath('BoingBallScreensaver'));
        Log('Active screen saver switched from BoingBallSaver to BoingBallScreensaver');
      end;
    end;
  end;
end;

{ --- Uninstall ------------------------------------------------------------ }

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  I: Integer;
  DelSettings, AnySettings: Boolean;
  Open: String;
begin
  if CurUninstallStep = usAppMutexCheck then
  begin
    { before anything is removed }
    Open := CloseOpenWindows(UninstallSilent);
    if (Open <> '') and not UninstallSilent then
    begin
      MsgBox(FmtMessage(CustomMessage('CloseRefused'), [Open]), mbInformation, MB_OK);
      Abort;
    end;
  end;
  if CurUninstallStep <> usUninstall then
    Exit;

  { Settings are kept unless the user agrees or /DELETESETTINGS is given }
  DelSettings := HasParam('/DELETESETTINGS');
  if (not DelSettings) and (not UninstallSilent) then
  begin
    AnySettings := False;
    for I := 0 to SaverCount - 1 do
      if DirExists(DocDir(SaverId(I))) and HasSettings(I) then
        AnySettings := True;
    if AnySettings then
      DelSettings := MsgBox(CustomMessage('AskDeleteSettings'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES;
  end;

  for I := 0 to SaverCount - 1 do
    if DirExists(DocDir(SaverId(I))) then
    begin
      DeactivateIfActive(SaverId(I));
      if DelSettings then
        DeleteSettings(I);
    end;
  if DelSettings then
    RegDeleteKeyIfEmpty(HKCU, SettingsKey);
end;
