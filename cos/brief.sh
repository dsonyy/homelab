#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
cd "$HOME/brain"
claude -p "$(cat "$here/brief.md")" --permission-mode bypassPermissions
