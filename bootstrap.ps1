#!/usr/bin/env pwsh
# Takes a fresh Windows machine to this full setup. Run once, elevated.
# After it finishes, use .\rebuild.ps1 for every later change.
# The Windows counterpart of kunchenguid/dotfiles bootstrap.sh.

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$DIR = $PSScriptRoot

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

Write-Host "==> Step 1: Developer Mode (needed for unprivileged file symlinks)"
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'
$current = (Get-ItemProperty -Path $key -Name AllowDevelopmentWithoutDevLicense -ErrorAction SilentlyContinue).AllowDevelopmentWithoutDevLicense
if ($current -eq 1) {
    Write-Host "    already on, skipping"
}
elseif (-not $isAdmin) {
    Write-Host "    Developer Mode is off and this shell is not elevated." -ForegroundColor Red
    Write-Host "    Re-run this script from an elevated PowerShell, or turn it on in" -ForegroundColor Red
    Write-Host "    Settings > System > For developers > Developer Mode." -ForegroundColor Red
    exit 1
}
else {
    New-Item -Path $key -Force | Out-Null
    Set-ItemProperty -Path $key -Name AllowDevelopmentWithoutDevLicense -Value 1 -Type DWord
    Write-Host "    enabled"
}

Write-Host "==> Step 2: prerequisites"
foreach ($t in @('git', 'winget', 'node', 'npm', 'gh')) {
    if (Get-Command $t -ErrorAction SilentlyContinue) { Write-Host "    ok    $t" -ForegroundColor DarkGray }
    else { Write-Host "    MISS  $t - install it before continuing" -ForegroundColor Red; exit 1 }
}

Write-Host "==> Step 3: PATH"
$binDir = Join-Path $HOME '.local\bin'
New-Item -ItemType Directory -Force -Path $binDir | Out-Null
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath -notlike "*$binDir*") {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$binDir", 'User')
    Write-Host "    added $binDir to the user PATH"
}
else { Write-Host "    ok    $binDir already on PATH" -ForegroundColor DarkGray }

Write-Host "==> Step 4: packages and links"
& (Join-Path $DIR 'rebuild.ps1') -Packages

Write-Host "==> Done. Open a new terminal, then use .\rebuild.ps1 for future changes."
