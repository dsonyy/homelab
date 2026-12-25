# homelab

One box that runs 24/7 for the agent. Clone it, run `./setup`, done.

Each top-level directory is one self-contained piece: its unit file(s) plus an
`install.sh` that symlinks the unit into systemd and enables it. `setup` runs
the dotfiles installer, then every `*/install.sh`.

- `cos/` - chief of staff: Telegram agent bridge, transcription, camera, plus a proactive brief (6/12/18)
- `dotfiles/` - submodule, shell + agent config, app installs (`setup.sh`)
- `kk/` - submodule, konduktor for coding agents
- `navidrome/`, `newsletter-digest/`, `webcam-alarm/`, `garmin-agent/` - services
- `chrome/` - persistent Chrome with remote debugging for the agent
- `vnc/` - remote desktop over Tailscale
- `github-backup/` - daily backup of all GitHub repos (00:00 UTC)
- `deploy/` - self-deploy: pull and restart cos when main moves

Day-to-day ops live in the `justfile` (`just status`, `just logs cos`, ...).
Submodules are bumped daily by a GitHub Action (`.github/workflows/bump-submodules.yml`).
Secrets are never here; they live in `dotfiles/.env` (gitignored).

## First boot (one-time, manual)

1. `./setup`
2. Enable autologin to the desktop, so services and Chrome come back after a reboot without a password.
3. `sudo tailscale up`
4. `gh auth login`
5. Open the agent Chrome once over VNC and sign in to the accounts it needs.
6. Trial the proactive brief when ready: `systemctl --user enable --now cos-brief.timer`
