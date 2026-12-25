#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/homelab-redeploy.service" "$HOME/.config/systemd/user/homelab-redeploy.service"
ln -sfnT "$d/homelab-redeploy.timer" "$HOME/.config/systemd/user/homelab-redeploy.timer"
systemctl --user daemon-reload
systemctl --user enable --now homelab-redeploy.timer
