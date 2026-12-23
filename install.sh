#!/bin/sh
set -eu

DOTFILES_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BACKUP_DIR=""

backup_if_needed() {
  rel_path="$1"
  dst="$2"

  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    if [ -z "$BACKUP_DIR" ]; then
      BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
      mkdir -p "$BACKUP_DIR"
    fi
    backup_target="$BACKUP_DIR/$rel_path"
    mkdir -p "$(dirname -- "$backup_target")"
    mv -- "$dst" "$backup_target"
    printf 'Backed up %s -> %s\n' "$dst" "$backup_target"
  fi
}

link_file() {
  rel_path="$1"
  src="$DOTFILES_DIR/$rel_path"
  dst="$HOME/$rel_path"

  if [ ! -e "$src" ]; then
    printf 'Skipping missing source: %s\n' "$src" >&2
    return 0
  fi

  if [ -L "$dst" ] && [ "$(readlink -- "$dst")" = "$src" ]; then
    printf 'Already linked: %s\n' "$dst"
    return 0
  fi

  backup_if_needed "$rel_path" "$dst"
  mkdir -p "$(dirname -- "$dst")"

  if [ -L "$dst" ]; then
    rm -- "$dst"
  fi

  ln -s -- "$src" "$dst"
  printf 'Linked %s -> %s\n' "$dst" "$src"
}

link_file ".vimrc"
link_file ".tmux.conf"
link_file ".inputrc"
link_file ".config/nvim"
link_file ".config/starship.toml"
