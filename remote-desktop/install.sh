#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v wayvnc >/dev/null || sudo apt install -y wayvnc
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/wayvnc.service" "$HOME/.config/systemd/user/wayvnc.service"
systemctl --user daemon-reload
systemctl --user enable --now wayvnc
