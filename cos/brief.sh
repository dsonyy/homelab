#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/.local/bin:$HOME/.nvm/versions/node/v24.22.0/bin:/usr/local/bin:/usr/bin:/bin:/snap/bin"
here="$(dirname "$(readlink -f "$0")")"
cd "$HOME/brain"
claude -p "$(cat "$here/brief.md")" --permission-mode bypassPermissions
