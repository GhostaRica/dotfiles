#!/usr/bin/env bash
# One-line install:
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/GhostaRica/dotfiles/main/install.sh)"
#
# Installs chezmoi if needed, migrates the old ~/.dotfiles symlink setup, then applies
# these dotfiles. Safe to re-run: on a machine that's already set up it just updates.
# Extra arguments go to `chezmoi init` (e.g. --branch some-branch).
set -euo pipefail

GITHUB_USER="GhostaRica"
OLD_DIR="$HOME/.dotfiles"
SOURCE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/chezmoi"

CYAN=$'\e[1;36m' GREEN=$'\e[1;32m' YELLOW=$'\e[1;33m' RESET=$'\e[0m'
info() { printf '%s\n' "${CYAN}$*${RESET}"; }
ok()   { printf '%s\n' "${GREEN}✔ $*${RESET}"; }
warn() { printf '%s\n' "${YELLOW}⚠ $*${RESET}"; }

# 1. chezmoi itself
if ! command -v chezmoi >/dev/null 2>&1; then
  info "Installing chezmoi..."
  if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm chezmoi
  elif command -v brew >/dev/null 2>&1; then
    brew install chezmoi
  else
    # Distro packages (apt etc.) are often too old, so use the official installer.
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
    export PATH="$HOME/.local/bin:$PATH"
  fi
fi
ok "chezmoi $(chezmoi --version | awk '{print $3}' | tr -d ,)"

# 2. Migrate from the old symlink setup: turn links into ~/.dotfiles into real files.
#    chezmoi then overwrites the ones it manages, removes obsolete ones (.chezmoiremove)
#    and leaves local-only files (like 19-func-local.zsh) alone.
if [[ -d $OLD_DIR && ! -d $SOURCE_DIR ]]; then
  info "Migrating old symlinks from $OLD_DIR..."
  while IFS= read -r -d '' link; do
    target=$(readlink "$link")
    rm -f "$link"
    if [[ -f $target ]]; then
      cp "$target" "$link"
      ok "Converted ${link/#"$HOME"/\~}"
    else
      ok "Removed broken ${link/#"$HOME"/\~}"
    fi
  done < <(find "$HOME" "$HOME/.zsh" "$HOME/.zsh/config" -maxdepth 1 -type l -lname "$OLD_DIR/*" -print0 2>/dev/null)
fi

# 3. Apply
if [[ -d $SOURCE_DIR ]]; then
  info "Dotfiles already set up, updating..."
  chezmoi update
else
  info "Applying dotfiles (you'll be asked a few questions)..."
  chezmoi init --apply "$@" "$GITHUB_USER"
fi

if [[ -d $OLD_DIR ]]; then
  warn "The old repo is still at $OLD_DIR. Delete it once you've checked nothing in it is needed."
fi
ok "Done! Open a new terminal to use the new setup."
