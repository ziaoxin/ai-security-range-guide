<#
.SYNOPSIS
Create a dedicated WSL Ubuntu instance from C:\WSL\ubuntu-26.04-wsl-amd64.wsl,
provision the AI security range toolchain, and capture the Day 1 baseline.
Idempotent: an existing distro with the same name is reused, not replaced.
#>
[CmdletBinding()]
param(
    [string]$DistroName = 'AISecRange-Ubuntu26',
    [string]$ImagePath = 'C:\WSL\ubuntu-26.04-wsl-amd64.wsl',
    [string]$InstallLocation = 'C:\WSL\AISecRange-Ubuntu26'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$reportDir = Join-Path $projectRoot 'reports\day01'
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null

if (-not (Test-Path -LiteralPath $ImagePath)) {
    throw "Image not found: $ImagePath"
}

$existing = @(wsl.exe --list --quiet | ForEach-Object { $_ -replace "`0", '' }).Where({ $_ -and $_.Trim() })
if ($existing -contains $DistroName) {
    Write-Host "Distro already exists, reusing: $DistroName"
} else {
    Write-Host "Importing $ImagePath as $DistroName at $InstallLocation"
    & wsl.exe --install --from-file $ImagePath --name $DistroName --location $InstallLocation --no-launch
    if ($LASTEXITCODE -ne 0) { throw "wsl import failed with exit code $LASTEXITCODE" }
}

& wsl.exe --manage $DistroName --set-default-user root | Out-Null

# Copy provisioning script into the distro through stdin (no Windows path quoting).
$provision = (Get-Content -Raw -Encoding utf8 (Join-Path $PSScriptRoot 'provision-ubuntu.sh')) -replace "`r`n", "`n"
$provision | & wsl.exe -d $DistroName -u root -- tee /root/provision-ubuntu.sh | Out-Null
& wsl.exe -d $DistroName -u root -- chmod +x /root/provision-ubuntu.sh | Out-Null

Write-Host "Provisioning $DistroName (log: $reportDir\provision.log)"
& wsl.exe -d $DistroName -u root -- bash /root/provision-ubuntu.sh 2>&1 |
    Tee-Object -FilePath (Join-Path $reportDir 'provision.log')

& wsl.exe --manage $DistroName --set-default-user ranger | Out-Null

# Copy Day 1 scripts into the instance and run them inside WSL.
$remoteDir = '/home/ranger/ai-pentest'
& wsl.exe -d $DistroName -u root -- mkdir -p "$remoteDir/scripts" "$remoteDir/reports/day01" | Out-Null
foreach ($name in @('env_check.py', 'probe_targets.py')) {
    $content = (Get-Content -Raw -Encoding utf8 (Join-Path $PSScriptRoot $name)) -replace "`r`n", "`n"
    $content | & wsl.exe -d $DistroName -u root -- tee "$remoteDir/scripts/$name" | Out-Null
}
& wsl.exe -d $DistroName -u root -- chown -R ranger:ranger "$remoteDir" | Out-Null

$python = "$remoteDir/.venv/bin/python"
Write-Host "Capturing environment baseline..."
& wsl.exe -d $DistroName -u ranger -- $python "$remoteDir/scripts/env_check.py" $DistroName 2>&1 |
    Tee-Object -FilePath (Join-Path $reportDir 'env_check_console.log')

Write-Host "Probing online targets..."
& wsl.exe -d $DistroName -u ranger -- $python "$remoteDir/scripts/probe_targets.py" 2>&1 |
    Tee-Object -FilePath (Join-Path $reportDir 'target_probe_console.log')

function Copy-FromWslToWindows {
    param([string]$Remote, [string]$Local)
    $lines = @(& wsl.exe -d $DistroName -u ranger -- cat $Remote)
    $text = ($lines -join "`n") + "`n"
    [System.IO.File]::WriteAllText($Local, $text, [System.Text.UTF8Encoding]::new($false))
}
Copy-FromWslToWindows "$remoteDir/reports/env_baseline.json" (Join-Path $projectRoot 'reports\env_baseline.json')
Copy-FromWslToWindows "$remoteDir/reports/day01/target_probe.json" (Join-Path $reportDir 'target_probe.json')

Write-Host "Done. Distro: $DistroName"
