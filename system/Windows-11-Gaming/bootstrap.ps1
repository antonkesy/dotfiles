# irm https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Windows-11-Gaming/bootstrap.ps1 | iex
Set-StrictMode -Version 1.0
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$PACKAGES = @(
	# runtimes first, so the apps below find them
	'Microsoft.DotNet.DesktopRuntime.10',
	'Microsoft.DotNet.DesktopRuntime.8',
	'Microsoft.VCRedist.2015+.x64',
	'Microsoft.VCRedist.2015+.x86',
	'Microsoft.EdgeWebView2Runtime',
	# older games and launchers still link these
	'Microsoft.VCRedist.2013.x64',
	'Microsoft.VCRedist.2013.x86',
	'Microsoft.DirectX',
	'Microsoft.XNARedist',

	'Microsoft.PowerShell',
	'7zip.7zip',
	'Microsoft.PowerToys',
	'Google.Chrome',
	'Valve.Steam',
	'EpicGames.EpicGamesLauncher',
	'Ubisoft.Connect',
	'RockstarGames.Launcher',
	'Discord.Discord',
	'Alacritty.Alacritty',
	'Microsoft.VisualStudioCode',
	'Logitech.GHUB',
	'Tailscale.Tailscale'
)
# fanatec ships nothing to winget; current link on https://www.fanatec.com/us/en/s/download-apps-driver
$FANATEC_URL = if ($env:FANATEC_URL) { $env:FANATEC_URL } else { 'https://www3.corsair.com/Files/Fanatec/App/FanatecAppInstaller_v1_5_4_2.zip' }
# lab's address reservation on the tp-link (lan.address in antonkesy/home-server settings.nix)
$PIHOLE = if ($env:PIHOLE) { $env:PIHOLE } else { '192.168.0.29' }

$ME = [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not ([Security.Principal.WindowsPrincipal]$ME).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
	throw 'run this from an elevated powershell.'
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
	Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
	Install-Module -Name Microsoft.WinGet.Client -Repository PSGallery -Scope AllUsers -Force
	Repair-WinGetPackageManager -Latest -Force
}
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
	throw 'winget is still missing: install App Installer from the Microsoft Store and re-run.'
}

foreach ($id in $PACKAGES) {
	winget list --exact --id $id --accept-source-agreements | Out-Null
	if ($LASTEXITCODE -eq 0) { continue }
	winget install --exact --id $id --source winget --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
	# 0x8a150062: installed, needs the reboot to finish
	if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335134) {
		throw "winget install $id failed ($LASTEXITCODE)"
	}
}

# shared config + theme mirror the linux ~/.config layout, so their imports resolve as-is;
# alacritty only reads %APPDATA%\alacritty on windows, which layers the windows overrides on top
# theme pinned to the home/.config/alacritty/themes submodule commit
$ALACRITTY_FILES = @{
	'https://raw.githubusercontent.com/antonkesy/dotfiles/main/home/.config/alacritty/alacritty.toml' = Join-Path $HOME '.config\alacritty\alacritty.toml'
	'https://raw.githubusercontent.com/alacritty/alacritty-theme/f82c742634b5e840731dd7c609e95231917681a5/themes/iterm.toml' = Join-Path $HOME '.config\alacritty\themes\themes\iterm.toml'
}
foreach ($url in $ALACRITTY_FILES.Keys) {
	$dest = $ALACRITTY_FILES[$url]
	New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
	Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
}
New-Item -ItemType Directory -Path (Join-Path $env:APPDATA 'alacritty') -Force | Out-Null
# WriteAllText: windows powershell Set-Content -Encoding UTF8 would prepend a BOM
[IO.File]::WriteAllText((Join-Path $env:APPDATA 'alacritty\alacritty.toml'), @'
[general]
import = ["~/.config/alacritty/alacritty.toml"]

[window]
decorations = "Full"
'@)

$UNINSTALL = @(
	'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
	'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
	'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
if (-not (Get-ItemProperty $UNINSTALL -ErrorAction SilentlyContinue | Where-Object DisplayName -like '*Fanatec*')) {
	$zip = Join-Path $env:TEMP 'fanatec-app.zip'
	$dir = Join-Path $env:TEMP 'fanatec-app'
	Invoke-WebRequest -Uri $FANATEC_URL -OutFile $zip -UseBasicParsing
	Expand-Archive -Path $zip -DestinationPath $dir -Force
	$installer = Get-ChildItem $dir -Recurse -Include '*.exe', '*.msi' | Select-Object -First 1
	if (-not $installer) { throw "no installer in $FANATEC_URL" }
	if ((Get-AuthenticodeSignature $installer.FullName).Status -ne 'Valid') {
		throw "$($installer.FullName) is not signed: install the fanatec app by hand."
	}
	Write-Host 'the fanatec installer is interactive: click through it.'
	Start-Process -FilePath $installer.FullName -Wait
}

# pi-hole on lab (antonkesy/home-server) for every lookup: ad blocking, and the *.antonkesy.de
# names, which public dns does not know. last, so the downloads above still use the old dns.
# a dead address would leave the box without any dns, so ask pi-hole first
try {
	Resolve-DnsName -Name 'lab.antonkesy.de' -Server $PIHOLE -Type A -DnsOnly -QuickTimeout -ErrorAction Stop | Out-Null
} catch {
	throw "pi-hole at $PIHOLE does not resolve lab.antonkesy.de, dns left unchanged: $_"
}
foreach ($adapter in Get-NetAdapter -Physical | Where-Object Status -eq 'Up') {
	Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses $PIHOLE
	# the router may also hand out an ipv6 dns server, over dhcpv6 and router
	# advertisements, and windows asks that one first
	netsh interface ipv6 set dnsservers name=$($adapter.ifIndex) source=static address=none validate=no | Out-Null
	if ($LASTEXITCODE -ne 0) { throw "clearing the ipv6 dns on $($adapter.Name) failed ($LASTEXITCODE)" }
	netsh interface ipv6 set interface $($adapter.ifIndex) rabaseddnsconfig=disabled | Out-Null
	if ($LASTEXITCODE -ne 0) { throw "ignoring router-advertised dns on $($adapter.Name) failed ($LASTEXITCODE)" }
}
Clear-DnsClientCache

Write-Host 'Done. Reboot.'
