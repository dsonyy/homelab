#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.local/state/sudo-broker"/{requests,decisions,results} "$HOME/.local/bin"
ln -sfnT "$d/sudo-request" "$HOME/.local/bin/sudo-request"
sed "s|@HOME@|$HOME|g" "$d/sudo.service" | sudo tee /etc/systemd/system/sudo-broker.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now sudo-broker.service
