#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/repos/homelab"
git submodule update --remote --recursive
git diff --quiet && exit 0
git commit -am "chore: bump submodules"
git push origin main
