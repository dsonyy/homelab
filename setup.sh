#!/usr/bin/env bash
set -e

step() { printf '\033[36m%s\033[0m\n' "$1"; }
error() { printf '\033[31m%s\033[0m\n' "$1"; }

cd "$(dirname "$0")"

############## REPOSITORIES

step "submodules"
git submodule update --init
git submodule foreach 'git symbolic-ref -q HEAD || git checkout main'
git submodule update

step "repo symlinks"
ln -sfnT "$PWD/dotfiles" "$HOME/repos/dotfiles"
ln -sfnT "$PWD/kk" "$HOME/repos/kk"

step "shared .env"
if [ ! -f dotfiles/.env ]; then
    read -rp "No dotfiles/.env. Continue without it? [y/N] " answer
    [[ "$answer" == [yY] ]] || exit 1
fi

############## SYSTEM

step "dotfiles"
"$HOME/repos/dotfiles/setup.sh"
export PATH="$HOME/.local/bin:$PATH"

step "ssh"
sudo systemctl enable --now ssh

step "linger"
loginctl enable-linger

############## SERVICES

for installer in */install.sh; do
    service="$(dirname "$installer")"
    step "$service"
    bash "$installer" || error "FAILED: $service"
done

step "DONE"
