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

############## SYSTEM

step "dotfiles"
"$HOME/repos/dotfiles/setup.sh"
export PATH="$HOME/.local/bin:$PATH"

step "ssh"
sudo systemctl enable --now ssh

step "linger"
loginctl enable-linger

############## SERVICES

step "shared .env"
[ -f dotfiles/.env ] || error "MISSING: dotfiles/.env, services that read it will not start"

failed=()
for installer in */install.sh; do
    service="$(dirname "$installer")"
    step "$service"
    bash "$installer" || failed+=("$service")
done

if [ ${#failed[@]} -gt 0 ]; then
    error "FAILED: ${failed[*]}"
    exit 1
fi

step "DONE"
