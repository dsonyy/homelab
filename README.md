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
runs the dotfiles setup, asks for the logins, then installs each service.
Right after installing 1Password it asks for the shared `dotfiles/.env`; cos and most services need it.
The logins are Tailscale, Claude, GitHub and Obsidian Sync. All of them work over SSH, and the ones
already done are skipped.

From then on `just` is the command center: `just status`, `just logs <service>`,
`just restart <service>`, `just update`.

## What's inside

- **[cos](https://github.com/dsonyy/chief-of-staff)** - my chief-of-staff agent: Telegram and Slack in, Claude out, runs 24/7, with a browser it can drive (its own repo, here as a submodule)
- **services** - music, github backups, camera alarm, health sync and more, each its own folder
- **notes** - the brain vault, synced to `~/brain` with Obsidian Sync
- **self-deploy** - push to `main` and the box updates itself, restarting cos only when its code changed
- **[sudo broker](https://github.com/dsonyy/chief-of-staff/tree/main/sudo)** - part of the cos repo, privileged commands run only after I approve them on Telegram
- secrets stay out of git; one shared `.env` feeds everything
