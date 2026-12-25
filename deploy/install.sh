#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.config/systemd/user"
for u in homelab-redeploy.service homelab-redeploy.timer bump-submodules.service bump-submodules.timer; do
  ln -sfnT "$d/$u" "$HOME/.config/systemd/user/$u"
done
systemctl --user daemon-reload
systemctl --user enable --now homelab-redeploy.timer bump-submodules.timer
