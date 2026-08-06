#!/usr/bin/env pwsh
# Reapply this dotfiles repo onto the current machine.
# Idempotent: run it as often as you like, a second run is a no-op.
# The Windows counterpart of kunchenguid/dotfiles rebuild.sh.
#
#   .\rebuild.ps1              links only
#   .\rebuild.ps1 -Packages    links, then install anything missing from packages.psd1
#   .\rebuild.ps1 -Prune       also report npm globals that are not in the manifest
#   .\rebuild.ps1 -Fallback    use hardlinks where symlinks are refused (see below)
#
# Developer Mode off means single-file symlinks are refused. -Fallback keeps going
# with hardlinks so the rest of the setup lands, but a hardlink is a second name for
# the same bytes, not a pointer: any program that REPLACES the file instead of
# editing it in place (Claude Code rewriting settings.json, git checking out
# AGENTS.md) silently detaches the two copies. Treat it as temporary and re-run
# without -Fallback once Developer Mode is on.

[CmdletBinding()]
param(
    [switch]$Packages,
    [switch]$Prune,
    [switch]$Fallback
)

$script:Degraded = @()

$ErrorActionPreference = 'Stop'
$DIR = $PSScriptRoot

function Expand-Token([string]$path) {
    $path.
        Replace('<HOME>', $HOME).
        Replace('<LOCALAPPDATA>', $env:LOCALAPPDATA).
        Replace('<APPDATA>', $env:APPDATA).
        Replace('<PSPROFILE>', $PROFILE)
}

