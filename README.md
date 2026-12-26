<div align="center">

<img src="banner.png" alt="homelab" width="100%">

</div>

The one repo I clone onto a fresh machine to turn it into my always-on agent box.
It pulls in my dotfiles and tools, then brings up every service as a self-contained
folder - including the agent itself.

## Run

```sh
git clone --recurse-submodules https://github.com/dsonyy/homelab ~/repos/homelab
cd ~/repos/homelab
./setup.sh
```

`setup.sh` initialises the submodules, links `~/repos/dotfiles` and `~/repos/kk` to them,
runs the dotfiles setup, then installs each service. It asks for the Obsidian login once.
Put the shared `.env` in `dotfiles/` first.

cos is installed but stays off. Turn it on with `systemctl --user enable --now cos cos-brief.timer`.

From then on `just` is the command center: `just status`, `just logs <service>`,
`just restart <service>`, `just update`.

## What's inside

- **[cos](https://github.com/dsonyy/chief-of-staff)** - my chief-of-staff agent: Telegram in, Claude out, runs 24/7 (its own repo, here as a submodule)
- **services** - music, github backups, camera alarm, health sync and more, each its own folder
- **notes** - the brain vault, synced to `~/brain` with Obsidian Sync
- **a browser** the agent can drive, reachable remotely
- **self-deploy** - push to `main` and the box updates and restarts itself
- **sudo broker** - privileged commands run only after I approve them on Telegram
- secrets stay out of git; one shared `.env` feeds everything
