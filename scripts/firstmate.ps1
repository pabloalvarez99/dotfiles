#!/usr/bin/env pwsh
# Launch the firstmate captain session.
# Loads FM_HOME / FM_ROOT_OVERRIDE and the `fm` helper, then hands the terminal
# to Claude Code inside the firstmate repo, which is what instantiates the first mate.

$ErrorActionPreference = 'Stop'

$fmHome = if ($env:FM_HOME) { $env:FM_HOME } else { 'C:\dev\firstmate-home' }
$fmRoot = if ($env:FM_ROOT_OVERRIDE) { $env:FM_ROOT_OVERRIDE } else { 'C:\dev\GitHub\05-forks\firstmate' }

$envScript = Join-Path $fmHome 'ENV.ps1'
if (Test-Path $envScript) { . $envScript }

if (-not (Test-Path $fmRoot)) {
    Write-Host "firstmate repo not found at $fmRoot" -ForegroundColor Red
    Write-Host "Clone it, or point FM_ROOT_OVERRIDE somewhere else." -ForegroundColor Red
    return
}

Set-Location $fmRoot
Write-Host "captain: $fmRoot  (FM_HOME=$fmHome, backend=$(Get-Content (Join-Path $fmHome 'config\backend') -ErrorAction SilentlyContinue))" -ForegroundColor DarkGray
claude --dangerously-skip-permissions @args