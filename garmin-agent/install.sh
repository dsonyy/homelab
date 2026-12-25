#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
envfile="$HOME/repos/homelab/dotfiles/.env"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/garmin-agent@.service" "$HOME/.config/systemd/user/garmin-agent@.service"
ln -sfnT "$d/garmin-agent@.timer" "$HOME/.config/systemd/user/garmin-agent@.timer"
uv sync --project "$d"
systemctl --user daemon-reload
for n in $(grep -oE '^GARMIN_EMAIL_[0-9]+' "$envfile" | grep -oE '[0-9]+$' | sort -un); do
  systemctl --user enable --now "garmin-agent@$n.timer"
done
