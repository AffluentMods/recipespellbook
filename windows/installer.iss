; Windows installer (Inno Setup 6). Build the app first, then from the repo root:
;   $env:APP_VERSION = (Select-String '^version:' pubspec.yaml).Line.Split(' ')[1].Split('+')[0]
;   & "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" windows\installer.iss
; Output: build\RecipeSpellbook-Setup.exe
;
; The wizard art in windows\installer\ comes from generate_wizard_images.py there. It has no
; version number in it, so it only needs making again when the logo changes.
;
; Official release builds are code-signed with Affluent Labs LLC's Certum SimplySign certificate
; via signtool.exe (/fd SHA256 and an RFC 3161 timestamp server) for both recipespellbook.exe and
; the built installer. Pass /DSignToolName=certum and /S"certum=..." to ISCC to sign the installer
; and uninstaller during compilation.

#define AppVersion GetEnv("APP_VERSION")
#if AppVersion == ""
  #define AppVersion "0.0.0"
#endif
#define AppName "Recipe Spellbook"
#define AppExe "recipespellbook.exe"
#define AppURL "https://recipespellbook.app"
#define BuildDir "..\build\windows\x64\runner\Release"
; The mutex every running Recipe Spellbook holds (windows\runner\main.cpp, kSingleInstanceMutex).
#define AppMutex "Local\AffluentLabs.RecipeSpellbook.SingleInstance"
; The mutex Setup holds while replacing installed files.
#define SetupInstallingMutex "Local\AffluentLabs.RecipeSpellbook.Setup.Installing"
; The Microsoft Store package: its family name, and what opens it.
#define StorePackageFamily "AffluentLabs.RecipeSpellbook_a13075jvne08e"
#define StoreAppTarget "shell:AppsFolder\" + StorePackageFamily + "!recipespellbook"

; The app needs the Visual C++ runtime, which Windows does not ship. The build puts it next to
; the exe (windows\CMakeLists.txt); an installer made from a build without it would install an
; app that does not start on a PC that never had the runtime, so it is not made at all.
#define RuntimeDir AddBackslash(SourcePath) + BuildDir + "\"
#if !FileExists(RuntimeDir + "msvcp140.dll") || !FileExists(RuntimeDir + "vcruntime140.dll") || !FileExists(RuntimeDir + "vcruntime140_1.dll")
  #error The Visual C++ runtime (msvcp140.dll, vcruntime140.dll, vcruntime140_1.dll) is not in the build folder. Build the app again with "flutter build windows --release".
#endif

