; Windows installer (Inno Setup 6): ISCC.exe /DAppVersion=<version> /DSource=<dir with the exe and libmpv-2.dll> setup.iss
; Per user, without admin rights: the in-app updater (src/update.rs) swaps files in the install folder, which Program Files would refuse.

#define Exe "stremflix-rs.exe"

[Setup]
; Identifies the install across versions: never change it.
AppId={{CA69BDF7-AF35-4873-80B8-4D2F8955633E}
AppName=Stremflix-rs
AppVersion={#AppVersion}
AppPublisher=theoneand33
AppPublisherURL=https://github.com/theoneand33/stremflix-rs
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\Stremflix-rs
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; "force": with minimize-to-tray on, a polite close only hides the window and the exe stays in use.
CloseApplications=force
SetupIconFile=..\..\assets\favicon.ico
UninstallDisplayIcon={app}\stremflix-rs.ico
UninstallDisplayName=Stremflix-rs
WizardStyle=modern
SolidCompression=yes
OutputBaseFilename=stremflix-rs-setup

[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; ignoreversion: the exe and the dll must always come from the same build, also over a newer self-updated install.
Source: "{#Source}\{#Exe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Source}\libmpv-2.dll"; DestDir: "{app}"; Flags: ignoreversion
; The exe has no embedded icon, so the shortcuts need one.
Source: "..\..\assets\favicon.ico"; DestDir: "{app}"; DestName: "stremflix-rs.ico"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Stremflix-rs"; Filename: "{app}\{#Exe}"; IconFilename: "{app}\stremflix-rs.ico"
Name: "{autodesktop}\Stremflix-rs"; Filename: "{app}\{#Exe}"; IconFilename: "{app}\stremflix-rs.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\{#Exe}"; Description: "{cm:LaunchProgram,Stremflix-rs}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Leftovers of the in-app updater.
Type: files; Name: "{app}\{#Exe}.old"
Type: files; Name: "{app}\libmpv-2.dll.old"
Type: filesandordirs; Name: "{app}\.stremflix-rs-update"

[Code]
{ A running exe can't be opened for writing. }
function InUse(Path: String): Boolean;
var
  F: TFileStream;
begin
  Result := False;
  if not FileExists(Path) then
    Exit;
  try
    F := TFileStream.Create(Path, fmOpenReadWrite);
    F.Free;
  except
    Result := True;
  end;
end;

{ The uninstaller doesn't close the app itself and would leave the running files behind. }
function InitializeUninstall(): Boolean;
begin
  Result := True;
  while Result and InUse(ExpandConstant('{app}\{#Exe}')) do
    Result := SuppressibleMsgBox('Stremflix-rs is running. Quit it (also from the tray icon), then retry.', mbError, MB_RETRYCANCEL, IDCANCEL) = IDRETRY;
end;

{ The app registers stremio:// links at start (src/instance.rs); drop the registration if it points at this install. }
procedure CurUninstallStepChanged(Step: TUninstallStep);
var
  Cmd: String;
begin
  if (Step = usPostUninstall)
    and RegQueryStringValue(HKCU, 'Software\Classes\stremio\shell\open\command', '', Cmd)
    and (Pos(Lowercase(ExpandConstant('{app}\{#Exe}')), Lowercase(Cmd)) > 0) then
    RegDeleteKeyIncludingSubkeys(HKCU, 'Software\Classes\stremio');
end;
