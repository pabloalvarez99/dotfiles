# dotfiles

Windows port of [kunchenguid/dotfiles](https://github.com/kunchenguid/dotfiles), the
agentic engineering setup from
[L8 Principal's Agentic Dev Environment From Scratch](https://www.youtube.com/watch?v=5N-okeDdIuI).

One repo, one command. Clone it, run `bootstrap.ps1` once elevated, and the machine
comes up configured. Every later change is `rebuild.ps1`.

```powershell
git clone <this repo> C:\dev\dotfiles
cd C:\dev\dotfiles
# elevated, once:
.\bootstrap.ps1
# every time after:
.\rebuild.ps1
```

## What is in here

| Path | What it configures |
|---|---|
| `home/AGENTS.md` | The single global memory file. Linked into Claude, Codex, Pi, Grok, and opencode so every agent reads the same rules. |
| `home/.claude/settings.json` | Claude Code: theme, model, statusline, and one PreToolUse guard. That is the whole harness config on purpose. |
| `home/.config/wezterm/wezterm.lua` | WezTerm: rose-pine-moon, Hack Nerd Font 15, frameless, dims when unfocused. |
| `home/.config/nvim/` | Neovim + lazy.nvim: snacks (picker/notifier/input), oil, neogit, gitsigns, which-key, rose-pine. |
| `home/.config/herdr/config.toml` | herdr keybinds, kept on `ctrl+b` so tmux muscle memory still works. |
| `home/.config/starship.toml` | Prompt. |
| `home/.pi/agent/` | Pi: theme, settings, model context caps, extensions. Credentials and sessions stay local, never linked. |
| `profile/` | PowerShell profile: ghost-text history prediction, `Ctrl+F` to accept, aliases, starship init. |
| `packages.psd1` | The declarative package list - winget ids, npm globals, GitHub release binaries. |
| `links.psd1` | The link map. Directories become junctions, single files become symlinks. |

## Why not Nix

The upstream repo uses Determinate Nix + nix-darwin + home-manager, which do not run
natively on Windows. `packages.psd1` plus `rebuild.ps1` keeps the property that matters -
one file lists everything, one command reapplies it - without pretending to be declarative
the way Nix is. Nothing is uninstalled automatically; `rebuild.ps1 -Packages -Prune`
reports drift instead of acting on it.

## Deliberate differences from upstream

- `macos_window_background_blur` dropped from `wezterm.lua`. No Windows equivalent.
- `default_prog` added so WezTerm opens PowerShell 7 rather than cmd.
- One `PreToolUse` hook kept in `settings.json` (a catastrophic-command denylist).
  Upstream has no hooks because it runs behind Automic Vault, which is macOS only.
- `AGENTS.md` carries two extra sections upstream does not have: a hard rule against
  writing credential values into any file, and a CLI-over-MCP preference.

## Where the rest of the setup lives

This repo is only the config. The capability lives in CLIs, which is the point of the
upstream design:

- [`firstmate`](https://github.com/kunchenguid/firstmate) - the agent distro. `FM_HOME` is
  `C:\dev\firstmate-home`, the code root is `C:\dev\GitHub\05-forks\firstmate`.
- [`herdr`](https://herdr.dev) - agent-aware terminal multiplexer, the session backend.
- [`treehouse`](https://github.com/kunchenguid/treehouse) - disposable worktrees per task.
- [`no-mistakes`](https://github.com/kunchenguid/no-mistakes) - local validation gate before merge.
- `gh-axi`, `chrome-devtools-axi`, `lavish-axi`, `quota-axi`, `tasks-axi` - the AXI CLIs.
