#!/usr/bin/env bash
set -euo pipefail
BACKUP_DIR="${1:-$HOME/data/github-backup}"
here="$(dirname "$(readlink -f "$0")")"
me="$(gh api user --jq .login)"
mkdir -p "$BACKUP_DIR"
failed=()
while read -r slug; do
  [ -n "$slug" ] || continue
  owner="${slug%%/*}"; name="${slug#*/}"
  [ "$owner" = "$me" ] && dir="$name" || dir="$owner-$name"
  path="$BACKUP_DIR/$dir"
  if [ -d "$path/.git" ]; then
    echo ":: fetch $dir"
    git -C "$path" fetch --all --prune --tags --force || failed+=("$slug")
  else
    echo ":: clone $dir"
    git clone "https://github.com/$slug.git" "$path" || failed+=("$slug")
  fi
done < <("$here/list.sh")
if [ ${#failed[@]} -gt 0 ]; then
  printf 'failed (%d):\n' "${#failed[@]}"; printf '  %s\n' "${failed[@]}"; exit 1
fi
