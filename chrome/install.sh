#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
u="$HOME/.config/systemd/user"
mkdir -p "$u"
systemctl --user stop chrome-proxy.socket chrome-proxy chrome 2> /dev/null || true
ln -sfnT "$d/chrome.service" "$u/chrome.service"
ln -sfnT "$d/chrome-proxy.service" "$u/chrome-proxy.service"
ln -sfnT "$d/chrome-proxy.socket" "$u/chrome-proxy.socket"
systemctl --user daemon-reload
systemctl --user enable --now chrome-proxy.socket
