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

`setup.sh` initialises the submodules, runs the dotfiles setup, then installs each
service. From then on `just` is the command center: `just status`, `just logs <service>`,
`just restart <service>`, `just update`.

## What's inside

- **[cos](https://github.com/dsonyy/chief-of-staff)** - my chief-of-staff agent: Telegram in, Claude out, runs 24/7 (its own repo, here as a submodule)
- **services** - music, github backups, camera alarm, health sync and more, each its own folder
- **a browser** the agent can drive, reachable remotely
- **self-deploy** - push to `main` and the box updates and restarts itself
- **sudo broker** - privileged commands run only after I approve them on Telegram
- secrets stay out of git; one shared `.env` feeds everything
