#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
ln -sfnT "$d/garmin-agent@.service" "$HOME/.config/systemd/user/garmin-agent@.service"
ln -sfnT "$d/garmin-agent@.timer" "$HOME/.config/systemd/user/garmin-agent@.timer"
systemctl --user daemon-reload
for inst in garmin-agent garmin-agent-oliwia; do
  [ -d "$d/$inst" ] || continue
  command -v uv >/dev/null && (cd "$d/$inst" && uv sync) || true
  systemctl --user enable --now "garmin-agent@$inst.timer"
done
