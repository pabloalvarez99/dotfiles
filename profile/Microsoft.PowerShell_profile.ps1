# Managed by C:\dev\dotfiles - edit there, not here.
# PowerShell translation of the programs.zsh block in kunchenguid/dotfiles home.nix.

$env:EDITOR = 'nvim'

# --- ghost text from history, the zsh-autosuggestions equivalent ---
# Only in a real terminal: prediction needs virtual terminal processing, and
# setting it with output redirected (scripts, CI, `pwsh -Command ... | ...`)
# throws a visible error on every invocation.
#
# Herdr on Windows often uses Windows PowerShell 5.1 with an older PSReadLine
# that lacks PredictionSource / AcceptSuggestion. Guard so profile never screams.
if (-not [Console]::IsOutputRedirected -and (Get-Module -ListAvailable PSReadLine)) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    # Colors work on PS 5.1 + modern PSReadLine; still wrap to be safe.
    try {
        Set-PSReadLineOption -Colors @{ Command = 'Green'; Parameter = 'DarkGray'; String = 'Cyan' } -ErrorAction Stop
    } catch { }

    # Prediction + AcceptSuggestion need PSReadLine 2.2+ (usually shipped with pwsh 7+).
    $psrl = Get-Module PSReadLine
    $psrlOk = $psrl -and ($psrl.Version -ge [version]'2.2.0')
    $isPs7 = $PSVersionTable.PSVersion.Major -ge 7
    if ($psrlOk -or $isPs7) {
        try {
            Set-PSReadLineOption -PredictionSource HistoryAndPlugin -ErrorAction Stop
            Set-PSReadLineOption -PredictionViewStyle InlineView -ErrorAction Stop
        } catch {
            try { Set-PSReadLineOption -PredictionSource History -ErrorAction Stop } catch { }
        }
        try {
            Set-PSReadLineKeyHandler -Chord 'Ctrl+f' -Function AcceptSuggestion -ErrorAction Stop
        } catch {
            try { Set-PSReadLineKeyHandler -Chord 'Ctrl+f' -Function ForwardChar -ErrorAction SilentlyContinue } catch { }
        }
    }
}

# --- aliases ---
function .. { Set-Location .. }
function add { git add . }
function push { git push @args }
function pull { git pull @args }
function m { git switch main }
function cc { claude --dangerously-skip-permissions @args }
function co { codex --full-auto @args }

# --- local additions ---
# Second brain entry point. FM_HOME is a user environment variable, so every
# shell gets this without dot-sourcing firstmate-home\ENV.ps1 by hand.
function fm {
    $script = Join-Path $env:FM_HOME 'scripts\fm.ps1'
    if (-not $env:FM_HOME -or -not (Test-Path $script)) {
        Write-Host "FM_HOME is not set, or $script is missing." -ForegroundColor Red
        return
    }
    & $script @args
}

# Start the captain session. The first mate only exists inside the firstmate
# repo, so this is how you reach it from a herdr pane sitting in FM_HOME.
function firstmate { & 'C:\dev\dotfiles\scripts\firstmate.ps1' @args }

function claude-kimi {
    Get-Content "$HOME\.claude\kimi-k3.env" | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            Set-Item -Path "env:$($Matches[1])" -Value $Matches[2]
        }
    }
    & claude @args
}

# --- prompt ---
if (Get-Command starship -ErrorAction SilentlyContinue) {
    try {
        Invoke-Expression (& starship init powershell)
    } catch {
        # ignore broken starship on old hosts
    }
}

# Short names for Claude Code (Herdr panes / any shell). Already in firstmate-home? just:
#   cc
#   claude-code
function claude-code { claude --dangerously-skip-permissions @args }
