#!/usr/bin/env bash
set -e

step() { printf '\033[36m%s\033[0m\n' "$1"; }
error() { printf '\033[31m%s\033[0m\n' "$1"; }

login() {
    step "$1 login"
    until $2 &> /dev/null; do
        select answer in "log in" "skip" "stop"; do break; done || exit 1
        case "$answer" in
            "log in") $3 || error "FAILED: $1 login" ;;
            skip) break ;;
            stop) exit 1 ;;
        esac
    done
}

cd "$(dirname "$0")"

############## REPOSITORIES

step "submodules"
git submodule update --init
git submodule foreach 'git symbolic-ref -q HEAD || git checkout main'
git submodule update

step "repo symlinks"
ln -sfnT "$PWD/dotfiles" "$HOME/repos/dotfiles"
ln -sfnT "$PWD/kk" "$HOME/repos/kk"
ln -sfnT ../.env.example dotfiles/.env.example

############## SYSTEM

step "dotfiles"
"$HOME/repos/dotfiles/setup.sh"
export PATH="$HOME/.local/bin:$PATH"

step "ssh"
sudo systemctl enable --now ssh

step "linger"
loginctl enable-linger

############## LOGINS

. "$HOME/.nvm/nvm.sh"

login "tailscale" "tailscale status" "sudo tailscale up"
login "claude" "claude auth status" "claude auth login"
login "github" "gh auth status" "gh auth login --web --git-protocol https"
login "obsidian sync" "ob sync-list-remote" "ob login"

############## SERVICES

for installer in */install.sh; do
    service="$(dirname "$installer")"
    step "$service"
    bash "$installer" || error "FAILED: $service"
done

step "DONE"