$script:BackupDir = $null
function Get-BackupDir {
    if (-not $script:BackupDir) {
        $script:BackupDir = Join-Path 'C:\dev\backup' ("dotfiles-displaced-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
        New-Item -ItemType Directory -Force -Path $script:BackupDir | Out-Null
    }
    $script:BackupDir
}

function Remove-LinkOnly([string]$path) {
    # Never recurse: on a junction that would follow the reparse point and
    # delete the real files on the other side.
    $item = Get-Item -LiteralPath $path -Force
    if ($item.PSIsContainer) { [System.IO.Directory]::Delete($path, $false) }
    else { [System.IO.File]::Delete($path) }
}

function Set-Link {
    param([string]$Source, [string]$Target, [string]$Type)

    $src = Join-Path $DIR $Source
    if (-not (Test-Path -LiteralPath $src)) {
        Write-Host "    SKIP  $Target (source missing: $Source)" -ForegroundColor DarkYellow
        return
    }
    $src = (Resolve-Path -LiteralPath $src).Path

    $parent = Split-Path -Parent $Target
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }

    if (Test-Path -LiteralPath $Target) {
        $existing = Get-Item -LiteralPath $Target -Force
        if ($existing.LinkType) {
            # A hardlink left behind by an earlier -Fallback run is never "already
            # correct" when a symlink was asked for: replace it so it gets upgraded.
            $degradedStandIn = ($existing.LinkType -eq 'HardLink' -and $Type -eq 'SymbolicLink')
            $current = @($existing.Target)[0]
            if (-not $degradedStandIn -and $current -and ($current.TrimEnd('\') -ieq $src.TrimEnd('\'))) {
                Write-Host "    ok    $Target" -ForegroundColor DarkGray
                return
            }
            Remove-LinkOnly $Target
        }
        else {
            # A real file or directory is in the way. Never delete it, move it.
            $backup = Get-BackupDir
            $leaf = Split-Path -Leaf $Target
            $dest = Join-Path $backup $leaf
            $n = 1
            while (Test-Path -LiteralPath $dest) { $dest = Join-Path $backup "$leaf.$n"; $n++ }
            Move-Item -LiteralPath $Target -Destination $dest -Force
            Write-Host "    moved $Target -> $dest" -ForegroundColor Yellow
        }
    }

    try {
        New-Item -ItemType $Type -Path $Target -Target $src -Force | Out-Null
        Write-Host "    link  $Target -> $Source" -ForegroundColor Green
    }
    catch {
        if ($Type -ne 'SymbolicLink' -or -not $Fallback) {
            Write-Host "    FAIL  $Target" -ForegroundColor Red
            Write-Host "          File symlinks need Developer Mode. Run bootstrap.ps1 elevated once," -ForegroundColor Red
            Write-Host "          or re-run with -Fallback to use hardlinks in the meantime." -ForegroundColor Red
            throw
        }
        New-Item -ItemType HardLink -Path $Target -Target $src -Force | Out-Null
        $script:Degraded += $Target
        Write-Host "    hard  $Target -> $Source (hardlink, not a symlink)" -ForegroundColor Yellow
    }
}

Write-Host "==> dotfiles: $DIR"

# Stable path, so nothing depends on where this repo was cloned.
$stable = Join-Path $HOME '.dotfiles'
Set-Link -Source '.' -Target $stable -Type 'Junction'

Write-Host "==> links"
$linkData = Import-PowerShellDataFile (Join-Path $DIR 'links.psd1')
foreach ($l in $linkData.Links) {
    Set-Link -Source $l.Source -Target (Expand-Token $l.Target) -Type $l.Type
}

if ($Packages) {
    $pkg = Import-PowerShellDataFile (Join-Path $DIR 'packages.psd1')

    Write-Host "==> winget"
    foreach ($id in $pkg.Winget) {
        $installed = winget list --id $id --exact 2>$null | Select-String -SimpleMatch $id
        if ($installed) { Write-Host "    ok    $id" -ForegroundColor DarkGray; continue }
        Write-Host "    get   $id" -ForegroundColor Green
        winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements
    }

    Write-Host "==> fonts"
    foreach ($f in $pkg.NerdFonts) {
        & (Join-Path $DIR 'scripts\install-nerd-font.ps1') -Font $f.Font -Family $f.Family
    }

    Write-Host "==> npm globals"
    $have = (npm ls -g --depth=0 --parseable 2>$null) | ForEach-Object { Split-Path -Leaf $_ }
    foreach ($p in $pkg.NpmGlobal) {
        $leaf = Split-Path -Leaf $p
        if ($have -contains $leaf) { Write-Host "    ok    $p" -ForegroundColor DarkGray; continue }
        Write-Host "    get   $p" -ForegroundColor Green
        npm install -g $p
    }

    Write-Host "==> github releases"
    $binDir = Expand-Token $pkg.BinDir
    New-Item -ItemType Directory -Force -Path $binDir | Out-Null
    foreach ($r in $pkg.GitHubRelease) {
        $dest = Join-Path $binDir $r.Binary
        if (Test-Path -LiteralPath $dest) { Write-Host "    ok    $($r.Repo)" -ForegroundColor DarkGray; continue }
        Write-Host "    get   $($r.Repo)" -ForegroundColor Green
        $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        gh release download --repo $r.Repo --pattern $r.Asset --dir $tmp
        Get-ChildItem $tmp -Filter *.zip | ForEach-Object { Expand-Archive -Path $_.FullName -DestinationPath $tmp -Force }
        $bin = Get-ChildItem $tmp -Recurse -Filter $r.Binary | Select-Object -First 1
        if (-not $bin) { throw "$($r.Binary) not found in $($r.Repo) release asset" }
        Copy-Item $bin.FullName $dest -Force
        Remove-Item $tmp -Recurse -Force
    }

    Write-Host "==> manual installs (checked, not installed)"
    foreach ($m in $pkg.Manual) {
        $cmd = ($m.Check -split ' ')[0]
        if (Get-Command $cmd -ErrorAction SilentlyContinue) { Write-Host "    ok    $($m.Name)" -ForegroundColor DarkGray }
        else { Write-Host "    MISS  $($m.Name) - install with: $($m.Install)" -ForegroundColor Yellow }
    }

    if ($Prune) {
        Write-Host "==> npm globals not in the manifest"
        $wanted = $pkg.NpmGlobal | ForEach-Object { Split-Path -Leaf $_ }
        $extra = $have | Where-Object { $_ -notin $wanted -and $_ -ne 'npm' -and -not $_.StartsWith('.') }
        if ($extra) { $extra | ForEach-Object { Write-Host "    extra $_" -ForegroundColor Yellow } }
        else { Write-Host "    none" -ForegroundColor DarkGray }
    }
}

if ($script:BackupDir) {
    Write-Host "==> displaced files moved to $script:BackupDir" -ForegroundColor Yellow
}
if ($script:Degraded) {
    Write-Host "==> $($script:Degraded.Count) hardlinks stand in for symlinks. Enable Developer Mode," -ForegroundColor Yellow
    Write-Host "    then re-run without -Fallback to upgrade them:" -ForegroundColor Yellow
    $script:Degraded | ForEach-Object { Write-Host "    $_" -ForegroundColor Yellow }
}
Write-Host "==> done"
