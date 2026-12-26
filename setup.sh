#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
git submodule update --init --recursive
./dotfiles/setup.sh
sudo systemctl enable --now ssh
for s in */install.sh; do [ -f "$s" ] && bash "$s"; done
