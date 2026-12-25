#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v uv >/dev/null || curl -fsSL https://astral.sh/uv/install.sh | sh
(cd "$d" && uv sync)
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/cos.service" "$HOME/.config/systemd/user/cos.service"
ln -sfnT "$d/cos-brief.service" "$HOME/.config/systemd/user/cos-brief.service"
ln -sfnT "$d/cos-brief.timer" "$HOME/.config/systemd/user/cos-brief.timer"
systemctl --user daemon-reload
systemctl --user enable --now cos
