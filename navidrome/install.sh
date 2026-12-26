#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
[ -x "$HOME/.local/bin/navidrome" ] || { mkdir -p "$HOME/.local/bin"; curl -fsSL https://github.com/navidrome/navidrome/releases/download/v0.64.2/navidrome_0.64.2_linux_amd64.tar.gz | tar xz -C "$HOME/.local/bin" navidrome; }
mkdir -p "$HOME/.config/systemd/user" "$HOME/.cache/navidrome" "$HOME/data/software/navidrome" "$HOME/data/music"
ln -sfnT "$d/navidrome.service" "$HOME/.config/systemd/user/navidrome.service"
systemctl --user daemon-reload
systemctl --user enable --now navidrome
sudo tailscale serve --bg 4533
