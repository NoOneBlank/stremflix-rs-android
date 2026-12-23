# Builds the installer around a stand-in app and checks install, upgrade over a running app, and uninstall.
# Usage: test-setup.ps1 <any long-running exe>. Installs for the current user, so run it on a throwaway machine (CI).
param([Parameter(Mandatory)][string]$StandIn)
$ErrorActionPreference = 'Stop'

$work = Join-Path ([IO.Path]::GetTempPath()) 'stremflix-rs-setup-test'
$app = "$env:LOCALAPPDATA\Programs\Stremflix-rs"
$exe = "$app\stremflix-rs.exe"
$scheme = 'HKCU:\Software\Classes\stremio'
$shortcut = "$([Environment]::GetFolderPath('Programs'))\Stremflix-rs.lnk"

function Check($ok, $what) { if (-not $ok) { throw "FAILED: $what" }; "ok: $what" }
function Run($file) { (Start-Process $file '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait -PassThru).ExitCode }

New-Item -ItemType Directory -Force $work | Out-Null
Copy-Item $StandIn "$work\stremflix-rs.exe"
Set-Content "$work\libmpv-2.dll" 'stand-in'
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" /Q /DAppVersion=0.0.0 "/DSource=$work" "/O$work" "$PSScriptRoot\setup.iss"
Check ($LASTEXITCODE -eq 0) 'installer compiles'
$setup = "$work\stremflix-rs-setup.exe"

Check ((Run $setup) -eq 0) 'installs'
Check ((Test-Path $exe) -and (Test-Path "$app\libmpv-2.dll") -and (Test-Path $shortcut)) 'exe, libmpv and Start menu shortcut are there'

$running = Start-Process $exe -PassThru
Start-Sleep 2
Check (-not $running.HasExited) 'stand-in app runs'
Check ((Run "$app\unins000.exe") -ne 0 -and (Test-Path $exe)) 'uninstall refuses while the app runs'
Check ((Run $setup) -eq 0 -and $running.WaitForExit(5000)) 'upgrade closes the running app'

# What the app itself leaves behind: its link registration and updater leftovers.
New-Item -Force "$scheme\shell\open\command" -Value "`"$exe`" `"%1`"" | Out-Null
Set-Content "$exe.old" ''
Check ((Run "$app\unins000.exe") -eq 0) 'uninstalls'
Check (-not (Test-Path $app) -and -not (Test-Path $shortcut) -and -not (Test-Path $scheme)) 'uninstall leaves nothing behind'
