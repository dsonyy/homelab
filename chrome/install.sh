#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/chrome.service" "$HOME/.config/systemd/user/chrome.service"
systemctl --user daemon-reload
systemctl --user enable chrome
systemctl --user restart chrome
