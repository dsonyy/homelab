# homelab

One box that runs 24/7 for the agent. Clone it, run `./setup`, done.

Each top-level directory is one self-contained piece: its unit file(s) plus an
`install.sh` that symlinks the unit into systemd and enables it. `setup` runs
the dotfiles installer, then every `*/install.sh`.

- `cos/` - chief of staff: the Telegram agent bridge, transcription, and camera
- `dotfiles/` - submodule, shell + agent config, app installs (`setup.sh`)
- `kk/` - submodule, konduktor for coding agents
- `navidrome/`, `newsletter-digest/`, `webcam-alarm/`, `garmin-agent/` - services
- `chrome/` - persistent Chrome with remote debugging for the agent
- `vnc/` - remote desktop over Tailscale

Submodules are bumped daily by `.github/workflows/bump-submodules.yml`.
Secrets are never here; they live in `dotfiles/.env` (gitignored).