[Setup]
; Keep this AppId forever: it is how upgrades find the existing install.
AppId={{6F1C2B7E-3D4A-4E9B-9B51-7A2E8C5D4F10}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Affluent Labs
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}
AppUpdatesURL={#AppURL}/download
AppCopyright=© 2026 Affluent Labs LLC. All rights reserved.
VersionInfoVersion={#AppVersion}.0
VersionInfoCompany=Affluent Labs
VersionInfoDescription={#AppName} setup
VersionInfoProductName={#AppName}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; A first install shows the folder page; an upgrade reuses the folder it is in.
DisableDirPage=auto
DisableWelcomePage=no
DisableReadyPage=yes
OutputDir=..\build
OutputBaseFilename=RecipeSpellbook-Setup
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
WizardSizePercent=110,110
WizardImageFile=installer\wizard_image.bmp
WizardSmallImageFile=installer\wizard_small_image.bmp
WizardImageStretch=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Installs for everyone by default, as every earlier version did, so an upgrade lands on top of
; the existing copy; the dialog still lets someone install just for themselves.
PrivilegesRequiredOverridesAllowed=dialog
; Offers to close a running Recipe Spellbook, so its files are not in use.
CloseApplications=force
CloseApplicationsFilter=*.exe,*.dll
RestartApplications=no
; Setup speaks the Windows display language when it has a translation for it.
ShowLanguageDialog=no
LanguageDetectionMethod=uilanguage
#ifdef SignToolName
SignTool={#SignToolName}
SignedUninstaller=yes
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"
Name: "dutch"; MessagesFile: "compiler:Languages\Dutch.isl"
Name: "polish"; MessagesFile: "compiler:Languages\Polish.isl"
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Messages]
english.WelcomeLabel1=Welcome to Recipe Spellbook
english.WelcomeLabel2=Every recipe you've saved, in one book: import from links and other apps, plan your meals and build shopping lists that sort themselves by aisle.%n%nThis installs [name/ver] on your computer.
english.FinishedHeadingLabel=You're all set
english.FinishedLabelNoIcons=Recipe Spellbook {#AppVersion} is installed and ready.
english.FinishedLabel=Recipe Spellbook {#AppVersion} is installed and ready. Open it to start your first cookbook.
english.SelectDirLabel3=Setup will install Recipe Spellbook in this folder.
english.SelectDirBrowseLabel=Click Next to continue, or Browse to pick a different folder.
english.ConfirmUninstall=Remove %1 from this PC?%n%nYour recipes and photos are kept in your Documents folder, so they are still there if you install it again.

; No language prefix: these show in English whatever language Setup speaks.
[CustomMessages]
StoreCopyFound=Recipe Spellbook from the Microsoft Store is already on this PC, and the Store keeps it up to date.%n%nBoth copies use the same recipes, so you only need one, and they should not be open at the same time.%n%nInstall this copy anyway?
WhatsNew=See what's new in {#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; The first file replaced: end any copy still running from this folder (when allowed by flags).
Source: "{#BuildDir}\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion; BeforeInstall: EndCopiesStillRunning
; Linker leftovers (.lib, .exp, .pdb) and a Store package left in the build folder are not part of the app.
Source: "{#BuildDir}\*"; DestDir: "{app}"; Excludes: "{#AppExe},*.lib,*.exp,*.pdb,*.msix"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"; Comment: "Every recipe you've saved, in one book"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Comment: "Every recipe you've saved, in one book"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
; In-app "Update and restart" (lib/services/app_updater.dart) runs Setup with
; /VERYSILENT ... /FROMAPP /RELAUNCH: reopen as the original non-elevated user
; after files are replaced. "Update and close" and /ONQUIT omit /RELAUNCH.
Filename: "{app}\{#AppExe}"; Flags: nowait runasoriginaluser; Check: IsUpdateRelaunch; BeforeInstall: InstallIsDone
Filename: "{#AppURL}/changelog"; Description: "{cm:WhatsNew}"; Flags: postinstall shellexec skipifsilent unchecked

[Registry]
; recipespellbook:// links (the website's "Open in app" buttons) open the app. HKA is HKLM for an
; install for everyone and HKCU for one just for this user; uninstall removes the whole key. A link
; clicked while the app is open goes to that window (windows\runner\main.cpp).
Root: HKA; Subkey: "Software\Classes\recipespellbook"; ValueType: string; ValueName: ""; ValueData: "URL:{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\recipespellbook"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\recipespellbook\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\recipespellbook\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""

[UninstallDelete]
Type: dirifempty; Name: "{app}"

[Code]

const
  SYNCHRONIZE = $00100000;
  PROCESS_TERMINATE = $00000001;
  WAIT_TIMEOUT = $00000102;

function OpenProcess(Access: Cardinal; Inherit: BOOL; Pid: Cardinal): THandle;
  external 'OpenProcess@kernel32.dll stdcall';
function WaitForSingleObject(Handle: THandle; Milliseconds: Cardinal): Cardinal;
  external 'WaitForSingleObject@kernel32.dll stdcall';
function CloseHandle(Handle: THandle): BOOL;
  external 'CloseHandle@kernel32.dll stdcall';
function TerminateProcess(Handle: THandle; ExitCode: Cardinal): BOOL;
  external 'TerminateProcess@kernel32.dll stdcall';
function GetCurrentProcessId(): Cardinal;
  external 'GetCurrentProcessId@kernel32.dll stdcall';
function ProcessIdToSessionId(Pid: Cardinal; var SessionId: Cardinal): BOOL;
  external 'ProcessIdToSessionId@kernel32.dll stdcall';
function CreateMutexW(Attributes: THandle; InitialOwner: BOOL; Name: String): THandle;
  external 'CreateMutexW@kernel32.dll stdcall';

type
  TPids = array of Cardinal;

var
  InstallingMutex: THandle;

// Whether [Name] is one of this setup's command-line parameters.
function HasParam(Name: String): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(ParamStr(I), Name) = 0 then
      Result := True;
end;

// Returns the value after a "Prefix=" command-line switch, or '' if absent.
function GetParamValue(Prefix: String): String;
var
  I, L: Integer;
  P: String;
begin
  Result := '';
  L := Length(Prefix);
  for I := 1 to ParamCount do
  begin
    P := ParamStr(I);
    if CompareText(Copy(P, 1, L), Prefix) = 0 then
      Result := RemoveQuotes(Copy(P, L + 1, Length(P) - L));
  end;
end;

// True when this setup was started in at-quit background update mode (/ONQUIT=<pid>).
function IsInstallAtQuit(): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 1 to ParamCount do
    if CompareText(Copy(ParamStr(I), 1, 8), '/ONQUIT=') = 0 then
      Result := True;
end;

// The process id after /ONQUIT=, or 0 if missing or malformed.
function InstallAtQuitPid(): Cardinal;
var
  J: Integer;
  V: String;
begin
  Result := 0;
  V := GetParamValue('/ONQUIT=');
  if (Length(V) = 0) or (Length(V) > 9) then
    exit;
  for J := 1 to Length(V) do
    if (V[J] < '0') or (V[J] > '9') then
      exit;
  Result := StrToInt(V);
end;

// True when the app's in-app updater started this setup (/FROMAPP, /RELAUNCH, or /ONQUIT).
function UpdateRequested(): Boolean;
begin
  Result := HasParam('/FROMAPP') or HasParam('/RELAUNCH') or IsInstallAtQuit();
end;

// True when Setup should reopen Recipe Spellbook after a silent in-app update.
// Never relaunches in /ONQUIT mode.
function IsUpdateRelaunch(): Boolean;
begin
  Result := WizardSilent and HasParam('/RELAUNCH') and (not IsInstallAtQuit());
end;

// Whether Recipe Spellbook from the Microsoft Store is installed for this Windows account:
// Windows keeps a folder for each installed package under its family name.
function StoreCopyInstalled(): Boolean;
begin
  Result := DirExists(ExpandConstant('{localappdata}\Packages\{#StorePackageFamily}'));
end;

// Whether a Recipe Spellbook copy is running in this Windows session.
function AppIsRunning(): Boolean;
begin
  Result := CheckForMutexes('{#AppMutex}');
end;

// True when the app timed out or cancelled waiting for this setup to start and left
// "<log>.cancelled" (windowsCancelMarkerFor, lib/services/app_updater.dart).
function UpdateCancelledByApp(): Boolean;
var
  LogPath: String;
begin
  LogPath := GetParamValue('/LOG=');
  Result := (LogPath <> '') and FileExists(LogPath + '.cancelled');
end;

// Writes "<log>.cancelled" when a /FROMAPP run is cancelled before install.
procedure MarkUpdateCancelled(Why: String);
var
  LogPath: String;
begin
  Log(Why);
  LogPath := GetParamValue('/LOG=');
  if LogPath <> '' then
    SaveStringToFile(LogPath + '.cancelled', Why + #13#10, False);
end;

// Writes "<log>.skipped" (updateSkippedMarkerFor, lib/services/app_updater.dart) when an
// /ONQUIT update defers because the app stayed open or reopened.
procedure MarkInstallAtQuitSkipped(Why: String);
var
  LogPath: String;
begin
  Log(Why);
  LogPath := GetParamValue('/LOG=');
  if LogPath <> '' then
    SaveStringToFile(LogPath + '.skipped', Why + #13#10, False);
end;

// True once process [Pid] exits within [Milliseconds]. A process that cannot be opened is gone.
function ProcessGoneWithin(Pid: Cardinal; Milliseconds: Cardinal): Boolean;
var
  H: THandle;
begin
  H := OpenProcess(SYNCHRONIZE, False, Pid);
  if H = 0 then
  begin
    Result := True;
    exit;
  end;
  Result := WaitForSingleObject(H, Milliseconds) <> WAIT_TIMEOUT;
  CloseHandle(H);
end;

// /ONQUIT: waits up to 60 seconds for the quitting app PID to exit and never closes the app.
// If it stays open or reopens, writes "<log>.skipped" and aborts cleanly.
function InstallAtQuitMayGoOn(): Boolean;
var
  Pid: Cardinal;
begin
  Result := False;
  if UpdateCancelledByApp() then
  begin
    Log('{#AppName} cancelled this update before install: nothing is installed.');
    exit;
  end;
  Pid := InstallAtQuitPid();
  if Pid = 0 then
  begin
    MarkInstallAtQuitSkipped('/ONQUIT names no process id: nothing is installed.');
    exit;
  end;
  if not ProcessGoneWithin(Pid, 60000) then
  begin
    MarkInstallAtQuitSkipped(Format('{#AppName} (process %d) had not quit after a minute: nothing is installed now. The update goes in when it next quits.', [Pid]));
    exit;
  end;
  Log(Format('{#AppName} (process %d) has quit.', [Pid]));
  if AppIsRunning() then
  begin
    MarkInstallAtQuitSkipped('{#AppName} is open again: nothing is installed now. The update goes in when it next quits.');
    exit;
  end;
  Log('{#AppName} quit: installing update without reopening.');
  Result := True;
end;

procedure AddPid(var Pids: TPids; Pid: Cardinal);
var
  N: Integer;
begin
  N := GetArrayLength(Pids);
  SetArrayLength(Pids, N + 1);
  Pids[N] := Pid;
end;

// Finds processes running {app}\recipespellbook.exe via WMI, split into this Windows session
// (Mine) and other sessions (Others). Never matches Store copies or other folders.
function CopiesRunningFromHere(var Mine, Others: TPids): Boolean;
var
  Locator, Service, Found, Item: Variant;
  I, Count: Integer;
  Here, Path: String;
  MySession, Session, Pid: Cardinal;
begin
  Result := False;
  SetArrayLength(Mine, 0);
  SetArrayLength(Others, 0);
  Here := ExpandConstant('{app}\{#AppExe}');
  if not ProcessIdToSessionId(GetCurrentProcessId(), MySession) then
  begin
    Log('The Windows session of this setup could not be read: no copy of {#AppName} is looked for.');
    exit;
  end;
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\CIMV2');
    Found := Service.ExecQuery('SELECT ProcessId, SessionId, ExecutablePath FROM Win32_Process WHERE Name = "{#AppExe}"');
    Count := Found.Count;
    for I := 0 to Count - 1 do
    begin
      Item := Found.ItemIndex(I);
      if not VarIsNull(Item.ExecutablePath) then
      begin
        Path := Item.ExecutablePath;
        if CompareText(Path, Here) = 0 then
        begin
          Pid := Item.ProcessId;
          Session := Item.SessionId;
          if Session = MySession then
            AddPid(Mine, Pid)
          else
            AddPid(Others, Pid);
        end;
      end;
    end;
    Result := True;
  except
    Log('Windows could not be asked which copies of {#AppName} run: ' + GetExceptionMessage);
  end;
end;

procedure EndProcess(Pid: Cardinal);
var
  H: THandle;
begin
  H := OpenProcess(PROCESS_TERMINATE or SYNCHRONIZE, False, Pid);
  if H = 0 then
  begin
    Log(Format('{#AppName} (process %d) could not be opened to end it.', [Pid]));
    exit;
  end;
  if TerminateProcess(H, 1) then
  begin
    WaitForSingleObject(H, 5000);
    Log(Format('{#AppName} (process %d) was ended.', [Pid]));
  end
  else
    Log(Format('{#AppName} (process %d) could not be ended.', [Pid]));
  CloseHandle(H);
end;

// Whether this run may close running copies of Recipe Spellbook. Never closes in /ONQUIT mode,
// when /NOCLOSEAPPLICATIONS is passed without /CLOSEAPPLICATIONS, or when the user chose not to.
function MayCloseTheApp(): Boolean;
begin
  Result := not IsInstallAtQuit();
  if Result and HasParam('/NOCLOSEAPPLICATIONS') and not HasParam('/CLOSEAPPLICATIONS') then
    Result := False;
  if Result and (not WizardSilent) and WizardForm.PreparingNoRadio.Visible and WizardForm.PreparingNoRadio.Checked then
    Result := False;
end;

procedure EndCopiesStillRunning();
var
  Mine, Others: TPids;
  I: Integer;
begin
  if not MayCloseTheApp() then
    exit;
  if not CopiesRunningFromHere(Mine, Others) then
    exit;
  for I := 0 to GetArrayLength(Mine) - 1 do
    EndProcess(Mine[I]);
end;

function EndCopiesOfOtherAccounts(): String;
var
  Mine, Others: TPids;
  I: Integer;
begin
  Result := '';
  if (not IsAdminInstallMode) or (not MayCloseTheApp()) then
    exit;
  if not CopiesRunningFromHere(Mine, Others) then
    exit;
  if GetArrayLength(Others) = 0 then
    exit;
  Log(Format('{#AppName} runs from this folder in %d process(es) of other Windows sessions.', [GetArrayLength(Others)]));
  if WizardSilent then
  begin
    Log('Silent run will not end {#AppName} in another Windows account: nothing is installed.');
    Result := '{#AppName} is open in another Windows account on this PC. Close it there, or sign that account out, then run Setup again.';
    exit;
  end;
  if SuppressibleMsgBox('{#AppName} is open in another Windows account on this PC.' + #13#10#13#10 +
       'To update it, Setup has to end it there before replacing its files.' + #13#10#13#10 +
       'End it there and install?', mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDYES) <> IDYES then
  begin
    Log('The person chose not to end it: nothing is installed.');
    Result := '{#AppName} is open in another Windows account on this PC. Close it there, or sign that account out, then run Setup again.';
    exit;
  end;
  for I := 0 to GetArrayLength(Others) - 1 do
    EndProcess(Others[I]);
end;

procedure InstallBegins();
begin
  if InstallingMutex = 0 then
    InstallingMutex := CreateMutexW(0, False, '{#SetupInstallingMutex}');
end;

procedure InstallIsDone();
begin
  if InstallingMutex <> 0 then
  begin
    CloseHandle(InstallingMutex);
    InstallingMutex := 0;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Mine, Others: TPids;
begin
  Result := '';
  if UpdateRequested() and UpdateCancelledByApp() then
  begin
    Result := '{#AppName} stopped waiting for this update and stayed open: nothing is installed.';
    Log(Result);
    exit;
  end;
  if IsInstallAtQuit() then
  begin
    InstallBegins();
    if AppIsRunning() or
       (CopiesRunningFromHere(Mine, Others) and (GetArrayLength(Mine) + GetArrayLength(Others) > 0)) then
    begin
      InstallIsDone();
      Result := '{#AppName} is open again: nothing is installed now. The update goes in when it next quits.';
      MarkInstallAtQuitSkipped(Result);
    end;
    exit;
  end;
  Result := EndCopiesOfOtherAccounts();
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
    InstallBegins()
  else if CurStep = ssPostInstall then
    InstallIsDone();
end;

procedure CancelButtonClick(CurPageID: Integer; var Cancel, Confirm: Boolean);
begin
  if Cancel and UpdateRequested() and (not IsInstallAtQuit()) then
  begin
    Confirm := False;
    MarkUpdateCancelled('Setup was cancelled before install completed.');
  end;
end;

procedure DeinitializeSetup();
begin
  InstallIsDone();
end;

// Interactive installs check for an existing Microsoft Store copy (which shares the recipe
// database in Documents) and offer to open it instead.
// In-app updates (/FROMAPP) skip that prompt, honor <log>.cancelled, and either wait for the
// quitting PID (/ONQUIT=<pid>, writing <log>.skipped if still open or reopened) or wait up to
// 30 seconds for the running copy to exit cleanly before installing.
function InitializeSetup(): Boolean;
var
  ResultCode: Integer;
  Waited: Integer;
begin
  if (not UpdateRequested()) and (not WizardSilent) and StoreCopyInstalled() then
  begin
    if SuppressibleMsgBox(CustomMessage('StoreCopyFound'), mbConfirmation, MB_YESNO, IDYES) = IDNO then
    begin
      Exec(ExpandConstant('{win}\explorer.exe'), '{#StoreAppTarget}', '', SW_SHOWNORMAL, ewNoWait, ResultCode);
      Result := False;
      exit;
    end;
  end;

  if UpdateRequested() and IsInstallAtQuit() then
  begin
    Result := InstallAtQuitMayGoOn();
    if Result then
      Sleep(400);
    exit;
  end;

  if UpdateRequested() then
  begin
    if UpdateCancelledByApp() then
    begin
      Log('{#AppName} stopped waiting for this update and stayed open: nothing is installed.');
      Result := False;
      exit;
    end;
    Waited := 0;
    while AppIsRunning() and (Waited < 120) and (not UpdateCancelledByApp()) do
    begin
      Sleep(250);
      Waited := Waited + 1;
    end;
    if UpdateCancelledByApp() then
    begin
      Log('{#AppName} stopped waiting for this update and stayed open: nothing is installed.');
      Result := False;
      exit;
    end;
  end;

  Result := True;
end;
