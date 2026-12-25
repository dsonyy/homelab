#!/usr/bin/env bash
set -e
d="$(cd "$(dirname "$0")" && pwd)"
command -v docker >/dev/null || { echo "docker required - see README"; exit 1; }
cd "$d"
docker compose up -d
