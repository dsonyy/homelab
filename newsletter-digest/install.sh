#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v uv >/dev/null || curl -fsSL https://astral.sh/uv/install.sh | sh
(cd "$d" && uv sync)
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/newsletter-digest.service" "$HOME/.config/systemd/user/newsletter-digest.service"
ln -sfnT "$d/newsletter-digest.timer" "$HOME/.config/systemd/user/newsletter-digest.timer"
systemctl --user daemon-reload
systemctl --user enable --now newsletter-digest.timer
