#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/webcam-alarm.service" "$HOME/.config/systemd/user/webcam-alarm.service"
systemctl --user daemon-reload
systemctl --user enable --now webcam-alarm
