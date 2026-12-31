#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/repos/homelab"
git fetch -q origin main
git merge-base --is-ancestor origin/main HEAD && exit 0
before="$(git -C cos rev-parse HEAD)"
git pull -q --ff-only
git submodule update -q --init
systemctl --user daemon-reload
git -C cos diff --quiet "$before" HEAD -- '*.py' cos.service pyproject.toml uv.lock ':!tests' ':!sudo' && exit 0
(cd cos && "$HOME/.local/bin/uv" sync -q)
systemctl --user try-restart cos
