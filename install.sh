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

# --- zsh ----------------------------------------------------------------
cp "$here/zshrc" "$HOME/.zshrc"
echo "[dotfiles] wrote $HOME/.zshrc"

# --- ssh key ------------------------------------------------------------
# Generate a default ed25519 key if one doesn't exist yet. Home is on a
# persistent volume, so this happens once per workspace, not every start.
if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  if ssh-keygen -t ed25519 -N "" -C "$(whoami)@$(hostname 2>/dev/null || echo coder)" \
       -f "$HOME/.ssh/id_ed25519" >/dev/null 2>&1; then
    echo "[dotfiles] generated new SSH key. Public key:"
    cat "$HOME/.ssh/id_ed25519.pub"
  fi
else
  echo "[dotfiles] SSH key already present, leaving it alone"
fi

echo "[dotfiles] done"
