#!/usr/bin/env bash
. "$HOME/.nvm/nvm.sh"
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v ob >/dev/null || npm install -g obsidian-headless
mkdir -p "$HOME/brain" "$HOME/.config/systemd/user"
ob login
ob sync-status --path "$HOME/brain" &>/dev/null || ob sync-setup --vault brain --path "$HOME/brain"
ln -sfnT "$d/obsidian-sync.service" "$HOME/.config/systemd/user/obsidian-sync.service"
systemctl --user daemon-reload
systemctl --user enable --now obsidian-sync
