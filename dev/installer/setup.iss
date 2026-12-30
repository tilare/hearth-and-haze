; The installer everybody gets, made by dev/installer.sh. It brings the launcher only, which then fetches the newest
; game, so it stays small and never goes out of date. For one user, never as administrator: the launcher has to be
; able to write where it stands. Given from outside: Version, App (folder with the launcher), Out, Art.
#define Name "Hearth & Haze"
#define Launcher "Hearth & Haze Launcher.exe"
; The folder all games of the studio share. Every installer of theirs has to spell it the same way.
#define Studio "Zaltware"

[Setup]
; Never change this: Windows knows an installed game by it.
AppId={{7B1C5E0A-3D0F-4B7E-9C55-6E1F0A2D8C41}
AppName={#Name}
AppVersion={#Version}
AppVerName={#Name}
AppPublisher=Zaltware
AppPublisherURL=https://tilare.github.io/hearth-and-haze-site/
VersionInfoVersion={#Version}
VersionInfoDescription=Hearth & Haze Setup
VersionInfoProductName={#Name}
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\{#Studio}\{#Name}
; InStudio() below does it, since Windows would add only the last of the two folders
AppendDefaultDirName=no
AlwaysShowDirOnReadyPage=yes
DirExistsWarning=no
DisableWelcomePage=no
DisableDirPage=no
DisableProgramGroupPage=yes
; Room for the game, which the launcher fetches: once packed, once unpacked
ExtraDiskSpaceRequired=1700000000
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern dark
WizardImageFile={#Art}\side.png
WizardSmallImageFile={#Art}\small.png
SetupIconFile={#Art}\icon.ico
UninstallDisplayIcon={app}\{#Launcher}
UninstallDisplayName={#Name}
CloseApplications=yes
RestartApplications=no
SetupMutex=HearthAndHazeSetup
OutputDir={#Out}
OutputBaseFilename=Hearth-and-Haze-Setup

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Messages]
WelcomeLabel1=Welcome to the tower
WelcomeLabel2=A tower, a pipe, and no particular plans.%n%nThis puts the launcher on your computer. The launcher then downloads the game, about 600 MB, and keeps it up to date.
WizardSelectTasks=Shortcuts
SelectTasksDesc=How would you like to find the way back?
SelectTasksLabel2=Choose what you want, then click Next.
SelectDirLabel3=Pick any place you like. The game gets a folder of its own there, inside one called {#Studio}.
FinishedHeadingLabel=The door is open
FinishedLabel=The launcher is ready. Press Install in it to download the game.
FinishedLabelNoIcons=The launcher is ready. Press Install in it to download the game.

[Tasks]
Name: "desktop"; Description: "An icon on the desktop"
Name: "start"; Description: "An entry in the Start menu"

[Files]
Source: "{#App}\{#Launcher}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userdesktop}\{#Name}"; Filename: "{app}\{#Launcher}"; WorkingDir: "{app}"; Tasks: desktop
Name: "{userprograms}\{#Name}"; Filename: "{app}\{#Launcher}"; WorkingDir: "{app}"; Tasks: start

[Run]
Filename: "{app}\{#Launcher}"; WorkingDir: "{app}"; Description: "Open the launcher"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Only what the launcher put there, by name: whoever chose a folder with other things in it keeps those.
Type: filesandordirs; Name: "{app}\game"
Type: filesandordirs; Name: "{app}\update"
Type: filesandordirs; Name: "{userappdata}\Hearth & Haze Launcher"
Type: dirifempty; Name: "{app}"

[Code]
{ Whatever is picked becomes <picked>\Zaltware\Hearth & Haze, without doubling what is there already. A folder that has
  the launcher in it stays as it is, so whoever installed before that rule keeps their place. }
function InStudio(Folder: String): String;
begin
  Result := RemoveBackslashUnlessRoot(Trim(Folder));
  if (Result = '') or FileExists(AddBackslash(Result) + '{#Launcher}') then
    Exit;
  if CompareText(ExtractFileName(Result), '{#Name}') = 0 then
    Result := RemoveBackslashUnlessRoot(ExtractFileDir(Result));
  if CompareText(ExtractFileName(Result), '{#Studio}') <> 0 then
    Result := AddBackslash(Result) + '{#Studio}';
  Result := AddBackslash(Result) + '{#Name}';
end;

procedure BrowseClick(Sender: TObject);
var
  Folder: String;
begin
  Folder := WizardForm.DirEdit.Text;
  if BrowseForFolder(SetupMessage(msgBrowseDialogLabel), Folder, True) then
    WizardForm.DirEdit.Text := InStudio(Folder);
end;

procedure InitializeWizard();
begin
  WizardForm.DirBrowseButton.OnClick := @BrowseClick;
end;

function CanWrite(Folder: String): Boolean;
var
  Existing, Trial: String;
begin
  { The nearest folder that is there already decides }
  Existing := RemoveBackslashUnlessRoot(Folder);
  while not DirExists(Existing) and (Length(ExtractFileDir(Existing)) < Length(Existing)) do
    Existing := ExtractFileDir(Existing);
  Trial := AddBackslash(Existing) + 'hearth_and_haze_trial.tmp';
  Result := SaveStringToFile(Trial, 'x', False);
  if Result then
    DeleteFile(Trial);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  { Typed by hand it is added here, and the last page shows it }
  if CurPageID = wpSelectDir then
    WizardForm.DirEdit.Text := InStudio(WizardForm.DirEdit.Text);
  if (CurPageID = wpSelectDir) and not CanWrite(WizardDirValue) then
  begin
    MsgBox('Windows protects this folder, and the launcher could not update the game in it.' + #13#10#13#10 + 'Please choose another one, for example in your own folders or on another drive.', mbError, MB_OK);
    Result := False;
  end;
end;

function IsHeld(FileName: String): Boolean;
var
  Stream: TFileStream;
begin
  Result := False;
  if FileExists(FileName) then
  try
    { Windows lets nobody write into a program that runs }
    Stream := TFileStream.Create(FileName, fmOpenReadWrite);
    Stream.Free;
  except
    Result := True;
  end;
end;

{ A virus scanner holds a new file for about a second as well, so only what is held for longer runs }
function IsRunning(FileName: String): Boolean;
var
  Tries: Integer;
begin
  Result := IsHeld(FileName);
  for Tries := 1 to 12 do
    if Result then
    begin
      Sleep(250);
      Result := IsHeld(FileName);
    end;
end;

function InitializeUninstall(): Boolean;
begin
  Result := True;
  while Result and (IsRunning(ExpandConstant('{app}\{#Launcher}')) or IsRunning(ExpandConstant('{app}\game\Hearth & Haze.exe'))) do
    Result := SuppressibleMsgBox('Please close the game and the launcher first.', mbError, MB_RETRYCANCEL, IDCANCEL) = IDRETRY;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Saves, Studio: String;
begin
  { Goes only when it is empty, so other games in it are safe }
  Studio := ExtractFileDir(ExpandConstant('{app}'));
  if (CurUninstallStep = usPostUninstall) and (CompareText(ExtractFileName(Studio), '{#Studio}') = 0) then
    RemoveDir(Studio);
  Saves := ExpandConstant('{userappdata}\Hearth & Haze');
  if (CurUninstallStep = usPostUninstall) and DirExists(Saves) then
    if SuppressibleMsgBox('Do you want to delete your save as well: the Grimoire, the plant, your settings and everything else you left in the tower?' + #13#10#13#10 + 'With No, everything will be where you left it, should you ever come back.', mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES then
      DelTree(Saves, True, True, True);
end;
