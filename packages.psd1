@{
    # Declarative package manifest. This is the Windows stand-in for the
    # home.packages / homebrew blocks in kunchenguid/dotfiles.
    # rebuild.ps1 -Packages installs anything listed here that is missing.

    Winget = @(
        'Neovim.Neovim'
        'Starship.Starship'
        'junegunn.fzf'
        'JesseDuffield.lazygit'
        'BurntSushi.ripgrep.MSVC'
        'sharkdp.fd'
        'jqlang.jq'
        'wez.wezterm'
    )

    # winget has no Hack Nerd Font package, so fonts come straight from the
    # nerd-fonts releases via scripts\install-nerd-font.ps1.
    NerdFonts = @(
        @{ Font = 'Hack'; Family = 'Hack Nerd Font' }
    )

    # Installed globally with npm. Anything not on this list is not part of the
    # setup - `rebuild.ps1 -Packages -Prune` reports the extras.
    NpmGlobal = @(
        '@earendil-works/pi-coding-agent'
        'gh-axi'
        'chrome-devtools-axi'
        'lavish-axi'
        'quota-axi'
        'tasks-axi'
        'notion-axi'
        'wrangler'
        'vercel'
        'firebase-tools'
        'pnpm'
    )

    # Single-binary tools published as GitHub release assets. Extracted into BinDir.
    GitHubRelease = @(
        @{ Repo = 'kunchenguid/treehouse';    Asset = 'treehouse-*-windows-amd64.zip';    Binary = 'treehouse.exe' }
        @{ Repo = 'kunchenguid/no-mistakes';  Asset = 'no-mistakes-*-windows-amd64.zip';  Binary = 'no-mistakes.exe' }
    )

    BinDir = '<HOME>\.local\bin'

    # Installed by its own installer, not winget. Checked, not installed, by rebuild.
    Manual = @(
        @{ Name = 'herdr'; Check = 'herdr --version'; Install = 'irm https://herdr.dev/install.ps1 | iex' }
        @{ Name = 'claude'; Check = 'claude --version'; Install = 'see claude.com/claude-code' }
    )
}
