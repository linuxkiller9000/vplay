; Inno Setup script for vplay. Build: iscc /DAppVersion=0.1.6 packaging\vplay.iss (run from repo root)
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#define Root SourcePath + ".."

[Setup]
AppId={{6B1D4E0A-7C0F-4C2B-9E55-76706C617900}
AppName=vplay
AppVersion={#AppVersion}
AppPublisher=linuxkiller9000
AppPublisherURL=https://github.com/linuxkiller9000/vplay
DefaultDirName={autopf}\vplay
DefaultGroupName=vplay
DisableProgramGroupPage=yes
LicenseFile={#Root}\LICENSE
OutputDir={#Root}
OutputBaseFilename=vplay-windows-x64-setup
SetupIconFile={#Root}\packaging\vplay.ico
UninstallDisplayIcon={app}\vplay.exe
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#Root}\dist\vplay\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\vplay"; Filename: "{app}\vplay.exe"
Name: "{group}\Uninstall vplay"; Filename: "{uninstallexe}"
Name: "{autodesktop}\vplay"; Filename: "{app}\vplay.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\vplay.exe"; Description: "Launch vplay"; Flags: nowait postinstall skipifsilent
