#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/garmin-agent@.service" "$HOME/.config/systemd/user/garmin-agent@.service"
ln -sfnT "$d/garmin-agent@.timer" "$HOME/.config/systemd/user/garmin-agent@.timer"
uv sync --project "$d"
systemctl --user daemon-reload
for tenant in me oliwia; do
  systemctl --user enable --now "garmin-agent@$tenant.timer"
done
