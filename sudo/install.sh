#!/usr/bin/env bash
set -euo pipefail
d="$(cd "$(dirname "$0")" && pwd)"
envfile="$HOME/repos/homelab/dotfiles/.env"
settings="$(grep -E '^TELEGRAM_BOT_TOKEN=' "$envfile"; grep -E '^TELEGRAM_CHAT_ID=' "$envfile")"
mkdir -p "$HOME/.local/bin"
ln -sfnT "$d/sudo-request" "$HOME/.local/bin/sudo-request"
# root runs copies the agent cannot edit, never files from the repo
sudo install -D -m 644 "$d/broker.py" /usr/local/lib/sudo-broker/broker.py
sed "s|@UID@|$(id -u)|" "$d/sudo.service" | sudo tee /etc/systemd/system/sudo-broker.service >/dev/null
# cos stops polling Telegram once this file exists
sudo sh -c 'umask 077; cat > /etc/sudo-broker.env' <<<"$settings"
sudo systemctl daemon-reload
sudo systemctl enable sudo-broker.service
sudo systemctl restart sudo-broker.service
