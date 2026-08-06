@{
    # Tokens expanded by rebuild.ps1:
    #   <HOME>         C:\Users\<you>
    #   <LOCALAPPDATA> C:\Users\<you>\AppData\Local
    #   <APPDATA>      C:\Users\<you>\AppData\Roaming
    #   <PSPROFILE>    the current PowerShell profile path
    #
    # Type is Junction for directories (works unprivileged) and SymbolicLink for
    # single files (needs Developer Mode, which bootstrap.ps1 turns on).
    Links = @(
        # --- terminal and editor ---
        @{ Source = 'home\.config\wezterm';  Target = '<HOME>\.config\wezterm'; Type = 'Junction' }
        @{ Source = 'home\.config\nvim';     Target = '<LOCALAPPDATA>\nvim';    Type = 'Junction' }
        @{ Source = 'home\.config\starship.toml';    Target = '<HOME>\.config\starship.toml'; Type = 'SymbolicLink' }
        @{ Source = 'home\.config\herdr\config.toml'; Target = '<APPDATA>\herdr\config.toml'; Type = 'SymbolicLink' }
        @{ Source = 'profile\Microsoft.PowerShell_profile.ps1'; Target = '<PSPROFILE>'; Type = 'SymbolicLink' }

        # --- harness config ---
        @{ Source = 'home\.claude\settings.json'; Target = '<HOME>\.claude\settings.json'; Type = 'SymbolicLink' }

        # --- one memory file, every agent (his home.nix does the same) ---
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.claude\CLAUDE.md';          Type = 'SymbolicLink' }
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.codex\AGENTS.md';           Type = 'SymbolicLink' }
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.pi\AGENTS.md';              Type = 'SymbolicLink' }
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.grok\AGENTS.md';            Type = 'SymbolicLink' }
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.grok\CLAUDE.md';            Type = 'SymbolicLink' }
        @{ Source = 'home\AGENTS.md'; Target = '<HOME>\.config\opencode\AGENTS.md'; Type = 'SymbolicLink' }

        # --- pi: authored files only, so credentials and sessions stay local ---
        @{ Source = 'home\.pi\agent\settings.json'; Target = '<HOME>\.pi\agent\settings.json'; Type = 'SymbolicLink' }
        @{ Source = 'home\.pi\agent\models.json';   Target = '<HOME>\.pi\agent\models.json';   Type = 'SymbolicLink' }
        @{ Source = 'home\.pi\agent\themes';        Target = '<HOME>\.pi\agent\themes';        Type = 'Junction' }
        @{ Source = 'home\.pi\agent\extensions';    Target = '<HOME>\.pi\agent\extensions';    Type = 'Junction' }
    )
}
