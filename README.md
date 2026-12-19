# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). Files are copied into place (no symlinks),
and templates adapt them to each machine.

## Install on a new machine

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/GhostaRica/dotfiles/main/install.sh)"
```

[`install.sh`](install.sh) installs chezmoi if needed, converts the old `~/.dotfiles` symlinks
(if any) into regular files, then runs `chezmoi init --apply GhostaRica`. Re-running it on a
machine that's already set up just updates it.

`init` asks three questions once, and stores the answers in `~/.config/chezmoi/chezmoi.toml`
(never committed):

| Prompt       | Used for                                     |
|--------------|----------------------------------------------|
| Machine type | `personal`, `work` or `server` (see below)   |
| Git name     | `~/.gitconfig`                               |
| Git email    | `~/.gitconfig` (use your work email at work) |

To change an answer later, edit `~/.config/chezmoi/chezmoi.toml`, or run
`chezmoi init --prompt` to be asked again.

`apply` then:

1. Installs base packages (`zsh git curl fzf`, plus `fastfetch` except on servers) and sets zsh as
   the login shell (`.chezmoiscripts/run_onchange_before_10-install-packages.sh.tmpl`)
2. Clones oh-my-zsh and its plugins, refreshing them weekly (`.chezmoiexternal.toml`)
3. Writes the config files

## Machine types

| What                     | personal | work | server |
|--------------------------|:--------:|:----:|:------:|
| zsh config, git config   | ✔        | ✔    | ✔      |
| `fastfetch`              | ✔        | ✔    |        |
| `~/.zsh/config/20-work.zsh` |       | ✔    |        |
| `cleanup`                | ✔ *      | ✔ *  | ✔ *    |

\* only where `pacman` exists (Arch).

Which files go where is decided in `home/.chezmoiignore`; per-machine content inside a file
uses templates (`*.tmpl`, e.g. `{{ if eq .machine "work" }}…{{ end }}`).

## Machine-local, unmanaged files

chezmoi only touches files it manages. For things that should never be in this repo:

- `~/.zsh/config/*.zsh`: any extra file you drop here is loaded but left alone
  (e.g. `19-func-local.zsh`)
- `~/.gitconfig.local`: included by `~/.gitconfig`

## Day to day

```bash
chezmoi edit ~/.zshenv      # edit the source, then `chezmoi apply`
chezmoi add ~/.config/foo   # start managing a file
chezmoi diff                # what apply would change
chezmoi apply               # write changes to ~
chezmoi update              # git pull + apply (alias: update-dotfiles)
chezmoi cd                  # shell in the repo, to commit/push
```

## Layout

```
install.sh                one-line installer (not copied to ~)
.chezmoiroot              -> source lives in home/
home/
  .chezmoi.toml.tmpl      prompts on init
  .chezmoiignore          per-machine file selection
  .chezmoiremove          old files to delete from ~
  .chezmoiexternal.toml   oh-my-zsh + plugins
  .chezmoiscripts/        package install script
  dot_zshenv              -> ~/.zshenv
  dot_gitconfig.tmpl      -> ~/.gitconfig
  dot_zsh/                -> ~/.zsh/
  dot_local/bin/          -> ~/.local/bin/ (cleanup)
```
