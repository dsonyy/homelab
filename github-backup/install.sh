#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v gh >/dev/null && gh auth setup-git || true
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/github-backup.service" "$HOME/.config/systemd/user/github-backup.service"
ln -sfnT "$d/github-backup.timer" "$HOME/.config/systemd/user/github-backup.timer"
systemctl --user daemon-reload
systemctl --user enable --now github-backup.timer
