#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/repos/homelab"
git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] && exit 0
git pull -q --recurse-submodules
systemctl --user restart cos
