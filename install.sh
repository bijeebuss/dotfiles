#!/usr/bin/env bash
#
# Dotfiles installer. Run by `coder dotfiles` (or manually) on workspace start,
# and by a dev container's postCreateCommand. Idempotent: safe to re-run.
#
set -e
here="$(cd "$(dirname "$0")" && pwd)"

echo "[dotfiles] installing from $here"

# --- code-server (browser VS Code) user settings ------------------------
# code-server reads settings from ~/.local/share/code-server/User, NOT
# ~/.config/Code. This is the path that matters for Coder workspaces.
cs_dir="$HOME/.local/share/code-server/User"
mkdir -p "$cs_dir"
cp "$here/vscode/settings.json" "$cs_dir/settings.json"
echo "[dotfiles] wrote $cs_dir/settings.json"

# --- Microsoft VS Code (Desktop Remote-SSH server), if present ----------
# Harmless if you never use VS Code Desktop; the dir just won't exist yet.
for d in "$HOME/.vscode-server/data/Machine" "$HOME/.config/Code/User"; do
  if [ -d "$(dirname "$d")" ]; then
    mkdir -p "$d"
    cp "$here/vscode/settings.json" "$d/settings.json"
    echo "[dotfiles] wrote $d/settings.json"
  fi
done

# --- git ----------------------------------------------------------------
cp "$here/gitconfig" "$HOME/.gitconfig"
echo "[dotfiles] wrote $HOME/.gitconfig"

echo "[dotfiles] done"
