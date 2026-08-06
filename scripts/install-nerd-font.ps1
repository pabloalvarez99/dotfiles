#!/usr/bin/env pwsh
# Install a Nerd Font from the ryanoasis/nerd-fonts releases.
# winget has no Hack Nerd Font package, so this is the supported path.
# Installs per-user (no elevation needed): the .ttf files land in the user font
# directory and each one gets a registry value so Windows picks them up.

[CmdletBinding()]
param(
    [string]$Font = 'Hack',
    [string]$Family = 'Hack Nerd Font'
)

$ErrorActionPreference = 'Stop'

$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$regPath = 'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'

if (Get-ChildItem $fontDir -Filter "$($Font)NerdFont-*.ttf" -ErrorAction SilentlyContinue) {
    Write-Host "    ok    $Family" -ForegroundColor DarkGray
    return
}

Write-Host "    get   $Family (ryanoasis/nerd-fonts)" -ForegroundColor Green
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
    gh release download --repo ryanoasis/nerd-fonts --pattern "$Font.zip" --dir $tmp
    Expand-Archive -Path (Join-Path $tmp "$Font.zip") -DestinationPath $tmp -Force

    New-Item -ItemType Directory -Force -Path $fontDir | Out-Null
    New-Item -Path $regPath -Force | Out-Null

    $installed = 0
    foreach ($ttf in Get-ChildItem $tmp -Recurse -Filter '*.ttf') {
        $dest = Join-Path $fontDir $ttf.Name
        Copy-Item $ttf.FullName $dest -Force
        # The registry name is what the font picker shows; Windows wants the
        # " (TrueType)" suffix for TTFs.
        $name = [System.IO.Path]::GetFileNameWithoutExtension($ttf.Name)
        New-ItemProperty -Path $regPath -Name "$name (TrueType)" -Value $dest -PropertyType String -Force | Out-Null
        $installed++
    }
    Write-Host "    done  $installed font files installed to $fontDir" -ForegroundColor Green
    Write-Host "          Log out and back in if an already-running app cannot see the family yet." -ForegroundColor DarkGray
}
finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
