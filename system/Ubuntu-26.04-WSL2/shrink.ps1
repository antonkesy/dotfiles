# Compact the ext4.vhdx of every registered WSL distro.
# Run `make shrink` inside each distro first so freed blocks are trimmed.
# Needs an elevated PowerShell. Uses Optimize-VHD (Hyper-V module) when
# present, otherwise falls back to diskpart (Windows Home).
Set-StrictMode -Version 1.0
$ErrorActionPreference = 'Stop'

$ME = [Security.Principal.WindowsIdentity]::GetCurrent()
if (-not ([Security.Principal.WindowsPrincipal]$ME).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
	throw 'run this from an elevated powershell.'
}

$LXSS = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
$disks = @(Get-ChildItem $LXSS -ErrorAction SilentlyContinue | ForEach-Object {
		$p = Get-ItemProperty $_.PSPath
		if (-not $p.BasePath) { return }
		$vhd = Join-Path ($p.BasePath -replace '^\\\\\?\\', '') 'ext4.vhdx'
		if (Test-Path -LiteralPath $vhd) {
			[pscustomobject]@{ Name = $p.DistributionName; Path = $vhd }
		}
	})

if (-not $disks) {
	Write-Host 'no WSL ext4.vhdx found.'
	return
}

Write-Host 'shutting down WSL'
wsl.exe --shutdown

$useHyperV = [bool](Get-Command Optimize-VHD -ErrorAction SilentlyContinue)
foreach ($d in $disks) {
	$before = (Get-Item -LiteralPath $d.Path).Length
	Write-Host "==> $($d.Name): $($d.Path)"
	try {
		if ($useHyperV) {
			Optimize-VHD -Path $d.Path -Mode Full
		}
		else {
			$script = Join-Path $env:TEMP 'wsl-shrink.diskpart'
			@(
				"select vdisk file=`"$($d.Path)`""
				'attach vdisk readonly'
				'compact vdisk'
				'detach vdisk'
			) | Set-Content -LiteralPath $script -Encoding ascii
			diskpart.exe /s $script | Out-Host
			$rc = $LASTEXITCODE
			Remove-Item -LiteralPath $script
			if ($rc -ne 0) { throw "diskpart exited $rc" }
		}
		$after = (Get-Item -LiteralPath $d.Path).Length
		Write-Host ('    {0:N2} GB -> {1:N2} GB' -f ($before / 1GB), ($after / 1GB))
	}
	catch {
		Write-Warning "$($d.Name): $_"
	}
}
