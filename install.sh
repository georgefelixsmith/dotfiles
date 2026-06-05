#!/usr/bin/env bash
#
# Symlink these dotfiles into place. Safe to re-run: existing correct
# links are left alone, and any real file in the way is moved to a
# timestamped backup dir before the link is created.
#
# Usage:  ./install.sh

set -euo pipefail

# Absolute path to this repo (the dir this script lives in).
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo file -> path under $HOME to link it to
LINKS=(
  "vimrc:.vimrc"
  "vimrc.bundles:.vimrc.bundles"
  "tmux.conf:.tmux.conf"
  "tmux.conf.local:.tmux.conf.local"
  "zprofile:.zprofile"
  "zshrc:.zshrc"
  "gitconfig:.gitconfig"
  "kitty.conf:.config/kitty/kitty.conf"
)

link() {
  local src="$DOTFILES/$1"
  local rel="$2"
  local dest="$HOME/$rel"

  if [ ! -e "$src" ]; then
    echo "skip   $rel (missing $src)"
    return
  fi

  # Already pointing at the right file? Nothing to do.
  if [ -L "$dest" ] && [ "$dest" -ef "$src" ]; then
    echo "ok     $rel"
    return
  fi

  mkdir -p "$(dirname "$dest")"

  # Move anything already there (real file, dir, or stale link) aside.
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$dest" "$BACKUP_DIR/$rel"
    echo "backup $rel -> $BACKUP_DIR/$rel"
  fi

  ln -s "$src" "$dest"
  echo "link   $rel -> $src"
}

echo "Installing dotfiles from $DOTFILES"
for entry in "${LINKS[@]}"; do
  link "${entry%%:*}" "${entry#*:}"
done

echo
echo "Symlinks done. Backups (if any) are in $HOME/.dotfiles-backup/"

# Install Homebrew packages.
if command -v brew >/dev/null 2>&1; then
  echo
  echo "Installing Homebrew packages from Brewfile..."
  brew bundle --file="$DOTFILES/Brewfile"
else
  echo
  echo "Homebrew not found. Install it from https://brew.sh then run:"
  echo "  brew bundle --file=\"$DOTFILES/Brewfile\""
fi

echo
echo "To finish vim setup on a fresh machine:"
echo "  1. git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim"
echo "  2. open vim and run :PluginInstall"
