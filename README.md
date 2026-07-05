# dotfiles

Personal dev-environment settings, applied automatically in every Coder
workspace (SSH-host and Docker-in-Docker templates) and inside dev containers.

## What's here

- `vscode/settings.json` — editor + terminal settings (predictive terminal echo,
  theme, etc.). Copied into code-server's user settings dir.
- `install.sh` — copies the settings into the right place. Idempotent.

## How it's applied

**Outer workspaces:** the Coder templates run this on start via
`coder dotfiles -y https://github.com/bijeebuss/dotfiles` (with a manual
git-clone fallback), which runs `install.sh`.

**Dev containers:** add to the repo's `.devcontainer/devcontainer.json`:

```json
"postCreateCommand": "git clone --depth 1 https://github.com/bijeebuss/dotfiles /tmp/dotfiles && bash /tmp/dotfiles/install.sh"
```

## Key detail

code-server reads user settings from
`~/.local/share/code-server/User/settings.json` — **not** `~/.config/Code`.
That's why `install.sh` targets that path explicitly.
